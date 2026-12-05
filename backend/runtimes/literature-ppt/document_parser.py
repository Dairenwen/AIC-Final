"""Extract source evidence for the portable literature presentation tool."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

import fitz


def parse_document(source: Path, output: Path) -> dict:
    assets = output.parent / f"{output.stem}.assets"
    assets.mkdir(parents=True, exist_ok=True)
    evidence = []
    warnings = []
    with fitz.open(source) as document:
        title = str(document.metadata.get("title") or source.stem).strip()
        for page_number, page in enumerate(document, 1):
            # Reading order and page coordinates remain available for review.
            for block in page.get_text("blocks", sort=True):
                if block[6] != 0:
                    continue
                text = re.sub(r"[ \t]+", " ", block[4]).strip()
                if text:
                    evidence.append({"kind": "text", "page": page_number,
                                     "text": text, "bbox": list(block[:4])})
            for index, image in enumerate(page.get_image_info(), 1):
                box = fitz.Rect(image["bbox"]) & page.rect
                if box.width < 40 or box.height < 30:
                    continue
                # Render the visible region, including PDF masks and colour spaces.
                target = assets / f"page-{page_number}-picture-{index}.png"
                page.get_pixmap(matrix=fitz.Matrix(1.5, 1.5), clip=box, alpha=False).save(target)
                evidence.append({"kind": "picture", "page": page_number,
                                 "path": str(target.resolve()), "bbox": list(box)})
            for table in page.find_tables().tables:
                rows = [[cell or "" for cell in row] for row in table.extract()]
                if rows:
                    evidence.append({"kind": "table", "page": page_number,
                                     "rows": rows, "bbox": list(table.bbox)})
        page_count = len(document)
    if not any(item["kind"] == "text" for item in evidence):
        warnings.append("PDF 未提取到可编辑正文；扫描页面需要先完成 OCR。")
    payload = {"schema_version": "literature_evidence_v1", "title": title,
               "source_file": source.name, "page_count": page_count,
               "evidence": evidence, "warnings": warnings}
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    return payload


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    result = parse_document(args.input, args.output)
    print(json.dumps({"evidence_count": len(result["evidence"]), "warnings": result["warnings"]}, ensure_ascii=False))


if __name__ == "__main__":
    main()
