# Story 023: Leistung am Gerät: Bildrate, Treffer im selben Bild, Platzwahl-Schritte, 150 Rümpfe

> **Epic**: Karte und Netzdarstellung
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 11, 16; „Leistung und Gerät“; KN OQ-1; AC-33, AC-34); übertragen aus `design/gdd/schiffe-und-reisen.md` AC-62 (Schiffe-Epic, TR-schiffe-008 an das Presentation-Epic)
**Requirement**: `TR-karte-003`, `TR-karte-006`, `TR-karte-007`; übernommen `TR-schiffe-008` (Render-Budget, vom Schiffe-Epic ausgelagert)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Messungen im Web-Build auf dem iPhone 18 Pro im Safari-Tab: Bildrate im Leerlauf und beim Ziehen, Treffer-Meldung im selben Bild wie das Ende des Tipps, Platzwahl-Schritte mit eingespeistem Messgerät, und Schiffe AC-62 mit erzwungenem Zeichnen über `KarteSeams.zeichnen_erzwingen` im Messbau. Dazu der Messwert eines Platzwahl-Laufs (KN OQ-1, Prüfpunkt A).

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand, Seam `zeichnen_erzwingen`; §6 Platzwahl); ADR-0008: Test- und Messinfrastruktur (§7 Messbau, Sonden); ADR-0003 (Scheibenbudget)
**ADR Decision Summary**: AC-62 misst die Zeichen-Fähigkeit bei erzwungenem Zeichnen über `KarteSeams.zeichnen_erzwingen` nur im Messbau, kein simuliertes Ziehen. Messwerte als JSON in `production/qa/evidence/`.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-07 (ADR-0008); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Verification Required aus ADR-0007: Dauer der Platzwahl am Referenzgerät, echter `render_us`, Bilder über 16,6 ms beim Bestätigen einer neuen Linie.

**Control Manifest Rules (this layer)**:
- Required: `zeichnen_erzwingen` nur im Messbau; Platzwahl höchstens `platzwahl_bild_us` je Bild.
- Forbidden: Für AC-62 kein simuliertes Ziehen.
- Guardrail: Schiffe AC-62 mindestens 3 564 Bilder in 60 s mit 150 eigenen fahrenden Rümpfen mit Heckwelle; Antwort auf Tippen ≤ 100 ms.

---

## Acceptance Criteria

- [ ] **AC-33** **GIVEN** `KN_S1` mit fahrenden eigenen Rümpfen, **WHEN** 60 s Leerlauf gemessen werden, **THEN** liegt die Bildrate bei 10 ± 1; ohne fahrende eigene Rümpfe bei höchstens 1; beim Ziehen in der Nahsicht bei mindestens 55 FPS.
- [x] **AC-34** **GIVEN** `KN_S1`, **WHEN** 20 Mal getippt wird, **THEN** liegt die Treffer-Meldung an `FAKE_17` jedes Mal im selben Bild wie das Ende des Tipps; jeder Platzwahl-Schritt endet nach dem Hafen, mit dem `platzwahl_bild_us` erreicht ist, gemessen mit einem eingespeisten Messgerät statt der Wanduhr. Die Summe eines Laufs von höchstens 16 ms ist ein Messwert am Referenzgerät beim Bau der Karte (vorläufig, Open Questions OQ-1) und kein Teil dieses Tests.
- [ ] **Schiffe AC-62** (Visual, Messung am Gerät; Schwellen Vorschlag) **GIVEN** das iPhone 18 Pro, Safari, 150 eigene fahrende Rümpfe, **WHEN** dieselbe Szene je 5-mal nach einem Warmlauf 60 s lang mit und ohne Heckwelle läuft, einmal im Ruhezustand und einmal mit laufender Prognose bei vollem `scheiben_budget_us`, **THEN** gilt je Bedingung mit Heckwelle: mindestens 3564 Bilder in 60 s, höchstens 36 Intervalle bei 33 ms oder mehr, höchstens 36 Bilder weniger als ohne Heckwelle, und die Draw-Calls je Bild steigen um höchstens 1. JSON je Lauf in `production/qa/evidence/`.

---

## Implementation Notes

- AC-34 erster und zweiter Teil laufen headless als Integrationstest (Bildzähler, eingespeistes Messgerät); AC-33 und Schiffe AC-62 sind Gerätemessungen nach der Messliste (ADR-0008 §7).
- Messwert eines Platzwahl-Laufs am Gerät in die Evidence-Datei (KN OQ-1); über 150 ms Darstellungsverzug entscheidet der Nutzer über eine einfachere Platzwahl (Tuning Knobs).
- Gerätelauf führt der Nutzer aus; bis dahin Chromium-Werte als Teilbeleg kennzeichnen.

---

## Out of Scope

- Story 024: Browser-Sperren und Akku

---

## Files

- `tests/integration/karte/karte_treffer_bild_test.gd` (neu, AC-34)
- `production/qa/evidence/karte-leistung-[datum].json`, `schiffe-ac62-[datum].json` (neu)
- `production/qa/evidence/karte-023-evidence.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_treffer_bild_test.gd` grün; Messwerte als JSON und Protokoll in `production/qa/evidence/karte-023-evidence.md`.

**Status**: [~] Teilweise (`production/qa/evidence/karte-023-evidence.md`; AC-34 grün, Gerätelauf offen)

---

## Dependencies

- Depends on: `production/epics/karte/story-006-platzwahl-in-schritten.md`, `production/epics/karte/story-009-bildrate-und-render-on-demand.md`, `production/epics/karte/story-008-treffer.md`, `production/epics/karte/story-018-beleg-ruempfe-und-heckwelle.md`
- Unlocks: None

---

## Completion Notes

**Nachtrag 2026-12-22 (Nutzerentscheid 8c, `platzwahl_bild_us` 8000)**: Stellschraube auf 8000 gesetzt (Test zuerst:
`karte_platzwahl_lauf_test.gd` erwartet 8000, rot gesehen, dann grün). Vorgaben-Datei und Lader haben keine eigene Grenze
(nur > 0); ADR-0007 und der Rückfall 4000 bleiben. `kl_platzwahl` zählt die Bilder je Lauf bei 4000 und 8000. Chromium
nicht gemessen (geteiltes Browserprofil belegt); Ersatz nativ headless, verrauscht: Median 18,5 Bilder bei 4000, 15,5 bei
8000; Schätzung Chromium rund 9 bzw. 5 Bilder. Details in `karte-023-evidence.md`.

**Nachtrag 2026-12-22 (Fix host/027 AC-3)**: Die Messszene rief `MessbauSteuerung.zeichnen_erzwingen` für den Fall `ac62`;
der Scan von host/027 AC-3 erlaubt den Seam-Namen nur in `messbau_steuerung.gd` und `karte_seams.gd` (ADR-0003 §1) und
wurde rot. Die Szene bietet `ac62` nicht mehr an (Fälle `platzwahl`, `ac33`); der AC-62-Wert unten stammt aus dem Bau von
cfb22f6e und ist mit der heutigen Szene nicht wiederholbar. Ob eine Messszene das Zeichnen über die Steuerung erzwingen
darf (Erweiterung der Scan-Ausnahme), entscheidet die Host-Session bzw. ADR-0003.

**Nachtrag 2026-12-22 (Messbau, Weg c)**: Neue Messszene `src/host/messbau/messbau_karte_szene.gd` (+ `.tscn`), gewählt
von `MessbauStart` über `?szene=karte`: echter Host-Start, Karte aus Produktionsdaten, AC-62 über `MessbauSteuerung`;
nichts aus `tests/`. Neu `Karte.platzwahl_eingaben()` (nur Lesen, für OQ-1). Messbau-Werte **getrennt** in
`karte-leistung-messbau-2026-12-22-chromium.json` (nicht vergleichbar mit den Testbau-Vorwerten): Platzwahl Startwelt
(12 Häfen) Median 11,5 ms; Ruhe 0 FPS und AC-62 ohne Heckwelle, weil die Startwelt keine fahrenden Rümpfe hat; Ziehen
ungültig (Installations-Blatt über der Karte). AC-62 mit 150 Rümpfen ist im Messbau mit Produktionsdaten nicht
herstellbar. Ein eigener Seam zum Erzeugen von Schiffen schiede nach ADR-0003 §1 aus (der Schalter `messbau` gibt nur die
Sonden und `zeichnen_erzwingen` frei, „keinen anderen Seam“); offen ist, ob eine Messszene den echten Kern über seinen
öffentlichen Kommandoweg treiben darf (Schiffe kaufen, Zeit vorlaufen). Nicht gebaut; Frage an den Koordinator. Testbau-Szene `kl_*` bleibt
Chromium-Vorwert.

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress, Gerätelauf am iPhone 18 Pro offen). ACs 1/3: AC-34 headless erfüllt; AC-33 und
Schiffe AC-62 nur als Chromium-Vorwert.
- AC-34: `tests/integration/karte/karte_treffer_bild_test.gd` (2 Tests): 20 Tipps über den Szenenbaum, Meldung im Bild des
  Loslassens; Platzwahl-Schritte mit eingespeistem Messgerät enden nach dem Hafen, der das Budget erreicht.
- Messwerkzeug: `KarteLeistungMessung` (`tests/web/karte/karte_leistung_messung.gd`, Unit-Tests 4) und Messszene
  `tests/web/karte/karte_leistung_beleg.gd` (`fall=kl_platzwahl|kl_ac33|kl_ac62`, `dauer`, `laeufe`, `welle`), Upload an
  `/protokoll`. Abweichung: läuft im Testbau mit selbst gesetztem `KarteSeams.messbau`, weil das Preset `Messbau` `tests/`
  ausschließt.
- Vorwerte Chromium (`karte-leistung-2026-12-22-chromium.json`): Platzwahl-Lauf `KN_S1` Median 48,3 ms (vorher 202,7 ms;
  Platzwahl beschleunigt), Ruhe 9,99 / 0,0 FPS, Ziehen 12,7 FPS (Software-Rendering).
- Befund (erledigt 2026-12-22): Die Heckwelle kostete je Rumpf einen Draw-Call (+150 bei 150 Rümpfen, erlaubt +1). Seit
  dem Umbau auf ein gemeinsames Dreiecks-Array (`KarteWellen`, Story 018) misst `kl_ac62` in Chromium 285 statt 284
  Draw-Calls je Bild (+1). Bildzahlen und Verlust bleiben Gerätemessung.
- Anleitung für den Gerätelauf in `karte-023-evidence.md`.


**Nachtrag 2026-12-22 (8c, Chromium nachgeholt):** `kl_platzwahl` im Testbau (Stand 6086cbf3): Bilder je Lauf bei
`platzwahl_bild_us` 4000 Median 22, bei 8000 Median 19; Lauf-Median 135,7 ms statt Vorwert 48,3 ms. Ursache: Korridor und
Bahnenband zählen seit den Fixes zu Story 018 geometrisch, mehr Kandidaten erreichen den geometrischen Rückfall; Flächen je
Eingabe sind zwischengespeichert (6086cbf3). Vorwert, kein Gerätewert. Folgearbeit: Lauf beschleunigen. Beleg
`production/qa/evidence/karte-023-evidence.md`, `karte-leistung-2026-12-22-chromium.json`.

**Platzwahl beschleunigt (2026-12-22):** `kl_platzwahl` in Chromium: Lauf-Median 39,6 und 32,8 ms (zwei Aufrufe, Rechner
stark belastet) statt 135,7 ms; Bilder je Lauf bei 8000 Median 8,5 und 7 statt 19, bei 4000 Median 11 und 11,5 statt 22.
Nativ, abwechselnd gemessen: bester Lauf rund 25 statt 65 ms. Teuer waren die Korridor-, Band- und Strahlprüfungen je
Kandidat, nicht Land-Umrisse oder fremde Strecken. Jetzt scheiden belegte Sektoren vor der Geometrie aus, Hindernisse und
Routenstücke sind je Hafen nach Abstand vorausgewählt, Hüllen laufen vor den genauen Tests, und die Zählung bricht ab,
sobald ein Kandidat nicht mehr gewinnen kann. Das Ergebnis ist unverändert: `karte_platzwahl_soll_test` vergleicht 147
Häfen (`KN_S1`, `KN_M`, Weltkarte mit Land; je drei Bildmaße) mit Sollwerten des alten Codes; ein einmaliger Vergleich
über 18 760 Häfen (überwiegend Zufallslagen) ergab keine Abweichung. Vorwert, kein Gerätewert.

**Nachtrag 2026-12-22 (Namensregel, Tempo):** Im direkten Vergleich in Chromium (je 5 Aufrufe `kl_platzwahl` abwechselnd,
Stand dc756650 gegen den Stand mit Namensregel) ist der neue Stand in jedem Paar gleich schnell oder schneller: Median
134/127, 144/115, 81/80, 83/63 und 157/91 ms. Die absoluten Werte liegen über den 33 bis 40 ms der Messung davor, auch beim
unveränderten Stand dc756650: Der Rechner war durch andere Läufe stark belastet (Load 10 bis 13 bei 4 Kernen). Das Ziel von
48 ms ist für den Stand mit Namensregel deshalb nicht belegt; eine Messung auf ruhigem Rechner steht aus. Vorwert, kein
Gerätewert.
