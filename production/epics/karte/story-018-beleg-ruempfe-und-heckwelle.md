# Story 018: Beleg Rümpfe je Zustand, Dichte-Stufen und Heckwelle

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 9; Ebenen 7 bis 9); übertragen aus `design/gdd/schiffe-und-reisen.md` AC-49 bis AC-52 (Schiffe-Epic, Definition of Done: „which the Presentation epic verifies“)
**Requirement**: `TR-karte-002`; Visual-Kriterien von Schiffe und Reisen ohne eigene TR der Karte
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet Rümpfe nach den Regeln von Schiffe und Reisen (Form je Zustand, Dichte-Tabelle, Heckwelle). Diese Story belegt das Aussehen im Web-Build.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Interpolation nur fahrender Rümpfe, Heckwelle im Bewegungstakt)
**ADR Decision Summary**: Fahrende Rümpfe werden interpoliert, die Heckwelle zeichnet die Karte mit `welle_fps`; im Lauf und bei reduzierter Bewegung gibt es keine Heckwelle.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web; 150 Rümpfe in einem `_draw` (Draw-Calls misst Story 023).

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach §5.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/schiffe-und-reisen.md`, Wortlaut unverändert:*

- [x] **Schiffe AC-49** (Visual) **GIVEN** eine Szene mit je einem eigenen Schiff je Zustand, einem ausscheidenden in Fahrt und einem fremden auf einer Linie, **WHEN** der Screenshot `sr-zustaende.png` entsteht, **THEN** sind Fährt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt und das fremde Schiff gefüllt, Überführung, Unzugeteilt und `ausscheidend` sind Umriss mit Kontur in Knochenweiß. Der Hochseefrachter behält im Umriss seinen Querstrich. Kein Rumpf trägt Hausfarbe, Zinnober, Messing oder Glow.
- [x] **Schiffe AC-50** (Visual) **GIVEN** per Fixture erzwungene Dichte-Stufen, **WHEN** die Screenshots `sr-dichte-1.png` bis `sr-dichte-3.png` entstehen, **THEN** gilt die Tabelle; die Ziffer nennt immer die Gesamtzahl der Gruppe, am Kai steht höchstens ein Rumpf je Route. Bei 150 fahrenden eigenen Rümpfen sind alle 150 gezeichnet.
- [x] **Schiffe AC-51** (Visual) **GIVEN** live eigene Rümpfe in Fährt, in Überführung und `ausscheidend` in Fahrt, dazu stehende und fremde fahrende Rümpfe, **WHEN** der Screenshot `sr-heckwelle.png` entsteht, **THEN** tragen die drei eigenen fahrenden Rümpfe je 3 Marken im Abstand von 8 dp, auf der Route Striche von 2 × 4 dp in Petrol, auf der Überführung Punkte von 2 dp in Knochen-Zwei. Stehende und fremde Rümpfe tragen keine.
- [x] **Schiffe AC-52** (Visual) **GIVEN** dieselbe Szene, **WHEN** bei reduzierter Bewegung (`sr-heckwelle-reduziert.png`) und im Zeitraffer (`sr-heckwelle-zeitraffer.png`) aufgenommen wird, **THEN** ist in beiden Bildern keine Marke zu sehen, die Rümpfe bleiben sichtbar.

---

## Implementation Notes

- Dichte-Tabelle und Formen: `design/gdd/schiffe-und-reisen.md` (Visual/Audio) per Abschnitt lesen.
- Dichte-Stufe kommt aus der Platzwahl (Story 005); für AC-50 per Fixture erzwungen.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 004: Ort und Phase der Rümpfe (Logic)
- Story 023: Schiffe AC-62 (Bildrate mit 150 Rümpfen)

---

## Files

- `production/qa/evidence/sr-zustaende.png`, `sr-dichte-1.png` bis `sr-dichte-3.png`, `sr-heckwelle.png`, `sr-heckwelle-reduziert.png`, `sr-heckwelle-zeitraffer.png` (neu)
- `production/qa/evidence/karte-018-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-018-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-018-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-004-rumpfort-fremde-linien-heckwelle.md`, `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: None

---

## Completion Notes

**Nachtrag 2026-12-22 (Frage 8b, Variante A; GDD 0221679e, Code b723bb9a)**: Die Abfahrtsreihe liegt jetzt auf der Seite der
Stundenmarken, gegenüber dem Bahnenband der eigenen Route. `PlatzwahlHafen.korridor_normale` ist umgedreht; Platzwahl
(`_korridor_frei`, `_stufe`) und Zeichnung (`EbeneStehend.reihe_mitte`) nutzen weiter diese eine Quelle. Das Band einer anderen
eigenen Route am selben Hafen liegt bei der Korridorprüfung jetzt auf seiner wirklichen Seite (vorher immer links der Richtung
ab dem Hafen). Tests zuerst: `karte_platzwahl_test.gd` neu `test_8b_korridor_beruehrt_das_eigene_bahnenband_nie` (10 Winkel,
beide Laufrichtungen; Bahnen über `Karte.versetzt`, Marken über `EbeneHafen.stundenmarken`) und
`test_8b_eigene_bahn_hebt_die_stufe_nicht`; AC-5-Tests und `karte_stehende_ruempfe_test.gd` auf die neue Seite gespiegelt.
Karte-Suiten 276 Tests, Exit 0. Abstände zur Routenmitte (positiv = Bandseite): Bahnen +5,5 / +9,5 / +13,5 / +17,5 dp, Band
außen +19; Reihe Achse −9 dp, Rumpfkörper −6 bis −12 (Küsten) und −5 bis −13 dp (Hochsee), ab 31 dp vom Kern. Belege:
`karte-018-evidence.md`, Abschnitt Frage 8b.
- **Entschieden (Nutzer 2026-12-22, GDD 55a39666, Edge Case Bahnenband):** Reihe und Stundenmarken liegen auf derselben
  Seite. Eine Marke reicht bis −7,5 dp (`eigene_strich`/2 + `stundenmarke_l`); steht sie im Bereich der Reihe (31 bis rund
  101 dp), liegen die stehenden Rümpfe (Ebene 7) darüber und dürfen sie teilweise verdecken. Die Marken werden weiter
  gezeichnet.
- Belege neu (Testbau mit b723bb9a): `karte-018/sr-bahnenband-abfahrtsreihe.png` und `-lupe.png`, `sr-dichte-1.png` bis
  `-3.png` mit Lupen dreifach um Dakar. Gemessen: Marke bei 57 dp unter dem Hochsee-Rumpf, 2,5 dp der 7,5 dp verdeckt.
  Befunde zur Lesbarkeit (offen): Name „Rotterdam“ berührt den mittleren Rumpf der Reihe (Platzwahl rechnet die Reihe auf der
  neuen Seite nicht als belegt); in Dakar lesen die Ziffern von Kette und Reihe in Stufe 1 und 2 wie „45“ bzw. „25“.

**Nachtrag 2026-12-22 (Heckwelle in einem Draw-Call, Schiffe AC-62)**: Die Karte zeichnet alle Marken der Heckwellen eines
Bildes mit einem Aufruf `RenderingServer.canvas_item_add_triangle_array` (neu `KarteWellen`,
`src/anzeige/karte/karte_wellen.gd`; Karte `_wellen_zeichnen`, Lesen `wellen_aufrufe()`, `wellen_marken()`). Die Marken
bleiben einzelne Einträge der Zeichenliste (Abdeckung, Treffer und Zählung je Rumpf unverändert). Bewusste Änderung der
Z-Folge: Alle Wellen liegen jetzt unter allen eigenen fahrenden Rümpfen, nicht nur unter dem eigenen; vorher konnte die
Welle von Schiff B über Rumpf A liegen. Test zuerst: `tests/unit/karte/karte_heckwelle_zeichnen_test.gd` (7; gegen den
alten Zeichenweg rot mit 3·N Aufrufen). Chromium `kl_ac62`: 285 statt 284 Draw-Calls je Bild (+1; vorher 434, +150).
Optik: Pixelvergleich `karte-018/sr-heckwelle-vergleich-einzeln-gebuendelt.png` (gleiche Marken, feste Phase, links
einzeln, rechts gebündelt) 0 abweichende Pixel; Vorher/Nachher `karte-018/sr-heckwelle-lupe-*-vorher-einzeln.png` und
`*-nachher-gebuendelt.png` (Phase läuft mit der Uhr, daher nicht pixelgleich). Karte-Suiten 253 Tests, Exit 0.

**Nachtrag 2026-12-22 (Auftrag B)**: AC-50 im Karten-Anteil erfüllt. Neu `EbeneStehend`
(`src/anzeige/karte/ebene_stehend.gd`): Kai, Kette, Abfahrtsreihe, Reede und Ziffern je Dichte-Stufe aus der Platzwahl;
`EbeneRumpf.Rumpf` trägt `zustand`, `von`, `nach`, `hin_ab`, `EbeneRumpf.element` ist öffentlich;
`PlatzwahlHafen.korridor_normale` (eine Quelle der Korridorseite) und `Eingabe.eigene_hin`; Test-Seam
`KarteSeams.stufe_erzwungen`. Tests `tests/unit/karte/karte_stehende_ruempfe_test.gd` (5). Belege `sr-dichte-1.png` bis
`sr-dichte-3.png` mit Lupen in `karte-018/`. Offen bleiben Sign-off, Muster fremder Rümpfe und Übergänge.

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress, nur Sign-off `art-director` offen). ACs 4/4 im Karten-Anteil: AC-49, AC-50,
AC-51, AC-52 belegt.
- Befund aus Story 016 behoben: Eigene Rümpfe sind Knochenweiß (`knochen_1`), fremde Fremd 1; kein Rumpf trägt Hausfarbe.
  `EbeneRumpf.bauen` nimmt keine Hausfarbe mehr.
- Form je Zustand: eigene in Überführung, Unzugeteilt oder `ausscheidend` als Umriss (Kontur `rumpf_kontur` 1,5 dp
  Knochenweiß, innen Petrol, außen Petrol-Rand `rumpf_rand` 2 dp), sonst gefüllt; fremde immer gefüllt, unzugeteilte fremde
  nicht gezeichnet. Maße und Laderaum-Segmente je Klasse aus `rumpf_klassen` (14 × 6 / 1, 22 × 8 / 2; Trenner als
  Querstrich, im Umriss erhalten). Rumpf als Polygon mit spitzem Bug (`Karte.rumpf_punkte`).
- Heckwelle: `welle_marken` 3 Marken im Abstand `welle_abstand` 8 dp hinter dem Heck, wandern je Periode 8 dp und blenden aus;
  auf der Route Striche 2 × 4 dp Petrol (`FORM_WELLE_STRICH`), auf der Überführung Punkte 2 dp Knochen-Zwei
  (`FORM_WELLE_PUNKT`). Aus bei reduzierter Bewegung und im Lauf. Abstände in Bild-dp (Regel 6).
- `karte.json`: `rumpf_l`, `rumpf_strich`, `heckwelle_l` ersetzt durch `rumpf_klassen`, `rumpf_kontur`, `rumpf_rand`,
  `welle_marken`, `welle_abstand`, `welle_strich_l`, `welle_strich_b`, `welle_punkt_d`.
- Tests: `tests/unit/karte/karte_rumpf_aussehen_test.gd` (9), angepasst `karte_rumpf_ort_test`, `karte_bildrate_test`,
  `karte_lauf_test`, `karte_heckwelle_pruefsumme_test` (drei Marken je Rumpf). Karte-Suiten 191 Tests, Exit 0.
- Belege: `sr-zustaende.png`, `sr-heckwelle.png`, `sr-heckwelle-reduziert.png`, `sr-heckwelle-zeitraffer.png`,
  Lupen in `production/qa/evidence/karte-018/`; Beschreibung in `karte-018-evidence.md`.
- Eigene Entscheidungen: Strich 2 × 4 dp liegt längs der Fahrtrichtung (4 dp lang, 2 dp breit); erste Marke eine halbe
  Teilung hinter dem Heck; unbekannte Klasse erhält das kürzeste Maß.
- Offen: AC-50 (stehende Rümpfe an Kette, Kai, Abfahrtsreihe und Reede samt Ziffern nach Dichte-Stufe zeichnet die Karte
  noch nicht; Platzwahl-Ergebnis aus Story 005 liegt vor), Muster fremder Rümpfe, Sign-off `art-director`.

**Nachtrag 2026-12-22 (Name auf der Reihe, Ziffern in Dakar):** Beide Lupen-Befunde test-first behoben. Name, Frachtpunkte
und Marke halten den Korridor der Reihe geometrisch frei (0c91fe39), Name und Marke auch das Bahnenband (15520ad1);
Frachtpunkte nicht das Band, sonst fänden am Durchgangshafen fünf Punkte nie Platz (Abweichung von GDD Regel 10, gemeldet).
Ziffern eines Hafens halten `ziffer_luft` (1 Ziffernbreite, karte.json) Abstand (693c1f31, eigene Entscheidung, keine Regel in
GDD und Art Bible). Heckwelle folgt der Zeitquelle der Karte (2d78fee8). Bilder neu: `karte-018/sr-bahnenband-abfahrtsreihe*`,
`sr-dichte-1..3` samt Lupen. Folge für die Laufzeit: Story 023. Beleg `production/qa/evidence/karte-018-evidence.md`.

**Nachtrag 2026-12-22 (Name am eigenen Hafen, GDD Regel 10 und AC-4 nach Nutzerentscheidung, 68afee40):** Die Mitte der
Namensfläche liegt näher am eigenen Hafenkern als an jedem anderen; andere Lagen scheiden aus. Bleibt keine freie Lage,
wird umgebrochen, gekürzt und zuletzt das Bahnenband berührt. Rot belegt mit `karte_name_am_hafen_test.gd` (vorher standen in `KN_S1`
13 von 25 Namen näher an einem fremden Hafen); geprüft sind `KN_S1` (alle 25 Häfen), `KN_M` und die Weltkarte in drei
Bildmaßen und mit Safe Area und Leiste. Kein Name berührt eine Engpass-Marke oder die Abfahrtsreihe, mit einer Ausnahme:
Hafen 21 (Hongkong) mit 25 Häfen auf 320 × 568, dort kreuzt der Korridor jede Lage im eigenen Gebiet, und das Gebiet geht
vor. Gekürzt in `kn-stufe1`: 9 von 25, wie vor der Regel. Bilder: `production/qa/evidence/karte-018-evidence.md`.

**Nachtrag 2026-12-22 (nächste Kante des Namens, Befund 7 in `eo-tippen-2026-12-22.md`):** „Savannah“ hielt die Regel nur mit
der Mitte ein (52 dp zum eigenen Hafen, 56 dp zu Dakar); das Schriftende stand 28 dp vor Dakar und 44 dp vor Savannah. Das
lag am Maß der Regel, nicht an Bildgröße, Zoom oder Pixelfaktor, und trat in allen geprüften Netzen auf. Regel 10 und AC-4 verlangen
jetzt Mitte und nächste Kante; gibt es dafür keine Lage, gilt nur die Mitte.
- Test zuerst (`karte_name_am_hafen_test.gd`, vorher 20 von 32 Bildern rot): Weltkarte mit vier Netzen, 390 × 844 und
  375 × 568, mit und ohne Leisten, Welt und Nah, alle 12 Häfen. Kein Name wird dadurch zusätzlich gekürzt; „Sydney“,
  „Durban“ und „Savannah“ (375 × 568, Nah) brechen in einigen Bildern um.
- Grenze: Im Stresstest mit 25 Häfen auf 375 × 568 mit Leisten liegen vier gekürzte Namen (15, 17, 21, 22) auch mit der Mitte
  näher an einem Nachbarn, wie vor dieser Änderung. Die Weltkarte hat 12 Häfen.
- Sollwerte der Platzwahl neu geschrieben: 22 von 183 Zeilen geändert.

**Nachtrag 2026-12-22 (neue Küsten, Name direkt am Hafen, Freigabe des Nutzers nach Vergleichsbild):** Fünf neue Umrisse
(Eurasien ist eine Landmasse), 56 Bögen neu geführt; Hafenlagen, Distanzen und Toleranzen unverändert. Der Name steht auf dem
Direktplatz neben dem Hafen (GDD Karte Regel 10 und `platz_kosten`, Art Bible „Beschriftung und Freiraum“). Zwei Fehler behoben:
Die Landfläche blieb bei manchen Maßstäben ungefüllt (die Zerlegung läuft jetzt einmal im Referenzraum), und in der Nahsicht
zog der Bildschirmrand Namen ferner Häfen ins Bild (jetzt gilt der Weltrand). AC-4 ohne Engpass: Name in Sektor 6 statt 2.
Offen: „Perth“ auf 320 × 568. Bilder: `production/qa/evidence/karte-018-evidence.md`.

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): Bilder im Hauptordner neu aufgenommen, keine Abweichung; die Lupen in `karte-018/` sind vom 2026-12-22. Status „In Review“.

**Nachtrag 2026-12-24** (Entscheidungen des Nutzers vom 2026-12-23): Auf kurzen Strecken ein Rumpf mit gemeinsamer Zahl für beide
wartenden Gruppen (Karte Regel 10, AC-46; 9d7f14af). Heckwelle erst neben dem Hafenpunkt des Starthafens (Karte Regel 9, AC-47;
08ec931f). Tests vorher rot, danach grün. Belege: `karte-018-evidence.md`, letzter Abschnitt. Status bleibt „In Review“, offen ist
die Bildabnahme.
