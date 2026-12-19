"""Deterministic offline v6.0 art & multi-frame sprite sheet baker for AT Recovery RPG.
Uses Pillow + NumPy to cleanly cut out generated JPGs, derive themed shadow bosses,
bake the Monarch Dungeon Gate backdrop, and generate Retro-HD multi-frame sprite sheets.
"""
import json
import math
import os
import shutil
from collections import deque

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "assets", "art")
SPRITES = os.path.join(ROOT, "assets", "sprites")
BRAIN = r"C:\Users\ahmed\.gemini\antigravity\brain\d1ca2814-bca0-47e4-9dd1-a2d70648783a"

os.makedirs(ART, exist_ok=True)
os.makedirs(SPRITES, exist_ok=True)


def cutout_dark_matte(img: Image.Image, thresh: int = 30, feather: int = 18) -> Image.Image:
    """Border flood-fill matte removal for dark-background (#090B10) boss illustrations."""
    rgba = img.convert("RGBA")
    arr = np.array(rgba, dtype=np.int16)
    h, w, _ = arr.shape
    # Sample corners for matte color
    corners = np.array([arr[2, 2, :3], arr[2, w - 3, :3], arr[h - 3, 2, :3], arr[h - 3, w - 3, :3]])
    bg = np.median(corners, axis=0)
    dist = np.sqrt(np.sum((arr[:, :, :3] - bg) ** 2, axis=2))

    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if dist[y, x] < thresh + feather:
                visited[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if not visited[y, x] and dist[y, x] < thresh + feather:
                visited[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                if dist[ny, nx] < thresh + feather:
                    visited[ny, nx] = True
                    q.append((ny, nx))

    alpha = np.full((h, w), 255, dtype=np.float32)
    alpha[visited] = np.clip((dist[visited] - thresh) / max(1, feather) * 255.0, 0, 255)
    alpha_img = Image.fromarray(alpha.astype(np.uint8), mode="L").filter(ImageFilter.GaussianBlur(0.8))
    out = rgba.copy()
    out.putalpha(alpha_img)
    return out


def recolor_boss(src: Image.Image, shadow_rgb, mid_rgb, hi_rgb, glow_rgb) -> Image.Image:
    """Luminance-preserving 3-stop duotone/tritone grade + outer rim aura."""
    rgba = src.convert("RGBA")
    arr = np.array(rgba, dtype=np.float32)
    r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
    lum = np.clip((0.299 * r + 0.587 * g + 0.114 * b) / 255.0, 0.0, 1.0)
    lum = np.power(lum, 0.85)

    s = np.array(shadow_rgb, dtype=np.float32)
    m = np.array(mid_rgb, dtype=np.float32)
    hi = np.array(hi_rgb, dtype=np.float32)

    t1 = np.clip(lum * 2.0, 0.0, 1.0)[:, :, None]
    t2 = np.clip((lum - 0.5) * 2.0, 0.0, 1.0)[:, :, None]
    low_blend = s * (1.0 - t1) + m * t1
    graded = np.where(lum[:, :, None] < 0.5, low_blend, m * (1.0 - t2) + hi * t2)

    out_arr = np.dstack([np.clip(graded, 0, 255), a]).astype(np.uint8)
    graded_img = Image.fromarray(out_arr, mode="RGBA")

    # Outer aura from blurred alpha
    glow_mask = graded_img.split()[3].filter(ImageFilter.GaussianBlur(22))
    aura = Image.new("RGBA", graded_img.size, (*glow_rgb, 0))
    aura.putalpha(glow_mask.point(lambda p: int(p * 0.55)))
    return Image.alpha_composite(aura, graded_img)


def add_lightning_arcs(img: Image.Image, color=(255, 70, 90), seed: int = 42) -> Image.Image:
    rng = np.random.default_rng(seed)
    w, h = img.size
    glow_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    core_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow_layer)
    cd = ImageDraw.Draw(core_layer)
    for _ in range(7):
        ang = rng.uniform(0, 2 * math.pi)
        r0 = rng.uniform(w * 0.14, w * 0.24)
        r1 = rng.uniform(w * 0.36, w * 0.46)
        pts = []
        steps = 10
        for i in range(steps + 1):
            t = i / steps
            rad = r0 + (r1 - r0) * t
            a = ang + rng.uniform(-0.22, 0.22) * (1 - abs(t - 0.5))
            pts.append((w * 0.5 + math.cos(a) * rad, h * 0.5 + math.sin(a) * rad))
        gd.line(pts, fill=(*color, 190), width=10)
        cd.line(pts, fill=(255, 225, 225, 235), width=3)
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(10))
    out = Image.alpha_composite(img, glow_layer)
    return Image.alpha_composite(out, core_layer)


def add_neon_ribbons(img: Image.Image) -> Image.Image:
    w, h = img.size
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    core = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    cd = ImageDraw.Draw(core)
    palette = [(255, 62, 165), (34, 228, 255), (168, 85, 247)]
    for i in range(6):
        c = palette[i % len(palette)]
        x_base = w * (0.18 + i * 0.13)
        pts = []
        for s in range(24):
            t = s / 23.0
            y = h * (0.22 + t * 0.72)
            x = x_base + math.sin(t * 5.0 + i * 1.1) * (w * 0.055)
            pts.append((x, y))
        gd.line(pts, fill=(*c, 160), width=14)
        cd.line(pts, fill=(255, 240, 255, 190), width=3)
    glow = glow.filter(ImageFilter.GaussianBlur(12))
    return Image.alpha_composite(Image.alpha_composite(glow, img), core)


def bake_bosses_and_backdrops():
    # 1. Copy mirage_boss -> boss_mirage.png
    mirage_path = os.path.join(ART, "mirage_boss.png")
    shutil.copyfile(mirage_path, os.path.join(ART, "boss_mirage.png"))
    mirage = Image.open(mirage_path).convert("RGBA").resize((1024, 1024), Image.LANCZOS)

    # 2. Cutout Boredom Leviathan from fresh generated JPG
    lev_src = os.path.join(BRAIN, "boredom_leviathan_boss_1797677529616.jpg")
    lev = cutout_dark_matte(Image.open(lev_src), thresh=26, feather=20).resize((1024, 1024), Image.LANCZOS)
    lev.save(os.path.join(ART, "boss_leviathan.png"), optimize=True)

    # 3. Stress Wraith (Crimson Specter with jagged lightning)
    wraith = recolor_boss(mirage, (18, 6, 12), (175, 22, 46), (255, 165, 145), (239, 68, 68))
    wraith = add_lightning_arcs(wraith, color=(255, 55, 75), seed=19)
    wraith.save(os.path.join(ART, "boss_wraith.png"), optimize=True)

    # 4. Chaser Hydra (Three-headed echo composite)
    base_hydra = recolor_boss(lev, (14, 8, 28), (118, 42, 188), (245, 140, 255), (168, 85, 247))
    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    for angle, dx, dy, scale, alpha_mult in [
        (-22, -165, -70, 0.72, 0.45),
        (22, 165, -70, 0.72, 0.45),
        (-12, -90, -30, 0.82, 0.70),
        (12, 90, -30, 0.82, 0.70),
        (0, 0, 25, 0.92, 1.0),
    ]:
        s = int(1024 * scale)
        copy = base_hydra.resize((s, s), Image.LANCZOS).rotate(angle, resample=Image.BICUBIC, expand=False)
        a = copy.split()[3].point(lambda p, m=alpha_mult: int(p * m))
        copy.putalpha(a)
        canvas.alpha_composite(copy, (512 - s // 2 + dx, 512 - s // 2 + dy))
    canvas.save(os.path.join(ART, "boss_hydra.png"), optimize=True)

    # 5. Doomscroll Siren (Hot-pink & electric-cyan neon phantom)
    siren = recolor_boss(mirage, (12, 10, 32), (225, 52, 162), (70, 238, 255), (255, 62, 165))
    siren = add_neon_ribbons(siren)
    siren.save(os.path.join(ART, "boss_siren.png"), optimize=True)

    # 6. Arena backdrop from fresh generated JPG
    arena_src = os.path.join(BRAIN, "boss_colosseum_arena_1797677564217.jpg")
    Image.open(arena_src).convert("RGB").resize((1600, 900), Image.LANCZOS).save(
        os.path.join(ART, "arena_bg.png"), optimize=True
    )

    # 7. 16-Bit Pixel Tavern backdrop (crisp nearest-neighbor pixel pass)
    tavern_src = os.path.join(BRAIN, "fantasy_tavern_keep_pixel_art_1797677539242.jpg")
    t_img = Image.open(tavern_src).convert("RGB").resize((400, 225), Image.NEAREST)
    t_img = t_img.quantize(colors=48, method=Image.Quantize.MEDIANCUT).convert("RGB")
    t_img = t_img.resize((1600, 900), Image.NEAREST)
    t_img.save(os.path.join(ART, "tavern_pixel_bg.png"), optimize=True)

    # 8. Monarch System Dungeon Gate backdrop (procedural swirling cyan/violet rift over graded citadel)
    c3 = Image.open(os.path.join(ART, "citadel_tier_3.png")).convert("RGB").resize((1600, 900), Image.LANCZOS)
    arr = np.array(c3, dtype=np.float32) / 255.0
    lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    # Abyssal blue-violet grade
    out = np.zeros_like(arr)
    out[:, :, 0] = np.clip(lum * 0.22 + (lum ** 2) * 0.25, 0, 1)
    out[:, :, 1] = np.clip(lum * 0.35 + (lum ** 2) * 0.48, 0, 1)
    out[:, :, 2] = np.clip(0.06 + lum * 0.65 + (lum ** 2) * 0.35, 0, 1)

    yy, xx = np.mgrid[0:900, 0:1600].astype(np.float32)
    cx, cy = 800.0, 420.0
    nx = (xx - cx) / 165.0
    ny = (yy - cy) / 275.0
    rad = np.sqrt(nx * nx + ny * ny)
    ang = np.arctan2(ny, nx)
    swirl = 0.5 + 0.5 * np.sin(ang * 5.0 - rad * 7.5 + np.cos(rad * 4.0) * 1.5)

    rim = np.exp(-((rad - 0.95) ** 2) / 0.045) * (0.7 + 0.3 * swirl)
    core = np.exp(-(rad ** 2) / 0.55) * (0.45 + 0.55 * swirl)
    halo = np.exp(-(rad ** 2) / 2.8) * 0.35

    out[:, :, 0] += core * 0.35 + rim * 0.10 + halo * 0.08
    out[:, :, 1] += core * 0.25 + rim * 0.88 + halo * 0.28
    out[:, :, 2] += core * 0.95 + rim * 1.00 + halo * 0.60

    # Mana mist & particles
    rng = np.random.default_rng(77)
    monarch = Image.fromarray(np.clip(out * 255, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")
    part = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
    pd = ImageDraw.Draw(part)
    for _ in range(140):
        px = int(rng.uniform(120, 1480))
        py = int(rng.uniform(80, 840))
        pr = int(rng.uniform(2, 6))
        col = (0, 212, 255, int(rng.uniform(110, 220))) if rng.random() > 0.35 else (167, 139, 250, 180)
        pd.ellipse((px - pr, py - pr, px + pr, py + pr), fill=col)
    part_glow = part.filter(ImageFilter.GaussianBlur(4))
    monarch = Image.alpha_composite(Image.alpha_composite(monarch, part_glow), part).convert("RGB")
    monarch.save(os.path.join(ART, "monarch_system_bg.png"), optimize=True)


def bake_hero_sheet():
    """4 rows x 6 cols @ 256x256 (1536x1024): idle(6), cast(6), hit(4), victory(4)."""
    hero = Image.open(os.path.join(ART, "guardian_knight.png")).convert("RGBA").resize((220, 220), Image.LANCZOS)
    fw, fh = 256, 256
    sheet = Image.new("RGBA", (fw * 6, fh * 4), (0, 0, 0, 0))

    def place(frame_img, col, row, dx=0, dy=0):
        cell = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        x = (fw - frame_img.width) // 2 + dx
        y = (fh - frame_img.height) // 2 + dy
        cell.alpha_composite(frame_img, (x, y))
        sheet.alpha_composite(cell, (col * fw, row * fh))

    # Row 0: 6-frame breathing idle + subtle lantern pulse
    for i in range(6):
        t = math.sin(i / 6.0 * 2 * math.pi)
        w = int(220 * (1.0 - t * 0.015))
        h = int(220 * (1.0 + t * 0.025))
        f = hero.resize((w, h), Image.LANCZOS)
        # Subtle emerald-gold glow pulse
        glow = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        r = int(26 + (t + 1) * 8)
        gd.ellipse((150 - r, 108 - r, 150 + r, 108 + r), fill=(16, 232, 160, int(45 + (t + 1) * 28)))
        glow = glow.filter(ImageFilter.GaussianBlur(14))
        sheet.alpha_composite(glow, (i * fw, 0))
        place(f, i, 0, dy=int(-t * 3))

    # Row 1: 6-frame spell cast
    for i in range(6):
        p = i / 5.0
        angle = -math.sin(p * math.pi) * 7.0
        f = hero.rotate(angle, resample=Image.BICUBIC, expand=False)
        burst = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        bd = ImageDraw.Draw(burst)
        rad = int(18 + math.sin(p * math.pi) * 58)
        bd.ellipse((170 - rad, 110 - rad, 170 + rad, 110 + rad), fill=(52, 211, 153, int(90 + math.sin(p * math.pi) * 110)))
        bd.ellipse((170 - rad // 2, 110 - rad // 2, 170 + rad // 2, 110 + rad // 2), fill=(245, 185, 66, 180))
        burst = burst.filter(ImageFilter.GaussianBlur(12))
        place(f, i, 1, dx=int(math.sin(p * math.pi) * 10))
        sheet.alpha_composite(burst, (i * fw, fh))

    # Row 2: 4-frame hit/guard
    for i in range(4):
        f = hero.copy()
        if i == 0:
            f = ImageEnhance.Brightness(f).enhance(1.75)
        recoil = (-10 if i == 0 else (-5 if i == 1 else 0))
        place(f, i, 2, dx=recoil)
        shield = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        sd = ImageDraw.Draw(shield)
        sd.arc((110, 42, 224, 214), start=290, end=70, fill=(16, 232, 160, 220 - i * 40), width=8)
        sheet.alpha_composite(shield.filter(ImageFilter.GaussianBlur(2)), (i * fw, 2 * fh))

    # Row 3: 4-frame victory
    for i in range(4):
        t = math.sin(i / 3.0 * math.pi)
        s = int(220 * (1.0 + t * 0.06))
        f = hero.resize((s, s), Image.LANCZOS)
        halo = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        hd.ellipse((58, 34, 198, 174), outline=(245, 185, 66, int(140 + t * 90)), width=6)
        sheet.alpha_composite(halo.filter(ImageFilter.GaussianBlur(4)), (i * fw, 3 * fh))
        place(f, i, 3, dy=int(-t * 8))

    sheet.save(os.path.join(SPRITES, "hero_sheet.png"), optimize=True)
    with open(os.path.join(SPRITES, "hero_sheet.json"), "w", encoding="utf-8") as fp:
        json.dump({
            "frameWidth": fw,
            "frameHeight": fh,
            "rows": {
                "idle": {"row": 0, "frames": 6},
                "cast": {"row": 1, "frames": 6},
                "hit": {"row": 2, "frames": 4},
                "victory": {"row": 3, "frames": 4},
            },
        }, fp, indent=2)


def add_pixel_outline(img: Image.Image, outline_rgb=(15, 12, 28)) -> Image.Image:
    arr = np.array(img.convert("RGBA"))
    a = arr[:, :, 3] > 60
    pad = np.pad(a, 1, mode="constant", constant_values=False)
    dilated = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    border = dilated & (~a)
    out = arr.copy()
    out[border] = [*outline_rgb, 255]
    return Image.fromarray(out, mode="RGBA")


def bake_pixel_hero_and_pet():
    # Pixel hero sheet: 48x48 base -> 4 rows x 6 cols -> x4 NEAREST (192x192 per frame)
    hero = Image.open(os.path.join(ART, "guardian_knight.png")).convert("RGBA").resize((42, 42), Image.LANCZOS)
    rgb_q = hero.convert("RGB").quantize(colors=16, method=Image.Quantize.MEDIANCUT).convert("RGBA")
    rgb_q.putalpha(hero.split()[3].point(lambda p: 255 if p > 80 else 0))
    base = add_pixel_outline(rgb_q)

    bw, bh = 48, 48
    small = Image.new("RGBA", (bw * 6, bh * 4), (0, 0, 0, 0))
    for i in range(6):
        dy = -1 if i in (2, 3) else 0
        small.alpha_composite(base, (i * bw + 3, 3 + dy))
    for i in range(6):
        dx = 2 if i in (2, 3) else 0
        small.alpha_composite(base, (i * bw + 3 + dx, bh + 3))
        if i in (2, 3, 4):
            d = ImageDraw.Draw(small)
            cx, cy = i * bw + 38, bh + 20
            d.rectangle((cx - 2, cy - 2, cx + 2, cy + 2), fill=(245, 185, 66, 255))
            d.rectangle((cx - 1, cy - 4, cx + 1, cy + 4), fill=(16, 232, 160, 255))
    for i in range(4):
        f = ImageEnhance.Brightness(base).enhance(1.6) if i == 0 else base
        small.alpha_composite(f, (i * bw + (1 if i == 0 else 3), 2 * bh + 3))
    for i in range(4):
        dy = -3 if i in (1, 2) else 0
        small.alpha_composite(base, (i * bw + 3, 3 * bh + 3 + dy))

    big = small.resize((bw * 6 * 4, bh * 4 * 4), Image.NEAREST)
    big.save(os.path.join(SPRITES, "pixel_hero_sheet.png"), optimize=True)
    with open(os.path.join(SPRITES, "pixel_hero_sheet.json"), "w", encoding="utf-8") as fp:
        json.dump({
            "frameWidth": 192,
            "frameHeight": 192,
            "rows": {
                "idle": {"row": 0, "frames": 6},
                "cast": {"row": 1, "frames": 6},
                "hit": {"row": 2, "frames": 4},
                "victory": {"row": 3, "frames": 4},
            },
        }, fp, indent=2)

    # Pixel pet sheet: evolving Ember-Fox Wisp Spirit (3 rows x 4 cols @ 32x32 -> x4 = 128x128)
    pw, ph = 32, 32
    pet_small = Image.new("RGBA", (pw * 4, ph * 3), (0, 0, 0, 0))
    for stage in range(3):
        for frame in range(4):
            cell = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            d = ImageDraw.Draw(cell)
            bob = -1 if frame in (1, 2) else 0
            if stage == 0:
                # Stage 1: Ember Wisp Spirit
                d.ellipse((10, 12 + bob, 22, 24 + bob), fill=(16, 185, 129, 255))
                d.ellipse((12, 13 + bob, 20, 21 + bob), fill=(52, 211, 153, 255))
                d.polygon([(13, 12 + bob), (16, 6 + bob - (frame % 2)), (19, 12 + bob)], fill=(245, 185, 66, 255))
                d.point([(14, 17 + bob), (18, 17 + bob)], fill=(255, 255, 255, 255))
            elif stage == 1:
                # Stage 2: Ember Fox Kit
                d.ellipse((8, 14 + bob, 22, 25 + bob), fill=(217, 119, 6, 255))
                d.ellipse((10, 15 + bob, 20, 22 + bob), fill=(245, 158, 11, 255))
                d.ellipse((9, 9 + bob, 19, 18 + bob), fill=(245, 158, 11, 255))
                d.polygon([(10, 10 + bob), (9, 5 + bob), (13, 9 + bob)], fill=(180, 83, 9, 255))
                d.polygon([(15, 9 + bob), (18, 5 + bob), (18, 10 + bob)], fill=(180, 83, 9, 255))
                d.polygon([(21, 18 + bob), (27, 13 + bob - (frame % 2)), (25, 22 + bob)], fill=(52, 211, 153, 255))
                d.point([(12, 13 + bob), (16, 13 + bob)], fill=(255, 255, 255, 255))
            else:
                # Stage 3: Radiant Sovereign Phoenix-Fox
                wing_y = -2 if frame in (1, 2) else 1
                d.polygon([(3, 12 + wing_y), (11, 15 + bob), (8, 22 + bob)], fill=(16, 232, 160, 255))
                d.polygon([(29, 12 + wing_y), (21, 15 + bob), (24, 22 + bob)], fill=(16, 232, 160, 255))
                d.ellipse((9, 13 + bob, 23, 26 + bob), fill=(245, 158, 11, 255))
                d.ellipse((11, 8 + bob, 21, 18 + bob), fill=(251, 191, 36, 255))
                d.polygon([(14, 8 + bob), (16, 3 + bob), (18, 8 + bob)], fill=(16, 232, 160, 255))
                d.point([(14, 13 + bob), (18, 13 + bob)], fill=(255, 255, 255, 255))
            cell = add_pixel_outline(cell)
            pet_small.alpha_composite(cell, (frame * pw, stage * ph))

    pet_big = pet_small.resize((pw * 4 * 4, ph * 3 * 4), Image.NEAREST)
    pet_big.save(os.path.join(SPRITES, "pixel_pet_sheet.png"), optimize=True)
    with open(os.path.join(SPRITES, "pixel_pet_sheet.json"), "w", encoding="utf-8") as fp:
        json.dump({
            "frameWidth": 128,
            "frameHeight": 128,
            "rows": {
                "stage1": {"row": 0, "frames": 4},
                "stage2": {"row": 1, "frames": 4},
                "stage3": {"row": 2, "frames": 4},
            },
        }, fp, indent=2)


if __name__ == "__main__":
    bake_bosses_and_backdrops()
    bake_hero_sheet()
    bake_pixel_hero_and_pet()
    print("Art & sprite sheets baked successfully.")
