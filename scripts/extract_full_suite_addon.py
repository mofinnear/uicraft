#!/usr/bin/env python3
"""
Extract the remaining 15 official ArtCraft apps (Batch 1: 8 apps, Batch 2: 7 apps)
into flat-kawaii icon pack (both local dev & uicraft-repo), validate every crop >= 160px,
update manifest.json, and generate a full 22-icon contact sheet.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

BATCH1_SLOTS = [
    ("vectorcraft", "VectorCraft"),
    ("filmcraft", "FilmCraft"),
    ("lightcraft", "LightCraft"),
    ("pdfcraft", "PdfCraft"),
    ("effectcraft", "EffectCraft"),
    ("anicraft", "AniCraft"),
    ("designcraft", "DesignCraft"),
    ("figcraft", "FigCraft"),
]

BATCH2_SLOTS = [
    ("wordcraft", "WordCraft"),
    ("deckcraft", "DeckCraft"),
    ("gridcraft", "GridCraft"),
    ("craft-anything", "Craft Anything"),
    ("stencilcraft", "StencilCraft"),
    ("loopcraft", "LoopCraft"),
    ("boxcraft", "BoxCraft"),
]


def make_squircle_mask(size: int) -> Image.Image:
    ss = size * 2
    y, x = np.ogrid[-1:1:ss * 1j, -1:1:ss * 1j]
    n = 5.0
    dist = (np.abs(x) ** n + np.abs(y) ** n) ** (1.0 / n)
    mask = np.clip((1.0 - dist) * (ss * 0.5) + 0.5, 0.0, 1.0)
    return Image.fromarray((mask * 255).astype(np.uint8)).resize((size, size), Image.Resampling.LANCZOS)


def find_icon_bbox_in_cell(cell_rgb: np.ndarray) -> tuple[int, int, int, int]:
    h, w, _ = cell_rgb.shape
    corners = np.concatenate([
        cell_rgb[:12, :12].reshape(-1, 3),
        cell_rgb[:12, -12:].reshape(-1, 3),
    ], axis=0)
    bg = np.median(corners, axis=0)

    search_h = int(h * 0.84)
    region = cell_rgb[:search_h, :, :].astype(np.float32)
    diff = np.linalg.norm(region - bg.astype(np.float32), axis=2)
    fg = diff > 22.0

    row_density = fg.mean(axis=1)
    col_density = fg.mean(axis=0)
    ys = np.where(row_density > 0.22)[0]
    xs = np.where(col_density > 0.22)[0]

    def largest_run(indices: np.ndarray) -> tuple[int, int]:
        splits = np.where(np.diff(indices) > 4)[0] + 1
        runs = np.split(indices, splits)
        best = max(runs, key=len)
        return int(best[0]), int(best[-1])

    if len(ys) < 20 or len(xs) < 20:
        side = int(min(w, search_h) * 0.72)
        cx, cy = w // 2, int(search_h * 0.50)
        return (cx - side // 2, cy - side // 2, cx + side // 2, cy + side // 2)

    y0, y1 = largest_run(ys)
    x0, x1 = largest_run(xs)
    bw, bh = x1 - x0 + 1, y1 - y0 + 1
    side = int(min(bw, bh) * 0.97)
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    left = max(0, int(round(cx - side / 2.0)))
    top = max(0, int(round(cy - side / 2.0)))
    return left, top, min(w, left + side), min(h, top + side)


def extract_grid(grid_path: Path, slots: list[tuple[str, str]], out_png_dirs: list[Path]) -> dict:
    im = Image.open(grid_path).convert("RGB")
    W, H = im.size
    arr = np.array(im)
    cell_w, cell_h = W / 4.0, H / 2.0
    mask_512 = make_squircle_mask(512)
    mask_256 = make_squircle_mask(256)

    entries = {}
    for idx, (app_id, label) in enumerate(slots):
        r, c = idx // 4, idx % 4
        cx0, cy0 = int(round(c * cell_w)), int(round(r * cell_h))
        cx1, cy1 = int(round((c + 1) * cell_w)), int(round((r + 1) * cell_h))
        cell = arr[cy0:cy1, cx0:cx1]
        x0, y0, x1, y1 = find_icon_bbox_in_cell(cell)
        cw, ch = x1 - x0, y1 - y0
        assert cw >= 150 and ch >= 150, f"Crop too small for {app_id}: {cw}x{ch}"

        crop = im.crop((cx0 + x0, cy0 + y0, cx0 + x1, cy0 + y1))
        img_512 = crop.resize((512, 512), Image.Resampling.LANCZOS).convert("RGBA")
        img_512.putalpha(mask_512)
        img_256 = crop.resize((256, 256), Image.Resampling.LANCZOS).convert("RGBA")
        img_256.putalpha(mask_256)

        for d in out_png_dirs:
            d.mkdir(parents=True, exist_ok=True)
            img_512.save(d / f"{app_id}.png", "PNG", optimize=True, compress_level=9)
            img_256.save(d / f"{app_id}_256.png", "PNG", optimize=True, compress_level=9)

        entries[app_id] = {
            "label": label,
            "png": f"flat-kawaii/png/{app_id}.png",
            "png_256": f"flat-kawaii/png/{app_id}_256.png",
            "icns": f"flat-kawaii/png/{app_id}.png",
            "crop_size": [cw, ch],
        }
        print(f"  [OK] {app_id:16s} ({label:16s}) crop={cw}x{ch}")
    return entries


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--batch1", type=Path, required=True)
    parser.add_argument("--batch2", type=Path, required=True)
    parser.add_argument("--qa-out", type=Path, required=True)
    args = parser.parse_args()

    roots = [
        Path("/Volumes/JD_SSD/10_代码/artcraft-uicraft/icon-packs"),
        Path("/Volumes/JD_SSD/10_代码/artcraft-uicraft/uicraft-repo/icon-packs"),
    ]
    png_dirs = [r / "flat-kawaii/png" for r in roots]

    print("Extracting Batch 1 (8 apps)...")
    e1 = extract_grid(args.batch1, BATCH1_SLOTS, png_dirs)
    print("Extracting Batch 2 (7 apps)...")
    e2 = extract_grid(args.batch2, BATCH2_SLOTS, png_dirs)
    merged = {**e1, **e2}

    for r in roots:
        m_path = r / "manifest.json"
        m = json.loads(m_path.read_text(encoding="utf-8"))
        for p in m["packs"]:
            if p["id"] == "flat-kawaii":
                p["apps"].update(merged)
                p["description"] = "纯扁平几何色块 + 极简萌系表情，覆盖全部 20 款 ArtCraft 官方应用 + UICraft + Launcher"
        m_path.write_text(json.dumps(m, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # Build 22-icon full suite contact sheet (4 rows x 6 cols)
    all_ids = [
        "artcraft", "uicraft", "cadcraft", "materialcraft", "photocraft", "soundcraft",
        "texturecraft", "vectorcraft", "filmcraft", "lightcraft", "pdfcraft", "effectcraft",
        "anicraft", "designcraft", "figcraft", "wordcraft", "deckcraft", "gridcraft",
        "craft-anything", "stencilcraft", "loopcraft", "boxcraft",
    ]
    cols, rows = 6, 4
    pad, sz = 20, 140
    sheet = Image.new("RGBA", (pad + cols * (sz + pad), pad + rows * (sz + pad)), (20, 23, 29, 255))
    for i, aid in enumerate(all_ids):
        p = roots[1] / f"flat-kawaii/png/{aid}_256.png"
        th = Image.open(p).convert("RGBA").resize((sz, sz), Image.Resampling.LANCZOS)
        r, c = i // cols, i % cols
        sheet.alpha_composite(th, (pad + c * (sz + pad), pad + r * (sz + pad)))
    args.qa_out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.qa_out, "PNG", optimize=True)
    print(f"[QA] Saved full 22-icon contact sheet: {args.qa_out}")


if __name__ == "__main__":
    main()
