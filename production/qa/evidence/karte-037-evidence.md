# Evidence: karte/037 (Vorschau der ersten Fernlinie)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844, eigener statischer
Server auf eigenem Port. Route `?szene=karte_zeichenliste&fall=r37_<fall>` (Beleg-Skript `tests/web/karte/karte_zier_beleg.gd`):
echte `Karte` mit Fake-Welt ohne Bögen (Gerade zwischen den Häfen), Safe Area 47/34, `leiste_h` 72.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-vorschau.png` | AC-57 | Ruf Hamburg–New York ohne eigene Linie dazwischen: Messing-Strichelung von Hafen zu Hafen (44 Striche auf Ebene 6). |
| `karte-037/kn-vorschau-fokus.png` | Nur in Ruhe | Hafenauswahl: keine Vorschau. |
| `karte-037/kn-vorschau-mit-linie.png` | AC-57 | Eigene Linie Hamburg–New York: Die Route steht, die Vorschau fehlt. |

Rufe für System 19: `Karte.vorschau(von, nach)` und `Karte.vorschau_beenden()`.

Unit-Tests: `tests/unit/karte/karte_vorschau_test.gd` (10 Fälle, vor dem Code geschrieben und mit leeren Methoden rot gesehen):
Strichmaß, Stärke und Farbe, Bogen wie eine Route, Stillstand mit und ohne reduzierte Bewegung, kein Tipp-Ziel, weg mit eigener
Linie (eine fremde ändert nichts), ungültige Häfen, jede der fünf Abdeckungen, Lauf samt Folge danach, Nachweis-Folge, Ruf und
Ende mit je einer Neuzeichnung. Ganze Kartentests (unit und integration): 362 Fälle, 0 Fehler, 0 Failures.

## Befunde und offen

- **Widerspruch im GDD:** Regel 22 nennt 2 dp und zugleich „wie eine Prognose der kleinsten Stufe“; diese ist `staerke_klein`
  1,5 dp. Gebaut sind 1,5 dp, wie es die Story verlangt.
- „Zwischen beiden Häfen“ gilt als erfüllt, sobald eine eigene Linie beide Häfen anläuft, auch mit Häfen dazwischen.
- In Ruhe heißt: `Karte.frei()` und keine laufende Folge. Bei offenem Sheet oder Halbblatt fehlt die Vorschau also auch.
- Die Eröffnungsfahrt gibt es noch nicht (Story 034). Sie muss `vorschau_sichtbar()` für ihre Dauer auf `false` bringen; das
  ist hier nicht geprüft.
- Die Nachweis-Folge ist über die Phase der Folge geprüft, nicht mit einem echten Nachweis-Fenster.
- Den Ruf aus dem Einstieg verdrahtet einstieg/035.
- **Sign-off `art-director`:** offen.
