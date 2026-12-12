#!/usr/bin/env python3
"""Wertet die Protokolldateien von Fall A aus (Spielstand-Story 002, ADR-0002).

Aufruf: auswerten.py --protokoll ORDNER [--lauf ID] [--soll 50]
Ohne --lauf gilt der Lauf der neuesten Fall-A-Datei. Gleiche Regeln wie
Block.werte_fall_a_aus in tests/web/rollback_block.gd. Exit 0 nur bei BESTANDEN.
"""
import argparse, json, pathlib, sys

p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
p.add_argument("--protokoll", required=True)
p.add_argument("--lauf")
p.add_argument("--soll", type=int, default=50)
a = p.parse_args()

zeilen = []
for f in sorted(pathlib.Path(a.protokoll).glob("*.json")):
    try:
        z = json.loads(f.read_text())
    except (OSError, ValueError):
        print(f"UNLESBAR: {f.name}")
        continue
    if isinstance(z, dict) and z.get("art") == "fall_a":
        zeilen.append(z)
lauf = a.lauf or (str(zeilen[-1]["lauf"]) if zeilen else "")
je_nr = {int(z["nr"]): z for z in zeilen if str(z.get("lauf")) == lauf}
fehlend = [n for n in range(1, a.soll + 1) if n not in je_nr]
befunde = [z for z in je_nr.values() if not z.get("bestanden")]
bestanden = len(je_nr) - len(befunde)
urteil = "BEFUND" if befunde else ("UNVOLLSTAENDIG" if fehlend else "BESTANDEN")
print(f"Lauf {lauf}: {urteil}, bestanden {bestanden} von {a.soll}, Befunde {len(befunde)}, fehlend {fehlend}")
for z in befunde:
    print(f"  Befund Versuch {z['nr']}: {z.get('befund')}")
zaehler = sorted(int(z["zaehler"]) for z in je_nr.values())
if zaehler and zaehler != list(range(zaehler[0], zaehler[0] + len(zaehler))):
    print(f"  Zähler mit Lücke: {zaehler}")
sys.exit(0 if urteil == "BESTANDEN" else 1)
