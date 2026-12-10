#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 OpenLF2 contributors
# Prints the advance widths (in em) of printable ASCII from a TrueType font, as a Lua string of 95 values.
# Usage: tools/font_widths.py scripts/base/fonts/dejavu_sans.ttf (the table in base/i18n/i18n.lua's ascii_em)
import struct, sys
data = open(sys.argv[1], "rb").read()
count = struct.unpack(">H", data[4:6])[0]
tables = {}
for i in range(count):
    tag, _, offset, length = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
    tables[tag.decode()] = offset
units = struct.unpack(">H", data[tables["head"] + 18:tables["head"] + 20])[0]
metrics = struct.unpack(">H", data[tables["hhea"] + 34:tables["hhea"] + 36])[0]
cmap = tables["cmap"]
subtables = struct.unpack(">H", data[cmap + 2:cmap + 4])[0]
glyph_of = {}
for i in range(subtables):
    platform, encoding, offset = struct.unpack(">HHI", data[cmap + 4 + 8 * i:cmap + 12 + 8 * i])
    base = cmap + offset
    if struct.unpack(">H", data[base:base + 2])[0] != 4 or (platform, encoding) not in ((3, 1), (0, 3)): continue
    segments = struct.unpack(">H", data[base + 6:base + 8])[0] // 2
    ends = struct.unpack(f">{segments}H", data[base + 14:base + 14 + 2 * segments])
    starts_at = base + 16 + 2 * segments
    starts = struct.unpack(f">{segments}H", data[starts_at:starts_at + 2 * segments])
    deltas = struct.unpack(f">{segments}h", data[starts_at + 2 * segments:starts_at + 4 * segments])
    range_at = starts_at + 4 * segments
    ranges = struct.unpack(f">{segments}H", data[range_at:range_at + 2 * segments])
    for code in range(32, 127):
        for s in range(segments):
            if starts[s] <= code <= ends[s]:
                if ranges[s] == 0: glyph = (code + deltas[s]) & 0xffff
                else:
                    at = range_at + 2 * s + ranges[s] + 2 * (code - starts[s])
                    glyph = struct.unpack(">H", data[at:at + 2])[0]
                    if glyph: glyph = (glyph + deltas[s]) & 0xffff
                glyph_of[code] = glyph
                break
    break
hmtx = tables["hmtx"]
def advance(glyph):
    glyph = min(glyph, metrics - 1)
    return struct.unpack(">H", data[hmtx + 4 * glyph:hmtx + 4 * glyph + 2])[0] / units
print(",".join(f"{advance(glyph_of[c]):.3f}".rstrip("0").rstrip(".") for c in range(32, 127)))
