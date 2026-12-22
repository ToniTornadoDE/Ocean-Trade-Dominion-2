# Evidence web-plattform: Bildfaktor (1 dp = 1 CSS-Pixel)

**Lauf**: 2026-12-22. Web-Export Preset „Spieler“ (Release) aus eab25ef7, einmal ohne und einmal mit der Änderung, statischer Server auf dem eigenen Rechner. Chromium ohne Fenster über Playwright, 390 × 844 CSS-Pixel mit Touch. Der Installationshinweis ist wie beim Spieler weggetippt.

**Fehler vorher:** Bei Gerätefaktor 3 war das Canvas 1170 × 2532 Pixel groß und eine Godot-Einheit ein Gerätepixel. Ein Knopf mit 48 dp war 16 CSS-Pixel hoch (`bildfaktor-1-vorher-nachher.png`).

| Fall | Erwartet | Ergebnis |
|---|---|---|
| Canvas bei Faktor 1, 2, 3 | volle Auflösung, CSS-Größe 390 × 844 | 390, 780 und 1170 Pixel breit, CSS-Größe je 390 × 844 |
| Textfeld „Name der Reederei“ | gleiche Lage bei jedem Faktor | x 16, y 517, 294 × 48 CSS-Pixel bei 1, 2 und 3 |
| Tippflächen im Blatt „Exportieren“ | gleiche Lage bei jedem Faktor | 16/708 und 16/768, je 358 × 52 CSS-Pixel bei 1, 2 und 3 |
| Tipps | dieselben CSS-Koordinaten treffen | Gründung, Leiste, Hafen Savannah und Spielstand bei 1, 2 und 3 bedient |
| Ziehen und Pinch in der Nahsicht | Karte folgt dem Finger | Ziehen bei 1 und 3 gleiches Bild; Pinch nur bei 3 im Bild (`bildfaktor-3-gesten.png`) |
| Karte: Platzwahl, Linien, Schrift | dieselbe Auswahl | gleiche Namen an gleicher Stelle (`bildfaktor-2-karte.png`). Auf 390 × 844 verkleinert weichen 956 (Faktor 2) und 736 (Faktor 3) von 329 160 Punkten stark ab, bei 2 Punkten Versatz wären es 5 532 |
| Safe Area oben 47, unten 34 (gestellt) | gleiche Verschiebung | bei 1 und 3 gleiches Bild |
| Zoom 200 % und 50 %, gleiche Pixelzahl | Faktor folgt | 195 und 780 dp breit, Bild passt sich an (`bildfaktor-4-betrieb.png`, Bau aus a047c60d mit der Änderung, letztes Bild und Faktorwechsel aus eab25ef7) |
| Nur der Faktor wechselt (3 auf 2) | gleiche Größe, Tipp trifft | ja |
| Faktor 2,625 bei 412 × 915 | Bild füllt die Fläche | ja, Canvas 1081 × 2401 |
| Drehen quer und zurück, Vollbild | Hinweis quer, danach wie vorher | ja; Tipp nach dem Drehen trifft |

**Bildzeit** (Abstand der Bilder, 90 je Messung, Mittel / Median / größter Wert in ms; Grafik über Software oder Rechner-GPU, nur untereinander vergleichbar, Rechner nebenher belastet):

| Stand | Faktor 1 | Faktor 3 |
|---|---|---|
| jung | 16,7 / 17 / 17 | 16,7 / 17 / 17 |
| nach 48 h, erste Messung | 23,7 / 17 / 33 | 23,3 / 17 / 33 |
| nach 48 h, zweite Messung | 25,6 / 33 / 33 | 23,3 / 17 / 34 |

In einem früheren Lauf stand bei Faktor 3 nach 48 h einmal ein Bild von 500 ms (Mittel 71); in zwei weiteren Messungen kam es nicht wieder. Ursache nicht geklärt.

**Nur im Test, nicht im Browser geprüft:** Tastaturhöhe bei Faktor 1, 2 und 3 (`plattform_host_bildfaktor_test.gd`).

**Befunde ohne Bezug zum Faktor (in dieser Änderung nicht angefasst):**

- Das Hinweisband zentrierte sich nach einer reinen Breitenänderung nicht neu, auch bei Faktor 1 und im Bau ohne die Änderung. Behoben in a047c60d; mit einem Bau aus a047c60d und dieser Änderung sitzt es bei Zoom 200 %, 80 %, 50 % und beim Drehen mittig.
- Die Leiste unten bleibt bei Safe Area unten 34 am Bildrand, bei Faktor 1 und 3 gleich.
- Bei 195 dp Breite (Zoom 200 % auf dem Handy) passt die Leiste nicht ins Bild.

**Gerät:** nicht gemessen.
