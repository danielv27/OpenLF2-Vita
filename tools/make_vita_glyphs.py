#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 OpenLF2 contributors
# Renders the Vita button glyphs (transparent PNGs) with 4x4 supersampling; pure Python, no Pillow.
# Usage: tools/make_vita_glyphs.py scripts/base/vita
import math, os, struct, sys, zlib

OUT = sys.argv[1]
SS = 4


def png(path, w, h, pixels):
    raw = b"".join(b"\x00" + bytes(pixels[y * w * 4:(y + 1) * w * 4]) for y in range(h))
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def render(path, w, h, layers):
    """layers: [(inside(x, y) -> bool, (r, g, b, a))], painted in order over transparency."""
    pixels = [0] * (w * h * 4)
    for py in range(h):
        for px in range(w):
            r = g = b = a = 0.0
            for inside, (cr, cg, cb, ca) in layers:
                hits = 0
                for sy in range(SS):
                    for sx in range(SS):
                        if inside(px + (sx + 0.5) / SS, py + (sy + 0.5) / SS):
                            hits += 1
                if not hits:
                    continue
                la = hits / (SS * SS) * ca / 255
                na = la + a * (1 - la)
                if na > 0:
                    r = (cr * la + r * a * (1 - la)) / na
                    g = (cg * la + g * a * (1 - la)) / na
                    b = (cb * la + b * a * (1 - la)) / na
                a = na
            i = (py * w + px) * 4
            pixels[i:i + 4] = [round(r), round(g), round(b), round(a * 255)]
    png(path, w, h, pixels)


def disc(cx, cy, r):
    return lambda x, y: (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def ring(cx, cy, r1, r2):
    return lambda x, y: r1 * r1 <= (x - cx) ** 2 + (y - cy) ** 2 <= r2 * r2


def segment(ax, ay, bx, by, t):
    def inside(x, y):
        dx, dy = bx - ax, by - ay
        k = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
        return (x - ax - k * dx) ** 2 + (y - ay - k * dy) ** 2 <= (t / 2) ** 2
    return inside


def union(*shapes):
    return lambda x, y: any(s(x, y) for s in shapes)


def rect(x0, y0, x1, y1):
    return lambda x, y: x0 <= x <= x1 and y0 <= y <= y1


def rounded(x0, y0, x1, y1, r):
    def inside(x, y):
        if not (x0 <= x <= x1 and y0 <= y <= y1):
            return False
        cx = min(max(x, x0 + r), x1 - r)
        cy = min(max(y, y0 + r), y1 - r)
        return (x - cx) ** 2 + (y - cy) ** 2 <= r * r
    return inside


def polygon_outline(points, t):
    edges = [segment(*points[i], *points[(i + 1) % len(points)], t) for i in range(len(points))]
    return union(*edges)


BASE = (24, 28, 38, 255)
RIM = (120, 130, 152, 255)
COLORS = {"cross": (124, 178, 232, 255), "circle": (236, 96, 96, 255),
          "square": (216, 143, 199, 255), "triangle": (64, 208, 168, 255)}


def face_button(name, size):
    c = size / 2
    r = size / 2 - 0.5
    rim = max(1.2, size / 22)
    t = max(2.0, size / 11)
    s = size * 0.2  # symbol half-size
    if name == "cross":
        symbol = union(segment(c - s, c - s, c + s, c + s, t), segment(c - s, c + s, c + s, c - s, t))
    elif name == "circle":
        symbol = ring(c, c, s * 1.05 - t / 2, s * 1.05 + t / 2)
    elif name == "square":
        symbol = polygon_outline([(c - s, c - s), (c + s, c - s), (c + s, c + s), (c - s, c + s)], t)
    else:
        h = s * 1.15
        symbol = polygon_outline([(c, c - h), (c + h * 1.05, c + h * 0.7), (c - h * 1.05, c + h * 0.7)], t)
    render(os.path.join(OUT, f"{name}_{size}.png"), size, size,
           [(disc(c, c, r), RIM), (disc(c, c, r - rim), BASE), (symbol, COLORS[name])])


def pill(name, w, h):
    rim = max(1.2, h / 22)
    render(os.path.join(OUT, f"{name}_{h}.png"), w, h,
           [(rounded(0.5, 0.5, w - 0.5, h - 0.5, h / 2 - 0.5), RIM),
            (rounded(0.5 + rim, 0.5 + rim, w - 0.5 - rim, h - 0.5 - rim, h / 2 - 0.5 - rim), BASE)])


def dpad(size, lit=None):
    c = size / 2
    arm = size * 0.19
    reach = size / 2 - 0.5
    cross = union(rect(c - arm, c - reach, c + arm, c + reach), rect(c - reach, c - arm, c + reach, c + arm))
    inner = arm - max(1.2, size / 22)
    core = union(rect(c - inner, c - reach + 1.3, c + inner, c + reach - 1.3),
                 rect(c - reach + 1.3, c - inner, c + reach - 1.3, c + inner))
    layers = [(cross, RIM), (core, BASE)]
    marks = {"up": (c, c - reach * 0.62), "down": (c, c + reach * 0.62), "left": (c - reach * 0.62, c),
             "right": (c + reach * 0.62, c)}
    if lit:
        # The pressed arm lights up whole.
        edge = c - reach + 1.3
        arms = {"up": rect(c - inner, edge, c + inner, c - inner), "down": rect(c - inner, c + inner, c + inner, size - edge),
                "left": rect(edge, c - inner, c - inner, c + inner), "right": rect(c + inner, c - inner, size - edge, c + inner)}
        layers.append((arms[lit], (235, 240, 250, 255)))
    else:
        for direction, (mx, my) in marks.items():
            layers.append((disc(mx, my, size * 0.06), (235, 240, 250, 255)))
    render(os.path.join(OUT, f"dpad{'_' + lit if lit else ''}_{size}.png"), size, size, layers)


def stick(size):
    c = size / 2
    render(os.path.join(OUT, f"stick_{size}.png"), size, size,
           [(disc(c, c, size / 2 - 0.5), RIM), (disc(c, c, size / 2 - 0.5 - max(1.2, size / 22)), BASE),
            (ring(c, c, size * 0.2, size * 0.27), (235, 240, 250, 255))])


os.makedirs(OUT, exist_ok=True)
for size in (26, 40):
    for name in COLORS:
        face_button(name, size)
    dpad(size)
    stick(size)
for size in (14, 16, 18, 20, 22):
    for name in COLORS:
        face_button(name, size)
pill("shoulder", 34, 26)
pill("shoulder", 52, 40)
pill("wide", 62, 26)
pill("wide", 92, 40)
for lit in ("up", "down", "left", "right"):
    dpad(40, lit)
print("ok")
