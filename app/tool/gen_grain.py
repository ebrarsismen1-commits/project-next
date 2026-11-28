"""Bake the Pist grain tile (tokens v2.0 pist.grain, D-075): 140 px @3x = 420x420, white with fractal value
noise in the alpha channel (baseFrequency 0.9, 2 octaves, tileable). Opacity (0.035, dark only) is applied
when drawn, never baked. Deterministic (seed 20251128) so the asset is reproducible. Standard library only."""

import pathlib
import random
import struct
import zlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/textures/pist_grain@3x.png"
TILE, SCALE, FREQ, OCTAVES = 140, 3, 0.9, 2
N = TILE * SCALE
rng = random.Random(20251128)


def lattice(cells):
    return [[rng.random() for _ in range(cells)] for _ in range(cells)]


def smooth(t):
    return t * t * (3 - 2 * t)


octaves = []
for o in range(OCTAVES):
    cells = round(TILE * FREQ * (2**o))  # lattice cells per tile, so the tile wraps seamlessly
    octaves.append((cells, lattice(cells), 0.5**o))
norm = sum(a for _, _, a in octaves)

rows = []
for y in range(N):
    row = bytearray([0])  # filter: none
    for x in range(N):
        v = 0.0
        for cells, g, amp in octaves:
            fx, fy = x * cells / N, y * cells / N
            x0, y0 = int(fx) % cells, int(fy) % cells
            x1, y1 = (x0 + 1) % cells, (y0 + 1) % cells
            tx, ty = smooth(fx - int(fx)), smooth(fy - int(fy))
            a = g[y0][x0] + (g[y0][x1] - g[y0][x0]) * tx
            b = g[y1][x0] + (g[y1][x1] - g[y1][x0]) * tx
            v += amp * (a + (b - a) * ty)
        row += bytes((255, 255, 255, int(255 * v / norm)))
    rows.append(bytes(row))


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", N, N, 8, 6, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
OUT.write_bytes(png)
print(f"wrote {OUT.relative_to(ROOT)} {N}x{N}, {len(png)} bytes")
