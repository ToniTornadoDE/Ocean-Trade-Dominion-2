# Evidence: karte/026 (Engpass-Marke: Einsetzen nach dem Zeitraffer, Abstände, Farbsehen)

Stand 2026-12-22. Aufbau wie `karte-025-evidence.md` (Route `?szene=karte_zeichenliste&fall=r26_<fall>`). Graustufen per
CSS-Filter `grayscale(1)` auf dem Canvas; Protanopie und Deuteranopie per SVG-`feColorMatrix` (Machado 2009, Schwere 1,0) auf
dem Canvas.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `eg-zeitraffer-ohne-marke.png` | Engpass AC-36 (1) | Drei Engpässe im Lauf (`lauf(true)`): keine Marke (Ebene 12 aus, `KarteLauf.EBENEN_AUS`). |
| `eg-rueckkehr-einsetzen.png` | AC-36 (2) | `ende()` ohne reduzierte Bewegung, Bild 112 ms nach Beginn des Einsetzens angehalten (`_halt100`): alle drei Marken bei Anteil 0,56, Deckkraft 0,56, Diagonale 13,9 dp. |
| `eg-platzwahl-knoten.png`, `karte-026/eg-platzwahl-knoten-lupe.png` | AC-37 (1) | Lissabon mit 12 Linien (jeder Sektor mit Route): Marke auf der Winkelhalbierenden der größten Routenlücke, 5,5 dp von der Route, 10 dp vom Ringstapel. **Name und Frachtpunkte überdecken die Marke** (−1,0 und −3,5 dp), siehe Befunde. |
| `eg-platzwahl-bildrand.png`, `karte-026/eg-platzwahl-bildrand-lupe.png` | AC-37 (2) | Hafen am linken Weltrand: Marke 14,6 dp vom Rand der Kartenfläche, 4 dp vom Ring, 21,5 dp von der Route. |
| `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png`, Lupen in `karte-026/` | AC-38 | Szene aus AC-35: Rhombus, Knochenweiß-Rand und Einschnitt bleiben in allen drei Filtern erkennbar (Zinnober wird bei Protanopie und Deuteranopie oliv, der helle Rand trennt ihn vom Grund). |

Zeitstempel des Einsetzens (Godot `Time.get_ticks_msec` ab `ende()`, Bild für Bild):

```text
t_ms=241 phase=2 anteil=0.000 deckkraft=0.000 diagonale=11.20
t_ms=275 phase=2 anteil=0.170 deckkraft=0.170 diagonale=12.02
t_ms=309 phase=2 anteil=0.340 deckkraft=0.340 diagonale=12.83
t_ms=343 phase=2 anteil=0.510 deckkraft=0.510 diagonale=13.65
t_ms=380 phase=2 anteil=0.675 deckkraft=0.675 diagonale=14.44
t_ms=433 phase=2 anteil=0.845 deckkraft=0.845 diagonale=15.26
t_ms=474 phase=0 anteil=1.000 deckkraft=1.000 diagonale=16.00
```

Die Marken setzen nach der Rückfahrt auf volle Breite ein (Phase 1, 150 ms plus Bildtakt) und erreichen nach etwa 200 ms
(Bildtakt des Headless-Browsers rund 34 ms) 100 % Deckkraft und 16 dp; die Diagonale steigt monoton von 70 % (11,2 dp) auf
16 dp, ohne Überschwingen. Kein Ton (die Karte hat keinen Audio-Knoten).

Abstände (Kante zu Kante, aus der Zeichenliste):

```text
fall=r26_knoten kern_rand=171.0
fall=r26_knoten marke=3 sektor=0 route=5.5 ring=10.0 name=-1.0 punkte=-3.5 bildrand=135.2
fall=r26_bildrand kern_rand=52.5
fall=r26_bildrand marke=1 sektor=6 route=21.5 ring=4.0 name=48.9 punkte=- bildrand=14.6
fall=r25_drei marke=2 route=21.5 ring=4.0 name=37.1 / marke=3 route=14.8 ring=4.0 name=74.3 / marke=4 route=21.5 ring=4.0 name=52.2
```

Unit-Tests (`tests/unit/karte/karte_engpass_test.gd`): neuer Engpass im Besuch erst nach `ende()`, endender blendet in 200 ms aus
(reduzierte Bewegung: sofort), Einsetzen ohne Überschwingen, keine Marke im Lauf, Abstände am 12-Linien-Knoten (Ring und Route
≥ 4 dp), 12 dp vom Bildrand bei einem Hafen 20 dp vom Rand.

## Befunde und offen

- **AC-37 am Knoten nicht erfüllt:** Name und Frachtpunkte halten 6 dp zur Marke nur, solange sie einen Sektor ohne
  Kollision finden. Am 12-Linien-Knoten kollidiert jeder Sektor; ihr Rückfall (wenigste Kollisionen) legt sie über die
  Marke. Nötig ist ein Ausweichen von Name und Frachtpunkten in ihren Dichte-Stufen (Karte Regel 10, Engpass „Platzwahl“).
- **Bildrand-Lage:** In der Übersicht hält die Einpassung der Welt den äußersten Hafen 52,5 dp vom Rand der Kartenfläche;
  20 dp entstehen dort nicht. Die 12-dp-Regel bei 20 dp belegt der Unit-Test.
- **Eingeblendete Abstände:** Die Bilder zeigen die Abstände nicht im Bild; sie stehen in der Konsole oben.
- **Zinnober-Grenzwerte der Art Bible Abschnitt 4** nicht nachgemessen; Sign-off `art-director` offen.
- Eine reservierte Prognose-Bahn am Knoten ist im Bild nicht gesetzt (das Bahnenband gilt in der Platzwahl immer als belegt).
