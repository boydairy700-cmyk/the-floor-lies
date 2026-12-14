#!/usr/bin/env python3
"""Generate the audio and image assets for الأرض تكذب (The Floor Lies).

Everything here is synthesised: no third-party audio, no third-party art.
Fonts (Almarai) are the only external asset and are SIL OFL 1.1.
"""
import math
import os
import struct
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUD = os.path.join(HERE, "audio")
IMG = os.path.join(HERE, "img")
SR = 22050


def save(name, samples):
    os.makedirs(AUD, exist_ok=True)
    samples = np.clip(samples, -1.0, 1.0)
    data = (samples * 32767).astype("<i2").tobytes()
    with wave.open(os.path.join(AUD, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


def env(n, attack=0.005, decay=None):
    t = np.linspace(0, 1, n, endpoint=False)
    a = max(1, int(attack * SR))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a)
    e[a:] = np.linspace(1, 0, n - a) ** (decay or 2.0)
    return e


def tone(freq_from, freq_to, dur, kind="sine", vol=0.5, decay=2.0):
    n = int(dur * SR)
    t = np.linspace(0, dur, n, endpoint=False)
    f = np.linspace(freq_from, freq_to, n)
    phase = 2 * math.pi * np.cumsum(f) / SR
    if kind == "sine":
        s = np.sin(phase)
    elif kind == "square":
        s = np.sign(np.sin(phase)) * 0.6
    elif kind == "saw":
        s = ((phase / math.pi) % 2.0 - 1.0) * 0.7
    else:
        s = np.sin(phase)
    return s * env(n, decay=decay) * vol


def noise(dur, vol=0.4, decay=3.0, lowpass=0.0):
    n = int(dur * SR)
    s = np.random.uniform(-1, 1, n)
    if lowpass:
        k = int(lowpass)
        if k > 1:
            s = np.convolve(s, np.ones(k) / k, mode="same")
    return s * env(n, decay=decay) * vol


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out / max(1.0, np.max(np.abs(out)) * 1.1)


def gen_audio():
    save("jump", mix(tone(420, 720, 0.10, "square", 0.32, 2.6)))
    save("land", mix(tone(150, 70, 0.11, "sine", 0.45, 3.0), noise(0.06, 0.18, 4.0, 12)))
    save("die", mix(tone(420, 70, 0.42, "saw", 0.4, 2.0), noise(0.30, 0.28, 2.4, 4)))
    save("win", mix(tone(523, 523, 0.10, "sine", 0.3, 2.0),
                    np.concatenate([np.zeros(int(0.09 * SR)), tone(659, 659, 0.10, "sine", 0.3, 2.0)]),
                    np.concatenate([np.zeros(int(0.18 * SR)), tone(784, 784, 0.28, "sine", 0.34, 1.4)])))
    save("warn", mix(tone(1000, 900, 0.05, "square", 0.16, 3.0)))
    save("spike", mix(noise(0.12, 0.3, 3.0, 3), tone(1300, 700, 0.09, "saw", 0.18, 3.0)))
    save("slam", mix(tone(110, 55, 0.26, "sine", 0.55, 2.2), noise(0.14, 0.3, 2.6, 8)))
    save("crack", mix(noise(0.07, 0.26, 4.0, 2)))
    save("doorrun", mix(tone(280, 760, 0.30, "saw", 0.22, 1.6)))
    save("swap", mix(tone(700, 1200, 0.07, "sine", 0.24, 3.0),
                     np.concatenate([np.zeros(int(0.07 * SR)), tone(1200, 500, 0.10, "sine", 0.2, 3.0)])))
    save("fake", mix(tone(620, 180, 0.34, "square", 0.24, 1.8)))
    save("shoot", mix(noise(0.08, 0.22, 4.0, 2), tone(1500, 500, 0.07, "saw", 0.14, 3.0)))
    save("slide", mix(noise(0.26, 0.2, 2.0, 22), tone(240, 160, 0.24, "sine", 0.16, 2.0)))
    save("ui", mix(tone(880, 880, 0.05, "sine", 0.2, 3.0)))


def gen_vignette():
    os.makedirs(IMG, exist_ok=True)
    w, h = 1280, 720
    yy, xx = np.mgrid[0:h, 0:w]
    cx, cy = w / 2.0, h / 2.0
    d = np.sqrt(((xx - cx) / cx) ** 2 * 0.85 + ((yy - cy) / cy) ** 2)
    a = np.clip((d - 0.55) / 0.75, 0, 1) ** 1.6 * 0.85
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img, "RGBA").save(os.path.join(IMG, "vignette.png"))


def gen_icon():
    S = 512
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=112, fill=(12, 15, 28, 255))
    # floor tile
    d.rounded_rectangle([64, 196, S - 64, S - 96], radius=26, fill=(35, 41, 69, 255))
    d.rounded_rectangle([64, 196, S - 64, 226], radius=12, fill=(62, 72, 118, 255))
    # crack
    d.line([(150, 232), (196, 300), (168, 356)], fill=(240, 196, 81, 255), width=7)
    d.line([(300, 240), (340, 306)], fill=(240, 196, 81, 255), width=6)
    # eyes on the tile
    d.ellipse([176, 268, 236, 344], fill=(255, 234, 194, 255))
    d.ellipse([276, 268, 336, 344], fill=(255, 234, 194, 255))
    d.ellipse([196, 292, 220, 322], fill=(24, 26, 40, 255))
    d.ellipse([296, 292, 320, 322], fill=(24, 26, 40, 255))
    img.save(os.path.join(HERE, "icon.png"))


if __name__ == "__main__":
    gen_audio()
    gen_vignette()
    gen_icon()
    print("assets written")
