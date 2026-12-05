"""Build an editable, source-bound presentation from extracted PDF evidence."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

from PIL import Image
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.text import MSO_ANCHOR
from pptx.oxml.xmlchemy import OxmlElement
from pptx.util import Inches, Pt


NAVY = RGBColor.from_string("173761")
BLUE = RGBColor.from_string("2E73B8")
GRAY = RGBColor.from_string("64748B")


def set_font(run, size: int, color, bold: bool) -> None:
    run.font.name = "Noto Sans CJK SC"
    run.font.size = Pt(size)
    run.font.color.rgb = color
    run.font.bold = bold
    # Set the East Asian font explicitly as Office stores it independently.
    east_asian = OxmlElement("a:ea")
    east_asian.set("typeface", "Noto Sans CJK SC")
    run._r.get_or_add_rPr().append(east_asian)


def text_box(slide, text: str, x: float, y: float, width: float, height: float,
             size: int = 20, color=NAVY, bold: bool = False):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(width), Inches(height))
    frame = box.text_frame
    frame.word_wrap = True
    frame.margin_left = frame.margin_right = Inches(0.04)
    frame.margin_top = frame.margin_bottom = Inches(0.02)
    for index, line in enumerate(text.splitlines()):
        paragraph = frame.paragraphs[0] if index == 0 else frame.add_paragraph()
        paragraph.space_after = Pt(12)
        run = paragraph.add_run()
        run.text = line
        set_font(run, size, color, bold)
    return box


def new_slide(deck, title: str, footer: str):
    slide = deck.slides.add_slide(deck.slide_layouts[6])
    text_box(slide, title[:100], 0.65, 0.35, 12.0, 0.85, 27, bold=True)
    line = slide.shapes.add_shape(1, Inches(0.65), Inches(1.25), Inches(0.6), Inches(0.05))
    line.fill.solid()
    line.fill.fore_color.rgb = BLUE
    line.line.fill.background()
    text_box(slide, footer, 0.65, 7.02, 12, 0.25, 10, GRAY)
    return slide


def visible_excerpt(text: str, limit: int = 420) -> str:
    text = re.sub(r"\s+", " ", text).strip()
    return text if len(text) <= limit else text[:limit].rstrip() + "…（全文见备注）"


def present_table(slide, rows: list[list[str]]) -> None:
    # Keep the slide readable; complete extracted cells remain in the notes.
    view = rows[:10]
    columns = min(max(map(len, view)), 6)
    table = slide.shapes.add_table(len(view), columns, Inches(0.7), Inches(1.65),
                                   Inches(11.9), Inches(4.7)).table
    for row_index, row in enumerate(view):
        for col_index in range(columns):
            cell = table.cell(row_index, col_index)
            value = str(row[col_index]) if col_index < len(row) else ""
            cell.text = value if len(value) <= 20 else value[:19] + "…"
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            for paragraph in cell.text_frame.paragraphs:
                for run in paragraph.runs:
                    set_font(run, 12, NAVY, row_index == 0)


def build_presentation(evidence_path: Path, output: Path, *, slides: int = 10,
                       audience: str = "课题组", language: str = "zh",
                       tone: str = "academic", focus: str = "", requirements: str = "") -> int:
    data = json.loads(evidence_path.read_text(encoding="utf-8"))
    items = data["evidence"]
    if not items:
        raise ValueError("PDF 中没有提取到可用于汇报的正文、图片或表格")
    english = language.lower().startswith("en")
    source = str(data["source_file"])
    deck = Presentation()
    deck.slide_width, deck.slide_height = Inches(13.333), Inches(7.5)
    slide = new_slide(deck, "Literature presentation" if english else "文献汇报", source)
    text_box(slide, str(data["title"])[:100], 0.7, 1.8, 11.9, 2.1, 28, bold=True)
    label = "Source evidence · editable excerpts" if english else "基于原文证据的可编辑汇报"
    text_box(slide, label, 0.7, 4.5, 11.9, 0.7, 20, BLUE)
    text_box(slide, audience, 0.7, 5.4, 11.9, 0.5, 17, GRAY)
    slide.notes_slide.notes_text_frame.text = json.dumps(
        {"audience": audience, "language": language, "tone": tone,
         "focus": focus, "requirements": requirements, "warnings": data.get("warnings", [])},
        ensure_ascii=False, indent=2)

    # Focus only reorders source evidence. It never creates research claims.
    keywords = [word for word in re.split(r"[,，;；\s]+", focus) if word]
    selected = sorted(enumerate(items), key=lambda pair: (
        -sum(word.lower() in str(pair[1].get("text", "")).lower() for word in keywords), pair[0]))
    content_count = min(max(slides - 2, 1), len(selected))
    # Spread remaining evidence over the content pages; preserve full text in notes.
    groups = [selected[index * len(selected) // content_count:(index + 1) * len(selected) // content_count]
              for index in range(content_count)]
    for number, group in enumerate(groups, 1):
        pages = sorted({item["page"] for _, item in group})
        footer = f"{source} | {'PDF pages' if english else 'PDF 页码'}: {', '.join(map(str, pages))}"
        title = f"Source evidence {number}" if english else f"原文证据 {number}"
        slide = new_slide(deck, title, footer)
        visuals = [item for _, item in group if item["kind"] in {"picture", "table"}]
        texts = [item["text"] for _, item in group if item["kind"] == "text"]
        if visuals:
            visual = visuals[0]
            if visual["kind"] == "table":
                present_table(slide, visual["rows"])
            else:
                image_path = Path(visual["path"])
                if not image_path.is_absolute():
                    image_path = evidence_path.parent / image_path
                with Image.open(image_path) as image:
                    width, height = image.size
                scale = min(11.9 / width, 4.8 / height)
                w, h = width * scale, height * scale
                slide.shapes.add_picture(str(image_path), Inches((13.333 - w) / 2),
                                         Inches(1.55 + (4.8 - h) / 2), Inches(w), Inches(h))
            if texts:
                text_box(slide, visible_excerpt(texts[0], 70), 0.7, 6.35, 11.9, 0.5, 13, GRAY)
        else:
            text_box(slide, visible_excerpt("\n\n".join(texts)), 0.7, 1.7, 11.9, 4.95, 20)
        slide.notes_slide.notes_text_frame.text = json.dumps([item for _, item in group], ensure_ascii=False, indent=2)

    slide = new_slide(deck, "Source and review" if english else "来源与复核", source)
    summary = (f"Source: {source}\nPDF pages: {data['page_count']}\nEvidence blocks: {len(items)}"
               if english else f"来源文件：{source}\nPDF 总页数：{data['page_count']}\n提取证据块：{len(items)}")
    text_box(slide, summary, 0.7, 1.8, 11.9, 2.2, 23)
    note = ("Excerpts retain source wording. Full evidence is stored in speaker notes and the JSON file."
            if english else "页面摘录保留原文表述。完整证据保存在演讲者备注及 JSON 文件中。")
    text_box(slide, note, 0.7, 4.65, 11.9, 1.1, 18, GRAY)
    output.parent.mkdir(parents=True, exist_ok=True)
    deck.save(output)
    return len(deck.slides)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--evidence", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--slides", type=int, default=10)
    parser.add_argument("--audience", default="课题组")
    parser.add_argument("--language", default="zh")
    parser.add_argument("--tone", default="academic")
    parser.add_argument("--focus", default="")
    parser.add_argument("--requirements", default="")
    args = parser.parse_args()
    count = build_presentation(args.evidence, args.output, slides=args.slides, audience=args.audience,
                               language=args.language, tone=args.tone, focus=args.focus, requirements=args.requirements)
    print(json.dumps({"slide_count": count, "mode": "source_extract"}))


if __name__ == "__main__":
    main()
