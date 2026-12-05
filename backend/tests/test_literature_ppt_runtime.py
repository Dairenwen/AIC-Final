from __future__ import annotations

import importlib.util
import json
from pathlib import Path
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
