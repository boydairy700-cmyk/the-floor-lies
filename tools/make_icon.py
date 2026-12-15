#!/usr/bin/env python3
"""Builds every identity image from the supplied artwork (img/logo_art.jpg).

The artwork is never cropped: each output fits the whole square inside the
visible area of its target, so the wordmark and the character both survive
launcher masks and any screen shape.
"""
import sys
from PIL import Image, ImageFilter, ImageDraw

SRC = "img/logo_art.jpg"
OUT = {}

def load():
    im = Image.open(SRC).convert("RGB")
    s = min(im.size)
    return im.crop(((im.width - s) // 2, (im.height - s) // 2,
                    (im.width + s) // 2, (im.height + s) // 2))

def backdrop(art, size, blur=18, dark=0.45):
    bg = art.resize((size, size), Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur))
    bg = Image.eval(bg, lambda v: int(v * dark))
    return bg

def contain(art, size, frac):
    inner = max(1, int(round(size * frac)))
    return art.resize((inner, inner), Image.LANCZOS), (size - inner) // 2

def rounded_mask(size, rad):
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size - 1, size - 1], radius=rad, fill=255)
    return m

def legacy(size):
    art = load()
    im = backdrop(art, size)
    small, off = contain(art, size, 0.74)
    # a soft dark plate behind the artwork keeps the gold type readable
    d = ImageDraw.Draw(im, "RGBA")
    pad = int(size * 0.035)
    d.rounded_rectangle([off - pad, off - pad, off + small.width + pad, off + small.height + pad],
                        radius=int(size * 0.06), fill=(8, 8, 12, 120))
    im.paste(small, (off, off))
    im.putalpha(rounded_mask(size, int(size * 0.2)))
    return im

def adaptive_fg(size):
    art = load()
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    small, off = contain(art, size, 0.62)
    im.paste(small, (off, off))
    return im

def adaptive_bg(size):
    art = load()
    im = backdrop(art, size, blur=26, dark=0.32).convert("RGBA")
    return im

def save(im, path):
    im.save(path)
    print("wrote", path, im.size)

art512 = legacy(512)
save(art512, "icon.png")
save(art512, "img/icon_512.png")
save(adaptive_fg(432), "img/icon_fg_432.png")
save(adaptive_bg(432), "img/icon_bg_432.png")
# previews for checking at real launcher sizes
for px in (48, 72, 96, 144, 192):
    art512.resize((px, px), Image.LANCZOS).save("/tmp/icon_%d.png" % px)
print("previews in /tmp/icon_*.png")
