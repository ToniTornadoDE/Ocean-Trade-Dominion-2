# Evidence: karte/038 (Dunkle Kontur um alle Kartentexte)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844, eigener statischer
Server. Route `?szene=karte_zeichenliste&fall=r38_<fall>` (Beleg-Skript `tests/web/karte/karte_belebung_beleg.gd`): echte
`Karte` auf der echten Weltkarte mit Küsten, Fake-Lesesichten.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-kontur.png` | AC-62 | Übersicht: alle Namen und Zahlen mit Kontur über Meer und Land. |
| `karte-038/kn-kontur-hell.png`, `kn-kontur-hell-ohne.png` | AC-62 | Ganze Karte 12 % aufgehellt (hellster Grund unter einer Wolke), mit und ohne Kontur. Größe und Lage der Texte sind gleich. |
| `karte-038/kn-kontur-lupe.png` | Regel 24 | Fünffach um Rotterdam: Saum rundum an „3“ und „900“. |
| `karte-038/kn-kontur-nah.png`, `kn-kontur-fokus.png` | Regel 24 | Nahsicht und Hafenauswahl. |

Unit-Tests: `tests/unit/karte/karte_textkontur_test.gd` (4 Fälle, vor dem Code geschrieben): Kontrast jedes Texts (Namen,
Frachtzahl, Ziffer einer Schiffsgruppe, Ziffern der Hafenwahl) gegen seine Kontur mindestens 4,5:1 über Meer, Land und Brandung
mit 34 %, je auch unter 12 % Aufhellung; Farbe und Deckkraft; Breite am gerasterten Zeichen; Text, Rechteck und Platzwahl mit und
ohne Kontur gleich. Ganze Kartentests (unit und integration): 366 Fälle, 0 Fehler, 0 Failures.

## Befunde und offen

- Der Betrag der Eröffnungsfahrt (Story 034) bekommt die Kontur von selbst, sobald er als Text in der Zeichenliste steht.
- Am iPhone nicht angesehen (Story 036).
- **Sign-off `art-director`:** offen.
