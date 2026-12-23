#!/usr/bin/env python3
"""Prueft die Version des Spiels vor dem Export (einstieg/022, ADR-0012 §1, Nachtrag 2026-12-23).

Aufruf:
  python3 tools/build/version_pruefen.py [--oeffentlich] [--quelle ORDNER] [--repo ORDNER]

  --oeffentlich  Bau fuer die Auslieferung: Eine schon ausgelieferte Version bricht ab statt zu warnen.
  --quelle       Ordner, aus dem exportiert wird (bei --sauber der Auszug von HEAD); Standard ist --repo.
  --repo         Repository fuer Tags und HEAD; Standard ist das Repository dieses Skripts.

Die Version ist der oberste Eintrag in assets/data/darstellung/neuigkeiten.json. Verglichen wird mit dem
hoechsten Tag otd-v<Version>.

Ausgabe: bei Erfolg nur die Version auf stdout; Hinweise, Warnungen und Fehler auf stderr.
Rueckgabe: 0 = Bau darf laufen, 1 = Bau abbrechen, 2 = falscher Aufruf.
"""
import argparse
import datetime
import json
import os
import re
import subprocess
import sys

DATEI = "assets/data/darstellung/neuigkeiten.json"
MUSTER = re.compile(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)")
TAG = "otd-v"


class Ungueltig(Exception):
    pass


def zahlen(version):
    """Die drei Zahlen von version oder None, wenn sie nicht dem Schema entspricht."""
    treffer = MUSTER.fullmatch(version) if isinstance(version, str) else None
    return tuple(int(t) for t in treffer.groups()) if treffer else None


def gefuellt(wert):
    return isinstance(wert, str) and wert.strip() != ""


def eintrag_pruefen(e):
    if not isinstance(e, dict) or zahlen(e.get("version")) is None:
        raise Ungueltig("Version fehlt oder ist nicht als 0.1.0 geschrieben: %r"
                        % (e.get("version") if isinstance(e, dict) else e))
    v = e["version"]
    try:
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", e.get("datum")):
            raise ValueError
        datetime.date.fromisoformat(e["datum"])
    except (TypeError, ValueError):
        raise Ungueltig("%s: datum ist kein Tag wie 2026-12-23." % v)
    neu, behoben = e.get("neu"), e.get("behoben")
    if not isinstance(neu, list) or not isinstance(behoben, list) or not neu + behoben:
        raise Ungueltig("%s: Text fehlt. neu und behoben sind Listen, mindestens eine hat einen Punkt." % v)
    if not all(isinstance(n, dict) and gefuellt(n.get("titel")) and gefuellt(n.get("text")) for n in neu):
        raise Ungueltig("%s: Jeder Punkt unter neu braucht titel und text." % v)
    if not all(gefuellt(b) for b in behoben):
        raise Ungueltig("%s: Leerer Punkt unter behoben." % v)


def version_lesen(quelle):
    """Prueft die ganze Datei und liefert die aktuelle Version."""
    try:
        with open(os.path.join(quelle, DATEI), encoding="utf-8") as f:
            daten = json.load(f)
    except (OSError, ValueError) as fehler:
        raise Ungueltig("Datei fehlt oder ist kein JSON (%s)." % type(fehler).__name__)
    if not isinstance(daten, dict) or daten.get("v") != 1:
        raise Ungueltig("v ist nicht 1.")
    versionen = daten.get("versionen")
    if not isinstance(versionen, list) or not versionen:
        raise Ungueltig("versionen ist keine Liste oder leer.")
    for e in versionen:
        eintrag_pruefen(e)
    folge = [zahlen(e["version"]) for e in versionen]
    if any(a <= b for a, b in zip(folge, folge[1:])):
        raise Ungueltig("Die neueste Version muss oben stehen, jede nur einmal.")
    return versionen[0]["version"]


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], check=True, capture_output=True, text=True).stdout.strip()


def letztes_tag(repo):
    """Hoechste ausgelieferte Version als Text oder None."""
    namen = [t[len(TAG):] for t in git(repo, "tag", "-l", TAG + "*").splitlines()]
    return max((n for n in namen if zahlen(n)), key=zahlen, default=None)


def main():
    p = argparse.ArgumentParser(description="Prueft die Version des Spiels vor dem Export.")
    p.add_argument("--oeffentlich", action="store_true")
    p.add_argument("--repo", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    p.add_argument("--quelle")
    a = p.parse_args()

    def melden(text):
        print("version: " + text, file=sys.stderr)

    try:
        version = version_lesen(a.quelle or a.repo)
    except Ungueltig as fehler:
        melden("%s: %s" % (DATEI, fehler))
        return 1
    try:
        letzte = letztes_tag(a.repo)
        if letzte is None:
            melden("Hinweis: noch kein Tag %s*, kein Vergleich möglich." % TAG)
        elif zahlen(version) <= zahlen(letzte):
            gleicher_stand = version == letzte and git(a.repo, "rev-parse", "HEAD") == git(
                a.repo, "rev-parse", "refs/tags/%s%s^{commit}" % (TAG, letzte))
            if not gleicher_stand:
                grund = ("Version %s ist schon ausgeliefert." % version if version == letzte
                         else "Version %s ist nicht höher als die letzte ausgelieferte %s." % (version, letzte))
                melden("%s%s Neuen Eintrag mit Text in neuigkeiten.json anlegen."
                       % ("" if a.oeffentlich else "WARNUNG: ", grund))
                if a.oeffentlich:
                    return 1
    except (OSError, subprocess.CalledProcessError) as fehler:
        melden("git: %s" % fehler)
        return 1
    print(version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
