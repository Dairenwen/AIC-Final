from __future__ import annotations

import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
from types import SimpleNamespace
from uuid import uuid4
from zipfile import ZipFile

import fitz
from PIL import Image
from pptx import Presentation


ROOT = Path(__file__).resolve().parents[1] / "runtimes" / "literature-ppt"


def load_runtime(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_pdf_to_editable_ppt_preserves_source_text_pages_and_picture(tmp_path):
    image = tmp_path / "plot.png"
    Image.new("RGB", (240, 100), "blue").save(image)
    source = tmp_path / "example-paper.pdf"
    with fitz.open() as pdf:
        for number in range(3):
            page = pdf.new_page()
            page.insert_text((50, 60), f"Study section {number + 1}", fontsize=20)
            page.insert_textbox(fitz.Rect(50, 100, 500, 200),
                                f"The source reports measured result {number + 1}. Evidence remains traceable.")
            if number == 1:
                page.insert_image(fitz.Rect(50, 250, 450, 420), filename=str(image))
        pdf.save(source)
    evidence_path = tmp_path / "evidence.json"
    payload = load_runtime("document_parser").parse_document(source, evidence_path)
    assert payload["page_count"] == 3
    assert {item["page"] for item in payload["evidence"]} == {1, 2, 3}
    assert any(item["kind"] == "picture" and Path(item["path"]).is_file() for item in payload["evidence"])

    output = tmp_path / "report.pptx"
    count = load_runtime("ppt_builder").build_presentation(evidence_path, output, slides=6,
                                                            audience="Research group", focus="result")
    deck = Presentation(output)
    assert count == len(deck.slides) == 6
    assert any("Research group" in shape.text for shape in deck.slides[0].shapes if shape.has_text_frame)
    assert any("measured result" in slide.notes_slide.notes_text_frame.text for slide in deck.slides)
    assert all(any("PDF 页码" in shape.text for shape in slide.shapes if shape.has_text_frame)
               for slide in list(deck.slides)[1:-1])
    with ZipFile(output) as archive:
        assert any(name.startswith("ppt/media/") for name in archive.namelist())
    assert json.loads(evidence_path.read_text())["source_file"] == source.name


def test_ppt_service_runs_parser_and_builder_with_venv_python(tmp_path, monkeypatch):
    """Exercise the actual subprocess boundary, not just imported runtime code."""
    from flask import Flask
    from app.extensions import db
    from app.tools.literature_ppt import LiteraturePptService

    source = tmp_path / "paper.pdf"
    with fitz.open() as pdf:
        page = pdf.new_page()
        page.insert_text((50, 60), "Research evidence", fontsize=18)
        page.insert_text((50, 100), "The study compares two measured methods using the same dataset.")
        pdf.save(source)

    # Config must retain the venv entry point, even when it links to system Python.
    result = subprocess.run(
        [sys.executable, "-c", "from app.config import Config; print(Config.LITERATURE_PPT_PYTHON)"],
        cwd=ROOT.parents[1], env={**os.environ, "LITERATURE_PPT_PYTHON": sys.executable},
        check=True, capture_output=True, text=True,
    )
    interpreter = result.stdout.strip()
    assert interpreter == str(Path(sys.executable).absolute())
    app = Flask(__name__)
    app.config.update(LITERATURE_PPT_RUNTIME_ROOT=ROOT, LITERATURE_PPT_PYTHON=interpreter,
                      LITERATURE_PPT_UPLOAD_DIR=tmp_path, LITERATURE_PPT_DATA_DIR=tmp_path / "outputs",
                      LITERATURE_PPT_TIMEOUT_SECONDS=30)
    task = SimpleNamespace(id=uuid4(), input_json={"source_path": str(source), "source_file": source.name,
                                                 "ppt_options": {"slides": 4}}, output_json={})
    monkeypatch.setattr(db.session, "get", lambda *_: task)
    monkeypatch.setattr(db.session, "commit", lambda: None)
    service = LiteraturePptService(app)
    events = []
    monkeypatch.setattr(service, "emit", lambda _task, name, *_args, **_kw: events.append(name))
    service.run(task.id, uuid4())
    assert task.status == "SUCCEEDED"
    assert task.output_json["slide_count"] == 4
    assert len(Presentation(task.output_json["artifacts"]["literature-ppt"]).slides) == 4
    assert events[-1] == "task.completed"
