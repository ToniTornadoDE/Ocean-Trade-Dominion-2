#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
"""Externe Referenz fuer Spike 1. Python rechnet mit unbegrenzten Ganzzahlen,
teilt also weder den 64-Bit-Pfad noch den mul32-Trick von GDScript.
Erzeugt referenz_daten.gd."""
import hashlib
import random
import struct

M32 = 0xFFFFFFFF
MAXI = 2**63 - 1


def rotl(x, r):
    return ((x << r) | (x >> (32 - r))) & M32


def murmur3_32(data, seed):
    """MurmurHash3_x86_32 nach dem veroeffentlichten Algorithmus."""
    c1, c2 = 0xCC9E2D51, 0x1B873593
    h = seed & M32
    n = len(data) // 4
    for i in range(n):
        k = struct.unpack_from("<I", data, i * 4)[0]
        k = (k * c1) & M32
        k = rotl(k, 15)
        k = (k * c2) & M32
        h ^= k
        h = rotl(h, 13)
        h = (h * 5 + 0xE6546B64) & M32
    tail = data[n * 4:]
    k = 0
    for i, b in enumerate(tail):
        k |= b << (8 * i)
    if tail:
        k = (k * c1) & M32
        k = rotl(k, 15)
        k = (k * c2) & M32
        h ^= k
    h ^= len(data)
    h ^= h >> 16
    h = (h * 0x85EBCA6B) & M32
    h ^= h >> 13
    h = (h * 0xC2B2AE35) & M32
    h ^= h >> 16
    return h


# Oeffentlich bekannte Testvektoren der x86_32-Variante.
PUBLIZIERT = [
    (b"", 0, 0x00000000),
    (b"", 1, 0x514E28B7),
    (b"", 0xFFFFFFFF, 0x81F16F39),
    (b"\xff\xff\xff\xff", 0, 0x76293B50),
    (b"\x21\x43\x65\x87", 0, 0xF55B516B),
    (b"\x21\x43\x65\x87", 0x5082EDEE, 0x2362F9DE),
    (b"\x21\x43\x65", 0, 0x7E4A8634),
    (b"\x21\x43", 0, 0xA0F7B07A),
    (b"\x21", 0, 0x72661CF4),
    (b"\x00\x00\x00\x00", 0, 0x2362F9DE),
    (b"\x00\x00\x00", 0, 0x85F0B427),
    (b"\x00\x00", 0, 0x30F4C306),
    (b"\x00", 0, 0x514E28B7),
]


def zufall(seed, quelle, art, index):
    return murmur3_32(struct.pack("<III", quelle, art, index), seed)


def sgn(x):
    return (x > 0) - (x < 0)


def rund_div(p, d):
    t = sgn(p) * sgn(d) * (abs(p) // abs(d))
    rest = abs(p - t * d)
    return t + sgn(p) * sgn(d) * (1 if 2 * rest >= abs(d) else 0)


def pruef(worte):
    p1, p2, b1, b2 = 2147483647, 2147483629, 1000003, 1000033
    h1 = h2 = 1
    for w in worte:
        h1 = (h1 * b1 + w) % p1
        h2 = (h2 * b2 + w) % p2
    return h1, h2, h1 * 2**31 + h2


def main():
    fehler = [(d.hex(), s) for d, s, e in PUBLIZIERT if murmur3_32(d, s) != e]
    if fehler:
        raise SystemExit(f"Referenz weicht von publizierten Vektoren ab: {fehler}")
    print(f"Publizierte Vektoren: {len(PUBLIZIERT)} von {len(PUBLIZIERT)} stimmen")

    r = random.Random(20261109)
    grenzen32 = [0, 1, 2, 12, 0x7FFFFFFF, 0x80000000, M32]

    murmur = []
    for s in grenzen32:
        for q in (0, 17, 2**31 - 1):
            for a in (0, 65535):
                for i in (0, 1, M32):
                    murmur.append((s, q, a, i, zufall(s, q, a, i)))
    for _ in range(300):
        s, q, a, i = r.getrandbits(32), r.getrandbits(31), r.getrandbits(16), r.getrandbits(32)
        murmur.append((s, q, a, i, zufall(s, q, a, i)))

    mul = []
    for _ in range(300):
        a, b = r.getrandbits(32), r.getrandbits(32)
        mul.append((a, b, (a * b) & M32))
    for a in grenzen32:
        for b in grenzen32:
            mul.append((a, b, (a * b) & M32))

    bereich = [(2555591991, 100, 59), (M32, 2**31, 2**31 - 1), (r.getrandbits(32), 1, 0)]
    for _ in range(300):
        w, n = r.getrandbits(32), r.randint(1, 2**31)
        bereich.append((w, n, (w * n) >> 32))

    rund = [(4135575, 1000, 4136), (-4135575, 1000, -4136), (-500, 1000, -1), (-7, 2, -4), (7, -2, -4)]
    for p, d in [(MAXI, 2**62), (-MAXI, 2**62), (MAXI, -2**62), (MAXI, 1), (-MAXI, -1), (MAXI, 3), (-MAXI, 7)]:
        rund.append((p, d, rund_div(p, d)))
    for _ in range(500):
        p = r.randint(-MAXI, MAXI) >> r.randint(0, 40)
        d = (r.randint(1, 2**62) >> r.randint(0, 40)) or 1
        d *= r.choice((-1, 1))
        rund.append((p, d, rund_div(p, d)))

    pruefs = [([5, 7],) + pruef([5, 7]), ([],) + pruef([])]
    for n in (1, 2, 64, 512):
        w = [r.getrandbits(32) for _ in range(n)]
        pruefs.append((w,) + pruef(w))
    if pruef([5, 7])[0] != 1431104176 or pruef([])[2] != 2**31 + 1:
        raise SystemExit("Pruefsumme weicht vom GDD-Beispiel ab")

    def liste(name, zeilen):
        return f"const {name} := [\n" + "".join(f"\t{list(z)},\n" for z in zeilen) + "]\n"

    sha = hashlib.sha256("Linienwerk".encode()).hexdigest()
    with open("referenz_daten.gd", "w", encoding="utf-8") as f:
        f.write("# PROTOTYPE - NOT FOR PRODUCTION\n# Erzeugt von referenz.py, nicht von Hand aendern.\nextends RefCounted\n\n")
        f.write(liste("MURMUR", murmur))
        f.write(liste("MUL32", mul))
        f.write(liste("BEREICH", bereich))
        f.write(liste("RUND", rund))
        f.write(liste("PRUEF", pruefs))
        f.write(f'const SHA256_LINIENWERK := "{sha}"\n')
    print(f"Geschrieben: {len(murmur)} Murmur, {len(mul)} mul32, {len(bereich)} Bereich, {len(rund)} rund_div, {len(pruefs)} Pruefsummen")


if __name__ == "__main__":
    main()
