#!/usr/bin/env python3
"""Prepare transparent, mobile-sized game assets and generate the app icon.

Runs in CI on a clean checkout. Original source art remains in Git; processed
RGBA files replace the working-tree copies only for the Godot export.
"""
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageOps
from rembg import new_session, remove

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
PAWNS = ("lion.png", "elephant.png", "giraffe.png", "gorilla.png")
ITEMS = (*PAWNS, "dice_sandstone.png")
MAX_EDGE = 768
session = new_session("u2net")


def cutout(path: Path) -> Image.Image:
    raw = path.read_bytes()
    result = remove(raw, session=session, alpha_matting=True,
                    alpha_matting_foreground_threshold=240,
                    alpha_matting_background_threshold=10,
                    alpha_matting_erode_size=10)
    image = Image.open(BytesIO(result)).convert("RGBA")
    alpha = image.getchannel("A")
    # Remove only tiny isolated transparency noise; preserve soft antialiased edges.
    bbox = alpha.getbbox()
    if bbox:
        image = image.crop(bbox)
    image.thumbnail((MAX_EDGE, MAX_EDGE), Image.Resampling.LANCZOS)
    image.save(path, "PNG", optimize=True, compress_level=9)
    return image


processed = {}
for name in ITEMS:
    path = ASSETS / name
    if not path.is_file():
        raise SystemExit(f"Missing required source art: {path}")
    processed[name] = cutout(path)
    if processed[name].mode != "RGBA" or processed[name].getchannel("A").getextrema()[0] >= 255:
        raise SystemExit(f"Background removal did not produce transparency: {name}")
    print(f"ASSET_READY {name} {processed[name].size[0]}x{processed[name].size[1]} RGBA {path.stat().st_size} bytes")

# A simple, legible square app icon: warm board crop plus a centered lion cut-out.
board_path = ASSETS / "board_master.jpg"
board = Image.open(board_path).convert("RGB")
side = min(board.size)
left = (board.width - side) // 2
top = (board.height - side) // 2
icon = ImageOps.fit(board.crop((left, top, left + side, top + side)),
                    (512, 512), method=Image.Resampling.LANCZOS).convert("RGBA")
lion = processed["lion.png"].copy()
lion.thumbnail((350, 390), Image.Resampling.LANCZOS)
x = (512 - lion.width) // 2
y = (512 - lion.height) // 2 + 16
icon.alpha_composite(lion, (x, y))
icon.save(ASSETS / "app_icon.png", "PNG", optimize=True, compress_level=9)
print("APP_ICON_READY assets/app_icon.png 512x512 RGBA")
