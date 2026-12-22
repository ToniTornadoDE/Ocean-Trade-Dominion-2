# Evidence: karte/016 (Ruhebild, Graustufen, Fokus, KI-Linie, Brennpunkt-Bild)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844 (CSS-Pixel
= dp), eigener statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r16_<fall>`
(Beleg-Skript `tests/web/karte/karte_ruhebild_beleg.gd`): echte `Karte` mit Fake-Welt (sieben Häfen; eigene Route A
Hamburg–Rotterdam–Lissabon und Rotterdam–Dakar in Minze; KI-Linien [5, 6] Santos–New York und [5, 7] Santos–Kapstadt von
Besitzer 2; je ein fahrender eigener und KI-Rumpf; ein gesehener Nachweis auf Rotterdam–Dakar), Safe Area 47/34, `leiste_h` 72,
reduzierte Bewegung an (Schlussbild). Graustufen per Bildumrechnung (Rec. 709) mit `tests/web/karte/karte_bild_messung.gd`,
das auch Mittelpixel und Breite an den Messpunkten der Konsolenzeile `KARTE_MESSPUNKTE` misst.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-ruhe.png` | AC-28 | Ruhebild. Konsole: `kartenflaeche=[P: (20, 71), S: (350, 667)] freihaltezone_eintraege=0 haefen_im_rand=0` — kein Eintrag der Ebenen 3 bis 12 unter y 738 (Freihaltezone `leiste_h` 72 + Safe Area 34), kein Hafenkern in den 20-dp-Rändern oder im 24-dp-Rand unter der Safe Area. |
| `kn-ruhe-grau.png` | AC-28 | Graustufen (L aus den Hex-Werten gerechnet, nicht im Bild gemessen): Petrol-Grund L 0,17; Fremd 1 L 0,60 (2 dp); Route Minze L 0,69 (3 dp); Nachweislinie Knochenweiß L 0,90 (3 dp, 3 dp neben der Route). Route, fremde Linie und Nachweis sind über Helligkeit und Stärke unterscheidbar. |
| `kn-fokus.png` | AC-29 | Fokus auf Rotterdam: Rotterdam (Kern, Name) frei, Abdeckung 70 % auf den Netz-Ebenen; die abgedeckten Linien werden an Rotterdam über 16 dp weich (Deckkraft je Punkt, `smoothstep`), keine Kreiskante, keine Maske. |
| `ki-reederei-fremd1-2026-12-22.png` | KI AC-46 | Gleiches Ruhebild. Messung: Mittelpixel KI-Linie 20 `#9c9888`, KI-Linie 21 `#9c9888`; Strich in der Zeichenliste 2 dp (Pixelmessung senkrecht 1,25 px, Raster ohne Antialiasing ±1 px); eigene Route `#40d0b0`, Strich 3 dp (Messung 2,5 px); KI-Rumpf `#9c9888` (Fremd 1, gedämpfte Knochenweiß-Stufe). An KI-Linien kein Zinnober, kein Messing, keine Nachweislinie (die Karte zeichnet Nachweis-Bahnen nur auf Linien des Spielers). |
| `bm-karte-ruhe.png` | Brennpunkte AC-35 | Gleiches Ruhebild: kein eigenes Brennpunkt-Zeichen der Karte. |
| `bm-karte-fokus.png` | Brennpunkte AC-35 | Fokus FB(1, A): Hafen 1 (Hamburg) und die ganze Route A frei; Petrol 70 % nur auf den Netz-Ebenen 3 bis 12; ohne Wahl kein Messing. |

Messausgabe (`kn-ruhe.png`):

```text
MESSUNG ebene=3 quelle=20 mitte=9c9888 soll=9c9888 breite_px=1.25 strich=2.0
MESSUNG ebene=3 quelle=21 mitte=9c9888 soll=9c9888 breite_px=1.25 strich=2.0
MESSUNG ebene=4 quelle=10 mitte=40d0b0 soll=40d0b0 breite_px=2.50 strich=3.0
MESSUNG ebene=6 quelle=3600 mitte=ece4d4 soll=ece4d4 breite_px=6.00 strich=3.0   (Route und Nachweislinie nebeneinander)
MESSUNG ebene=8 quelle=6 mitte=9c9888 soll=9c9888
```

## Offen (nicht belegbar mit dem heutigen Stand)

- **Prognose und Engpass-Marke** zeichnet die Karte noch nicht (Stories karte/021 und 025/026): Graustufen-Unterscheidbarkeit
  von Prognose und Engpass-Marke (AC-28), Engpass(3)-Marke im Ruhebild und Messing-Strichelung nach der Wahl
  (Brennpunkte AC-35) fehlen.
- **Land und Küste**: Die Karte zeichnet noch keine Küsten (Ebene 2 leer); „Land und Küste nicht abgedeckt“ (AC-29, AC-35)
  gilt bauartbedingt (die Abdeckung wirkt nur auf die Ebenen 3 bis 12), ist im Bild aber nicht sichtbar.
- **Zustand nach KI AC-15**: Die KI-Linien stehen in einer Fake-Welt, nicht aus einem echten KI-Lauf.
- **iPhone-Lauf** (GDD-Referenz) steht aus; Beleg nur Chromium.
- **Sign-off `art-director`** (Lead-Rolle): offen. Im Lean-Lauf nicht eingeholt; die Bilder liegen zur Freigabe bereit.

## Befunde

- Eigene Rümpfe stehen in Hausfarbe; die Art Bible verlangt volles Knochenweiß (Rumpf-Aussehen gehört Story 018).
- Namen stehen weit vom Kern ab (Platzwahl, Story 005/017).
