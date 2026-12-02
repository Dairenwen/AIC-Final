"""Check resource release and output equivalence, without production services."""
from __future__ import annotations

import json
import random
import threading
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from types import SimpleNamespace
from uuid import uuid4

import pytest
from flask import Flask
from sqlalchemy import event, text

from app.agents import team_service
from app.agents.academic_translation.service import parse_translation_stdout
from app.api import tasks as tasks_api
from app.extensions import db
from app.integrations.personal_rag.service import RetrievedChunk, _lexical_rank, _tokens
from app.tools.formula_recognition.service import FormulaRecognitionService


@pytest.fixture
def polling_app(tmp_path):
    app = Flask(__name__)
    app.config.update(
        TESTING=True,
        SQLALCHEMY_DATABASE_URI=f"sqlite:///{tmp_path / 'polling.sqlite'}",
        SQLALCHEMY_ENGINE_OPTIONS={
            "pool_size": 1,
            "max_overflow": 0,
            "pool_timeout": 0.1,
            "execution_options": {"schema_translate_map": {"zhiyan": None}},
        },
    )
    db.init_app(app)
    with app.app_context():
        with db.engine.begin() as connection:
            # Deliberately omit large Task result columns: polling must only
            # need the identity and state, irrespective of report size.
            connection.execute(text("CREATE TABLE tasks (id CHAR(32) PRIMARY KEY, status TEXT)"))
            connection.execute(text(
                "CREATE TABLE task_events (id CHAR(32) PRIMARY KEY, task_id CHAR(32), "
                "sequence BIGINT, event_type TEXT, payload JSON, created_at DATETIME)"
            ))
        yield app
        db.session.remove()
        db.engine.dispose()


def seed_events(task_id, count):
    with db.engine.begin() as connection:
        connection.execute(text("INSERT INTO tasks VALUES (:id, 'SUCCEEDED')"), {"id": task_id.hex})
        if count:
            connection.execute(
                text("INSERT INTO task_events VALUES (:id, :task_id, :seq, :kind, :payload, CURRENT_TIMESTAMP)"),
                [
                    {"id": uuid4().hex, "task_id": task_id.hex, "seq": index,
                     "kind": "task.completed" if index == count else "report.delta",
                     "payload": json.dumps({"text": f"片段 {index}"}, ensure_ascii=False)}
                    for index in range(1, count + 1)
                ],
            )


@pytest.mark.parametrize("last_id,first", [("0", 1), ("199", 200), ("broken", 1), ("-10", 1)])
def test_sse_replays_every_event_and_releases_pool_before_yield(polling_app, monkeypatch, last_id, first):
    task_id = uuid4()
    seed_events(task_id, 405)
    monkeypatch.setattr(tasks_api, "find_task", lambda _: SimpleNamespace(id=task_id))
    monkeypatch.setattr(tasks_api.time, "sleep", lambda _: None)
    with polling_app.test_request_context(headers={"Last-Event-ID": last_id}):
        response = tasks_api.task_events(str(task_id))
        frames = []
        for frame in response.response:
            # A slow client can pause indefinitely at this yield point.
            assert db.engine.pool.checkedout() == 0
            frames.append(frame)
        response.close()
    assert [int(frame.splitlines()[0].split(": ")[1]) for frame in frames] == list(range(first, 406))
    assert "event: task.completed" in frames[-1]
    assert "片段 405" in frames[-1]
    assert db.engine.pool.checkedout() == 0


def test_sse_disconnect_does_not_keep_a_connection(polling_app, monkeypatch):
    task_id = uuid4()
    seed_events(task_id, 3)
    monkeypatch.setattr(tasks_api, "find_task", lambda _: SimpleNamespace(id=task_id))
    with polling_app.test_request_context():
        response = tasks_api.task_events(str(task_id))
        next(response.response)
        assert db.engine.pool.checkedout() == 0
        response.close()
    assert db.engine.pool.checkedout() == 0


@pytest.mark.parametrize("terminal", ["SUCCEEDED", "FAILED", "CANCELED", "WAITING_INPUT", None])
def test_team_wait_releases_only_connection_and_observes_committed_status(polling_app, monkeypatch, terminal):
    child_id = uuid4()
    with db.engine.begin() as connection:
        connection.execute(text("INSERT INTO tasks VALUES (:id, 'RUNNING')"), {"id": child_id.hex})
    waits = []
    statements = []
    event.listen(db.engine, "before_cursor_execute", lambda _c, _cu, statement, *_a: statements.append(statement))

    def complete_child(_seconds):
        assert db.engine.pool.checkedout() == 0
        waits.append(1)
        # With pool_size=1, this simulates a child trying to save its result
        # while its parent is waiting. A pinned connection would time out.
        with db.engine.begin() as connection:
            if terminal is None:
                connection.execute(text("DELETE FROM tasks WHERE id=:id"), {"id": child_id.hex})
            else:
                connection.execute(text("UPDATE tasks SET status=:status WHERE id=:id"),
                                   {"id": child_id.hex, "status": terminal})

    monkeypatch.setattr(team_service.time, "sleep", complete_child)
    team_service.AgentTeamService(polling_app, lambda _: None).wait_for_child(child_id)
    assert waits == [1]
    assert db.engine.pool.checkedout() == 0
    assert not any("output_json" in statement or "trace_summary" in statement for statement in statements)


@pytest.mark.parametrize("limit", [0, 1, 5, 20, 600, -2])
def test_rag_top_k_matches_original_full_sort_with_ties(limit):
    rng = random.Random(42)
    chunks = [
        RetrievedChunk(
            chunk_id=f"chunk-{index}", document_id=f"paper-{index % 11}", title="RAG 检索",
            text=" ".join(rng.choices(["graph", "network", "检索", "研究", "evidence"], k=20)),
            section_path="方法", page_start=1, page_end=1,
        ) for index in range(500)
    ]
    question = "graph graph network 检索研究"
    counts = Counter(_tokens(question))
    expected = []
    for chunk in chunks:
        haystack = Counter(_tokens(f"{chunk.title} {chunk.section_path} {chunk.text}"))
        score = sum(min(count, haystack.get(token, 0)) for token, count in counts.items())
        if score:
            expected.append((chunk, score / max(sum(counts.values()), 1)))
    expected.sort(key=lambda item: (-item[1], item[0].document_id, item[0].chunk_id))
    assert _lexical_rank(question, chunks, limit) == expected[:limit]


def test_translation_parser_handles_large_noisy_stdout_without_changing_result():
    payload = {"outputs": {"monolingual_markdown": "译文.md"}, "segments": [{"source": "a", "target": "甲"}]}
    stdout = ('log {not json}\n' * 5000) + json.dumps(payload, ensure_ascii=False) + "\nfinished"
    assert parse_translation_stdout(stdout) == payload


def test_concurrent_formula_status_calls_share_one_expensive_probe(monkeypatch):
    service = FormulaRecognitionService(Flask(__name__))
    started = threading.Event()
    release = threading.Event()
    calls = []

    def probe():
        calls.append(1)
        started.set()
        assert release.wait(5)
        return {"ready": True, "device": "cpu"}

    monkeypatch.setattr(service, "_probe_status", probe)
    with ThreadPoolExecutor(max_workers=8) as pool:
        pending = [pool.submit(service.status) for _ in range(8)]
        try:
            assert started.wait(5)
        finally:
            release.set()
        results = [future.result(timeout=5) for future in pending]
    assert calls == [1]
    assert results == [{"ready": True, "device": "cpu"}] * 8
    service._status_cache_at -= 31
    assert service.status()["ready"] is True
    assert calls == [1, 1]
