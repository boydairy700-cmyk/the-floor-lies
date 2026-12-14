#!/usr/bin/env python3
"""Identity assets for THE FLOOR LIES: wordmark, app icon, adaptive icon layers,
store banner and a launcher-grid mock used to check the icon at real sizes.

Everything is drawn from scratch; the only external asset is the Archivo Black
font (SIL OFL 1.1) used for the wordmark.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(HERE, "img")
ART = os.path.join(HERE, "art")
FONT = os.path.join(HERE, "fonts_en", "ArchivoBlack-Regular.ttf")

CREAM = (255, 234, 194)
CREAM_D = (222, 198, 158)
GOLD = (245, 196, 81)
GOLD_D = (196, 150, 48)
BG0 = (8, 11, 20)
BG1 = (30, 38, 62)


def font(size):
    return ImageFont.truetype(FONT, size)


def tracked(draw, xy, text, fnt, fill, tracking=0.0):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + tracking
    return x


def tracked_width(draw, text, fnt, tracking=0.0):
    return sum(draw.textlength(c, font=fnt) for c in text) + tracking * max(0, len(text) - 1)


def vgrad(size, top, bottom):
    w, h = size
    img = Image.new("RGB", (1, h))
    for y in range(h):
        k = y / max(1, h - 1)
        img.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * k) for i in range(3)))
    return img.resize((w, h))


def crack_polyline(x, y0, y1, amp=9, segs=6):
    pts = []
    for i in range(segs + 1):
        k = i / segs
        pts.append((x + (amp if i % 2 else -amp) * (0.5 + 0.5 * math.sin(i)), y0 + (y1 - y0) * k))
    return pts


def tile_piece(size, radius, split="left"):
    """One half of a cracked floor tile, as RGBA."""
    w, h = size
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=CREAM + (255,))
    # top lip
    d.rounded_rectangle([0, 0, w - 1, int(h * 0.16)], radius=radius, fill=(255, 246, 216, 255))
    d.rectangle([0, int(h * 0.10), w - 1, int(h * 0.17)], fill=(255, 246, 216, 255))
    # bottom shade
    d.rectangle([0, h - int(h * 0.10), w - 1, h - 1], fill=CREAM_D + (255,))
    if split == "left":
        mask = Image.new("L", (w, h), 255)
        md = ImageDraw.Draw(mask)
        md.polygon([(w - 1, 0), (w - 1, h)] + [(w - 1 - x, y) for x, y in
                   [(14, h), (8, int(h * 0.78)), (16, int(h * 0.6)), (6, int(h * 0.4)), (14, int(h * 0.2)), (6, 0)]],
                   fill=0)
        img.putalpha(Image.composite(img.getchannel("A"), Image.new("L", (w, h), 0), mask))
    return img


def draw_wordmark(width=2048):
    """THE / FLOOR LIES — two-line lockup with a broken gold floor line."""
    pad = 24
    big = font(300)
    small = font(104)
    probe = Image.new("RGBA", (10, 10))
    pd = ImageDraw.Draw(probe)

    word = "FLOOR LIES"
    track = -6.0
    w_word = tracked_width(pd, word, big, track)
    w_the = tracked_width(pd, "THE", small, 34.0)
    total = max(w_word, w_the)
    H = int(104 + 40 + 300 * 1.05 + 150)
    img = Image.new("RGBA", (int(total + pad * 2), H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    x0 = pad
    tracked(d, (x0, 6), "THE", small, GOLD + (255,), 34.0)
    cap_top = 150
    tracked(d, (x0, cap_top), word, big, CREAM + (255,), track)
    asc, desc = big.getmetrics()
    baseline = cap_top + asc

    ly = baseline + 34
    line_x0 = x0 + 10
    line_x1 = x0 + w_word - 10
    gap_c = x0 + w_word * 0.60
    gap_w = 58.0
    d.rounded_rectangle([line_x0, ly, gap_c - gap_w * 0.5, ly + 10], radius=5, fill=GOLD + (255,))
    d.rounded_rectangle([gap_c + gap_w * 0.5, ly, line_x1, ly + 10], radius=5, fill=GOLD + (255,))
    drop = 42
    d.rounded_rectangle([gap_c - 21, ly + drop, gap_c + 21, ly + drop + 10], radius=5, fill=GOLD_D + (235,))
    d.rounded_rectangle([gap_c + 34, ly + drop + 26, gap_c + 50, ly + drop + 33], radius=3, fill=GOLD_D + (150,))
    d.rounded_rectangle([gap_c - 48, ly + drop + 34, gap_c - 36, ly + drop + 40], radius=3, fill=GOLD_D + (110,))

    img = ImageOps.expand(img.crop(img.getbbox()), border=14, fill=(0, 0, 0, 0))
    img = img.resize((width, int(img.height * width / img.width)), Image.LANCZOS)
    img.save(os.path.join(IMG, "logo_wordmark.png"))
    return img


def draw_icon(size=512):
    S = size
    base = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    grad = vgrad((S, S), (20, 26, 45), (44, 54, 88)).convert("RGBA")
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=int(S * 0.22), fill=255)
    base.paste(grad, (0, 0), mask)
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([S * 0.10, S * 0.14, S * 0.90, S * 0.80], fill=(245, 196, 81, 44))
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.10))
    base.alpha_composite(Image.composite(glow, Image.new("RGBA", (S, S), (0, 0, 0, 0)), mask))
    tw, th = int(S * 0.62), int(S * 0.34)
    left = tile_piece((tw, th), int(th * 0.18), "left")
    right = tile_piece((tw, th), int(th * 0.18), "right").transpose(Image.FLIP_LEFT_RIGHT)
    cx, cy = S * 0.5, S * 0.46
    sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.rounded_rectangle([cx - tw * 0.58, cy - th * 0.30, cx + tw * 0.62, cy + th * 0.72],
                         radius=int(th * 0.18), fill=(0, 0, 0, 150))
    sh = sh.filter(ImageFilter.GaussianBlur(S * 0.025))
    base.alpha_composite(Image.composite(sh, Image.new("RGBA", (S, S), (0, 0, 0, 0)), mask))
    lx = int(cx - tw * 0.54)
    ly = int(cy - th * 0.52)
    base.alpha_composite(left, (lx, ly))
    r = right.rotate(-7, expand=True, resample=Image.BICUBIC)
    base.alpha_composite(r, (int(cx + tw * 0.06), int(cy - th * 0.24)))
    d = ImageDraw.Draw(base)
    for (px, py, pr, a) in [(cx + tw * 0.34, cy + th * 0.78, S * 0.013, 160),
                            (cx - tw * 0.40, cy + th * 0.86, S * 0.010, 120)]:
        d.ellipse([px - pr, py - pr, px + pr, py + pr], fill=CREAM + (a,))
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.paste(base, (0, 0), mask)
    rim = ImageDraw.Draw(out)
    rim.rounded_rectangle([1, 1, S - 2, S - 2], radius=int(S * 0.22), outline=(245, 196, 81, 60), width=max(2, S // 128))
    out.save(os.path.join(IMG, "icon_512.png"))
    return out


def draw_adaptive(size=432):
    """Foreground layer: tile only, inside the 66% safe zone. Background: flat."""
    S = size
    fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    tw, th = int(S * 0.50), int(S * 0.28)
    left = tile_piece((tw, th), int(th * 0.20), "left")
    right = tile_piece((tw, th), int(th * 0.20), "right").transpose(Image.FLIP_LEFT_RIGHT)
    cx, cy = S * 0.5, S * 0.5
    fg.alpha_composite(left, (int(cx - tw * 0.52), int(cy - th * 0.5)))
    r = right.rotate(-5, expand=True, resample=Image.BICUBIC)
    fg.alpha_composite(r, (int(cx + tw * 0.02), int(cy - th * 0.34)))
    fg.save(os.path.join(IMG, "icon_fg_432.png"))
    bg = vgrad((S, S), (20, 26, 45), (44, 54, 88)).convert("RGBA")
    bg.save(os.path.join(IMG, "icon_bg_432.png"))


def draw_banner(w=1280, h=640):
    img = vgrad((w, h), BG0, (18, 23, 38)).convert("RGBA")
    d = ImageDraw.Draw(img)
    # floor strip
    d.rectangle([0, int(h * 0.86), w, h], fill=(22, 26, 44, 255))
    for i in range(0, w, 80):
        d.rectangle([i + 2, int(h * 0.86) + 2, i + 78, h - 2], fill=(28, 34, 56, 255))
        d.rectangle([i + 2, int(h * 0.86) + 2, i + 78, int(h * 0.86) + 7], fill=(48, 56, 92, 255))
    d.rectangle([0, int(h * 0.86), w, int(h * 0.86) + 3], fill=(60, 70, 112, 255))
    # a tile falling out of the floor
    d.rounded_rectangle([w * 0.62, h * 0.90, w * 0.62 + 72, h * 0.90 + 34], radius=7, fill=(34, 40, 66, 255))
    # glow
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([w * 0.10, h * 0.10, w * 0.90, h * 0.80], fill=(245, 196, 81, 26))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(70)))
    logo = Image.open(os.path.join(IMG, "logo_wordmark.png")).convert("RGBA")
    lw = int(w * 0.74)
    logo = logo.resize((lw, int(logo.height * lw / logo.width)), Image.LANCZOS)
    img.alpha_composite(logo, ((w - lw) // 2, int(h * 0.34)))
    img.convert("RGB").save(os.path.join(ART, "banner_1280x640.png"))


def launcher_mock(path):
    """A phone home screen at 1080x2160 with our icon in the grid, plus size strip."""
    W, H = 1080, 2160
    img = vgrad((W, H), (10, 12, 22), (26, 32, 52)).convert("RGBA")
    d = ImageDraw.Draw(img)
    d.text((60, 40), "22:41", font=font(46), fill=(240, 240, 245))
    d.text((W - 150, 40), "4G  82%", font=font(34), fill=(220, 220, 230))

    icon = Image.open(os.path.join(IMG, "icon_512.png")).convert("RGBA")
    cell = 144
    gap = 42
    cols = 4
    x0 = (W - (cols * cell + (cols - 1) * gap)) // 2
    y0 = 320
    names = ["Mail", "Photos", "Maps", "Notes", "Music", "Files", "Clock", "Camera",
             "Store", "Bank", "News", "Video"]
    palette = [(70, 90, 140), (120, 80, 120), (70, 120, 110), (140, 110, 70),
               (90, 100, 160), (110, 90, 70), (60, 80, 110), (120, 70, 80),
               (80, 110, 90), (100, 90, 140), (70, 100, 130), (110, 100, 80)]
    ours_at = 6
    n = 0
    for row in range(4):
        for col in range(cols):
            if n >= 12:
                break
            cx = x0 + col * (cell + gap)
            cy = y0 + row * (cell + gap)
            if n == ours_at:
                ic = icon.resize((cell, cell), Image.LANCZOS)
                img.alpha_composite(ic, (cx, cy))
                label = "Floor Lies"
                lf = font(22)
            else:
                c = palette[n]
                d.rounded_rectangle([cx, cy, cx + cell - 1, cy + cell - 1], radius=36, fill=c + (255,))
                d.ellipse([cx + 40, cy + 40, cx + cell - 40, cy + cell - 40], fill=(255, 255, 255, 60))
                label = names[n]
                lf = font(22)
            tw = d.textlength(label, font=lf)
            d.text((cx + (cell - tw) / 2, cy + cell + 12), label, font=lf, fill=(238, 238, 245))
            n += 1

    # size strip: same icon at 48 / 72 / 96 / 144
    sy = H - 380
    d.text((60, sy - 60), "Icon at launcher sizes", font=font(32), fill=(190, 196, 215))
    sx = 60
    for s in (48, 72, 96, 144):
        ic = icon.resize((s, s), Image.LANCZOS)
        img.alpha_composite(ic, (sx, sy + (144 - s) // 2))
        sx += s + 50
    # circle mask variant (Pixel launcher)
    cm = Image.new("L", (cell, cell), 0)
    ImageDraw.Draw(cm).ellipse([0, 0, cell - 1, cell - 1], fill=255)
    circ = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
    circ.paste(icon.resize((cell, cell), Image.LANCZOS), (0, 0), cm)
    img.alpha_composite(circ, (sx + 30, sy))
    d.text((sx + 30, sy + cell + 12), "circle mask", font=font(24), fill=(200, 200, 215))
    img.convert("RGB").save(path)


if __name__ == "__main__":
    os.makedirs(IMG, exist_ok=True)
    os.makedirs(ART, exist_ok=True)
    wm = draw_wordmark()
    print("wordmark", wm.size)
    draw_icon()
    draw_adaptive()
    draw_banner()
    launcher_mock("/downloads/launcher_grid.png")
    print("assets written")


def adaptive_mock(path):
    """What Android shows: background + foreground layers, squircle and circle masked."""
    fg = Image.open(os.path.join(IMG, "icon_fg_432.png")).convert("RGBA")
    bg = Image.open(os.path.join(IMG, "icon_bg_432.png")).convert("RGBA")
    comp = Image.alpha_composite(bg, fg)
    comp.save(os.path.join(IMG, "icon_adaptive_preview.png"))
    cell = 192
    out = Image.new("RGBA", (cell * 2 + 120, cell + 70), (24, 27, 38, 255))
    d = ImageDraw.Draw(out)
    for i, kind in enumerate(("squircle", "circle")):
        m = Image.new("L", (432, 432), 0)
        md = ImageDraw.Draw(m)
        if kind == "circle":
            md.ellipse([0, 0, 431, 431], fill=255)
        else:
            md.rounded_rectangle([0, 0, 431, 431], radius=120, fill=255)
        ic = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
        ic.paste(comp, (0, 0), m)
        ic = ic.resize((cell, cell), Image.LANCZOS)
        out.alpha_composite(ic, (30 + i * (cell + 60), 20))
        d.text((30 + i * (cell + 60), cell + 34), kind, font=font(24), fill=(210, 214, 230))
    out.convert("RGB").save(path)
