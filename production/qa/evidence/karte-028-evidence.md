# Evidence: karte/028 (Kielwasser neben fahrenden eigenen Rümpfen)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844, eigener statischer
Server auf eigenem Port. Route `?szene=karte_zeichenliste&fall=r28_<fall>` (Beleg-Skript `tests/web/karte/karte_zier_beleg.gd`):
echte `Karte` mit Fake-Welt, Safe Area 47/34, `leiste_h` 72, Anzeigezeit fest 400 ms. Zusatz `_lupe<q>`: fünffach um Rumpf `q`.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-kielwasser.png` | AC-54 | Übersicht: Fünf fahrende eigene Rümpfe tragen Kielwasser, der stehende eigene und der fremde (Santos–New York) nicht. |
| `karte-028/kn-kielwasser-lupe-kuestenfrachter.png`, `…-hochseefrachter.png`, `…-ueberfuehrung.png` | AC-54 | Je Seite drei Striche vom Bug schräg nach hinten, nach hinten blasser; drei Marken der Heckwelle wie zuvor. |
| `karte-028/kn-kielwasser-lupe-abdeckung.png` | Regel 17, 20 | Hafenauswahl: Kielwasser mit 30 % Deckkraft. |
| `karte-028/kn-kielwasser-reduziert.png` | Aus | Reduzierte Bewegung: weder Heckwelle noch Kielwasser. |

Konsole (`KARTE_BELEG_ZIER`, Auszug; Maße samt Strichbreite, erlaubt sind 6 dp neben der Kante und 8 dp hinter dem Heck):

```text
fall=r28_kielwasser bildrate_milli=10000 deckkraft=1.00 striche=28
fall=r28_kielwasser rumpf=5 ebene=7 striche=0
fall=r28_kielwasser rumpf=6 ebene=8 striche=0
fall=r28_kielwasser rumpf=1 ebene=9 striche=6 neben_dp=5.4 hinter_heck_dp=3.6
fall=r28_kielwasser rumpf=4 ebene=9 striche=4 neben_dp=4.6 hinter_heck_dp=0.0
fall=r28_kielwasser_reduziert bildrate_milli=1000 deckkraft=1.00 striche=0
fall=r28_kielwasser_fokus_lupe2 bildrate_milli=10000 deckkraft=0.30 striche=28
```

Rumpf 4 hat eben in Lissabon abgelegt: Die beiden Striche, die noch auf oder hinter dem Hafenpunkt lägen, fehlen.

Unit-Tests: `tests/unit/karte/karte_kielwasser_test.gd` (11 Fälle): Grenzen in 20 Phasen, Hafenpunkt, Abstand 12 dp, nur eigener
fahrender Rumpf, Takt (20 Schritte zu 50 ms: 10 Bilder, Karte und Kielwasser zeichnen je 10-mal), Phase der Heckwelle, Aus bei
reduzierter Bewegung und im Lauf, Deckkraft unter der Abdeckung.

Kontrast des hellsten Strichs (Knochen-Zwei, 50 %) gegen Petrol: 2,95:1, erlaubt sind für Zier 3,14:1 (gerechnet).

## Befunde und offen

- In der Übersicht ist das Kielwasser zart (Strich 1 dp breit). Ob das reicht, entscheidet die Bildabnahme; Stellschrauben sind
  `kiel_strich_b`, `kiel_strich_l` und `kiel_deckkraft` in `karte.json` (heller als 3,14:1 erlaubt Regel 17 nicht).
- Bildrate und Akku am iPhone sind nicht gemessen (Story 036).
- **Sign-off `art-director`:** offen.
