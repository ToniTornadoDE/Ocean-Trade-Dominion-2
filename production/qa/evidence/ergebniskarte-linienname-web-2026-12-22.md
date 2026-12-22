# Liniennamen auf der Nachweis-Karte im Web-Bau (2026-12-22)

Anlass: Die Karte nannte „Linie 12582912“ (`eo-tippen-2026-12-22.md`, zweiter Tipplauf). Story: entscheidung/028.

Release-Web-Bau aus einer Arbeitskopie von `c678a186` mit den Änderungen „Liniennamen“ und „Platzsicherung in Live“ (spielstand/053), Chromium über Playwright, 390 × 844.

Eingriffe des Prüfers: Eine Hilfsszene mit dem echten Host gründete die Welt, sendete Schiffszahl 1 auf 0 und stellte die Uhr 48 Stunden vor. Nach dem Neuladen meldete sie der Oberfläche den Treffer Kerbe. Auf die Kerbe selbst wurde nicht getippt.

| Bild | Inhalt |
| ---- | ---- |
| `ergebniskarte-linienname-web-2026-12-22.png` | Nach dem Neuladen: „Hamburg – Rotterdam · Takt 24 h“ und „Schiffe auf Hamburg – Rotterdam von 1 auf 0: 180 TEU weniger abgeliefert.“ |

Automatisch geprüft in `tests/integration/host/host_eingriff_zwischenstand_test.gd` (`test_karte_zur_kerbe_nennt_die_linie_nach_ihren_haefen`).

## Offen

- Auf dem iPhone nicht geprüft.
