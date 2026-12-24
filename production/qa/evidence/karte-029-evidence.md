# Evidence: karte/029 (Zier-Uhr mit Takt, Wellen und Brandung)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844. Route
`?szene=karte_zeichenliste&fall=r29_<fall>` (Beleg-Skript `tests/web/karte/karte_belebung_beleg.gd`): echte `Karte` auf der
echten Weltkarte, Fake-Lesesichten.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-meer.png`, `karte-029/kn-meer-spaeter.png` | Regel 18 | Übersicht bei 2 000 ms und 3 500 ms der Zier-Uhr: Wellen auf dem Meer, Brandung an den Küsten, Lücke an Häfen mit Route. |
| `karte-029/kn-meer-nah.png` | Regel 18 | Nahsicht um Rotterdam. |
| `karte-029/kn-meer-fokus.png` | AC-49 | Hafenauswahl: Belebung steht mit 30 %. |
| `karte-029/kn-meer-sheet.png` | AC-49, HB-18 | Offenes Sheet: zwei Bilder im Abstand von 2 s byteweise gleich. |
| `karte-029/kn-meer-reduziert.png` | AC-50 | Reduzierte Bewegung ohne fahrende Rümpfe: zwei Bilder im Abstand von 2 s byteweise gleich. |

## Gezeichnete Bilder je Sekunde (AC-8)

`Engine.get_frames_drawn()` über 4 s im Web-Build am Entwicklungsrechner; kein Wert vom iPhone.

| Fall | Bilder/s | davon Karte neu | davon Zier-Takt |
|---|---|---|---|
| Belebung, eigener Rumpf fährt | 9,1 | 9,1 | 9,1 |
| Belebung, keine Rümpfe | 9,9 | 0,0 | 9,6 |
| Offenes Sheet, keine Rümpfe | 0,0 | 0,0 | 0,0 |

Beide Takte teilen sich dieselben Bilder. Ohne fahrende Rümpfe zeichnet die Karte selbst nicht neu.

## Tests

`tests/unit/karte/karte_zier_takt_test.gd` (12 Fälle) und `karte_zier_meer_test.gd` (10 Fälle), vor dem Code geschrieben.
`karte_bildrate_test.gd` besteht unverändert: Ihre Fixture hat keine Küsten-Daten, und ohne sie gibt es weder Wellen noch
Brandung. Kartentests (unit und integration) und Integrationstests des Hosts: 875 Fälle, 0 Fehler, 0 Failures.

## Befunde und offen

- Wellen und Brandung erscheinen einige Bilder nach der ersten Platzwahl: Das Raster der Küste kostet einmal rund 65 ms
  (Entwicklungsrechner, nativ), verteilt auf Schritte von je 4 ms. Danach je Wechsel des Ausschnitts rund 7 ms.
- Die Drift und der Hub einer Welle stehen im Shader und in `KarteMeerZier.welle()`. Die Unit-Tests prüfen nur die zweite
  Fassung, den Shader belegen die Bilder.
- AC-50: Möwen und Lichtkegel gibt es noch nicht; Stories 031 und 032 ergänzen den Test.
- `zier_fps` 10 ist am iPhone nicht gemessen (Story 036, OQ-11).
- **Sign-off `art-director`:** offen.
