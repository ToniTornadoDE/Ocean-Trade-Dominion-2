#!/usr/bin/env python3
"""Kartenbild der Weltdaten-Quelldaten (Weltdaten Story 027, AC-5).

Liest `regeldaten_quelle.json`, `weltkarte.json` und `kuesten.json` aus dem Quellordner und
zeichnet Küsten, Bögen und Häfen mit Namen in ein PNG im Referenzraum 390 x 844 dp.
Nur Standardbibliothek (kein PIL), Ausgabe deterministisch: gleiche Quelldaten, gleiches PNG.
Das Bild gehört nicht zum Spiel; es ist ein Nachweis für die Freigabe durch den Nutzer.

Aufruf (aus der Projektwurzel):
    python3 tools/weltdaten/kartenbild.py [--quelle=<Ordner>] [--ziel=<PNG>] [--massstab=3]
"""
import json, math, os, struct, sys, zlib

BREITE, HOEHE = 390, 844
SEGMENTE = 64  # wie werkzeug.json: Teilstuecke je Bogen
MEER, LAND, KUESTE = (14, 52, 62), (38, 96, 104), (120, 170, 176)
RASTER = (22, 64, 74)
BOGEN_FARBEN = [(238, 196, 96), (226, 120, 90), (150, 205, 130), (120, 170, 235), (210, 140, 220)]
HAFEN, TEXT, WARN = (248, 244, 232), (248, 244, 232), (230, 110, 90)

# 5x7-Zeichensatz, nur Grossbuchstaben, Ziffern und wenige Zeichen (Namen werden gross geschrieben).
GLYPHEN = {
 "A": "01110 10001 10001 11111 10001 10001 10001", "B": "11110 10001 10001 11110 10001 10001 11110",
 "C": "01111 10000 10000 10000 10000 10000 01111", "D": "11110 10001 10001 10001 10001 10001 11110",
 "E": "11111 10000 10000 11110 10000 10000 11111", "F": "11111 10000 10000 11110 10000 10000 10000",
 "G": "01111 10000 10000 10011 10001 10001 01111", "H": "10001 10001 10001 11111 10001 10001 10001",
 "I": "11111 00100 00100 00100 00100 00100 11111", "J": "00111 00010 00010 00010 00010 10010 01100",
 "K": "10001 10010 10100 11000 10100 10010 10001", "L": "10000 10000 10000 10000 10000 10000 11111",
 "M": "10001 11011 10101 10101 10001 10001 10001", "N": "10001 11001 10101 10011 10001 10001 10001",
 "O": "01110 10001 10001 10001 10001 10001 01110", "P": "11110 10001 10001 11110 10000 10000 10000",
 "Q": "01110 10001 10001 10001 10101 10010 01101", "R": "11110 10001 10001 11110 10100 10010 10001",
 "S": "01111 10000 10000 01110 00001 00001 11110", "T": "11111 00100 00100 00100 00100 00100 00100",
 "U": "10001 10001 10001 10001 10001 10001 01110", "V": "10001 10001 10001 10001 10001 01010 00100",
 "W": "10001 10001 10001 10101 10101 11011 10001", "X": "10001 10001 01010 00100 01010 10001 10001",
 "Y": "10001 10001 01010 00100 00100 00100 00100", "Z": "11111 00001 00010 00100 01000 10000 11111",
 "0": "01110 10001 10011 10101 11001 10001 01110", "1": "00100 01100 00100 00100 00100 00100 01110",
 "2": "01110 10001 00001 00010 00100 01000 11111", "3": "11110 00001 00001 01110 00001 00001 11110",
 "4": "00010 00110 01010 10010 11111 00010 00010", "5": "11111 10000 11110 00001 00001 10001 01110",
 "6": "00110 01000 10000 11110 10001 10001 01110", "7": "11111 00001 00010 00100 01000 01000 01000",
 "8": "01110 10001 10001 01110 10001 10001 01110", "9": "01110 10001 10001 01111 00001 00010 01100",
 "-": "00000 00000 00000 11111 00000 00000 00000", ".": "00000 00000 00000 00000 00000 01100 01100",
 ":": "00000 01100 01100 00000 01100 01100 00000", " ": "00000 00000 00000 00000 00000 00000 00000",
}


class Bild:
    """Pixelpuffer (RGB) mit Fuellen, Linien, Scheiben und Text."""

    def __init__(self, b, h, farbe):
        self.b, self.h = b, h
        self.px = bytearray(bytes(farbe) * (b * h))

    def setzen(self, x, y, f):
        if 0 <= x < self.b and 0 <= y < self.h:
            i = 3 * (y * self.b + x)
            self.px[i:i + 3] = bytes(f)

    def scheibe(self, cx, cy, r, f):
        r2 = r * r
        for y in range(int(cy - r), int(cy + r) + 1):
            for x in range(int(cx - r), int(cx + r) + 1):
                if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r2:
                    self.setzen(x, y, f)

    def linie_zug(self, pts, dicke, f):
        r = dicke / 2.0
        for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
            n = max(1, int(math.hypot(x2 - x1, y2 - y1) / max(0.5, r * 0.6)))
            for i in range(n + 1):
                t = i / n
                self.scheibe(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r, f)

    def fuellen(self, pts, f):
        """Gerade-ungerade-Fuellung eines geschlossenen Zugs, zeilenweise."""
        kanten = [(a, b) for a, b in zip(pts, pts[1:]) if a[1] != b[1]]
        for y in range(max(0, int(min(p[1] for p in pts))), min(self.h, int(max(p[1] for p in pts)) + 1)):
            yc = y + 0.5
            xs = sorted(a[0] + (yc - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
                        for a, b in kanten if (a[1] > yc) != (b[1] > yc))
            for i in range(0, len(xs) - 1, 2):
                for x in range(max(0, int(math.ceil(xs[i] - 0.5))), min(self.b, int(math.floor(xs[i + 1] - 0.5)) + 1)):
                    self.setzen(x, y, f)

    def text(self, x, y, s, skala, f, schatten=None):
        for pass_f, dx in ((schatten, skala), (f, 0)) if schatten else ((f, 0),):
            cx = x
            for ch in s.upper():
                zeilen = GLYPHEN.get(ch, GLYPHEN[" "]).split()
                for zy, zeile in enumerate(zeilen):
                    for zx, c in enumerate(zeile):
                        if c == "1":
                            for sy in range(skala):
                                for sx in range(skala):
                                    self.setzen(cx + zx * skala + sx + dx // 2, y + zy * skala + sy + dx // 2, pass_f)
                cx += 6 * skala

    def breite_text(self, s, skala):
        return 6 * skala * len(s) - skala

    def png(self, pfad):
        roh = b"".join(b"\x00" + bytes(self.px[3 * y * self.b:3 * (y + 1) * self.b]) for y in range(self.h))

        def chunk(t, d):
            return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)

        daten = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", self.b, self.h, 8, 2, 0, 0, 0))
                 + chunk(b"IDAT", zlib.compress(roh, 9)) + chunk(b"IEND", b""))
        with open(pfad, "wb") as f:
            f.write(daten)


def punkt(p):
    return (int(p["x"]), int(p["y"]))


def bezier(a, k, b, n=SEGMENTE):
    out = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        out.append((u * u * a[0] + 2 * u * t * k[0] + t * t * b[0], u * u * a[1] + 2 * u * t * k[1] + t * t * b[1]))
    return out


def _im_land(zuege, x, y):
    """Liegt (x, y) im Inneren eines Umrisses (gerade-ungerade-Regel)?"""
    for zug in zuege:
        innen = False
        for (x1, y1), (x2, y2) in zip(zug, zug[1:]):
            if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
                innen = not innen
        if innen:
            return True
    return False


def laden(ordner):
    def lesen(name):
        with open(os.path.join(ordner, name), encoding="utf-8") as f:
            return json.load(f)
    return lesen("regeldaten_quelle.json")["welt"], lesen("weltkarte.json"), lesen("kuesten.json")


def zeichnen(ordner, ziel, m):
    welt, karte, kuesten = laden(ordner)
    bild = Bild(BREITE * m, HOEHE * m, MEER)
    sk = lambda p: (p[0] * m, p[1] * m)
    for gx in range(0, BREITE + 1, 50):
        bild.linie_zug([sk((gx, 0)), sk((gx, HOEHE))], 1, RASTER)
    for gy in range(0, HOEHE + 1, 50):
        bild.linie_zug([sk((0, gy)), sk((BREITE, gy))], 1, RASTER)
    zuege = []
    for u in kuesten["umrisse"]:
        zug = []
        for s in u["stuecke"]:
            zug += [sk(p) for p in bezier(punkt(s["a"]), punkt(s["k"]), punkt(s["b"]))][:-1]
        zug.append(zug[0])
        zuege.append(zug)
        bild.fuellen(zug, LAND)
        bild.linie_zug(zug, max(2, m), KUESTE)
    lage = {int(h["id"]): (int(h["karte_x"]), int(h["karte_y"])) for h in karte["haefen"]}
    namen = {int(h["id"]): h["name_key"].split(".", 1)[1].replace("_", " ") for h in welt["haefen"]}
    seite = {int(h["id"]): h["namen_seite"] for h in karte["haefen"]}
    distanz = {(int(d["hafen_a"]), int(d["hafen_b"])): int(d["distanz"]) for d in welt["distanzen"]}
    zwei = 0
    for i, d in enumerate(karte["distanzen"]):
        pfad = []
        for b in d["boegen"]:
            pfad += [sk(p) for p in bezier(punkt(b["a"]), punkt(b["k"]), punkt(b["b"]))]
        zwei += 1 if len(d["boegen"]) == 2 else 0
        farbe = WARN if len(d["boegen"]) == 2 else BOGEN_FARBEN[int(d["hafen_a"]) % 3]
        bild.linie_zug(pfad, max(1.0, m * 0.6), farbe)
        if len(d["boegen"]) == 2:
            v = punkt(d["boegen"][0]["b"])
            bild.scheibe(v[0] * m, v[1] * m, m * 1.2, WARN)
    ts = max(2, m)
    for hid, (x, y) in sorted(lage.items()):
        bild.scheibe(x * m, y * m, m * 4.5, (20, 20, 20))
        bild.scheibe(x * m, y * m, m * 3.2, HAFEN)
        s = "%d %s" % (hid, namen[hid])
        w = bild.breite_text(s, ts)
        # `namen_seite` heisst: Name auf der Land- oder der Seeseite des Hafens; am Rand nach innen geklappt.
        land_rechts = _im_land(zuege, (x + 20) * m, y * m) or not _im_land(zuege, (x - 20) * m, y * m)
        rechts = land_rechts == (seite[hid] == "land")
        tx = x * m + 6 * m if rechts else x * m - 6 * m - w
        if tx + w > BREITE * m - 2:
            tx = x * m - 6 * m - w
        if tx < 2:
            tx = x * m + 6 * m
        bild.text(int(tx), int(y * m - 3.5 * ts), s, ts, TEXT, (0, 0, 0))
    bild.text(6 * m, 6 * m, "VORLAEUFIG - FREIGABE OFFEN", ts, WARN, (0, 0, 0))
    bild.text(6 * m, 6 * m + 10 * ts, "%d HAEFEN %d PAARE %d MIT ZWEI BOEGEN" % (len(lage), len(distanz), zwei), ts, TEXT, (0, 0, 0))
    bild.png(ziel)
    print("Kartenbild geschrieben: %s (%d x %d px, %d Haefen, %d Paare, %d mit zwei Boegen)" % (
        ziel, bild.b, bild.h, len(lage), len(distanz), zwei))


def main(argv):
    quelle = "assets/data/regeldaten/quelle"
    ziel = "production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png"
    m = 3
    for a in argv:
        if a.startswith("--quelle="):
            quelle = a[9:]
        elif a.startswith("--ziel="):
            ziel = a[7:]
        elif a.startswith("--massstab="):
            m = int(a[11:])
        else:
            print("Unbekannte Option: " + a, file=sys.stderr)
            return 1
    zeichnen(quelle, ziel, m)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
