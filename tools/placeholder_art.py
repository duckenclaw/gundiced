#!/usr/bin/env python3
"""Draws stand-in pictures for pieces that have no final art yet.

    python3 tools/placeholder_art.py

Replace a picture in assets/ with real art under the same name, take it out of
this script, and run tools/make_palette.gd again.
"""
import random
from PIL import Image, ImageDraw

INK = (20, 13, 10, 255)
WOOD, WOOD_LIGHT = (122, 72, 38, 255), (168, 104, 56, 255)
STEEL, STEEL_LIGHT = (96, 104, 116, 255), (160, 170, 182, 255)
COLORS = {"red": (214, 62, 52, 255), "green": (84, 176, 76, 255), "purple": (150, 92, 206, 255)}


def new(w, h):
    img = Image.new("RGBA", (w, h))
    return img, ImageDraw.Draw(img)


def save(img, name, scale=4):
    img.resize((img.width * scale, img.height * scale), Image.NEAREST).save(f"assets/{name}.png")


def shotgun():
    img, d = new(42, 14)
    d.polygon([(0, 6), (10, 3), (16, 3), (16, 8), (10, 8), (2, 13), (0, 12)], fill=INK)
    d.polygon([(1, 7), (10, 4), (15, 4), (15, 7), (9, 7), (2, 12)], fill=WOOD_LIGHT)
    d.rectangle((14, 1, 41, 7), fill=INK)
    d.rectangle((15, 2, 40, 3), fill=STEEL_LIGHT)
    d.rectangle((15, 5, 40, 6), fill=STEEL)
    d.rectangle((22, 7, 32, 10), fill=INK)
    d.rectangle((23, 7, 31, 9), fill=WOOD)
    d.line((12, 9, 14, 11), fill=INK)
    save(img, "weapons/shotgun")


def lasso():
    img, d = new(26, 26)
    rope, dark = (222, 184, 112, 255), (164, 120, 62, 255)
    for i, box in enumerate([(2, 2, 20, 15), (4, 5, 22, 18), (3, 8, 21, 21)]):
        d.ellipse(box, outline=INK, width=4)
        d.ellipse([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], outline=dark if i == 1 else rope, width=2)
    d.line((18, 18, 24, 25), fill=INK, width=4)
    d.line((18, 18, 23, 24), fill=rope, width=2)
    save(img, "weapons/lasso")


def mud():
    rng = random.Random(4)
    img, d = new(32, 32)
    base, dark, wet = (92, 58, 36, 235), (66, 40, 26, 235), (138, 96, 64, 235)
    d.rounded_rectangle((1, 1, 30, 30), 7, fill=base)
    for _ in range(9):
        x, y, w = rng.randint(3, 23), rng.randint(3, 25), rng.randint(3, 7)
        d.ellipse((x, y, x + w, y + w // 2 + 1), fill=dark)
    for _ in range(7):
        x, y = rng.randint(4, 24), rng.randint(4, 27)
        d.line((x, y, x + rng.randint(1, 4), y), fill=wet)
    save(img, "props/mud", 2)


def rail():
    """Runs to the right; the board turns it."""
    img, d = new(32, 32)
    for x in (2, 10, 18, 26):
        d.rectangle((x, 4, x + 4, 27), fill=INK)
        d.rectangle((x + 1, 5, x + 3, 26), fill=WOOD)
    for y in (8, 21):
        d.rectangle((0, y, 31, y + 3), fill=INK)
        d.rectangle((0, y + 1, 31, y + 1), fill=STEEL_LIGHT)
        d.rectangle((0, y + 2, 31, y + 2), fill=STEEL)
    d.polygon([(12, 11), (21, 15.5), (12, 20)], fill=INK)
    d.polygon([(13, 13), (18, 15.5), (13, 18)], fill=(255, 209, 64, 255))
    save(img, "props/rail", 2)


def keg():
    """The barrel, painted red."""
    img = Image.open("assets/props/barrel.png").convert("RGBA")
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a and r > g + 18:
                px[x, y] = (min(255, int(r * 1.2)), int(g * 0.38), int(b * 0.5), a)
    d = ImageDraw.Draw(img)
    cx, cy = img.width // 2, img.height // 2
    d.rectangle((cx - 36, cy - 20, cx + 36, cy + 20), fill=INK)
    d.rectangle((cx - 31, cy - 15, cx + 31, cy + 15), fill=(255, 240, 209, 255))
    for x, shape in ((-26, "T"), (-6, "N"), (14, "T")):
        x += cx
        if shape == "T":
            d.rectangle((x, cy - 10, x + 13, cy - 6), fill=COLORS["red"])
            d.rectangle((x + 5, cy - 10, x + 9, cy + 10), fill=COLORS["red"])
        else:
            d.rectangle((x, cy - 10, x + 3, cy + 10), fill=COLORS["red"])
            d.rectangle((x + 10, cy - 10, x + 13, cy + 10), fill=COLORS["red"])
            d.line((x + 2, cy - 8, x + 11, cy + 8), fill=COLORS["red"], width=4)
    img.save("assets/props/explosive_barrel.png")


def button(name, color):
    img, d = new(32, 32)
    d.rounded_rectangle((3, 3, 28, 28), 3, fill=INK)
    d.rounded_rectangle((4, 4, 27, 27), 3, fill=STEEL)
    d.ellipse((7, 7, 24, 24), fill=INK)
    d.ellipse((8, 8, 23, 23), fill=color)
    d.arc((10, 10, 21, 21), 180, 280, fill=(255, 255, 255, 200), width=2)
    save(img, f"props/button_{name}", 2)


def gate(name, color):
    img, d = new(32, 32)
    for x in (2, 9, 16, 23):
        d.rectangle((x, 1, x + 6, 31), fill=INK)
        d.rectangle((x + 1, 2, x + 5, 30), fill=STEEL)
        d.rectangle((x + 2, 2, x + 2, 30), fill=STEEL_LIGHT)
    for y in (5, 21):
        d.rectangle((0, y, 31, y + 6), fill=INK)
        d.rectangle((1, y + 1, 30, y + 5), fill=color)
    save(img, f"props/gate_{name}", 2)


if __name__ == "__main__":
    shotgun(), lasso(), mud(), rail(), keg()
    for name, color in COLORS.items():
        button(name, color), gate(name, color)
