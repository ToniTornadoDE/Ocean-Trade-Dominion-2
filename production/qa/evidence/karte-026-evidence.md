# Evidence: karte/026 (Engpass-Marke: Einsetzen nach dem Zeitraffer, Abstände, Farbsehen)

Stand 2026-12-22. Aufbau wie `karte-025-evidence.md` (Route `?szene=karte_zeichenliste&fall=r26_<fall>`). Graustufen per
CSS-Filter `grayscale(1)` auf dem Canvas; Protanopie und Deuteranopie per SVG-`feColorMatrix` (Machado 2009, Schwere 1,0) auf
dem Canvas.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `eg-zeitraffer-ohne-marke.png` | Engpass AC-36 (1) | Drei Engpässe im Lauf (`lauf(true)`): keine Marke (Ebene 12 aus, `KarteLauf.EBENEN_AUS`). |
| `eg-rueckkehr-einsetzen.png` | AC-36 (2) | `ende()` ohne reduzierte Bewegung, Bild 112 ms nach Beginn des Einsetzens angehalten (`_halt100`): alle drei Marken bei Anteil 0,56, Deckkraft 0,56, Diagonale 13,9 dp. |
| `eg-platzwahl-knoten.png`, `karte-026/eg-platzwahl-knoten-lupe.png` | AC-37 (1) | Lissabon mit 12 Linien (jeder Sektor mit Route): Marke auf der Winkelhalbierenden der größten Routenlücke, 5,5 dp von der Route, 10 dp vom Ringstapel. Nachtrag 2026-12-22: Name umgebrochen („Liss-/abon“) 25,0 dp, Frachtpunkte auf einen Punkt verkleinert und auf 82 dp nach außen gerückt, 43,2 dp von der Marke (vorher −1,0 und −3,5 dp). |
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
fall=r26_knoten kern_rand=171.0 kern=191,355 name_form=umbruch fracht_form=eins fracht_r=82.0
fall=r26_knoten marke=3 sektor=0 route=5.5 ring=10.0 name=25.0 punkte=43.2 bildrand=135.2
fall=r26_bildrand kern_rand=52.5 kern=72,308 name_form=voll fracht_form=fuenf fracht_r=30.0
fall=r26_bildrand marke=1 sektor=6 route=21.5 ring=4.0 name=53.5 punkte=- bildrand=14.6
fall=r25_drei marke=2 route=21.5 ring=4.0 name=37.1 / marke=3 route=14.8 ring=4.0 name=74.3 / marke=4 route=21.5 ring=4.0 name=52.2
```

Unit-Tests (`tests/unit/karte/karte_engpass_test.gd`): neuer Engpass im Besuch erst nach `ende()`, endender blendet in 200 ms aus
(reduzierte Bewegung: sofort), Einsetzen ohne Überschwingen, keine Marke im Lauf, Abstände am 12-Linien-Knoten (Ring und Route
≥ 4 dp), 12 dp vom Bildrand bei einem Hafen 20 dp vom Rand.

## Befunde und offen

- **AC-37 am Knoten (Nachtrag 2026-12-22, Auftrag C):** erfüllt. `PlatzwahlHafen._platz_suchen` lässt Name
  (voll, Umbruch, gekürzt) und Frachtpunkte (fünf, eins) Stufe für Stufe über die Sektoren wählen; ohne freien Sektor prüft
  sie geometrisch (Routen als Strahlen ab dem Hafen) jede Form am Grundradius und rückt dann die kleinste Form in 2-dp-
  Schritten nach außen. Die Marke mit `marke_luft_platz` ist harte Sperre, nie Rückfall. Der Platz der Frachtpunkte ist der
  Bogen der gezeichneten Punkte (`EbeneFracht.platz`, 5 Plätze etwa 54° plus Zahl mit `fracht_zahl_stellen` 4); dieselbe
  Funktion liefert das Element-Rechteck (`EbeneFracht.platz_huelle`, AC-40 unverändert mengenunabhängig). Tests:
  `tests/unit/karte/karte_platzwahl_ausweichen_test.gd` (4); als Vorher-Nachher-Beleg dienen die Werte von `r26_knoten`
  (vorher −1,0 und −3,5 dp, jetzt 25,0 und 43,2 dp). Befund: Am Knoten steht der einzelne Frachtpunkt 82 dp vom Kern; ob das
  lesbar zugeordnet ist, entscheidet der Sign-off. Bewusste Abweichung: Im Sektormodell prüft die Platzwahl den Frachtbogen
  nicht gegen die Routen als Strahlen (54° füllen eine Lücke von 60° zwischen zwei Routen fast ganz); erst der geometrische
  Rückfall tut das. Der Name hält dagegen immer 4 dp zu jeder Route ab dem Hafen.
- **Bildrand-Lage:** In der Übersicht hält die Einpassung der Welt den äußersten Hafen 52,5 dp vom Rand der Kartenfläche;
  20 dp entstehen dort nicht. Die 12-dp-Regel bei 20 dp belegt der Unit-Test.
- **Eingeblendete Abstände:** Die Bilder zeigen die Abstände nicht im Bild; sie stehen in der Konsole oben.
- **Zinnober-Grenzwerte der Art Bible Abschnitt 4** nicht nachgemessen; Sign-off `art-director` offen.
- Eine reservierte Prognose-Bahn am Knoten ist im Bild nicht gesetzt (das Bahnenband gilt in der Platzwahl immer als belegt).

**Nachtrag 2026-12-22 (Review vor dem Push, Befunde b und c; Story 005/018):** `eg-platzwahl-bildrand.png` und
`karte-026/eg-platzwahl-bildrand-lupe.png` neu aufgenommen (Testbau 15520ad1): Namen ziehen jetzt Land- oder Seeseite nach
`namen_seite` vor und meiden Korridor und Bahnenband. Konsole `fall=r26_bildrand marke=1 sektor=6 route=21.5 ring=4.0
name=36.0 bildrand=14.6` (Name vorher 53,5 dp von der Marke); Marke unverändert. `eg-platzwahl-knoten.png` und
`fn-platzmangel.png` sind pixelgleich geblieben.

**Nachtrag 2026-12-22 (Name am eigenen Hafen):** `eg-platzwahl-knoten.png` und Lupe neu: „Lis.“ (gekürzt statt umgebrochen)
steht 8,3 dp neben der Marke; Marke und Frachtpunkt unverändert. Übersicht in `karte-018-evidence.md`.

**Nachtrag 2026-12-23 (AC-37 vollständig, AC-38 gemessen, alle Bilder neu aufgenommen):**

- AC-36: `eg-zeitraffer-ohne-marke.png` und `eg-rueckkehr-einsetzen.png` neu. Zeitstempel aus der Browser-Konsole (Playwright, bis zum
  Anhalten bei 100 ms): Die Marken beginnen 224 ms nach `ende()`, also nach den 150 ms, und steigen gleichmäßig bis Deckkraft 0,575. Den
  vollen Verlauf bis 100 % zeigt die Messung oben (241 bis 474 ms, rund 34 ms je Bild). Neuer und endender Engpass, reduzierte
  Bewegung: `karte_engpass_test.gd`.
- AC-37, Abstände stehen jetzt im Bild. Knoten mit 12 Linien, Dichte-Stufe 2 und Prognose-Bahn: Route 5,5, Ring 10,0, Name 16,7,
  Frachtpunkte 9,1, Bildrand 155,2 dp. Hafen 20 dp vom Bildrand: Route 21,5, Ring 4,0, Name 59,6, Bildrand 20,1 dp.
- Dabei gefundener Fehler, behoben: Bei einem Hafen 28 bis 34 dp vom Bildrand setzte die Platzwahl die Marke außerhalb des Bilds,
  weil sie den Platz bei 30 dp bewertete und bei 32 dp setzte. Test `test_ac37_marke_bleibt_am_bildrand_im_bild`, ohne die Korrektur
  rot. Auf der Weltkarte liegt kein Hafen so nah am Rand.
- AC-38, aus den Bildpixeln: Zinnober `#ec4c20` auf Petrol 3,56:1, auf Petrol-Hoch 2,54:1, gegen den Rand 2,96:1; Werte wie in der Art
  Bible, Abschnitt 4. Wo Zinnober unter 3:1 liegt, trägt der verlangte 2-dp-Rand (`#ece4d4`: 10,51:1 auf Petrol, 7,51:1 auf
  Petrol-Hoch). Rand und Einschnitt sind in Graustufen, Protanopie und Deuteranopie erkennbar.
- Offen ist nur die Bildabnahme.
