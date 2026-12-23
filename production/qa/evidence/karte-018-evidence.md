# Evidence: karte/018 (Rümpfe je Zustand, Dichte-Stufen, Heckwelle)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844 (CSS-Pixel
= dp), eigener statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r18_<fall>`
(Beleg-Skript `tests/web/karte/karte_ruempfe_beleg.gd`): echte `Karte` mit Fake-Welt (sieben Häfen, eigene Route
Hamburg–Rotterdam–Lissabon–Dakar in Minze, KI-Linie Santos–New York), Safe Area 47/34, `leiste_h` 72. Zusatz `_lupe<q>`
vergrößert die Ansicht dreifach um Rumpf `q` (Control-Skalierung, Zeichenliste unverändert). Klassen: „1“ Küstenfrachter,
„2“ Hochseefrachter (`rumpf_klassen` in `assets/data/darstellung/karte.json`).

| Bild | Kriterium | Inhalt |
|---|---|---|
| `sr-zustaende.png` | Schiffe AC-49 | Eigen: Fährt Küsten (1) und Hochsee (2), Überführung Dakar→Kapstadt (3), `ausscheidend` in Fahrt (4), Wartet auf Kai Hamburg (5), Am Kai Rotterdam (6), Wartet auf Abfahrt Lissabon (7), Unzugeteilt Dakar (8); fremd fahrend (9), fremd unzugeteilt (11, nicht gezeichnet). Reduzierte Bewegung. |
| `karte-018/sr-zustaende-lupe-hochsee.png` | AC-49 | Hochseefrachter gefüllt Knochenweiß, 22 × 8 dp, Laderaum-Trenner in Petrol. |
| `karte-018/sr-zustaende-lupe-ueberfuehrung.png` | AC-49 | Überführung als Umriss (Kontur 1,5 dp Knochenweiß, innen Petrol) mit Querstrich. |
| `karte-018/sr-zustaende-lupe-unzugeteilt.png` | AC-49 | Unzugeteilt (Hochsee) als Umriss mit Querstrich; darunter die Überführung. |
| `sr-heckwelle.png` | AC-51 | Fährt, Überführung, `ausscheidend` in Fahrt je 3 Marken; Am Kai und fremder Rumpf ohne. Bewegung an. |
| `karte-018/sr-heckwelle-lupe-route.png` | AC-51 | Striche 2 × 4 dp in Petrol auf der Route hinter dem Heck, ausblendend. |
| `karte-018/sr-heckwelle-lupe-ueberfuehrung.png` | AC-51 | Punkte 2 dp in Knochen-Zwei hinter der Überführung. |
| `sr-heckwelle-reduziert.png` | AC-52 | Reduzierte Bewegung: keine Marke, alle Rümpfe sichtbar. |
| `sr-heckwelle-zeitraffer.png` | AC-52 | Lauf (`lauf(true)`, `t_lauf(0)`): keine Marke, Rümpfe sichtbar. |

Konsole (`KARTE_BELEG_018`, Auszug):

```text
fall=r18_zustaende rumpf quelle=6 ebene=7 gefuellt farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=8 ebene=7 umriss farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=9 ebene=8 gefuellt farbe=9c9888 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=3 ebene=9 umriss farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=4 ebene=9 umriss farbe=ece4d4 mass=14x6 segmente=1
fall=r18_heckwelle welle quelle=1 marken=3 form=welle_strich farbe=0c3440 groesse=4 strich=2 abstand_hinter_mitte=11.4,19.4,27.4
fall=r18_heckwelle welle quelle=3 marken=3 form=welle_punkt farbe=c8c0b0 groesse=2 strich=0 abstand_hinter_mitte=15.4,23.4,31.4
fall=r18_heckwelle_reduziert welle keine
fall=r18_heckwelle_zeitraffer welle keine
```

Kein Rumpf in Hausfarbe (`#40D0B0`), Zinnober, Messing oder Glow.

## Dichte-Stufen (Schiffe AC-50), Nachtrag 2026-12-22

Fixture `KN_M` (`tests/fixtures/karte/kn_s1.gd`), Beleg-Skript `tests/web/karte/karte_kn_beleg.gd`, Route
`?szene=karte_zeichenliste&fall=kn_dichte<n>`, Viewport 390 × 844. In Dakar (Wendehafen der Linie 102 Rotterdam–Dakar):
2 eigene am Kai (Kennungen 1, 2), 5 in der Kette (3–7), 4 eigene in der Abfahrtsreihe (8–11), 2 fremde in der Reihe (12, 13),
4 eigene unzugeteilt (14–17). Die Stufe setzt der Test-Seam `KarteSeams.stufe_erzwungen` („per Fixture erzwungen“).

| Bild | Stufe | Gezeichnete Rümpfe (Kennung) | Ziffern |
|---|---|---|---|
| `sr-dichte-1.png`, `karte-018/sr-dichte-1-lupe.png` | 1 | Kai 1; Kette 3, 4, 5; Reihe 8, 9, 10; fremd 12; Reede 14, 15, 16 | Kai 2, Kette 5, Reihe 4, fremd 2, Reede 4 |
| `sr-dichte-2.png`, `karte-018/sr-dichte-2-lupe.png` | 2 | Kai 1; Kette 3, 4, 5; Reihe 8; fremd 12; Reede 14 | Kai 2, Kette 5, Reihe 4, fremd 2, Reede 4 |
| `sr-dichte-3.png`, `karte-018/sr-dichte-3-lupe.png` | 3 | Kai 1; Kette 3, 4, 5 | Kai 2, Kette 5, Sammelziffer 10 (4 + 2 + 4) |

Die Ziffer nennt die Gesamtzahl der Gruppe; am Kai steht ein Rumpf je Route. 150 fahrende eigene Rümpfe sind alle gezeichnet
(`tests/unit/karte/karte_stehende_ruempfe_test.gd`, Zähltest). Lagen: Kai auf der ankommenden Route, Bug 2 dp vor dem Kern;
Kette ab 31 dp mit 2 dp Petrol zwischen den Körpern; Reihe im Korridor 9 dp neben der abgehenden Route, auf der Seite der
Stundenmarken (seit b723bb9a, Frage 8b; Bilder neu aufgenommen); Reede im Reede-Sektor der Platzwahl, waagerecht.

Eigene Entscheidungen: Fremde in der Reihe (auf Reede, „Wartet auf Abfahrt“) zeigen höchstens einen Rumpf plus Ziffer hinter
den eigenen. Reede-Rümpfe stehen untereinander, Bug vom Kern weg nach links oder rechts („seewärts“ ohne Land nicht
bestimmbar). Sammelziffer der Stufe 3 in der größten Lücke zwischen den Routen außerhalb des Viererstapels.

Befunde:
- An einem Wendehafen mit nur einer Linie liegen Kette (auf der Route) und Abfahrtsreihe (Achse 9 dp daneben) an derselben
  Route; mit 8 dp Rumpfbreite bleibt 1 dp Luft. Die GDD-Werte erlauben das; Bewertung beim Sign-off.
- GDD-Konflikt (nicht gelöst): Bahnenband (Karte Edge Cases) und Abfahrtsreihe (Schiffe Visual) liegen beide auf der Seite
  gegenüber den Stundenmarken. Die Platzwahl legte den Korridor bisher rechts der Route ab dem Hafen, also an einem Ende auf
  die Seite der Stundenmarken; jetzt bestimmt `PlatzwahlHafen.korridor_normale(d, hin)` die Seite für Platzwahl und Zeichnung.
- Mit `deviceScaleFactor` 3 sieht die Karte im Testgerüst 1170 × 2532 Pixel als dp (Maßstab 2,79, Zeichen ein Drittel so
  groß). Die Belege laufen mit Faktor 1; ob der Host im Produkt die Inhaltsskalierung setzt, gehört zum Gerätelauf (Story 023).

## Offen

- Übergänge der stehenden Rümpfe (Aufrücken der Kette 200 ms, Gleiten ins Reede-Feld, Ablegen aus der Reihe) und „Fahrende
  enden am Kettenende“: nicht gebaut.
- `element_rechteck` für einen stehenden Rumpf, der nur in einer Ziffer steckt: liefert kein Rechteck.
- **Fremde Rümpfe gemustert** (Rückfall ohne Farbton, Schiffe Visual): kein Muster, nur Fremd 1.
- **Sign-off `art-director`:** offen (Lean-Lauf); die Heckwellen-Form hat der art-director laut GDD nie geprüft.
- **iPhone-Lauf** (150 Rümpfe, Ruhe der Heckwelle): Story 023.

## Heckwelle in einem Draw-Call (Schiffe AC-62), Nachtrag 2026-12-22

Die Karte bündelt alle Marken der Heckwellen eines Bildes in ein Dreiecks-Array (`KarteWellen`) und zeichnet es mit einem
Aufruf. Optik unverändert:

| Bild | Inhalt |
|---|---|
| `karte-018/sr-heckwelle-vergleich-einzeln-gebuendelt.png` | Route `fall=r18_wellenvergleich`: 12 Marken (vier Rümpfe, einer in Überführung) mit fester Phase (`sicht_ms` 400), links einzeln mit `draw_line`/`draw_circle` (Zeichenweg vor dem Umbau), rechts als ein Dreiecks-Array, je zweifach vergrößert auf Routenfarbe. Pixelvergleich der beiden Felder (192 × 192 px, Godot `Image`): 0 abweichende Pixel bei 312 Markenpixeln. |
| `karte-018/sr-heckwelle-lupe-route-vorher-einzeln.png`, `karte-018/sr-heckwelle-lupe-route-nachher-gebuendelt.png` | `r18_heckwelle_lupe1` aus dem Bau vor und nach dem Umbau: drei Striche Petrol hinter dem Heck, ausblendend. Die Phase folgt der Uhr, daher stehen die Marken nicht an derselben Stelle. |
| `karte-018/sr-heckwelle-lupe-ueberfuehrung-vorher-einzeln.png`, `karte-018/sr-heckwelle-lupe-ueberfuehrung-nachher-gebuendelt.png` | `r18_heckwelle_lupe3`: Punkte 2 dp Knochen-Zwei hinter der Überführung, vor und nach dem Umbau. |

Draw-Calls je Bild (`kl_ac62`, `dauer=10`, `laeufe=1`, Chromium): nach dem Umbau 285 mit, 284 ohne Welle (+1); Gegenlauf mit
dem Bau vor dem Umbau 434 / 284 (+150). Werte in `karte-leistung-2026-12-22-chromium.json`.

## Bahnenband und Abfahrtsreihe, Frage 8b

Stand 2026-12-22, nach Entscheidung 8b Variante A (GDD 0221679e, Code b723bb9a) und 8a (1f975600): `bahnenband` 18,
`bahn_abstand` 4, Stärken 1,5 / 2 / 3 dp, `korridor_start` 31, `korridor_achse` 9. Szene
`?szene=karte_zeichenliste&fall=r21_band8b` (Beleg-Skript `tests/web/karte/karte_bahnen_beleg.gd`), Viewport 390 × 844,
Safe Area 47/34, `leiste_h` 72. Route A Rotterdam–Dakar (eigene Linie, Hin ab Rotterdam), Bedarf 8 (Stundenmarken alle
Viertel); auf A die bestätigten Prognosen +1, +2, −2 und die gewählte +3; in Rotterdam 3 eigene Schiffe „Wartet auf
Abfahrt“ in Hin-Richtung (Küsten, Hochsee, Küsten). Vorher-Bilder (beide auf derselben Seite): Commit 676092d1.

| Bild | Inhalt |
|---|---|
| `karte-018/sr-bahnenband-abfahrtsreihe.png` | Gesamtbild: Bahnenband rechts der Route (links in Laufrichtung Hin), Abfahrtsreihe und Stundenmarken links. |
| `karte-018/sr-bahnenband-abfahrtsreihe-lupe.png` | Lupe dreifach um Rotterdam (`_lupe1`), Beschriftung per Overlay im Browser: 1 Bahnenband, 2 Abfahrtsreihe, 3 Stundenmarke. |

Abstände zur Routenmitte (Konsole `KARTE_BELEG_021 … seite`, positiv = Seite des Korridors
`PlatzwahlHafen.korridor_normale(d, true)`, also jetzt Seite der Stundenmarken):

| Element | Abstand (dp) | entlang der Route ab Kern (dp) |
|---|---|---|
| Route A (Strich 3) | −1,5 bis 1,5 | 0 bis 226 |
| Stundenmarken (Strich 1,5) | 0 bis 7,5 | 57, 113, 170 |
| Bahn +1 / +2 / −2 / gewählte +3 (Mitte, Strich) | −5,5 (1,5) / −9,5 (2) / −13,5 (2) / −17,5 (3); Band außen −19 | 0 bis 226 |
| Abfahrtsreihe, Rumpfmitten (Breite 6 / 8 / 6) | 9; Körper 6–12 / 5–13 / 6–12 | 42, 66, 90 (Körper 35–49, 55–77, 83–97) |

Was man sieht: Bahnenband und Abfahrtsreihe liegen auf verschiedenen Seiten; zwischen Rumpfkante (5 dp) und Innenkante der
ersten Bahn (−4,75 dp) liegen 9,75 dp, die Route dazwischen. Die erste Stundenmarke (57 dp) steht unter dem Hochsee-Rumpf
(55–77 dp): Von der Marke (0 bis 7,5 dp) bleiben 1,5 bis 5 dp neben der Routenkante sichtbar, die äußeren 2,5 dp verdeckt der
Rumpf. Die Marken bei 113 und 170 dp liegen hinter der Reihe und sind frei. Entschieden vom Nutzer (GDD 55a39666): Die Rümpfe
liegen über den Marken und dürfen sie teilweise verdecken; Zeichenfolge geprüft in
`karte_stehende_ruempfe_test.gd` (`test_reihe_liegt_ueber_der_stundenmarke`, 99c21ee8).

Lesbarkeit (eigene Beurteilung): Rümpfe, Bahnen und Marken sind getrennt lesbar. **Der Name „Rotterdam“ berührt den
mittleren Rumpf der Reihe** (in der Lupe läuft das „m“ in den Hochsee-Rumpf): Die Platzwahl des Namens rechnet die Reihe auf
der neuen Seite nicht als belegt. Offen, nicht behoben.

Dichte-Belege neu (Reihe auf der neuen Seite): `sr-dichte-1.png` bis `sr-dichte-3.png`, Lupen dreifach um Dakar
(CSS-Vergrößerung des Bildes im Browser) `karte-018/sr-dichte-1-lupe.png` bis `-3-lupe.png`; Rümpfe und Ziffern wie in der
Tabelle oben (Konsole `KARTE_BELEG_KN`: Stufe 1 stehende 12, 1, 3, 4, 5, 8, 9, 10, 14, 15, 16; Stufe 2: 12, 1, 3, 4, 5, 8, 14;
Stufe 3: 1, 3, 4, 5, Ziffern 2, 5, 10). **Lesbarkeit:** In Stufe 1 und 2 stehen die Ziffer der Kette („5“) und die Ziffer
daneben („4“ der Reihe in Stufe 1, „2“ der fremden Reihe in Stufe 2) so dicht, dass sie wie „45“ bzw. „25“ lesen
(`karte-018/sr-dichte-1-lupe.png`, `-2-lupe.png`). Die Reihe steht 1 dp neben der Kette (wie vorher, nur gespiegelt).

### Nachtrag 2026-12-22: Name auf der Reihe und Ziffern in Dakar behoben, Bilder neu

Ursache des Namens belegt: Die Platzwahl zählte Korridor und Bahnenband nur im Sektor der eigenen Route (`fest`); ein Name
im Nachbarsektor wurde nur gegen den Routenstrahl geprüft. `eigene_hin` aus der Beleg-Szene war richtig (Hin ab Rotterdam).
Rot belegt mit `test_name_fracht_und_marke_schneiden_die_reihe_nie` (24 Treffer, 9 Winkel × beide Richtungen × eine/zwei
Routen). Fix in zwei Schritten: 0c91fe39 (Korridor geometrisch), danach lief „Rotterdam“ auf die Bahnen; 15520ad1 (Name und
Marke halten auch Abstand zum Bahnenband, Test `test_name_und_marke_schneiden_das_bahnenband_nie`, rot gesehen; Korridor und
Band als gedrehte Rechtecke; der Name rückt vor dem Wandern nach außen). Frachtpunkte prüfen nur den Korridor, nicht das
Band: Am Durchgangshafen fänden fünf Punkte sonst nie Platz (`test_durchgangshafen_behaelt_fuenf_frachtpunkte`, mit Band 14
von 16 Fällen rot). Das weicht von GDD Regel 10 („Band immer belegt“) ab und ist gemeldet.

Ziffern: GDD Karte, Schiffe und Reisen und Art Bible haben keine Regel zur Lage der Ziffern zueinander. Eigene Entscheidung
(693c1f31): Zwischen zwei Ziffern eines Hafens bleiben `ziffer_luft` (karte.json, 1) Ziffernbreiten frei; eine Ziffer der
Reihe rückt dafür in 1-dp-Schritten von der Route weg. Test `test_ziffern_am_wendehafen_halten_eine_ziffernbreite_abstand`
(Stufe 1 bis 3, rot gesehen).

Neu aufgenommen (Testbau 15520ad1, Chromium, Cache geleert): `karte-018/sr-bahnenband-abfahrtsreihe.png` und `-lupe.png`
(Overlay jetzt mit 4 Name), `sr-dichte-1.png` bis `-3.png` und die drei Lupen. Abstände der Tabelle oben unverändert.
Lesbarkeit: „Rotterdam“ steht links neben der Reihe, frei von Rumpf und Band. In Dakar stehen „4“ und „5“ jetzt mit Lücke
(mehr als eine Ziffernbreite). Rest: Die Ziffer der Kette („5“) liegt auf der Route; der Name „Lissabon“ kommt einem Rumpf
der Kette von Dakar bis etwa 2 dp nahe (stehende Rümpfe anderer Häfen sind keine Hindernisse der Platzwahl).

### Nachtrag 2026-12-22: Name immer am eigenen Hafen, Bilder neu

**Nachtrag 2026-12-22 (Name am eigenen Hafen, GDD Regel 10 und AC-4 nach Nutzerentscheidung, 68afee40):** Die Mitte der
Namensfläche liegt näher am eigenen Hafenkern als an jedem anderen; andere Lagen scheiden aus. Bleibt keine freie Lage,
wird umgebrochen, gekürzt und zuletzt das Bahnenband berührt.

Neu aufgenommen (Testbau, Chromium, Playwright): `kn-ruhe.png`, `kn-ruhe-grau.png`, `ki-reederei-fremd1-2026-12-22.png` (gleich
`kn-ruhe.png`), `kn-fokus.png`, `bm-karte-ruhe.png`, `bm-karte-fokus.png`, `bm-karte-fokus-wahl.png`, `kn-nah.png`, `kn-stufe1.png`,
`kn-klein.png`, `karte-017/kn-ringe.png`, `sr-dichte-1.png` bis `-3.png` samt Lupen, `kn-bahnen.png`, `kn-bahnen-grau.png`,
`kn-bahnen-lupe.png`, `eg-platzwahl-knoten.png` samt `karte-026/eg-platzwahl-knoten-lupe.png`. Pixelgleich geblieben:
`karte-018/sr-bahnenband-abfahrtsreihe.png`, `eg-platzwahl-bildrand.png`, `fn-platzmangel.png`.

| Bild | Gekürzte Namen |
|---|---|
| `kn-ruhe.png` | 0 von 12; „New York“ steht über dem eigenen Hafen |
| `kn-stufe1.png` | 9 von 25: Rotterdam, Antwerpen, Bilbao, Marseille, Dubai, Colombo, Hongkong, Shanghai, Yokohama (vor der Regel auch 9) |
| `karte-017/kn-ringe.png`, `sr-dichte-1.png` bis `-3.png` | 0 von 12 |
| `kn-klein.png` (320 × 568) | 3 von 12: Rotterdam, Bilbao, Marseille |
| `eg-platzwahl-knoten.png` | „Lissabon“ jetzt gekürzt statt umgebrochen |

Lesbarkeit: In `kn-stufe1.png` stehen „Mar.“ und „Sha.“ dicht untereinander zwischen den Häfen Marseille und Shanghai. In
`sr-dichte-1.png` liegt die Ziffer „5“ der Kette weiter auf der Route.

## Neue Küsten und Direktplatz des Namens, Nachtrag 2026-12-22

Echtes Spiel im Web-Testbau, Chromium headless über Playwright, neues Spiel mit der ersten Linie Hamburg–Rotterdam. Jedes Bild
zeigt Übersicht, Nah und Nah nach dem Ziehen. Die Umrisse sind selbst gezeichnet.

| Bild | Inhalt |
|---|---|
| `karte-018/kueste-402.png` (402 × 874) | Alle zwölf Häfen auf der Küste, Namen direkt daneben. Hamburg und Rotterdam stehen schräg darunter, weil die Rümpfe der Abfahrtsreihe den Platz auf Hafenhöhe brauchen; Sydney steht über dem Hafen. |
| `karte-018/kueste-390.png` (390 × 844) | Wie bei 402. |
| `karte-018/kueste-320.png` (320 × 568) | „Buenos Aires“ bricht um. **Offen:** „Perth“ steht links unten im Meer, etwa 50 dp vom Hafen, und ist schwer zuzuordnen. In Nah liegen „Savannah“, „Schanghai“ und „Singapur“ über oder unter dem Hafen. |

Kontrast der Namen (`#C8C0B0`): auf Meer 7,35:1, auf Land 5,25:1. Wo die 1 dp breite Küstenlinie einen Buchstaben kreuzt, sind
es dort 2,34:1.

**Nachtrag 2026-12-23:** Die `sr-*`-Bilder im Hauptordner und `karte-018/sr-heckwelle-vergleich-einzeln-gebuendelt.png` neu
aufgenommen und angesehen. Die übrigen Lupen in `karte-018/` sind vom 2026-12-22; Rümpfe, Dichte-Stufen
und Heckwelle wie beschrieben. Offen ist nur die Bildabnahme.

## Kurze Strecke und Heckwelle am Starthafen, Nachtrag 2026-12-24

Entscheidungen des Nutzers vom 2026-12-23: Karte AC-46 (Code 9d7f14af) und AC-47 (Code 08ec931f). Testbau zu 59644698, Chromium
headless über Playwright, 390 × 844.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `karte-018/karte-ac46-kurze-strecke.png` | Karte AC-46 | Hamburg–Rotterdam auf der Weltkarte, vier Ausschnitte (Fälle `g_reihe_2_1`, `g_reihe_2_3`, `g_kette_2_2`, `g_beide_2_2`): je ein Rumpf neben der Route am eigenen Hafen; 1 Schiff ohne Zahl, 3 auf Abfahrt mit „3“, 2 auf einen Kai mit „2“, 2 auf Abfahrt und 2 auf einen Kai mit der gemeinsamen Zahl „4“. Im vierten Ausschnitt liegen zusätzlich ein Schiff am Kai, 600 TEU und vier Prognose-Bahnen; die Zahl steht frei. |
| `sr-dichte-1.png` bis `-3.png` | AC-50 | Neu: „Rotterdam“ steht jetzt links neben dem Hafen. Die Rümpfe in Dakar und ihre Lupen sind unverändert. |

- **AC-47:** kein eigenes Bild. Belegt durch `tests/unit/karte/karte_heckwelle_start_test.gd` und
  `tests/integration/host/host_schiff_faehrt_test.gd`. `sr-heckwelle.png` zeigt Rümpfe weit vom Starthafen und bleibt gültig.
- Tests: Karten-Suiten mit Host- und Sheet-Test 329 Fälle, 0 Fehler.
- `karte-018/sr-bahnenband-abfahrtsreihe.png` und `-lupe.png` sind vom 2026-12-22; dort steht nur der Name „Lissabon“ heute anders.
- Offen ist die Bildabnahme.
