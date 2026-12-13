# Sprint 11 — 2027-05-03 to 2027-05-16

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 10, aus den Completion Notes und Reviews von `simulationskern/story-051` und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 11 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 10. Vorlage ist `production/sprints/sprint-010.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-13 nach Commit `b24e551a`. Vor den Änderungen dieser Planung: 298 Stories, 19 Epic-Kanten, 0 Zyklen, 22 freie Stories (15 Ready). Nach dem Anlegen von `simulationskern/story-052` und der Verengung von `schiffe/story-035` (siehe „Kanten“): 299 Stories, **18 Epic-Kanten, 0 Zyklen**, 23 freie Stories (16 Ready). Neu frei ist `simulationskern/story-052`. `schiffe/story-035` hängt nur noch an `liniennetz/story-021` und wird mit S11-03 frei.
> **Abhängigkeiten innerhalb des Sprints:** `schiffe/story-035` (nach `liniennetz/021`), `liniennetz/story-007` (nach `liniennetz/006`), `spielstand/story-031` (nach `spielstand/030`). Jede steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** (1) Lücken-Story `simulationskern/story-052`; `050` ist nicht frei (siehe unten); (2) `spielstand/story-030` (Übernahme des Kern-Ladens); (3) Fachsystem-Epics: `schiffe/035` mit AC-B1 samt Vorstufe `liniennetz/021`, die Liniennetz-Kette `006` bis `009`, `wirtschaft/004`; (4) `spielstand/story-031` als Nachprüfung; (5) Geräteblock S10-G aus Sprint 10.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 11 verdrahtet Besuch, Fenster und Zwischenstände im echten `Kern` (Lücken-Story `simulationskern/story-052`): Die Rechensperre bei offener Journal-Frist sitzt danach im Kern-Weg, und der Nachweis bekommt die echte `Wirkung` jedes Kommandos. Danach übernimmt der Spielstand das Kern-Laden (`spielstand/story-030`) und prüft die neue Welt nach (`031`). In den Fachsystemen folgen die Prüfketten des Liniennetzes mit der ersten Wirkung (`linie_anlegen`), `schiffe_bedarf` mit der echten Umlaufquelle aus Schiffe und die Formel Betriebskosten. Der Geräteblock S10-G kommt unverändert mit.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 10 in `production/hours.md` buchen und gegen die Schwelle 0,4 h je Story halten. | Weiter offen seit Sprint 2. | Nutzer |
| V2 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Ohne Termin bleiben `spielstand/story-028`, `029` und `weltdaten/story-011` den fünften Sprint In Progress; `simulationskern/story-043` bleibt offen. | Nutzer |
| V3 | Entscheidung zu `spielstand/story-031`: Bekommt die Story ein Nachprüf-AC „Laden gescheitert erlaubt Gründung“? | Die Story hat heute nur AC-14 und AC-15 (Gründungsblatt, Streifen). Die Nachprüfung steht nur in diesem Plan (S11-09). Die Schreibfreigabe dieser Planung deckte kein neues AC. | Nutzer |
| V4 | Abschnitt Files von `spielstand/story-030` um `src/kern/lade_stand.gd` und `src/kern/lade_ergebnis.gd` ergänzen; klären, was „Zufall“ im `LadeStand` füllt. | Der Auftrag nennt Warteschlange, Besitz, Zufall und E im `LadeStand`; laut Completion Notes von 051 hält der Kern keinen eigenen Zufallszustand (nur `ZufallZustand` im Fork). | technical-director |
| V5 | ADR-0005 §8: Richtung „Liniennetz liest `umlauf_s` bei Schiffe“ (Port `UmlaufQuelle`) ergänzen oder im Scan-Test ausdrücklich zulassen. | `liniennetz/021` und `schiffe/035` nennen die Lücke selbst. `docs/` war für diese Planung gesperrt. | technical-director |

V1 blockiert den Sprintstart nicht. V2 blockiert nur S10-G, V3 nur den Abschluss von S11-09, V4 muss vor S11-02 stehen, V5 vor S11-03.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je Story, weil V1 offen ist. Sprint 10 hat alle zwölf neuen Stories samt beiden Nachrückern und beide Abschlüsse geliefert; offen blieb nur der Geräteblock.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: 5 × 1 h = **5,0 h**
- Should Have: 5 × 1 h = **5,0 h**
- Geräteblock S10-G: 1 h Aufbau `simulationskern/story-043` + 0,5 h für die vier Nachweisläufe = **1,5 h** (die Handzeit am iPhone zählt beim Nutzer, nicht hier)
- Summe: **11,5 h**, 1,3 h unter der verfügbaren Kapazität (Reserve für 052, „S, oberer Rand“)
- Nice to Have: 2 × 1 h = 2,0 h, **über der Kapazität**, nur als Nachrücker
- Neue Stories: 12 (davon 2 Nachrücker), dazu der Geräteblock aus dem Übertrag

## Tasks

Bearbeitungsreihenfolge und Merge-Gruppen (siehe Datei-Hotspots):

- `src/kern/` mit `kern.gd`: S11-01, danach S11-02, danach S11-09.
- Umlaufquelle: S11-03, danach S11-04.
- Liniennetz: S11-05, danach S11-06; S11-07 und S11-08 unabhängig davon, getrennt mergen.
- Unabhängig: S11-10; Nachrücker S11-11, S11-12; S10-G jederzeit, sobald V2 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S11-01 | **Kritischer Pfad (Kern-Zusammenführung, Lücken-Story).** Besuch, Fenster, Zwischenstände in `kern.gd` — `production/epics/simulationskern/story-052-kern-zusammenfuehrung-besuch-fenster-zwischenstaende.md` | godot-gdscript-specialist | 1 h | simulationskern 037, 038, 051 (Complete) | Wie in der Story-Datei: AC-1 bis AC-6 gegen den echten `Kern` (gleiche Frist-Instanz, `klein_schreiben` beim Öffnen, Rechensperre bei offener und hängender Frist, echte `Wirkung` an `NachweisPort.kommando_angenommen`, Hauptverlauf unverändert). Test: `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd` |
| S11-02 | Übernahme des Kern-Ladens — `production/epics/spielstand/story-030-kern-laden-uebernahme.md` | godot-gdscript-specialist | 1 h | spielstand 009, 014, 015, 022, simulationskern 008, 010, 014, 029, 030, 049, weltdaten 010 (Complete); nach S11-01 mergen (`src/kern/`); V4 | Wie in der Story-Datei; dazu `LadeStand` füllt Warteschlange, Besitz, Zufall und E, und `LadeErgebnis.eintraege_fehlen` ist gesetzt. Test: `tests/integration/spielstand/spielstand_kern_laden_test.gd` |
| S11-03 | `schiffe_bedarf` und `bedarf_vorschau` — `production/epics/liniennetz/story-021-schiffe-bedarf-und-vorschau.md` | godot-gdscript-specialist | 1 h | alle Complete; V5 | Wie in der Story-Datei; legt den Port `UmlaufQuelle` an |
| S11-04 | Umlaufquelle aus Schiffe — `production/epics/schiffe/story-035-umlauf-quelle-fuer-liniennetz.md` | godot-gdscript-specialist | 1 h | S11-03 (im Sprint); schiffe 002, 003, weltdaten 006, 007 (Complete; Kante verengt) | Wie in der Story-Datei, insbesondere **AC-B1** (670 sm, `takt_s` 21600: `umlauf_s` 204840/Bedarf 10 bzw. 140000/Bedarf 7), Liniennetz AC-4, AC-32 Teil `reise_s`, Tabelle „Folgen für die Planung“, Fehlerfall |
| S11-05 | Prüfkette `linie_anlegen` — `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md` | godot-gdscript-specialist | 1 h | liniennetz 001, 002, 005 (Complete) | Wie in der Story-Datei |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S11-06 | Wirkung `linie_anlegen` und Vergabe der `quelle` — `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md` | godot-gdscript-specialist | 1 h | S11-05 (im Sprint); simulationskern 015, 018 (Complete) | Wie in der Story-Datei |
| S11-07 | Prüfkette `takt_setzen` — `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md` | godot-gdscript-specialist | 1 h | liniennetz 002, 005 (Complete) | Wie in der Story-Datei |
| S11-08 | Prüfkette `linie_aufloesen` — `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md` | godot-gdscript-specialist | 1 h | liniennetz 005 (Complete) | Wie in der Story-Datei |
| S11-09 | Neue Welt mit dem Kern — `production/epics/spielstand/story-031-kern-neue-welt.md` | godot-gdscript-specialist | 1 h | S11-02 (im Sprint); spielstand 021, simulationskern 042 (Complete); V3 | Wie in der Story-Datei: AC-14, AC-15 über den Stub von Gründungsblatt und Streifen. **Nachprüfung:** „Laden gescheitert“ erlaubt die Gründung (umgesetzt in 051 AC-5, Test `test_laden_gescheitert_gruendet_die_neue_welt` in `tests/integration/spielstand/spielstand_gruendung_test.gd`); gegen den echten Kern aus S11-02 wiederholen, `GESPERRT` sperrt weiter |
| S11-10 | Formel Betriebskosten der Periode — `production/epics/wirtschaft/story-004-formel-betriebskosten.md` | godot-gdscript-specialist | 1 h | alle Complete | Wie in der Story-Datei |

### Geräteblock (eine Aufgabe, Übertrag aus Sprint 10, unverändert)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run aufbauen und laufen lassen — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md` (Brücke im Browser und als Home-Screen-App); (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h | simulationskern 012, 023 (Complete); V2 | Golden-Run headless, Chromium und Safari am iPhone mit gleichem Ergebnis; je Nachweis Beleg in der Story-Datei und Screenshot in `production/qa/evidence/`. Chromium-Läufe über das Playwright-Plugin. Danach `/story-done` für 043, `spielstand/028`, `029`, `weltdaten/011` |

### Nice to Have (Nachrücker, über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S11-11 | Modulgerüst Fracht — `production/epics/fracht/story-002-modulgeruest-und-api.md` | godot-gdscript-specialist | 1 h | alle Complete | Wie in der Story-Datei; Fehler nur über `Kern.fehler_melden` (siehe Konflikte) |
| S11-12 | `kauf_pruefen` und `kauf_buchen` — `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md` | godot-gdscript-specialist | 1 h | alle Complete | Wie in der Story-Datei |

### Bewusst nicht eingeplant

- **`simulationskern/story-050`** (Fork, Strom, Sonde): hängt weiter an `simulationskern/story-024`, die wegen Lücke L4 (Logbuch-Zusammenfassungen) In Progress bleibt. Die Kante ist fachlich echt und wird nicht verengt.
- `liniennetz/story-011`, `simulationskern/story-031`, `035`, `039`, `041`, `wirtschaft/story-005`: frei, aber außerhalb der Vorrangstufen oder über der Kapazität. `wirtschaft/005` teilt `wirtschaft_formeln.gd` mit S11-10 und läuft nur danach.

## Kanten

Am 2026-12-13 geändert, mit Vermerk im Abschnitt Dependencies der Story-Datei (Muster: Commits c5a6a5ba, 135ac283):

| Story | Vorher | Nachher | Beleg in der Story-Datei |
|-------|--------|---------|--------------------------|
| `schiffe/story-035` | `schiffe/002`, `003`, `liniennetz/021`, Epic `weltdaten` | `schiffe/002`, `003`, `liniennetz/021`, `weltdaten/story-006`, `007` | Implementation Notes: „Distanzen und Klassenwerte aus der Weltdaten-Lesesicht“; `geschwindigkeit` in 006, `klassen()` und `distanz_paare` in 007. Alle ACs rechnen mit eigenen Testdistanzen, der Datenbestand `weltdaten/026` (Blocked) ist nicht nötig. Beantwortet für 035 die offene Frage „Code oder Datenbestand“ aus Sprint 10 |
| `simulationskern/story-052` (neu) | — | `simulationskern/037`, `038`, `051` | Lücken-Story; bewusst **keine** Kante auf 050 (Vermerk in der Story): 050 ist nicht frei und würde 052 ohne fachlichen Grund sperren |

Nicht verengt:
- `spielstand/story-031` → „Epic identitaet/Einstieg: Gründungsblatt (noch keine Story)“: Das Prüfskript führt den Bezug als unaufgelöst und zählt ihn nicht als Kante; die Story wird mit S11-02 frei. Die Implementation Notes treiben Gründungsblatt und Streifen über einen Stub.
- `simulationskern/story-050` → `024`: echte Kante (L4).
- Übrige Vorschläge aus Sprint 10 (`schiffe/008`, `010`, `012`, `fracht/014`) blockieren keine Story dieses Sprints und bleiben für eine spätere Runde.

## Konflikte

### `spielstand/story-031`: Nachprüfung ohne AC

Der Auftrag verlangt zu klären, dass „Laden gescheitert“ eine Gründung erlaubt. Umgesetzt ist das in `simulationskern/story-051` AC-5 (Koordinator-Entscheidung 2026-12-13 nach `design/gdd/spielstand.md`). In `spielstand/story-031` steht dazu kein AC; die Nachprüfung lebt nur in S11-09. Ein eigenes AC braucht die Freigabe des Nutzers (V3). Außerdem fehlt im Abschnitt Files ein Quellpfad; nur die Testdatei ist genannt.

### `spielstand/story-030`: Files und „Zufall“

Der Abschnitt Files nennt nur `src/spielstand/spielstand.gd` und `lade_pipeline.gd`. `LadeStand` und `LadeErgebnis` liegen aber in `src/kern/lade_stand.gd` und `src/kern/lade_ergebnis.gd`; die Story greift damit in Kern-Dateien. „Zufall“ im `LadeStand` hat im Kern kein Ziel, solange der Kern keinen eigenen Zufallszustand hält (Completion Notes 051). Klärung durch technical-director (V4) vor S11-02.

### `simulationskern/story-052` gegen den Vorschlag „nach 050“

Die Completion Notes von 051 schlugen die Story „nach 050“ vor. Die Planung legt sie vor 050, weil 050 an L4 hängt. Folge: 050 baut später auf der Verdrahtung aus 052 auf und berührt dieselben Dateien (`kern.gd`, `ereignis_lauf.gd`); die Reihenfolge 052 vor 050 ist damit festgelegt. Die Sperre steht heute nur in `ZwischenstandAblauf.rechnen_bis`; AC-4 von 052 legt fest: Der Kern-Weg prüft die Frist, `rechnen_bis` behält seine Prüfung auf derselben Instanz, und der Test ruft beide Wege bei hängender Frist.

### Port `UmlaufQuelle` gegen ADR-0005 §8

`liniennetz/021` und `schiffe/035` verletzen die Aufrufmatrix formal, bis ADR-0005 ergänzt ist (V5). Beide Stories ändern dafür denselben Scan-Test; deshalb S11-03 vor S11-04.

### `fracht/story-002` und der Fehlerzähler

Der Titel nennt einen „Fehlerzähler“; seit `fracht/story-030` und ADR-0005 §8, §13 meldet Fracht nur über `Kern.fehler_melden` (V3 aus Sprint 10). Die Control-Manifest-Regel der Story sagt bereits „Fehler über `Kern.fehler_melden`, F nie in E“. Vor S11-11 prüfen, ob AC oder Titel noch einen eigenen Zähler verlangen.

### Offen aus Sprint 10 (Stand nicht geprüft)

- V4 aus Sprint 10: Control Manifest und ADR-0001/ADR-0003 an „Gründung aus Sichern hängt“ (051 AC-6) anpassen; GDD Simulationskern nachziehen.
- ADR-0002 Nachtrag `journal_ersetzen`: Freigabe beim Nutzer. Der Brückenlauf in S10-G belegt das Verhalten, ersetzt die Freigabe nicht.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S11-01 (Verdrahtung, Sperre beim Vorrücken); S11-02 möglich (Laden-Übernahme) | **hart** | S11-01 → S11-02 → S11-09, nie parallel |
| `src/kern/ereignis_lauf.gd` | S11-01 (`_kommando_ausfuehren` gibt `Wirkung` zurück) | weich | nur S11-01; 050 später |
| `src/kern/zwischenstand_ablauf.gd`, `fenster.gd`, `besuch.gd`, `journal_frist.gd` | S11-01 | weich | nur S11-01 |
| `src/kern/lade_stand.gd`, `lade_ergebnis.gd`, ggf. `laden.gd` | S11-02 | weich | nach S11-01 |
| `src/spielstand/spielstand.gd`, `lade_pipeline.gd` | S11-02, S11-09 (Test gegen den echten Kern) | Abhängigkeit | S11-02 vor S11-09 |
| `src/systeme/liniennetz/api/umlauf_quelle.gd`, Scan-Test ADR-0005 §8 | S11-03 (anlegen), S11-04 (umsetzen, zulassen) | **hart** | S11-03 → S11-04 |
| `src/systeme/liniennetz/liniennetz.gd` | S11-06 (Anbindung) | weich | nach S11-05 |
| `src/systeme/liniennetz/pruefung/` | S11-05, S11-07, S11-08 (je eigene Datei) | weich | getrennt mergen |
| `src/systeme/wirtschaft/` | S11-10 (`wirtschaft_formeln.gd`), S11-12 (`wirtschaft.gd`) | weich | keine Überschneidung |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-043` | Geräteblock S10-G nicht gelaufen (V2) | in S10-G |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |
| Brückenlauf `journal_ersetzen` | Teil von S10-G | in S10-G |
| `simulationskern/story-024` | Lücke L4 offen | 0 h, nur geführt |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| 052 ist „S, oberer Rand“ mit fünf Verdrahtungspunkten und einer Signaturänderung im `EreignisLauf`; 1 h ist knapp. | mittel | hoch | S11-01 am ersten Tag; 1,3 h Reserve; läuft S11-01 über 2 h, zuerst S11-10, dann S11-08 zurückstellen. |
| `kern.gd` als Engpass: S11-01 vor S11-02 vor S11-09. | mittel | mittel | Feste Reihenfolge; S11-03 bis S11-08 laufen parallel ohne Kern-Dateien. |
| V4 (030: Files, Zufall) oder V5 (ADR-0005 Matrix) nicht entschieden. | mittel | mittel | S11-02 bzw. S11-03, S11-04 warten; Liniennetz-Prüfketten und S11-10 rücken vor. |
| Geräteblock fällt zum fünften Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V2); alle Läufe gebündelt. |
| L4 offen: `simulationskern/story-024` und `050` bleiben gesperrt. | hoch | mittel | Entscheidung mit game-designer und technical-director (Umschnitt von AC-31). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; V1 offen. | hoch | mittel | Wie in Sprint 10. |

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Code reviewed and merged
- [ ] S11-01, S11-02, S11-09 nacheinander auf `src/kern/` gemergt; `Wirkung.new()` in `_angenommen_melden` entfernt
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen
