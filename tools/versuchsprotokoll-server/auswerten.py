#!/usr/bin/env python3
"""Wertet die Protokolldateien des Abbruchtests aus (Spielstand-Story 002 und 003, ADR-0002).

Aufruf: auswerten.py --protokoll ORDNER [--fall a|b|beide|puffer] [--lauf ID] [--soll N] [--ersatz]
  --fall a      (Standard) Fall A, Soll 50. Ohne --lauf gilt der Lauf der neuesten Fall-A-Datei.
  --fall b      Fall B, Soll 20 unterbrochene Versuche; zählt nur Versuche, die nicht durchliefen.
                Zeilen des Chromium-Ersatzes (ersatz=true) zählen nur mit --ersatz, und dann nur sie.
  --fall beide  beide Fälle, Soll 50 und 20, plus Gesamturteil "bestanden", "Befund" oder "offen".
  --fall puffer Prüftest Brücke A (Story 023), Soll 100 Runden je Weg; Urteil je Gerät (iPhone, Chromium) und der Weg für IdbAdapter.
               Exit 0 nur, wenn beide Geräte vorliegen und ein Weg auf beiden besteht (Puffer vor Base64).
Gleiche Regeln wie Block.werte_fall_a_aus, Block.werte_fall_b_aus und Block.gesamturteil
in tests/web/rollback_block.gd. Exit 0 nur bei BESTANDEN bzw. "bestanden". Das Gesamturteil ist
eine Ableitung; den Rollback-Entscheid (ADR-Klausel) trifft der Nutzer.
"""
import argparse, json, pathlib, sys

SOLL_A, SOLL_B = 50, 20


def lade(ordner):
    zeilen = []
    for f in sorted(pathlib.Path(ordner).glob("*.json")):
        try:
            z = json.loads(f.read_text())
        except (OSError, ValueError):
            print(f"UNLESBAR: {f.name}")
            continue
        if isinstance(z, dict):
            zeilen.append(z)
    return zeilen


def fall_a(zeilen, lauf, soll):
    nur = [z for z in zeilen if z.get("art") == "fall_a"]
    lauf = lauf or (str(nur[-1]["lauf"]) if nur else "")
    je_nr = {int(z["nr"]): z for z in nur if str(z.get("lauf")) == lauf}
    fehlend = [n for n in range(1, soll + 1) if n not in je_nr]
    befunde = [z for z in je_nr.values() if not z.get("bestanden")]
    bestanden = len(je_nr) - len(befunde)
    urteil = "BEFUND" if befunde else ("UNVOLLSTAENDIG" if fehlend else "BESTANDEN")
    print(f"Fall A, Lauf {lauf}: {urteil}, bestanden {bestanden} von {soll}, Befunde {len(befunde)}, fehlend {fehlend}")
    for z in befunde:
        print(f"  Befund Versuch {z['nr']}: {z.get('befund')}")
    zaehler = sorted(int(z["zaehler"]) for z in je_nr.values())
    if zaehler and zaehler != list(range(zaehler[0], zaehler[0] + len(zaehler))):
        print(f"  Zähler mit Lücke: {zaehler}")
    return urteil


def fall_b(zeilen, lauf, soll, ersatz):
    marke = "Chromium-Ersatz" if ersatz else "Gerät"
    nur = [z for z in zeilen if z.get("art") == "fall_b" and bool(z.get("ersatz", False)) == ersatz]
    lauf = lauf or (str(nur[-1]["lauf"]) if nur else "")
    je_nr = {int(z["nr"]): z for z in nur if str(z.get("lauf")) == lauf}
    befunde = [z for z in je_nr.values() if not z.get("bestanden")]
    gut = [z for z in je_nr.values() if z.get("bestanden")]
    gezaehlt = [z for z in gut if z.get("zaehlt")]
    nicht_unterbrochen = [z for z in gut if not z.get("zaehlt")]
    urteil = "BEFUND" if befunde else ("UNVOLLSTAENDIG" if len(gezaehlt) < soll else "BESTANDEN")
    alt = sum(1 for z in gezaehlt if z.get("ergebnis") == "alt")
    neu = sum(1 for z in gezaehlt if z.get("ergebnis") == "neu")
    print(f"Fall B ({marke}), Lauf {lauf}: {urteil}, unterbrochen und bestanden {len(gezaehlt)} von {soll} "
          f"(alter Block {alt}, neuer Block {neu}), nicht unterbrochen {len(nicht_unterbrochen)}, Befunde {len(befunde)}")
    for z in befunde:
        print(f"  Befund Versuch {z['nr']}: {z.get('befund')}")
    starts = {int(z["nr"]) for z in zeilen if z.get("art") == "fall_b_start" and str(z.get("lauf")) == lauf
              and bool(z.get("ersatz", False)) == ersatz}
    ohne_ergebnis = sorted(starts - set(je_nr))
    if ohne_ergebnis:
        print(f"  Start ohne Ergebnis (noch nicht neu geöffnet oder Zeile verloren): {ohne_ergebnis}")
    return urteil


def tab_zwei(zeilen):
    for z in (z for z in zeilen if z.get("art") == "fall_b_tab2"):
        ende = "fertig" if z.get("abgeschlossen") else "NOCH NICHT fertig (Wartegrenze)"
        print(f"Zweiter Tab: Beanspruchen {ende} nach {z.get('dauer_ms')} ms ({z.get('versuch')})")


def geraet(z):
    return "iPhone" if "iPhone" in str(z.get("user_agent", "")) else "Chromium/anderes"


def puffer(zeilen, soll):
    """Prüftest Brücke A (Story 023): je Gerät der neueste Lauf, je Weg ein Urteil; Entscheid wie
    pruefbruecke_puffer.gd entscheide_weg. Vollständig erst, wenn iPhone und Chromium vorliegen."""
    nur = [z for z in zeilen if z.get("art") == "bruecke_puffer"]
    urteile = {"puffer": {}, "base64": {}}
    for g in sorted({geraet(z) for z in nur}):
        lauf = str([z for z in nur if geraet(z) == g][-1]["lauf"])
        for weg in urteile:
            ws = [z for z in nur if geraet(z) == g and str(z["lauf"]) == lauf and z.get("weg") == weg]
            if not ws:
                u = "UNVOLLSTAENDIG"
            elif any(int(z.get("abweichungen", 1)) > 0 for z in ws):
                u = "BEFUND"
            elif any(int(z.get("runden", 0)) < soll for z in ws):
                u = "UNVOLLSTAENDIG"
            else:
                u = "BESTANDEN"
            urteile[weg][g] = u
            print(f"Brücke A, {g}, Lauf {lauf}, Weg {weg}: {u}" + "".join(f" ({z.get('befund')}; JS sah {z.get('empfangen')})" for z in ws if z.get("befund")))
    geraete = set(urteile["puffer"])
    fehlt = [g for g in ("iPhone", "Chromium/anderes") if g not in geraete]
    for g in fehlt:
        print(f"  Gerät ohne Lauf: {g}")
    if fehlt:
        print("Gesamtauswertung: offen (nicht beide Geräte)")
        return 1
    for weg in ("puffer", "base64"):
        if all(u == "BESTANDEN" for u in urteile[weg].values()):
            print(f"Gesamtauswertung: Weg für IdbAdapter = {weg}")
            return 0
    print("Gesamtauswertung: Befund, kein Weg besteht auf beiden Geräten")
    return 1


p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
p.add_argument("--protokoll", required=True)
p.add_argument("--fall", choices=["a", "b", "beide", "puffer"], default="a")
p.add_argument("--lauf")
p.add_argument("--soll", type=int)
p.add_argument("--ersatz", action="store_true")
a = p.parse_args()

zeilen = lade(a.protokoll)
if a.fall == "puffer":
    sys.exit(puffer(zeilen, a.soll or 100))
if a.fall == "a":
    sys.exit(0 if fall_a(zeilen, a.lauf, a.soll or SOLL_A) == "BESTANDEN" else 1)
if a.fall == "b":
    u = fall_b(zeilen, a.lauf, a.soll or SOLL_B, a.ersatz)
    tab_zwei(zeilen)
    sys.exit(0 if u == "BESTANDEN" else 1)
ua = fall_a(zeilen, None, SOLL_A)
ub = fall_b(zeilen, None, SOLL_B, a.ersatz)
tab_zwei(zeilen)
gesamt = "Befund" if "BEFUND" in (ua, ub) else ("bestanden" if ua == ub == "BESTANDEN" else "offen")
print(f"Gesamtauswertung: {gesamt} (Fall A {ua}, Fall B {ub})")
sys.exit(0 if gesamt == "bestanden" else 1)
