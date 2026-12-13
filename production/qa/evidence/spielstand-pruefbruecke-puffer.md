# Evidenz: Spielstand-Story 023, Prüftest Brücke A (Puffer-Übergabe, int64-Rundweg)

Story: `production/epics/spielstand/story-023-pruefbruecke-puffer.md`
ADR: ADR-0002 §5, Verification Required (2), Validation Criteria „Prüftest Brücke“.
Stand: 2026-12-13. **Beide Läufe erledigt (2026-12-13). Entscheid: Base64.** `auswerten.py --fall puffer` meldet „Weg für IdbAdapter = base64“, Exit 0 (`story-023-pruefbruecke-puffer/auswertung.txt`).

## Gebaut und geprüft (ohne Gerät)

- `tests/web/pruefbruecke_puffer.gd` und `.tscn`: Szene, erreichbar über `?szene=puffer[&runden=N]` (Weiche in `tests/web/testgeruest_web.gd`).
- `tests/web/rollback_bruecke.js`: Prüffunktionen `pufferZuruecksetzen`, `pufferAnnehmen`, `base64Annehmen`, `pufferAblegen`, `pufferLesen`. Sie nutzen die Datenbank `linienwerk_rollback_spike` (Store `plaetze`, Schlüssel `puffer_puffer` und `puffer_base64`); Platz A und Wächter bleiben unberührt, keine Versionsänderung der Datenbank.
- Auswertung: `auswerten.py --fall puffer`.
- gdUnit: `tests/unit/spielstand/spielstand_pruefbruecke_puffer_test.gd` (11 Tests: Block, Bewertung, Parameter, Weiche, Zeile, Urteil, Entscheid). `auswerten.py --fall puffer` mit einem Fixture-Protokoll geprüft: iPhone-Pufferweg Befund, übrige Wege bestanden ergibt „Weg = base64“, Exit 0.
- Export des Presets `Testbau` (headless): Exit 0, `pruefbruecke_puffer.tscn` und die neuen JS-Funktionen liegen im PCK.

## Ablauf eines Laufs

Je Weg `runden` (Standard 100) Runden. Runde `n`: Block aus drei int64 (2^62+1, 2^63−1, `n`; little endian; 24 Byte) bauen.
- **Puffer:** `JavaScriptBridge.get_interface("RB").call("pufferAnnehmen", PackedByteArray)`. JS meldet in `RB.S.pTyp`, was ankam (`ArrayBuffer`, `Uint8Array`, `undefined` oder anderes).
- **Base64:** `Marshalls.raw_to_base64`, JS wandelt mit `atob`.

Dann in IndexedDB ablegen (bestätigt bei `oncomplete`), in neuer Transaktion lesen, per `eval` als `PackedByteArray` zurückholen und bytegleich vergleichen. Die erste Abweichung beendet den Weg (Befund mit Runde und Grund). Je Weg eine Zeile `bruecke_puffer` an `POST /protokoll`.

## Anleitung Chromium (Koordinator, Playwright)

1. Export und Server wie in `tools/versuchsprotokoll-server/README.md` (HTTP 127.0.0.1:8942).
2. Öffnen: `http://127.0.0.1:8942/?szene=puffer`
3. Erwartet in der Konsole, in dieser Reihenfolge:
   - `PUFFER_BRUECKE: START lauf=<zeit> runden=100`
   - `PUFFER_BRUECKE: WEG puffer - BESTANDEN 100 von 100 Runden` oder `... - BEFUND 0 von 100 Runden, Befund: Runde 1: JS erhielt keinen Puffer, sondern: undefined (JS sah: undefined)`
   - `PUFFER_BRUECKE: WEG base64 - BESTANDEN 100 von 100 Runden`
   - `PUFFER_BRUECKE: ENDE weg=puffer|base64|keiner puffer=<Urteil> base64=<Urteil>`
4. Screenshot der Seite nach `production/qa/evidence/story-023-pruefbruecke-puffer/01-chromium.png`.
5. Zwei Protokolldateien (`*-puffer-<lauf>-puffer.json`, `*-puffer-<lauf>-base64.json`) im Protokollordner.

## Anleitung iPhone

1. Server mit `--cert` und `--key` (HTTPS, Port 8943, Firewall-Freigabe). Seite `https://<Rechner>:8943/?szene=puffer` in Safari öffnen.
2. Warten, bis `Entscheid dieses Geräts: Weg …` erscheint (wenige Sekunden). Screenshot der Anzeige.
3. Ein Lauf je Gerät genügt; der neueste Lauf je Gerät zählt.

## Auswertung

```bash
python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall puffer
```

Exit 0 nur, wenn Chromium und iPhone je einen Lauf haben und ein Weg auf beiden besteht; der Pufferweg hat Vorrang. Die Ausgabe `Weg für IdbAdapter = puffer|base64` ist der Entscheid für Story 027 und wird unten eingetragen.

## Ergebnis (nach dem Gerätelauf einzutragen)

| Gerät | Weg Puffer | Weg Base64 | JS sah (Puffer) | Protokolldateien |
|---|---|---|---|---|
| Chromium (Playwright, Godot 4.7.2 Web, 2026-12-13, Lauf 1797174191) | BEFUND, Runde 1: JS erhielt keinen Puffer | BESTANDEN, 100 von 100 | `undefined` | `story-023-pruefbruecke-puffer/protokoll-chromium/` (2 Dateien), Screenshot `01-chromium.png` |
| iPhone (iOS 27.2.1, Safari aus iOS 27.2.1, HTTPS 192.168.1.109:8943, 2026-12-13, Lauf 1797183783) | BEFUND, Runde 1: JS erhielt keinen Puffer | BESTANDEN, 100 von 100 | `undefined` | `story-023-pruefbruecke-puffer/protokoll-iphone/` (2 Dateien), Screenshot `02-iphone.png` |

**Entscheid für `IdbAdapter`:** Base64. Der Pufferweg scheitert auf beiden Geräten gleich: Godot 4.7.2 übergibt `PackedByteArray` als Methodenargument nicht als Puffer an JS, dort kommt `undefined` an. Base64 besteht auf beiden Geräten 100 von 100 Rundwege bytegleich. Gilt für Story 027.
