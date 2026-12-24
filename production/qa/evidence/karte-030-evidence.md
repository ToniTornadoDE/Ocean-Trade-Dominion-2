# Evidence: karte/030 (Wolken mit Schatten)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844. Route
`?szene=karte_zeichenliste&fall=r30_<fall>` (Beleg-Skript `tests/web/karte/karte_belebung_beleg.gd`): echte `Karte` auf der
echten Weltkarte, Fake-Lesesichten.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-wolken.png`, `karte-030/kn-wolken-spaeter.png` | Lesbarkeit, Zug | Übersicht bei 20 s und 90 s der Zier-Uhr. |
| `karte-030/kn-wolken-nah.png` | Lesbarkeit | Nahsicht: halbe Aufhellung. |
| `karte-030/kn-wolken-sheet.png`, `kn-wolken-reduziert.png` | Stehen | Offenes Sheet und reduzierte Bewegung ohne fahrende Rümpfe: je zwei Bilder im Abstand von 2 s byteweise gleich. |

Unit-Tests: `tests/unit/karte/karte_wolken_test.gd` (8 Fälle): Kontrast der Namen und aller Hausfarben in 12 Phasen an den
echten Hafenlagen, Grenzen 12 %, 6 % und 15 %, Dauer und Ein- und Austritt außerhalb des Bilds, keine Überlagerung (auch mit
12 Wolken), Stillstand. Kartentests (unit und integration) und Integrationstests des Hosts: 884 Fälle, 0 Fehler, 0 Failures.

## Befunde und offen

- Die Unit-Tests rechnen mit `KarteWolken.deckung()`. Dieselbe Rechnung steht im Shader; ihn belegen nur die Bilder.
- Größe und Bahnhöhe hängen an `wolken_zahl`: Mit mehr Wolken werden sie kleiner, damit sie sich nie überlagern.
- Bildrate am iPhone nicht gemessen (Story 036).
- **Sign-off `art-director`:** offen.
