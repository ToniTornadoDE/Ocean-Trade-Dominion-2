# Evidenz: Spielstand-Story 024, Prüftest Brücke B (binäre Schlüssel, getBigInt64, res://-Laden, Base64-Länge)

Story: `production/epics/spielstand/story-024-pruefbruecke-schluessel-res.md`
ADR: ADR-0002 §3 und "Verification Required" (3), (4), (5).
Stand: 2026-12-13. **Beide Läufe bestanden (2026-12-13).** `auswerten.py --fall schluessel` meldet „Gesamtauswertung: bestanden“, Exit 0 (`story-024-pruefbruecke-schluessel/auswertung.txt`).

## Gebaut und geprüft (ohne Gerät)

- `tests/web/pruefbruecke_schluessel.gd` und `.tscn`: Szene, erreichbar über `?szene=schluessel` (Weiche in `tests/web/testgeruest_web.gd`, `?szene=puffer` und `?szene=rollback` unverändert).
- `tests/web/rollback_bruecke.js`: neue Funktionen `schluesselOeffnen`, `schluesselAblegen`, `schluesselLesen`, `bigintPruefen`, `base64Laenge`. Eigene Datenbank `linienwerk_bruecke_schluessel` (Store `journal`); die Rollback-Datenbank bleibt unberührt. Bytes gehen als Base64 über die Brücke (vorläufiger Entscheid aus Story 023); nach einem anderen iPhone-Ergebnis dort ist das hier unverändert gültig, weil der Pufferweg nicht benutzt wird.
- Auswertung: `auswerten.py --fall schluessel` (mit Fixture-Protokoll geprüft: beide Geräte bestanden ergibt Exit 0, ein Gerät unvollständig ergibt "offen", Exit 1).
- gdUnit: `tests/unit/spielstand/spielstand_pruefbruecke_schluessel_test.gd` (10 Tests: Big-Endian-Kodierung, Schlüsselordnung, erwartete Reihenfolge, Bewertungen, AC-11-Längen in Godot, Zeile, Urteil, Weiche). JS-Logik von `bigintPruefen` und `base64Laenge` zusätzlich in Node geprüft (BigInt-Vergleich 2^53 gegen 2^53+1 stimmt).
- Export des Presets `Testbau` (headless): Exit 0.

## Die vier Prüfungen (je eine Zeile `bruecke_schluessel`)

| Prüfung | Was geschieht | AC der Story |
|---|---|---|
| `laden` | Das Skript wird mit `FileAccess.get_file_as_string("res://tests/web/rollback_bruecke.js")` gelesen und mit `JavaScriptBridge.eval` ausgeführt; danach müssen die RB-Funktionen existieren und IndexedDB bereit sein. Weg im Beleg: **Laden zur Laufzeit** (nicht in die Seite eingebettet). Die Einbettung in die Seite (`head_include`) ist nicht getestet. | AC 3 |
| `reihenfolge` | 169 Einträge mit 16-Byte-Schlüsseln (Log-Index, dann Generation, je 8 Byte Big Endian) aus 13 Werten (0, 1, 255, 256, 65535, 65536, 2^32−1, 2^32, 2^53−1, 2^53+1, 2^62+1, 2^63−2, 2^63−1), gestreut eingefügt, dazu die Text-Schlüssel `waechter` und `ersetzen_offen`. Cursor liest zurück; Log-Index und Generation je mit `DataView.getBigInt64`. Erwartet: erst die zwei Text-Schlüssel (`ersetzen_offen`, `waechter`), dann die 169 Paare numerisch aufsteigend. | AC 1 |
| `bigint` | 11 Werte (darunter 2^53 und 2^53+1, die als Number gleich wären, und 2^63−1) als 8 Byte Big Endian; JS liest mit `getBigInt64`, gibt Dezimaltext zurück und vergleicht benachbarte Werte (`<`, `=`, `>`). | AC 2 |
| `laenge` | `Marshalls.raw_to_base64` für n = 0, 1, 2, 3, 4, 1000: Länge 0, 4, 4, 4, 8, 1336, kein Zeilenumbruch, n = 1000 endet auf `=`, JS (`atob`) dekodiert zu n Byte. Die Enden stehen im Feld `detail`. | AC 4 |

## Anleitung Chromium (Koordinator, Playwright)

1. Export und Server wie in `tools/versuchsprotokoll-server/README.md` (HTTP 127.0.0.1:8942).
2. Öffnen: `http://127.0.0.1:8942/?szene=schluessel`
3. Erwartet in der Konsole:
   - `SCHLUESSEL_BRUECKE: START lauf=<zeit>`
   - `SCHLUESSEL_BRUECKE: PRUEFUNG laden - BESTANDEN | Weg: FileAccess.get_file_as_string(res://) + JavaScriptBridge.eval, nicht in die Seite eingebettet; <n> Zeichen`
   - `SCHLUESSEL_BRUECKE: PRUEFUNG reihenfolge - BESTANDEN | 171 Schlüssel, 16 Byte, Text zuerst`
   - `SCHLUESSEL_BRUECKE: PRUEFUNG bigint - BESTANDEN | 11 Werte bis 2^63-1`
   - `SCHLUESSEL_BRUECKE: PRUEFUNG laenge - BESTANDEN | n=0:len=0:ende='', n=1:len=4:ende='==', n=2:len=4:ende='A=' (Endzeichen der Daten), n=3:len=4:..., n=4:len=8:..., n=1000:len=1336:ende='...='`
   - `SCHLUESSEL_BRUECKE: ENDE urteil=BESTANDEN`
   Bei einem Befund steht statt `BESTANDEN` der Befund mit Stelle oder Wert in der Zeile.
4. Screenshot nach `production/qa/evidence/story-024-pruefbruecke-schluessel/01-chromium.png`.
5. Vier Protokolldateien `*-schluessel-<lauf>-<pruefung>.json` im Protokollordner.

## Anleitung iPhone

1. Server mit `--cert` und `--key` (HTTPS, Port 8943). Seite `https://<Rechner>:8943/?szene=schluessel` in Safari öffnen.
2. Warten, bis `Urteil dieses Geräts: …` erscheint. Screenshot der Anzeige nach `production/qa/evidence/story-024-pruefbruecke-schluessel/02-iphone.png`; iOS- und Safari-Version eintragen.
3. Ein Lauf je Gerät genügt; der neueste Lauf je Gerät zählt.

## Auswertung

```bash
python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall schluessel
```

Exit 0 nur, wenn Chromium und iPhone je einen Lauf haben und alle vier Prüfungen bestehen.

## Ergebnis (nach dem Gerätelauf einzutragen)

| Gerät | laden | reihenfolge | bigint | laenge | Auffüllung n=1, 2, 3 | Protokolldateien |
|---|---|---|---|---|---|---|
| Chromium (Playwright, Godot 4.7.2 Web, 2026-12-13, Lauf 1797174559) | BESTANDEN (15 506 Zeichen, Laden zur Laufzeit) | BESTANDEN (171 Schlüssel, Text zuerst) | BESTANDEN (11 Werte bis 2^63−1) | BESTANDEN (0, 4, 4, 4, 8, 1336) | n=1 `==`, n=2 ein `=`, n=3 keins | `story-024-pruefbruecke-schluessel/protokoll-chromium/` (4 Dateien), Screenshot `01-chromium.png` |
| iPhone (iOS 27.2.1, Safari aus iOS 27.2.1, HTTPS 192.168.1.109:8943, 2026-12-13, Lauf 1797183816) | BESTANDEN (15 506 Zeichen, Laden zur Laufzeit) | BESTANDEN (171 Schlüssel, Text zuerst) | BESTANDEN (11 Werte bis 2^63−1) | BESTANDEN (0, 4, 4, 4, 8, 1336) | n=1 `==`, n=2 ein `=`, n=3 keins | `story-024-pruefbruecke-schluessel/protokoll-iphone/` (4 Dateien), Screenshot `02-iphone.png` |

Hinweis Chromium: `Marshalls.raw_to_base64` mit leerem Puffer (n = 0) liefert `""`, schreibt aber `ERROR: Condition "ret.is_empty()" is true` (core_bind.cpp:1352) in die Konsole. Für Story 017 und 025: leere Puffer vor dem Aufruf abfangen, damit keine Fehlerzeile entsteht.

**Weg für das Brücken-Skript (Story 025):** Laden zur Laufzeit aus `res://` (`FileAccess.get_file_as_string` und `JavaScriptBridge.eval`), auf beiden Geräten bestanden. Die Einbettung in die Seite ist nicht geprüft und wird nicht gebraucht.
**Befund für ADR-0002:** keiner bisher. Zeigt `raw_to_base64` im Web eine andere Auffüllung als in Godot headless, ist das ein Befund für ADR-0002 (Story 017).
