from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path("c:/Projects/ent_quest_app/assets/mascot")


def is_bg_pixel(r: int, g: int, b: int, white_strict: bool) -> bool:
    mx = max(r, g, b)
    mn = min(r, g, b)
    sat = mx - mn
    # Outer paper (#F7F6F2) or white die-cut sticker halo (#FFFFFF)
    if white_strict:
        return mx >= 232 and sat <= 24
    return mx >= 218 and sat <= 34


def cutout_rgba(src_path: Path, dst_path: Path, remove_sticker_halo: bool = True, strict_bg: bool = False) -> None:
    img = Image.open(src_path).convert("RGBA")
    arr = np.array(img)
    h, w, _ = arr.shape
    rgb = arr[:, :, :3].astype(np.int32)

    visited = np.zeros((h, w), dtype=bool)
    bg = np.zeros((h, w), dtype=bool)
    q = deque()

    def seed(y: int, x: int):
        if not visited[y, x] and is_bg_pixel(int(rgb[y, x, 0]), int(rgb[y, x, 1]), int(rgb[y, x, 2]), white_strict=strict_bg):
            visited[y, x] = True
            bg[y, x] = True
            q.append((y, x))

    for x in range(w):
        seed(0, x)
        seed(h - 1, x)
    for y in range(h):
        seed(y, 0)
        seed(y, w - 1)

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                r, g, b = int(rgb[ny, nx, 0]), int(rgb[ny, nx, 1]), int(rgb[ny, nx, 2])
                if is_bg_pixel(r, g, b, white_strict=strict_bg):
                    visited[ny, nx] = True
                    bg[ny, nx] = True
                    q.append((ny, nx))

    # For strict_bg, also erase isolated light enclosed pockets inside the outer frame only
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    if remove_sticker_halo and not strict_bg:
        for _ in range(2):
            border_mask = np.zeros((h, w), dtype=bool)
            border_mask[1:, :] |= bg[:-1, :]
            border_mask[:-1, :] |= bg[1:, :]
            border_mask[:, 1:] |= bg[:, :-1]
            border_mask[:, :-1] |= bg[:, 1:]
            cand = border_mask & (~bg)
            mx = rgb.max(axis=2)
            mn = rgb.min(axis=2)
            sat = mx - mn
            fringe = cand & (mx >= 205) & (sat <= 40)
            bg |= fringe
            alpha[fringe] = 0

    # Also remove tiny faint disconnected shadow wisps (e.g. under sticker feet)
    arr[:, :, 3] = alpha
    if strict_bg:
        # Clean 1px white edge softly
        edge = np.zeros((h, w), dtype=bool)
        edge[1:, :] |= bg[:-1, :]
        edge[:-1, :] |= bg[1:, :]
        edge[:, 1:] |= bg[:, :-1]
        edge[:, :-1] |= bg[:, 1:]
        mx = rgb.max(axis=2)
        mn = rgb.min(axis=2)
        fringe = edge & (~bg) & (mx >= 218) & ((mx - mn) <= 28)
        alpha[fringe] = 0
        arr[:, :, 3] = alpha
    else:
        edge = np.zeros((h, w), dtype=bool)
        edge[1:, :] |= bg[:-1, :]
        edge[:-1, :] |= bg[1:, :]
        edge[:, 1:] |= bg[:, :-1]
        edge[:, :-1] |= bg[:, 1:]
        soft = edge & (~bg)
        mx = rgb.max(axis=2)
        alpha[soft & (mx >= 170)] = 160
        arr[:, :, 3] = alpha

    # Tight crop to opaque bbox with small clean margin
    ys, xs = np.where(alpha > 20)
    if len(ys) > 0:
        pad = 8
        y0 = max(0, int(ys.min()) - pad)
        y1 = min(h, int(ys.max()) + pad + 1)
        x0 = max(0, int(xs.min()) - pad)
        x1 = min(w, int(xs.max()) + pad + 1)
        arr = arr[y0:y1, x0:x1]

    out_img = Image.fromarray(arr, mode="RGBA")
    out_img.save(dst_path, format="PNG")
    print(f"Saved {dst_path.name}: {out_img.size} transparent_px={(arr[:,:,3]==0).sum()}")


if __name__ == "__main__":
    # Always re-read clean source sheets to guarantee zero cropping artifacts
    sheet3 = Path("C:/Users/IV/.gemini/antigravity/brain/aabec94c-97a5-41cf-a09d-196b493c8ed2/qadam_snow_leopard_style3_sheet_1798143319004.jpg")
    sheet1 = Path("C:/Users/IV/.gemini/antigravity/brain/aabec94c-97a5-41cf-a09d-196b493c8ed2/qadam_snow_leopard_style1_flat_vector_v2_1798143334915.jpg")
    celeb = Path("C:/Users/IV/.gemini/antigravity/brain/aabec94c-97a5-41cf-a09d-196b493c8ed2/.user_uploaded/media_1798143420632_84280b50.jpg")

    cutout_rgba(celeb, OUT / "barys_celebrating.png", remove_sticker_halo=True, strict_bg=True)

    s3 = Image.open(sheet3).convert("RGBA")
    w3, h3 = s3.size
    tmp_g = OUT / "_tmp_g.png"
    tmp_sl = OUT / "_tmp_sl.png"
    s3.crop((0, 0, w3 // 2, h3 // 2)).save(tmp_g)
    s3.crop((w3 // 2, h3 // 2 + 28, w3, h3)).save(tmp_sl)
    cutout_rgba(tmp_g, OUT / "barys_greeting.png", remove_sticker_halo=True)
    cutout_rgba(tmp_sl, OUT / "barys_sleeping.png", remove_sticker_halo=True)
    tmp_g.unlink(missing_ok=True)
    tmp_sl.unlink(missing_ok=True)

    s1 = Image.open(sheet1).convert("RGBA")
    w1, h1 = s1.size
    tmp_sad = OUT / "_tmp_sad.png"
    s1.crop((8, h1 // 2 + 8, w1 // 2 - 8, h1 - 8)).save(tmp_sad)
    cutout_rgba(tmp_sad, OUT / "barys_sad.png", remove_sticker_halo=True)
    tmp_sad.unlink(missing_ok=True)

    # Remove legacy .jpg
    (OUT / "barys_celebrating.jpg").unlink(missing_ok=True)
    print("All 4 transparent PNGs ready!")
