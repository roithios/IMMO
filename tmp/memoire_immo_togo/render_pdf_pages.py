from pathlib import Path
import sys

import pypdfium2 as pdfium
from PIL import Image, ImageDraw


pdf_path = Path(sys.argv[1]).resolve()
out_dir = Path(sys.argv[2]).resolve()
out_dir.mkdir(parents=True, exist_ok=True)
pdf = pdfium.PdfDocument(pdf_path)
scale = 150 / 72
rendered = []
for index in range(len(pdf)):
    bitmap = pdf[index].render(scale=scale)
    image = bitmap.to_pil().convert("RGB")
    path = out_dir / f"page-{index + 1:03d}.png"
    image.save(path, optimize=True)
    rendered.append(image)

thumb_width = 360
margin = 20
label_height = 30
for sheet_index in range(0, len(rendered), 4):
    subset = rendered[sheet_index : sheet_index + 4]
    thumbs = []
    for offset, image in enumerate(subset):
        ratio = thumb_width / image.width
        thumb = image.resize((thumb_width, round(image.height * ratio)), Image.Resampling.LANCZOS)
        card = Image.new("RGB", (thumb.width, thumb.height + label_height), "white")
        card.paste(thumb, (0, label_height))
        ImageDraw.Draw(card).text((8, 7), f"Page {sheet_index + offset + 1}", fill="black")
        thumbs.append(card)
    sheet_width = margin + sum(t.width + margin for t in thumbs)
    sheet_height = max(t.height for t in thumbs) + 2 * margin
    sheet = Image.new("RGB", (sheet_width, sheet_height), (220, 224, 230))
    x = margin
    for thumb in thumbs:
        sheet.paste(thumb, (x, margin))
        x += thumb.width + margin
    sheet.save(out_dir / f"contact-{sheet_index // 4 + 1:02d}.png", optimize=True)

print(f"{len(rendered)} pages rendues dans {out_dir}")
