from pathlib import Path
from zipfile import ZipFile
import hashlib
import json
import sys

from docx import Document


source = Path(sys.argv[1]).resolve()
out_dir = Path(sys.argv[2]).resolve()
out_dir.mkdir(parents=True, exist_ok=True)
doc = Document(source)

lines = []
for index, paragraph in enumerate(doc.paragraphs):
    text = paragraph.text.strip()
    if text:
        lines.append(f"P{index:04d}\t[{paragraph.style.name}]\t{text}")

for table_index, table in enumerate(doc.tables):
    lines.append(f"\nTABLE {table_index} ({len(table.rows)}x{len(table.columns)})")
    for row_index, row in enumerate(table.rows):
        values = [cell.text.replace("\n", " | ").strip() for cell in row.cells]
        lines.append(f"R{row_index:03d}\t" + " || ".join(values))

(out_dir / "reference_text_inventory.txt").write_text("\n".join(lines), encoding="utf-8")

package_parts = []
with ZipFile(source) as archive:
    for info in archive.infolist():
        package_parts.append({"path": info.filename, "size": info.file_size})

summary = {
    "reference": str(source),
    "sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
    "paragraphs": len(doc.paragraphs),
    "tables": len(doc.tables),
    "inline_shapes": len(doc.inline_shapes),
    "sections": len(doc.sections),
    "package_parts": package_parts,
}
(out_dir / "reference_summary.json").write_text(
    json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
)
print(json.dumps({k: v for k, v in summary.items() if k != "package_parts"}, ensure_ascii=False, indent=2))
