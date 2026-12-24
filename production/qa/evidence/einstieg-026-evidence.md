# Beleg: Zielkarte und Zielzeile (einstieg/026)

**Datum**: 2026-12-24. **Bau**: Web-Export „Testbau“ aus einer sauberen Kopie von `main` mit den Dateien der Story.
**Szene**: `tests/web/ziele_szene.tscn` (`?szene=ziele&fall=…`), Chrome über Playwright, Pixelverhältnis 2.

Die Szene zeigt die echte Zielkarte über der echten Leiste, mit den Beispielwerten der Startwelt aus der UX-Spec. Unter der Karte liegt eine einfarbige Fläche statt der Weltkarte, und die Leiste trägt Testwerte („3 Brennpunkte“). Im Spiel erscheint die Zielkarte erst mit einstieg/034; ein Bild aus dem Spiel gibt es deshalb noch nicht.

| Bild | Fall | Größe | Gemessene Fläche (dp) |
|---|---|---|---|
| `ei-ziel-1.png` | Dichterer Takt | 390 × 844 | 571,5 bis 764, Höhe 192,5 |
| `ei-ziel-2.png` | Erster Brennpunkt, ruhig | 390 × 844 | 552 bis 764, Höhe 212 |
| `ei-ziel-3.png` | Erste Fernlinie, Region bezahlbar | 390 × 844 | 537,5 bis 764, Höhe 226,5 |
| `ei-ziel-klein.png` | Erste Fernlinie | 320 × 568 | 261,5 bis 488, Höhe 226,5 |
| `ei-zielzeile.png` | Zielzeile „Dichterer Takt“ | 390 × 844 | 720 bis 764, Höhe 44 |
| `ei-ohne-speicher-ziel.png` | Ohne Speicher | 390 × 844 | 566 bis 764, Höhe 198 |

- **Lage**: Unterkante immer 8 dp über der Leiste. Auf 390 × 844 liegt sie hier bei 764 statt 730 dp, weil der Browser keinen Rand für die Home-Anzeige (34 dp) meldet. Die Werte 730, 587 und 488 prüft `tests/unit/einstieg/zielkarte_test.gd`.
- **Ohne Farbe (EI-UX-AC-40)**: Gefüllte Segmente sind volle Flächen, offene nur ein Umriss, beide in derselben Farbe. Der Unterschied hängt an der Fläche und bleibt in Graustufen.
- **Höhe ohne Segmente**: Die Spec nennt nur die Höhe mit Segmenten. Ohne Speicher entfallen die 6 dp Segment und die 8 dp Luft darunter.
