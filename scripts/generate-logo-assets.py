from pathlib import Path
import sys

from PIL import Image


PROJECT = Path(__file__).resolve().parents[1]
SOURCE = Path(sys.argv[1]).resolve()
MOBILE = PROJECT / "mobile"


def fitted_logo(size: int, scale: float, background=None) -> Image.Image:
    source = Image.open(SOURCE).convert("RGBA")
    alpha_box = source.getchannel("A").getbbox()
    if alpha_box is None:
        raise ValueError("Le logo source ne contient aucun pixel visible.")
    source = source.crop(alpha_box)
    target = max(1, round(size * scale))
    source.thumbnail((target, target), Image.Resampling.LANCZOS)
    color = (0, 0, 0, 0) if background is None else background
    canvas = Image.new("RGBA", (size, size), color)
    position = ((size - source.width) // 2, (size - source.height) // 2)
    canvas.alpha_composite(source, position)
    return canvas


master_dir = MOBILE / "assets" / "branding"
master_dir.mkdir(parents=True, exist_ok=True)
fitted_logo(1024, 0.9).save(master_dir / "immo_togo_logo.png", optimize=True)

web_dir = MOBILE / "web"
fitted_logo(64, 0.9).save(web_dir / "favicon.png", optimize=True)
for size in (192, 512):
    fitted_logo(size, 0.84).save(web_dir / "icons" / f"Icon-{size}.png", optimize=True)
    fitted_logo(size, 0.68, (246, 248, 252, 255)).save(
        web_dir / "icons" / f"Icon-maskable-{size}.png", optimize=True
    )

android_icons = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
for folder, size in android_icons.items():
    destination = MOBILE / "android" / "app" / "src" / "main" / "res" / folder
    destination.mkdir(parents=True, exist_ok=True)
    fitted_logo(size, 0.78, (246, 248, 252, 255)).save(
        destination / "ic_launcher.png", optimize=True
    )

print("Logo Flutter, favicon, icônes Web et icônes Android générés.")
