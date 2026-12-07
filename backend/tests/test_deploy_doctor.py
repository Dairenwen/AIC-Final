"""Check the normal startup sequence before reporting installation readiness."""
import importlib.util
import io
import json
from pathlib import Path
import sys
from types import SimpleNamespace

import pytest


SCRIPT = Path(__file__).resolve().parents[2] / "scripts/deploy/doctor.py"
spec = importlib.util.spec_from_file_location("deployment_doctor", SCRIPT)
doctor = importlib.util.module_from_spec(spec)
spec.loader.exec_module(doctor)


def test_doctor_waits_for_ready_and_checks_the_configured_python(tmp_path, monkeypatch):
    (tmp_path / "backend").mkdir()
    python = str(tmp_path / ".venv/bin/python")
    (tmp_path / "backend/.env").write_text(f"LITERATURE_PPT_PYTHON={python}\n")
    monkeypatch.setattr(Path, "is_file", lambda _path: True)
    states = iter(["degraded", "ready"])
    requests = []

    def ready(url, timeout):
        state = next(states)
        requests.append(state)
        return io.BytesIO(json.dumps({"data": {"status": state, "components": {"database": "up"},
                            "agents": {"paper_reading": {"readiness": "READY"}}}}).encode())

    commands = []
    monkeypatch.setattr(doctor, "urlopen", ready)
    monkeypatch.setattr(doctor.time, "sleep", lambda _: None)
    monkeypatch.setattr(doctor.subprocess, "run", lambda command, **_: commands.append(command) or SimpleNamespace(returncode=0))
    monkeypatch.setattr(sys, "argv", [str(SCRIPT), "--root", str(tmp_path), "--wait", "10"])
    with pytest.raises(SystemExit) as outcome:
        doctor.main()
    assert outcome.value.code == 0
    assert requests == ["degraded", "ready"]
    assert commands[0] == [python, "-c", "import fitz, pptx"]
    assert commands[1] == [python, str(tmp_path / 'backend/app/agents/paper_reading/runtime/scripts/run_real_pdf_agent.py'), '--help']
    assert commands[2][0] == python
    assert 'chromium.launch(headless=True)' in commands[2][2]
