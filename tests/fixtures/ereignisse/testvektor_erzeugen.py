#!/usr/bin/env python3
"""Erzeugt testvektor_k0_k2.json (Ereignisse Story 012, GDD AC-7).

Aufruf aus dem Projektordner: python3 tests/fixtures/ereignisse/testvektor_erzeugen.py
Quelle der Zufallswerte: `zufall` aus prototypes/simulationskern-spike-2026-11-09/referenz.py (MurmurHash3 x86 32,
gegen veroeffentlichte Vektoren geprueft). Die Formeln sind hier unabhaengig vom GDScript-Code nach GDD Regeln 3 bis 5
ausgeschrieben. Eingaben: Welt-Seed aus tests/fixtures/simulationskern/sz_seed.json, Regeln aus ev_r0.json.
"""
import json, sys, datetime
sys.path.insert(0, "prototypes/simulationskern-spike-2026-11-09")
from referenz import zufall

QUELLE_W = 8388608 + 4194304
ART = 40
HAEFEN = list(range(1, 13))
S = 1794096000


def bereich(w, n):
    return (w * n) >> 32


seed = int(json.load(open("tests/fixtures/simulationskern/sz_seed.json"))["welt_seed"])
ev = json.load(open("tests/fixtures/ereignisse/ev_r0.json"))
anlaesse = sorted(ev["anlaesse"], key=lambda a: a["schluessel"])
takt, streu = int(ev["ereignis_takt_s"]), int(ev["streu_pm"])
g = sum(int(a["gewicht"]) for a in anlaesse)
a_lo = takt * (1000 - streu) // 1000
a_hi = takt * (1000 + streu) // 1000
belegt = []
zeilen = []
for k in range(3):
    w = [zufall(seed, QUELLE_W, ART, 8 * k + i) for i in range(5)]
    frei = [h for h in HAEFEN if h not in belegt]
    hafen = frei[bereich(w[0], len(frei))]
    r = bereich(w[1], g)
    kum, an = 0, None
    for a in anlaesse:
        kum += int(a["gewicht"])
        if kum > r:
            an = a
            break
    f = [int(an[x]) for x in ("f_min", "f_max", "f_schritt")]
    d = [int(an[x]) for x in ("d_min", "d_max", "d_schritt")]
    faktor = f[0] + f[2] * bereich(w[2], -(-(f[1] - f[0]) // f[2]) + 1)
    dauer = d[0] + d[2] * bereich(w[3], -(-(d[1] - d[0]) // d[2]) + 1)
    abstand = a_lo + bereich(w[4], a_hi - a_lo + 1)
    belegt.append(hafen)
    zeilen.append({"k": str(k), "w": [str(x) for x in w], "hafen": str(hafen), "anlass": an["schluessel"],
                   "faktor_pm": str(faktor), "dauer_s": str(dauer), "abstand_s": str(abstand)})
out = {
    "herkunft": "prototypes/simulationskern-spike-2026-11-09/referenz.py (zufall); erzeugt mit "
                "tests/fixtures/ereignisse/testvektor_erzeugen.py am " + str(datetime.date.today()),
    "welt_seed": str(seed), "quelle_w": str(QUELLE_W), "art": str(ART), "start_s": str(S),
    "regeln": "tests/fixtures/ereignisse/ev_r0.json", "haefen": "FN-Welt12 (1 bis 12)",
    "planungen": zeilen,
}
with open("tests/fixtures/ereignisse/testvektor_k0_k2.json", "w") as fh:
    json.dump(out, fh, indent="\t", ensure_ascii=False)
    fh.write("\n")
for z in zeilen:
    print(z)
