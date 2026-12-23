# Evidence: karte/017 (Nahsicht, kleines Gerät, Stufe 1, Treffer auf KI-Linie)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, gezielt per PID beendet. Szene wie `kn-ruhe.png` (Story 016, Beleg-Skript
`tests/web/karte/karte_ruhebild_beleg.gd`), Route `?szene=karte_zeichenliste&fall=r17_nah`: Tipp auf Rotterdam, dann
`Karte.nah()` (Maßstab · `nah_faktor` 2, Mitte Rotterdam), reduzierte Bewegung.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-nah.png` | AC-30 | Nahsicht um Rotterdam. Konsolenzeile `KARTE_MASSE` je Ebene und Form gleich in Übersicht (`r16_ruhe`) und Nahsicht. |

`KARTE_MASSE` (in beiden Fällen identisch, im selben Testbau gemessen):

```text
03 linie strich=2.0 · 04 linie strich=3.0 · 05 kreis groesse=10.0 · 06 linie strich=3.0
08 rumpf strich=1.5 groesse=14.0 · 09 rumpf strich=1.5 groesse=14.0 · 11 text groesse=12.0
```

Nur Positionen skalieren (Regel 6): Striche, Kern, Rumpf und Schrift bleiben in dp gleich. Hinweis: `kn-ruhe.png` stammt vom
Stand vor Story 018 (Rumpf damals als Strich in Hausfarbe); der Vergleich oben nutzt beide Fälle im heutigen Testbau.

KI-Reederei AC-47, Karten-Hälfte: Playwright zählt in beiden Fällen `getByRole('button')` = 0 (Karte ohne Element mit Rolle
`button`). Der Treffer „fremde Linie“ mit Kennung ist durch `tests/unit/karte/karte_treffer_test.gd` (Story 008) belegt.

## Taktringe und Ziffer (AC-31), Nachtrag 2026-12-22

Fixture `KN_M` aus `tests/fixtures/karte/kn_s1.gd` (12 Häfen, Hamburg (192, 102), Rotterdam (175, 160); eigene Linien
101 Hamburg–Rotterdam–Le Havre–Lissabon, 3 Abfahrten, Bedarf 8, und 102 Rotterdam–Dakar, 2 Abfahrten, Bedarf 6). Beleg-Skript
`tests/web/karte/karte_kn_beleg.gd`, Route `?szene=karte_zeichenliste&fall=kn_<fall>`.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-klein.png` | AC-31 | Viewport 320 × 568, Safe Area 20/0, `leiste_h` 72: Maßstab 0,536 wie im GDD-Beispiel. Hamburg und Rotterdam je ein Ring und die Ziffer der Abfahrten (Hamburg 3, Rotterdam 2) in Knochen-Zwei; Lissabon 3 und Dakar 2 Ringe. Stundenmarken als Querstriche rechts in Laufrichtung. |
| `karte-017/kn-ringe.png` | Gegenprobe | Dieselbe Welt in 390 × 844 (0,790): volle Stapel (Hamburg 3, Rotterdam 2), keine Ziffer. |

Konsole (`KARTE_BELEG_KN`):

```text
fall=kn_klein massstab=0.536 ringe={1:1, 2:1, 6:3, 11:2} ziffern={1:"3", 2:"2"}
fall=kn_ringe massstab=0.79 ringe={1:3, 2:2, 6:3, 11:2} ziffern={}
```

Eigene Entscheidungen (Art-Bible-Nachtrag „Ring plus Ziffer“ fehlt, Liniennetz AC-85 vorläufig): Die Ziffer steht im freien
Raum des Viererstapels (zwischen dem einzelnen Ring und 19 dp), in der Richtung der größten Lücke zwischen den Routen am Hafen
und den überlappenden Nachbarn. Stundenmarken: Strich von der Routenmitte bis 6 dp über die Routenkante, rechts in Hin-Richtung
(gegenüber den Bahnen, die links liegen). Fehlt `abfahrten_je_tag`, gilt `86400 / takt_s`, sonst 1 Ring.

Befund (gehört zu AC-32 und Story 026/005): Der Name Lissabon berührt den eigenen Ringstapel; Kandidaten der Platzwahl stehen
mit ihrer Mitte `platz_abstand` 30 dp vom Kern, breite Namen reichen dann in den Stapel.

## AC-32 (Nachtrag 2026-12-22, Auftrag C)

`kn-stufe1.png`: `KN_S1` (`tests/fixtures/karte/kn_s1.gd`, 25 Häfen, 12 eigene Linien), Engpässe Rotterdam, Marseille,
Port Said, Safe Area 47/34, Viewport 390 × 844, Route `?szene=karte_zeichenliste&fall=kn_stufe1`. Alle drei Marken stehen;
kein Name über Route, Ring, Marke oder einem anderen Namen. Protokoll (Konsole `KARTE_BELEG_KN`):

```text
marken=[2, 9, 15] massstab=0.79
gekuerzt=["2 Rotterdam", "3 Antwerpen", "9 Marseille", "13 Istanbul", "19 Colombo", "21 Hongkong", "24 Yokohama"]
```

Headless: `tests/unit/karte/karte_taktringe_test.gd` `test_kn_s1_marken_stehen_und_namen_frei` (Name gegen Route, Ring,
Marke und andere Namen; gekürzte Namen im Protokoll `Platzwahl.gekuerzt`). Rot vor Auftrag C (9 Treffer), rot ohne die
belegten Plätze früherer Häfen (Namen über Namen), grün mit beidem.

Was dafür geändert ist (Platzwahl, siehe `karte-026-evidence.md`): Kandidaten bleiben außerhalb des Viererstapels
(`PlatzwahlHafen.r_aussen`); der Name hält 4 dp zu jeder Route ab dem Hafen und rückt dafür im Sektor bis 24 dp nach außen;
die Namen werden in ihrer Form gezeichnet (voll, Umbruch in zwei Zeilen, gekürzt „Hon.“), vorher zeichnete die Karte immer
den vollen Namen; Marken anderer Häfen sind harte Sperre; Name und Frachtbogen der schon gerechneten Häfen meidet jeder
folgende Hafen.

Befund für den Sign-off: Bei hoher Dichte stehen manche Namen weit vom Kern (Hamburg, New York); die Zuordnung ist im Bild
nicht immer eindeutig. Sieben von 25 Namen sind gekürzt.

## Offen

- **KI-Reederei AC-47:** Die Infokarte der fremden Linie gibt es in der EO (`Oberflaeche.INFOKARTE_FREMDE_LINIE`), aber keine
  Web-Beleg-Route, die Karte, EO und eine KI-Linie zusammen zeigt (Zustand „Südkreuz“, Santos – Dakar). Bild
  `ki-reederei-infokarte-[datum].png` offen; gehört zur EO-Session oder einem Produktweg mit KI-Linie.
- **Sign-off `art-director`:** offen (Lean-Lauf).

**Nachtrag 2026-12-22 (Platzwahl-Fixes, Story 018/005):** `kn-stufe1.png` neu aufgenommen (Testbau 15520ad1). Korridor und
Bahnenband zählen jetzt geometrisch; Konsole `gekuerzt=["2 Rotterdam", "3 Antwerpen", "9 Marseille", "16 Dschidda",
"17 Dubai", "19 Colombo", "21 Hongkong", "22 Shanghai", "24 Yokohama"]` (9 statt 7 von 25), Marken 2, 9, 15 stehen; mehrere
Namen stehen weiter von ihrem Hafen ab. Die AC-32-Tests über `KN_S1` bleiben grün. Lesbarkeit am 12-Linien-Knoten schlechter
als vorher, ehrlich vermerkt.

**Nachtrag 2026-12-22 (Name am eigenen Hafen, GDD Regel 10):** Bilder dieser Story neu aufgenommen; Liste und Zahl der
gekürzten Namen in `karte-018-evidence.md`.

**Nachtrag 2026-12-23:** `kn-nah.png`, `kn-klein.png`, `kn-stufe1.png` und `karte-017/kn-ringe.png` neu aufgenommen. Gekürzt in
`kn-stufe1`: 8 von 25 (`2 Rotterdam`, `3 Antwerpen`, `5 Bilbao`, `9 Marseille`, `15 Port Said`, `19 Colombo`, `21 Hongkong`,
`22 Shanghai`); in `kn-klein`: `2 Rotterdam`, `5 Bilbao`.

**KI AC-47 erfüllt (2026-12-23, Testbau zu 524c1c9d mit dem geänderten Beleg-Skript).** `karte-017/ki-reederei-infokarte-santos-dakar-2026-12-23.png`: echter
Kern nach KI AC-15 (KI-Linien Santos – Buenos Aires und Santos – Dakar), Route `?szene=karte_zeichenliste&fall=g_ki`, danach ein
Touch-Tipp auf die Linie Santos – Dakar bei (144, 406). Die Infokarte zeigt „Südkreuz“, „Santos – Dakar“, „Takt 24 h“, „1 Schiff“
und den festen Satz im Wortlaut. Playwright zählt vor und nach dem Tipp 0 Elemente mit der Rolle `button`. Der Name kommt seit
4484bc4b aus dem Ladebefund. Die Häfen der Testwelt tragen im Beleg jetzt die Namen der echten Welt; `ki-reederei-fremd1-2026-12-23.png`
ist deshalb neu aufgenommen. Dasselbe Blatt aus dem laufenden Spiel, für die Linie Santos – Buenos Aires:
`ki-reederei-infokarte-2026-12-23.png` (Entscheidung Story 018).

**Nachtrag 2026-12-24 (Testbau zu 59644698):** `kn-klein.png`, `kn-stufe1.png`, `karte-017/kn-ringe.png`,
`ki-reederei-fremd1-2026-12-23.png` und `karte-017/ki-reederei-infokarte-santos-dakar-2026-12-23.png` neu aufgenommen; die
Infokarte öffnet dabei die Beleg-Szene selbst (Fall `g_ki_info`) statt eines Tipps. Der kürzere Korridor auf kurzen Strecken gibt
Platz frei, deshalb stehen mehrere Namen und zwei Engpass-Marken anders. Gekürzt in `kn-stufe1`: 8 von 25 (`2 Rotterdam`,
`3 Antwerpen`, `5 Bilbao`, `9 Marseille`, `15 Port Said`, `17 Dubai`, `21 Hongkong`, `22 Shanghai`). Befund: „Dub.“ und
„Dschidda“ stehen dort dicht nebeneinander.
