#!/usr/bin/env python3
"""Erzeugt die Unicode-Tabellen des Namensvergleichs (ADR-0011, Entscheidung 4).

Schreibt assets/data/text/unicode_namen.json (alle Zahlen sind Codepunkte als Zahl-Text) und mit --referenz die
Referenzdatei tests/unit/identitaet/unicode_namen_referenz.json, gegen die der Test (ADR-0011 T2) vergleicht.
Aufruf vom Repo-Wurzelordner: python3 tools/unicode/tabellen_erzeugen.py [--referenz]
Der Kopf `unicode_version` ist die Version, die Python meldet (unicodedata.unidata_version). Das Werkzeug bricht ab,
wenn sie nicht UNICODE_ERWARTET ist: Eine andere Version zu übernehmen ist eine bewusste Änderung (Dateien neu erzeugen,
Wert hier und im Test nachziehen, ADR-0011 Risiken). Erzeugt mit Python 3.13.5, Unicode 15.1.0.

Referenzdatei: `einzeln` trägt je erlaubtem Zeichen die Ausgaben von nfc, casefold und vergleichsform als Text
(`nfc|casefold|vergleichsform`). `paare` und `folgen` tragen je Fall nur einen 32-Bit-FNV-1a-Wert dieses Textes als acht
Hexzeichen, hintereinander; so bleibt die Datei klein (unter 500 KB). Der Test rechnet denselben Wert (`fnv`).
"""
import json
import sys
import unicodedata as ud
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
AUSGABE = WURZEL / "assets/data/text/unicode_namen.json"
REFERENZ = WURZEL / "tests/unit/identitaet/unicode_namen_referenz.json"
UNICODE_ERWARTET = "15.1.0"
LATEIN_MAX = 0x17F
AKZENT_VON = 0x300
AKZENT_BIS = 0x36F
SONDERZEICHEN = [0x20, 0x2E, 0x2D, 0x26, 0x27, 0x2019]
# Zeichen außerhalb des Vorrats, die nach der Zerlegung vorkommen können und gefaltet werden müssen (ADR-0011 §3).
EXTRA_CASEFOLD = [0x1E9E]
# Akzente für die Folgen Grundzeichen + zwei Akzente: alle, die an einer Zusammensetzung oder Zerlegung beteiligt sind.
REFERENZ_BASEN_DOPPEL = [ord(c) for c in "aeiouAEIOUnsz"]


def erlaubt_bereiche():
    """Liste [lo, hi] der erlaubten Codepunkte (GDD Reederei-Identität, Formel erlaubt)."""
    menge = [cp for cp in range(0, LATEIN_MAX + 1) if ud.category(chr(cp)).startswith("L")]
    menge += list(range(ord("0"), ord("9") + 1))
    menge += list(range(AKZENT_VON, AKZENT_BIS + 1))
    menge += SONDERZEICHEN
    menge = sorted(set(menge))
    bereiche = []
    for cp in menge:
        if bereiche and bereiche[-1][1] == cp - 1:
            bereiche[-1][1] = cp
        else:
            bereiche.append([cp, cp])
    return bereiche


def alle(bereiche):
    return [cp for lo, hi in bereiche for cp in range(lo, hi + 1)]


def vorrat_abschluss(erlaubt):
    """Der Vorrat samt allen Zeichen, die nach NFC aus ihm entstehen können (Grundzeichen + Akzent, wiederholt)."""
    vorrat = set(erlaubt)
    akzente = range(AKZENT_VON, AKZENT_BIS + 1)
    neu = set(vorrat)
    while neu:
        gefunden = set()
        for a in neu:
            if AKZENT_VON <= a <= AKZENT_BIS:
                continue
            for b in akzente:
                r = ud.normalize("NFC", chr(a) + chr(b))
                if len(r) == 1 and ord(r) not in vorrat:
                    gefunden.add(ord(r))
        vorrat |= gefunden
        neu = gefunden
    return vorrat


def tabellen():
    bereiche = erlaubt_bereiche()
    erlaubt = alle(bereiche)
    vorrat = vorrat_abschluss(erlaubt)
    akzente = range(AKZENT_VON, AKZENT_BIS + 1)
    zerlegung = []
    ccc = set()
    for cp in sorted(vorrat):
        d = ud.normalize("NFD", chr(cp))
        if d != chr(cp):
            zerlegung.append([cp, [ord(c) for c in d]])
            for c in d:
                if ud.combining(c):
                    ccc.add(ord(c))
        if ud.combining(chr(cp)):
            ccc.add(cp)
    zusammensetzung = []
    for a in sorted(vorrat):
        if AKZENT_VON <= a <= AKZENT_BIS:
            continue
        for b in akzente:
            r = ud.normalize("NFC", chr(a) + chr(b))
            if len(r) == 1:
                zusammensetzung.append([a, b, ord(r)])
    casefold = []
    for cp in sorted(vorrat | set(EXTRA_CASEFOLD)):
        f = chr(cp).casefold()
        if f != chr(cp):
            casefold.append([cp, [ord(c) for c in f]])
    return {
        "unicode_version": ud.unidata_version,
        "erlaubt": bereiche,
        "zerlegung": zerlegung,
        "ccc": [[cp, ud.combining(chr(cp))] for cp in sorted(ccc)],
        "zusammensetzung": zusammensetzung,
        "casefold": casefold,
    }


def vergleichsform(text):
    """Referenz: nfc(casefold(nfd(text))) nach Faltung von U+2019 zu U+0027 (ADR-0011 Entscheidungen 1 und 6)."""
    text = text.replace("’", "'")
    return ud.normalize("NFC", ud.normalize("NFD", text).casefold())


def referenz_zeile(text):
    return "|".join([ud.normalize("NFC", text), text.casefold(), vergleichsform(text)])


def fnv(text):
    """FNV-1a über die Codepunkte, 32 Bit (derselbe Wert wie in unicode_namen_test.gd)."""
    h = 0x811C9DC5
    for c in text:
        h = ((h ^ ord(c)) * 16777619) & 0xFFFFFFFF
    return "%08x" % h


def referenz(daten):
    erlaubt = alle(daten["erlaubt"])
    akzente = list(range(AKZENT_VON, AKZENT_BIS + 1))
    basen = [cp for cp in erlaubt if not (AKZENT_VON <= cp <= AKZENT_BIS)]
    # Akzente der Doppelfolgen: jeder, der an einer Zerlegung oder Zusammensetzung beteiligt ist.
    beteiligt = {b for _, b, _ in daten["zusammensetzung"]}
    for _, zerlegt in daten["zerlegung"]:
        beteiligt |= {c for c in zerlegt if AKZENT_VON <= c <= AKZENT_BIS}
    doppel = sorted(beteiligt)
    einzeln = [referenz_zeile(chr(cp)) for cp in erlaubt]
    paare = "".join(fnv(referenz_zeile(chr(a) + chr(b))) for a in basen for b in akzente)
    folgen = "".join(fnv(referenz_zeile(chr(a) + chr(b) + chr(c)))
                     for a in REFERENZ_BASEN_DOPPEL for b in doppel for c in doppel)
    return {"unicode_version": daten["unicode_version"], "doppel_akzente": doppel,
            "einzeln": einzeln, "paare": paare, "folgen": folgen}


def als_text(wert):
    """Alle Ganzzahlen der Tabellen als Zahl-Text ("97"): Der Lader liest sie wie die Weltdaten ohne Fließkomma."""
    if isinstance(wert, bool):
        return wert
    if isinstance(wert, int):
        return str(wert)
    if isinstance(wert, list):
        return [als_text(w) for w in wert]
    return wert


def schreiben(pfad, inhalt):
    pfad.parent.mkdir(parents=True, exist_ok=True)
    pfad.write_text(json.dumps(inhalt, separators=(",", ":"), ensure_ascii=True) + "\n", encoding="utf-8")
    print("geschrieben:", pfad.relative_to(WURZEL), pfad.stat().st_size, "Byte")


def main():
    if ud.unidata_version != UNICODE_ERWARTET:
        sys.exit("Abbruch: Python meldet Unicode %s, erwartet ist %s." % (ud.unidata_version, UNICODE_ERWARTET))
    daten = tabellen()
    schreiben(AUSGABE, {k: (v if k == "unicode_version" else als_text(v)) for k, v in daten.items()})
    if "--referenz" in sys.argv:
        schreiben(REFERENZ, referenz(daten))


if __name__ == "__main__":
    main()
