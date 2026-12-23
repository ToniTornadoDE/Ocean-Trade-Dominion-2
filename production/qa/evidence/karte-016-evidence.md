# Evidence: karte/016 (Ruhebild, Graustufen, Fokus, KI-Linie, Brennpunkt-Bild)

Stand 2026-12-22, zweiter Lauf mit Land und Küste (Ebene 2). Web-Testbau (Preset „Testbau“, Export aus dem Arbeitsstand
vor Commit dd3f6a76, mit derselben Karte und `Darstellung`; die Beleg-Szene nutzt den Host nicht), Chromium headless über das Playwright-Plugin, Viewport 390 × 844 (CSS-Pixel = dp), eigener
statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r16_<fall>`
(Beleg-Skript `tests/web/karte/karte_ruhebild_beleg.gd`).

**Szene.** Echte `Karte` auf der echten Weltkarte (`KN_M`): 12 Häfen, Lagen, Bögen und Namensseiten aus
`assets/data/darstellung/weltkarte.json`, Land und Küste aus `assets/data/darstellung/kuesten.json`, beides über
`Darstellung` gelesen wie im Host (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1). Fake-Lesesichten: eigene Route A
Hamburg–Rotterdam–Dakar und Route B Rotterdam–New York (Minze), KI-Linien [5, 6] Santos–Buenos Aires und [5, 7]
Santos–Dakar von Besitzer 2 (Fremd 1), je ein fahrender eigener und KI-Rumpf, Engpass des Spielers an Hafen 3
(New York, Engpass(3)), ein gesehener Nachweis auf Route B. Safe Area 47/34, `leiste_h` 72, reduzierte Bewegung an
(Schlussbild). Graustufen per Bildumrechnung (Rec. 709) mit `tests/web/karte/karte_bild_messung.gd`, das auch Mittelpixel
und Breite an den Messpunkten der Konsolenzeile `KARTE_MESSPUNKTE` misst.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-ruhe.png` | AC-28 | Ruhebild mit bestätigter Prognose (Messing-Strichelung) auf Route A. Konsole: `kartenflaeche=[P: (20, 71), S: (350, 667)] freihaltezone_eintraege=0 haefen_im_rand=0 land_eintraege=12 land_abgedeckt=0 kuesten=6 kuesten_protokoll=0`. Kein Eintrag der Ebenen 3 bis 12 unter y 738, kein Hafenkern in den Rändern. Sechs Landmassen in Petrol-Hoch `#184C58` mit Küstenlinie `#648084`, 1 dp. |
| `kn-ruhe-grau.png` | AC-28 | Graustufen: Route (durchgezogen, 3 dp), fremde Linie (dünn, 2 dp, dunkler), Prognose (gestrichelt), Nachweis (hellste Linie mit Kerbe) und Engpass-Marke (Raute mit hellem Rand) sind über Helligkeit, Stärke und Form unterscheidbar. Land und Meer heben sich ab. |
| `kn-fokus.png` | AC-29 | Fokus auf Rotterdam: Rotterdam frei, Abdeckung 70 % nur auf den Netz-Ebenen; Land und Küste unverändert (`land_abgedeckt=0`), weicher Rand 16 dp an den Linien, keine Kreiskante in der Landfläche (die Abdeckung ist keine Maske, sie mischt nur Einträge der Ebenen 3 bis 12). |
| `ki-reederei-fremd1-2026-12-22.png` | KI AC-46 | Gleiches Bild wie `kn-ruhe.png`. Messung: Mittelpixel KI-Linie 20 und 21 `#9c9888`, Strich 2 dp (Zeichenliste); eigene Route `#40d0b0`, 3 dp; KI-Rumpf `#9c9888` (Fremd 1). An KI-Linien kein Zinnober, kein Messing, keine Nachweislinie. |
| `bm-karte-ruhe.png` | Brennpunkte AC-35 | Teil der Lage aus AC-12 mit den kartenwirksamen Befunden Engpass(3) und FB(1, A) (die übrigen Befunde zeichnet die Karte nicht), in Ruhe, ohne Prognose: kein eigenes Brennpunkt-Zeichen; nur Engpass(3) trägt die Engpass-Marke; kein Messing. |
| `bm-karte-fokus.png` | Brennpunkte AC-35 | Fokus FB(1, A): Hafen 1 (Hamburg) und die ganze Route A frei; Petrol 70 % nur auf den Netz-Ebenen; Küste und Land unverändert; ohne Wahl kein Messing. |
| `bm-karte-fokus-wahl.png` | Brennpunkte AC-35 | wie oben nach der Wahl Stufe +2 auf Route A: Messing-Strichelung 6 dp an, 4 dp aus (`bahn_strich`/`bahn_luecke`) auf eigener Bahn neben Route A, 4 dp neben dem Rand der Route (`bahn_abstand`); Kriterium nach GDD 55a39666: 4 dp, erfüllt. |

Messausgabe (`kn-ruhe.png`, Auszug):

```text
MESSUNG ebene=3 quelle=20 mitte=9c9888 soll=9c9888 breite_px=2.00 strich=2.0
MESSUNG ebene=3 quelle=21 mitte=9c9888 soll=9c9888 breite_px=6.00 strich=2.0   (Messpunkt am Rumpf)
MESSUNG ebene=4 quelle=10 mitte=40d0b0 soll=40d0b0 breite_px=5.00 strich=3.0   (Route und Prognose nebeneinander)
MESSUNG ebene=4 quelle=10 mitte=ece4d4 soll=40d0b0 breite_px=3.00 strich=3.0   (Messpunkt auf dem eigenen Rumpf)
MESSUNG ebene=6 quelle=5 mitte=d4a848 soll=d4a848 strich=1.5                   (Prognose-Strichelung, Messing)
MESSUNG ebene=6 quelle=3600 mitte=ece4d4 soll=ece4d4 breite_px=6.00 strich=3.0  (Nachweislinie neben Route B)
MESSUNG ebene=8 quelle=6 mitte=9c9888 soll=9c9888
```

## Offen

- **Zustand nach KI AC-15:** Die KI-Linien stehen in Fake-Lesesichten, nicht aus einem echten KI-Lauf.
- **iPhone-Lauf** (GDD-Referenz): nicht gemessen; Beleg nur Chromium.
- **Sign-off `art-director`** (Lead-Rolle): nicht eingeholt. Die Bilder liegen zur Freigabe bereit.

## Befunde

- Hafennamen auf der Landseite stehen jetzt sichtbar auf der Landfläche (Rotterdam, Hamburg, Dakar). Die Platzwahl bekommt
  die Land-Umrisse noch nicht: `PlatzwahlHafen.Eintrag.land` bleibt leer, der Vorzugssektor des Namens (GDD Formel
  `platz_kosten`, `vorzug_r`) gilt darum für alle Sektoren gleich. Die Umrisse liegen jetzt über
  `KarteWeltdaten.land_umrisse()` vor; das Verdrahten gehört zur Platzwahl (Story 005/017), nicht zu dieser Story.

**Nachtrag 2026-12-22 (Review vor dem Push, Befunde b und c; Story 005):** `kn-ruhe.png`, `kn-ruhe-grau.png`, `kn-fokus.png`,
`bm-karte-ruhe.png`, `bm-karte-fokus.png`, `bm-karte-fokus-wahl.png` und das gleiche Bild `ki-reederei-fremd1-2026-12-22.png`
neu aufgenommen (Testbau 15520ad1). Die Karte reicht jetzt die Land-Umrisse an die Platzwahl: „New York“ (`namen_seite` =
`see`) steht nun unter dem Hafen auf dem Meer statt oben im Land. Lesbarkeit: Der Name steht damit näher am Kern von
Savannah als am eigenen. Folgt aus den Weltdaten, kein Fehler der Platzwahl; als Befund vermerkt. Konsolenwerte (Freihaltezone,
Ränder, Land) unverändert.

**Nachtrag 2026-12-22 (Name am eigenen Hafen, GDD Regel 10):** Bilder dieser Story neu aufgenommen; Liste und Zahl der
gekürzten Namen in `karte-018-evidence.md`.

**Nachtrag 2026-12-23 (neue Küsten, KI-Zustand aus echtem Lauf):** Alle Bilder dieser Story mit den Küsten aus 225609fd neu
aufgenommen (5 Umrisse, 10 Land-Einträge in der Zeichenliste; die Zahlen „kuesten=6“ und „land_eintraege=12“ oben gelten für den alten Stand).
`ki-reederei-fremd1-2026-12-23.png` ersetzt `ki-reederei-fremd1-2026-12-22.png`: echter Kern, KI-Kette aus KI AC-15 bis +18 000 s
(Fall `g_ki`, `tests/web/karte/karte_gegenstuecke_beleg.gd`), KI-Linien 5–6 und 5–7, eine Linie von Besitzer 1. Gemessen im
dreifach aufgelösten Bild: beide KI-Linien `#9c9888`, 2,0 dp breit; eigene Route 3 dp laut Zeichenliste (der Messpunkt lag auf dem Rumpf). KI-Rümpfe in der Fremdfarbe, keine Bahn und
keine Kerbe an KI-Linien. Die Häfen tragen die Namen der echten Welt (Bild neu am 2026-12-23, Testbau zu 524c1c9d). Damit ist der offene Punkt „Zustand
nach KI AC-15“ erledigt. Offen bleiben die Bildabnahme und der iPhone-Lauf (nicht gemessen).
