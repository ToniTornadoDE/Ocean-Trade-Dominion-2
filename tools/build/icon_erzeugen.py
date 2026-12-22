#!/usr/bin/env python3
"""Zeichnet die App-Icons (ADR-0010 Entscheidung 1) aus Formen der Karte: zwei Haefen, eigene Linie, Schiff.

Eigenes Werk ohne fremde Vorlage, Farben aus design/art/art-bible.md. Nur Standardbibliothek.
Aufruf: tools/build/icon_erzeugen.py [zielordner]   (Standard: web/pwa)
"""
import math
import pathlib
import struct
import sys
import zlib

GROESSEN = (144, 180, 512)
PETROL, LAND = (0x0C, 0x34, 0x40), (0x18, 0x4C, 0x58)
MINZE, KNOCHEN = (0x40, 0xD0, 0xB0), (0xEC, 0xE4, 0xD4)
# Lagen im Einheitsquadrat, y nach unten.
HAFEN_A, HAFEN_B = (0.27, 0.70), (0.73, 0.30)


def kreis(p, m, r):
    return math.hypot(p[0] - m[0], p[1] - m[1]) - r


def strecke(p, a, b, r):
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy)))
    return kreis(p, (a[0] + t * dx, a[1] + t * dy), r)


def rumpf(p):
    """Schiff in der Mitte der Linie: Rechteck mit Bug in Fahrtrichtung, Ecken gerundet (Art Bible, Formsprache)."""
    laenge = math.hypot(HAFEN_B[0] - HAFEN_A[0], HAFEN_B[1] - HAFEN_A[1])
    ex, ey = (HAFEN_B[0] - HAFEN_A[0]) / laenge, (HAFEN_B[1] - HAFEN_A[1]) / laenge
    x, y = p[0] - 0.5, p[1] - 0.5
    u, v = x * ex + y * ey, abs(y * ex - x * ey)
    rund = 0.016
    kanten = (-u - 0.090 + rund, v - 0.050 + rund, (u - 0.100 + rund) * 0.6 + v * 0.8)
    if max(kanten) <= 0:
        return max(kanten) - rund
    ecken = ((-0.074, 0.0), (-0.074, 0.034), (0.0387, 0.034), (0.084, 0.0))
    return min(strecke((u, v), ecken[i], ecken[i + 1], rund) for i in range(3))


def farbe(p, weich):
    f = PETROL
    ebenen = (
        (min(kreis(p, (0.02, 0.10), 0.42), kreis(p, (1.02, 0.98), 0.40)), LAND),
        (strecke(p, HAFEN_A, HAFEN_B, 0.026), MINZE),
        (kreis(p, HAFEN_A, 0.115), MINZE), (kreis(p, HAFEN_A, 0.088), PETROL), (kreis(p, HAFEN_A, 0.062), KNOCHEN),
        (kreis(p, HAFEN_B, 0.115), MINZE), (kreis(p, HAFEN_B, 0.088), PETROL), (kreis(p, HAFEN_B, 0.062), KNOCHEN),
        (rumpf(p) - 0.018, PETROL), (rumpf(p), KNOCHEN),
    )
    for abstand, ton in ebenen:
        a = max(0.0, min(1.0, 0.5 - abstand / weich))
        if a:
            f = tuple(f[i] + (ton[i] - f[i]) * a for i in range(3))
    return bytes(round(k) for k in f)


def png(n):
    zeilen = b"".join(b"\0" + b"".join(farbe(((x + 0.5) / n, (y + 0.5) / n), 1.0 / n) for x in range(n)) for y in range(n))
    teil = lambda art, d: struct.pack(">I", len(d)) + art + d + struct.pack(">I", zlib.crc32(art + d))
    return (b"\x89PNG\r\n\x1a\n" + teil(b"IHDR", struct.pack(">IIBBBBB", n, n, 8, 2, 0, 0, 0))
            + teil(b"IDAT", zlib.compress(zeilen, 9)) + teil(b"IEND", b""))


if __name__ == "__main__":
    ziel = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).parents[2] / "web/pwa")
    ziel.mkdir(parents=True, exist_ok=True)
    for n in GROESSEN:
        (ziel / f"index.{n}x{n}.png").write_bytes(png(n))
