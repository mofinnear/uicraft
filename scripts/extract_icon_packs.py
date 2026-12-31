#!/usr/bin/env python3
"""
Extract 5 ArtCraft kawaii icon packs (A-E) from 2x4 showcase grids into:
  - 1024x1024 transparent macOS squircle PNGs (card / raw)
  - 1024x1024 macOS icon-grid padded PNGs + .icns via iconutil
  - pack manifest.json for UICraft & ArtCraft Launcher
  - QA contact sheet for visual verification
"""
import argparse
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_ROOT = REPO_ROOT / "icon-packs"

PACKS = [
    {
        "id": "flat-kawaii",
        "name": "极简扁平萌系 (方案 E)",
        "name_en": "Minimalist Flat Kawaii",
        "file": "E_现代极简扁平萌系.jpg",
        "default": True,
        "description": "纯扁平几何色块 + 极简萌系表情，小尺寸锐利，适合推广至任意 macOS App",
    },
    {
        "id": "clay-3d",
        "name": "3D 软萌盲盒黏土 (方案 A)",
        "name_en": "3D Soft Clay Blind-Box",
        "file": "A_3D软萌盲盒黏土风.jpg",
        "default": False,
        "description": "皮克斯盲盒黏土立体质感 + 原版动物 Q 版萌化",
    },
    {
        "id": "flat-cats",
        "name": "日系治愈萌猫家族 (方案 B)",
        "name_en": "Kawaii Flat Cat Family",
        "file": "B_日系治愈萌猫家族.jpg",
        "default": False,
        "description": "全员职业治愈系小猫，统一萌宠 IP 辨识度拉满",
    },
    {
        "id": "plush-jelly",
        "name": "毛绒果冻玻璃质感 (方案 C)",
        "name_en": "Plush & Jelly Glass",
        "file": "C_毛绒果冻玻璃质感.jpg",
        "default": False,
        "description": "磨砂糖果果冻玻璃 + 绒毛萌宠，精致通透",
    },
    {
        "id": "pixel-tools",
        "name": "软萌像素拟人工具 (方案 D)",
        "name_en": "Kawaii Pixel Tools",
        "file": "D_软萌像素拟人工具.jpg",
        "default": False,
        "description": "复古潮玩像素风 + 拟人化萌系创意工具",
    },
]

# 2 rows x 4 cols order (slot 0..6, slot 7 is title badge)
APP_SLOTS = [
    ("cadcraft", "CADCraft"),
    ("materialcraft", "MaterialCraft"),
    ("photocraft", "PhotoCraft"),
    ("soundcraft", "SoundCraft"),
    ("texturecraft", "TextureCraft"),
    ("uicraft", "UICraft"),
    ("artcraft", "ArtCraft Launcher"),
]


def make_squircle_mask(size: int, radius_ratio: float = 0.2237) -> Image.Image:
    """Superellipse (macOS continuous corner squircle) mask with 4x supersampling."""
    ss = size * 2
    y, x = np.ogrid[-1:1:ss * 1j, -1:1:ss * 1j]
    # n=5 closely approximates Apple's continuous curvature squircle
    n = 5.0
    dist = (np.abs(x) ** n + np.abs(y) ** n) ** (1.0 / n)
    mask = np.clip((1.0 - dist) * (ss * 0.5) + 0.5, 0.0, 1.0)
    im = Image.fromarray((mask * 255).astype(np.uint8), mode="L")
    return im.resize((size, size), Image.Resampling.LANCZOS)


def find_icon_bbox_in_cell(cell_rgb: np.ndarray) -> tuple[int, int, int, int]:
    """
    Detect the squircle icon bounding box inside a single 2x4 grid cell,
    ignoring the dark charcoal background (#14171D) and the small white text label at the bottom.
    """
    h, w, _ = cell_rgb.shape
    # Sample background color from top corners of the cell
    corners = np.concatenate([
        cell_rgb[:12, :12].reshape(-1, 3),
        cell_rgb[:12, -12:].reshape(-1, 3),
    ], axis=0)
    bg = np.median(corners, axis=0)

    # Ignore bottom 18% where white label text lives
    search_h = int(h * 0.84)
    region = cell_rgb[:search_h, :, :].astype(np.float32)
    diff = np.linalg.norm(region - bg.astype(np.float32), axis=2)

    # Threshold foreground pixels that differ clearly from dark background
    fg = diff > 24.0

    # Row/col density to isolate the solid icon square (text or stray pixels have low density)
    row_density = fg.mean(axis=1)
    col_density = fg.mean(axis=0)

    ys = np.where(row_density > 0.22)[0]
    xs = np.where(col_density > 0.22)[0]

    if len(ys) < 20 or len(xs) < 20:
        # Fallback to centered square
        side = int(min(w, search_h) * 0.72)
        cx, cy = w // 2, int(search_h * 0.52)
        return (cx - side // 2, cy - side // 2, cx + side // 2, cy + side // 2)

    # Keep the largest contiguous run along y (prevents picking up stray text)
    def largest_run(indices: np.ndarray) -> tuple[int, int]:
        splits = np.where(np.diff(indices) > 4)[0] + 1
        runs = np.split(indices, splits)
        best = max(runs, key=len)
        return int(best[0]), int(best[-1])

    y0, y1 = largest_run(ys)
    x0, x1 = largest_run(xs)

    # Force square centered on detected box, inset slightly by 1.5% to avoid dark halo edge
    bw = x1 - x0 + 1
    bh = y1 - y0 + 1
    side = int(min(bw, bh) * 0.97)
    cx = (x0 + x1) / 2.0
    cy = (y0 + y1) / 2.0
    left = max(0, int(round(cx - side / 2.0)))
    top = max(0, int(round(cy - side / 2.0)))
    right = min(w, left + side)
    bottom = min(h, top + side)
    return left, top, right, bottom


def build_icns(padded_png_1024: Image.Image, out_icns: Path) -> None:
    """Create standard macOS .icns using iconutil."""
    with tempfile.TemporaryDirectory() as tmp:
        iconset = Path(tmp) / "AppIcon.iconset"
        iconset.mkdir()
        sizes = [
            (16, "icon_16x16.png"),
            (32, "icon_16x16@2x.png"),
            (32, "icon_32x32.png"),
            (64, "icon_32x32@2x.png"),
            (128, "icon_128x128.png"),
            (256, "icon_128x128@2x.png"),
            (256, "icon_256x256.png"),
            (512, "icon_256x256@2x.png"),
            (512, "icon_512x512.png"),
            (1024, "icon_512x512@2x.png"),
        ]
        for sz, fname in sizes:
            resized = padded_png_1024.resize((sz, sz), Image.Resampling.LANCZOS)
            resized.save(iconset / fname, "PNG")
        subprocess.run(
            ["iconutil", "-c", "icns", str(iconset), "-o", str(out_icns)],
            check=True,
            capture_output=True,
        )


def main() -> None:
    parser = argparse.ArgumentParser(description="Extract 2x4 icon showcase grids into macOS icon packs.")
    parser.add_argument(
        "--showcase-dir",
        type=Path,
        default=Path(os.environ.get("UICRAFT_SHOWCASE_DIR", str(REPO_ROOT / "showcase"))),
        help="Directory containing the 2x4 showcase grid images",
    )
    args = parser.parse_args()
    showcase_dir: Path = args.showcase_dir

    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    mask_1024 = make_squircle_mask(1024)
    # macOS Big Sur+ icon body occupies ~824x824 centered in 1024x1024 canvas with subtle drop shadow
    body_size = 832
    mask_body = make_squircle_mask(body_size)

    qa_rows = []
    manifest = {"version": 1, "packs": []}

    for pack in PACKS:
        src = showcase_dir / pack["file"]
        im = Image.open(src).convert("RGB")
        W, H = im.size
        arr = np.array(im)

        pack_dir = OUT_ROOT / pack["id"]
        png_dir = pack_dir / "png"
        icns_dir = pack_dir / "icns"
        png_dir.mkdir(parents=True, exist_ok=True)
        icns_dir.mkdir(parents=True, exist_ok=True)

        cell_w = W / 4.0
        cell_h = H / 2.0

        row_thumbs = []
        app_entries = {}

        for idx, (app_id, app_label) in enumerate(APP_SLOTS):
            r = idx // 4
            c = idx % 4
            cx0 = int(round(c * cell_w))
            cy0 = int(round(r * cell_h))
            cx1 = int(round((c + 1) * cell_w))
            cy1 = int(round((r + 1) * cell_h))

            cell = arr[cy0:cy1, cx0:cx1]
            x0, y0, x1, y1 = find_icon_bbox_in_cell(cell)
            crop = im.crop((cx0 + x0, cy0 + y0, cx0 + x1, cy0 + y1))

            # Full-bleed 1024x1024 squircle PNG (for Launcher cards & previews)
            full_1024 = crop.resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGBA")
            full_1024.putalpha(mask_1024)
            png_path = png_dir / f"{app_id}.png"
            full_1024.save(png_path, "PNG")

            # Also save crisp 256x256 for fast UI loading
            full_256 = full_1024.resize((256, 256), Image.Resampling.LANCZOS)
            full_256.save(png_dir / f"{app_id}_256.png", "PNG")

            # macOS padded 1024x1024 canvas for .icns
            canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
            body = crop.resize((body_size, body_size), Image.Resampling.LANCZOS).convert("RGBA")
            body.putalpha(mask_body)
            offset = (1024 - body_size) // 2
            canvas.alpha_composite(body, (offset, offset))
            icns_path = icns_dir / f"{app_id}.icns"
            build_icns(canvas, icns_path)

            app_entries[app_id] = {
                "label": app_label,
                "png": str(png_path.relative_to(OUT_ROOT)),
                "png_256": str((png_dir / f"{app_id}_256.png").relative_to(OUT_ROOT)),
                "icns": str(icns_path.relative_to(OUT_ROOT)),
                "crop_size": [x1 - x0, y1 - y0],
            }
            row_thumbs.append(full_1024.resize((160, 160), Image.Resampling.LANCZOS))

        manifest["packs"].append({
            "id": pack["id"],
            "name": pack["name"],
            "name_en": pack["name_en"],
            "default": pack["default"],
            "description": pack["description"],
            "apps": app_entries,
        })
        qa_rows.append((pack["id"], row_thumbs))
        print(f"[OK] {pack['id']}: extracted {len(APP_SLOTS)} icons (sample crop {app_entries['cadcraft']['crop_size']})")

    with open(OUT_ROOT / "manifest.json", "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)

    # Build QA contact sheet (5 rows x 7 icons) on dark bg
    pad = 24
    cell_sz = 160
    sheet_w = pad + 7 * (cell_sz + pad)
    sheet_h = pad + len(qa_rows) * (cell_sz + pad)
    sheet = Image.new("RGBA", (sheet_w, sheet_h), (20, 23, 29, 255))
    for r_idx, (_, thumbs) in enumerate(qa_rows):
        for c_idx, th in enumerate(thumbs):
            x = pad + c_idx * (cell_sz + pad)
            y = pad + r_idx * (cell_sz + pad)
            sheet.alpha_composite(th, (x, y))
    qa_path = OUT_ROOT / "qa_contact_sheet.png"
    sheet.save(qa_path, "PNG")
    print(f"[QA] Saved contact sheet: {qa_path}")


if __name__ == "__main__":
    main()
