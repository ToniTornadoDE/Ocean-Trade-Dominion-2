# Beleg: WebKit-Rollback-Test, Fall A (Spielstand-Story 002)

Status: gerätefreier Teil umgesetzt; **50 Versuche in Safari: wartet auf Gerät.**

## Gerätefrei erledigt
- Brücke `RB.fallAVersuch()` (`tests/web/rollback_bruecke.js`): eine Transaktion auf `plaetze`, drei `put` (Wächter 2, Platz A neu, Platz A neu als Kopie, rund 1 MB), dann `tx.abort()`; wahr nur bei `onabort`.
- Versuchsschleife (`tests/web/testgeruest_rollback.gd`, `?szene=rollback&fall=a[&versuche=N]`); Zähler und Protokollzeile gehen je Versuch an den Server, bevor der nächste beginnt; der erste Befund beendet den Lauf.
- Logik und Auswertung mit Tests: `tests/unit/spielstand/spielstand_rollback_fall_a_test.gd`.
- Auswertung der Dateien: `python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll <Ordner>`.

## Gerätelauf (auszufüllen)
| Feld | Wert |
|---|---|
| Gerät | wartet auf Gerät |
| iOS-Version | wartet auf Gerät |
| Safari-Version | wartet auf Gerät |
| Datum | wartet auf Gerät |
| Lauf-ID | wartet auf Gerät |
| Ergebnis | wartet auf Gerät (Soll: 50 von 50, alter Block bytegleich, Wächter 1) |
| Ausgabe `auswerten.py` | wartet auf Gerät |

Ein veränderter Block ist ein Befund: sofort dem Nutzer melden, ADR-0002 öffnen, Rollback-Plan prüfen.

## Chromium-Vorlauf (2026-12-12, gerätefrei)

Lauf über das Playwright-Plugin in Chromium, Server HTTP 127.0.0.1:8942, URL `?szene=rollback&fall=a&versuche=5`. Konsole: `ROLLBACK_AUFBAU: OK`, dann `ROLLBACK_FALL_A: BESTANDEN - 5 von 5 Versuchen, Lauf 1797115506`. `auswerten.py --soll 5`: `BESTANDEN, bestanden 5 von 5, Befunde 0`, Exit 0. Der Wächter erscheint jetzt als `1`. Screenshot: `production/qa/evidence/story-002-rollback-fall-a/01-chromium-fall-a-5-versuche.png`.

Chromium rollt Abbrüche sicher zurück; der Vorlauf belegt nur, dass Schleife, Brücke und Protokoll laufen, nichts über WebKit.
