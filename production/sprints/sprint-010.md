# Sprint 10 — 2027-04-19 to 2027-05-02

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 9, aus den Reviews der In-Progress-Stories und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 10 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 9. Vorlage ist `production/sprints/sprint-009.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-13 nach Commit `8fb82b2d`. Vor den Kantenänderungen: 298 Stories, 24 Epic-Kanten, 0 Zyklen, 23 freie Stories (14 Ready). Nach den Kantenänderungen dieser Planung (siehe „Kanten“): 298 Stories, **19 Epic-Kanten, 0 Zyklen**, 24 freie Stories (16 Ready). Neu frei sind `liniennetz/story-004` und `schiffe/story-003`. `simulationskern/story-046` ist nicht mehr frei, weil sie jetzt an `fracht/story-030` und `wirtschaft/story-028` hängt.
> **Abhängigkeiten innerhalb des Sprints:** `simulationskern/story-038` (nach `037`), der Abschluss von `simulationskern/story-028` (nach `038`), `simulationskern/story-051` (nach `049` und dem Abschluss von `028`), der Abschluss von `simulationskern/story-046` (nach `fracht/030` und `wirtschaft/028`) und `liniennetz/story-005` (nach `liniennetz/004`). Jede steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** (1) Kern-Zusammenführung `simulationskern/story-049`, danach `051`; (2) Stories, die In-Progress-Stories freimachen (`fracht/030`, `wirtschaft/028` für `046`; `037`, `038` für `028`) und `simulationskern/story-034` aus dem Übertrag; (3) Schiffe, Liniennetz, Fracht, Wirtschaft, Spielstand; (4) ein Geräteblock.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 10 verdrahtet die Ladereihenfolge im echten `Kern` (Kern-Zusammenführung Laden) und schließt zwei In-Progress-Stories des Kerns ab: `simulationskern/story-046` (Fracht und Wirtschaft melden über `Kern.fehler_melden`) und `simulationskern/story-028` (über Besuch, Fenster und Hauptwert). Danach folgen Gründung und Journalweg im Kern. Daneben kommen der Liniennetz-Abschnitt, die Bezugsklasse der Schiffe und die Modulhülle der Wirtschaft. Ein gebündelter Geräteblock holt den Golden-Run und die seit Sprint 7 offenen Gerätenachweise nach.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 9 in `production/hours.md` buchen und gegen die Schwelle 0,4 h je Story halten. | Weiter offen seit Sprint 2. | Nutzer |
| V2 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Ohne den Termin bleiben `spielstand/story-028`, `029` und `weltdaten/story-011` den vierten Sprint In Progress; `simulationskern/story-043` bleibt offen. | Nutzer |
| V3 | technical-director bestätigt, dass `fracht/story-030` ADR-0005 §8 und §13 folgt und nicht dem Fehlerzähler F aus GDD und `fracht/story-002`, `020`. | Die Story nennt den Widerspruch selbst als Entscheidung von game-designer und technical-director. | technical-director, game-designer |
| V4 | technical-director passt Control Manifest und ADR-0001/ADR-0003 an die Nutzerentscheidung zu „Gründung aus Sichern hängt“ an (siehe Konflikte). | Die Regel „nach Fristablauf verlässt nur Neuladen Pausiert“ widerspricht AC-6 von `simulationskern/story-051` im Wortlaut. `docs/` war für diese Planung gesperrt. | technical-director |

V1 und V3 blockieren den Sprintstart nicht. V3 muss vor S10-02 entschieden sein, V4 vor S10-08. V2 blockiert nur S10-G.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je Story, weil V1 offen ist.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: 6 × 1 h + 2 Abschlüsse × 0,5 h = **7,0 h**
- Should Have: 4 × 1 h = **4,0 h**
- Geräteblock S10-G: 1 h Aufbau `simulationskern/story-043` + 0,5 h für die vier Nachweisläufe = **1,5 h** (die Handzeit am iPhone zählt beim Nutzer, nicht hier)
- Summe: **12,5 h**, 0,3 h unter der verfügbaren Kapazität
- Nice to Have: 2 × 1 h = 2,0 h, **über der Kapazität**, nur als Nachrücker
- Neue Stories: 12 (davon 2 Nachrücker), dazu 2 Abschlüsse und der Geräteblock

## Tasks

Bearbeitungsreihenfolge und Merge-Gruppen (siehe Datei-Hotspots):

- `kern.gd`: S10-01, danach S10-07, danach S10-08.
- Fenster-Kette: S10-05, danach S10-06, danach S10-07.
- `BEKANNT` im Architektur-Scan: S10-02, danach S10-03, danach S10-04.
- Liniennetz: S10-10, danach S10-13.
- Unabhängig: S10-09, S10-11, S10-12, S10-14; S10-G jederzeit, sobald V2 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-01 | **Kritischer Pfad (Kern-Zusammenführung).** Laden, Journal-Wiedergabe und Nachholen in `kern.gd` — `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md` | godot-gdscript-specialist | 1 h | simulationskern 029, 030, 032, 048 (Complete) | Wie in der Story-Datei: AC-1 bis AC-6 gegen den echten `Kern`. Test: `tests/integration/simulationskern/simulationskern_kern_laden_test.gd` |
| S10-02 | Fracht meldet über `Kern.fehler_melden` — `production/epics/fracht/story-030-fehler-ueber-kern-melden.md` | godot-gdscript-specialist | 1 h | fracht 001, simulationskern 008, 021 (Complete); V3 | Wie in der Story-Datei: AC-1 bis AC-5, Eintrag `fracht/fracht_zustand.gd` aus `BEKANNT` gestrichen |
| S10-03 | Geldrechnung meldet über `Kern.fehler_melden` — `production/epics/wirtschaft/story-028-geldrechnung-meldet-ueber-kern.md` | godot-gdscript-specialist | 1 h | wirtschaft 002, 006, simulationskern 021 (Complete); nach S10-02 mergen (gleiche Testdatei) | Wie in der Story-Datei: AC-1 bis AC-5, Eintrag `wirtschaft/geld_rechnung.gd` aus `BEKANNT` gestrichen |
| S10-04 | **Abschluss (In Progress).** `Kern.fehler_melden` als einzige Meldestelle, Rest AC-7 — `production/epics/simulationskern/story-046-kern-fehler-melden.md` | godot-gdscript-specialist | 0,5 h | S10-02, S10-03 (im Sprint) | `BEKANNT` ist leer, der Architektur-Scan besteht. Danach `/code-review` und `/story-done` |
| S10-05 | Besuch und Fenster — `production/epics/simulationskern/story-037-besuch-und-fenster.md` | godot-gdscript-specialist | 1 h | simulationskern 019, 030, 033 (Complete) | Wie in der Story-Datei |
| S10-06 | Hauptwert sichern und Marke `zwischenstand_hier` — `production/epics/simulationskern/story-038-hauptwert-sichern-und-marke.md` | godot-gdscript-specialist | 1 h | S10-05 (im Sprint) | Wie in der Story-Datei |
| S10-07 | **Abschluss (In Progress).** Journal-Frist, Rest AC-77 Fall 2 — `production/epics/simulationskern/story-028-journal-frist-und-sichern-haengt.md` | godot-gdscript-specialist | 0,5 h | S10-06 (im Sprint); nach S10-01 mergen (`kern.gd`) | AC-77 Fall 2 vollständig: Fenster schließen, gleicher Hauptwert; Review-Befund `klein_schreiben` beim Öffnen. Danach `/code-review` und `/story-done` |
| S10-08 | **Kern-Zusammenführung, bedingt.** Gründung, `JournalWeg` und `JournalFrist` — `production/epics/simulationskern/story-051-kern-zusammenfuehrung-gruendung-journal.md` | godot-gdscript-specialist | 1 h | S10-01, S10-07 (im Sprint); V4 | Wie in der Story-Datei: AC-1 bis AC-5 und **neu AC-6** (Gründung aus „Sichern hängt“ gilt als neuer Kern, verlässt den Zustand, nicht Pausiert). Test: `tests/integration/simulationskern/simulationskern_kern_gruendung_journal_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-09 | Stabile Kennungen im Kontrollverlauf (Übertrag aus Sprint 9) — `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md` | godot-gdscript-specialist | 1 h | simulationskern 015, 033 (Complete) | Wie in der Story-Datei: AC-55, AC-65 |
| S10-10 | Zustandsabschnitt Liniennetz — `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md` | godot-gdscript-specialist | 1 h | liniennetz 001, 003, simulationskern 008, 010, 032, weltdaten 007 (Complete; Kante verengt) | Wie in der Story-Datei: AC-58, AC-50, AC-51, AC-52 |
| S10-11 | Bezugsklasse für die Planung — `production/epics/schiffe/story-003-bezugsklasse-fuer-planung.md` | godot-gdscript-specialist | 1 h | schiffe 002, weltdaten 006, 007 (Complete; Kante verengt) | Wie in der Story-Datei: AC-6 und die Regel zu ausscheidenden Schiffen |
| S10-12 | Modulhülle Wirtschaft — `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md` | godot-gdscript-specialist | 1 h | alle Complete | Wie in der Story-Datei |

### Geräteblock (eine Aufgabe)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run aufbauen und laufen lassen — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md` (Brücke im Browser und als Home-Screen-App); (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h | simulationskern 012, 023 (Complete); V2 | Golden-Run headless, Chromium und Safari am iPhone mit gleichem Ergebnis; je Nachweis Beleg in der Story-Datei und Screenshot in `production/qa/evidence/`. Chromium-Läufe über das Playwright-Plugin. Danach `/story-done` für 043, `spielstand/028`, `029`, `weltdaten/011` |

### Nice to Have (Nachrücker, über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-13 | Modulhülle Liniennetz — `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md` | godot-gdscript-specialist | 1 h | S10-10 (im Sprint) | Wie in der Story-Datei. Macht `liniennetz/006`, `008`, `009`, `011` und `fracht/002` frei |
| S10-14 | Ersetzen scheitert — `production/epics/spielstand/story-020-ersetzen-scheitert.md` | godot-gdscript-specialist | 1 h | alle Complete | Wie in der Story-Datei |

### Bewusst nicht eingeplant

- **`simulationskern/story-050`** (Fork, Strom, Sonde): hängt an `simulationskern/story-024`, die wegen Lücke L4 (Logbuch-Zusammenfassungen) In Progress bleibt. Nicht erreichbar, solange L4 nicht entschieden ist.
- `simulationskern/story-031`, `035`, `039`, `liniennetz/story-021`, `wirtschaft/story-004`, `005`: frei, aber außerhalb der Vorrangstufen oder über der Kapazität. Nachrücker; `wirtschaft/004` und `005` teilen `wirtschaft_formeln.gd` und laufen nur nacheinander.
- `spielstand/story-030`: hängt jetzt an `simulationskern/story-049` und wird mit S10-01 frei. Kandidat für Sprint 11.

## Kanten

Am 2026-12-13 geändert, je mit Vermerk im Abschnitt Dependencies der Story-Datei (Muster: Commit c5a6a5ba):

| Story | Vorher | Nachher | Beleg in der Story-Datei |
|-------|--------|---------|--------------------------|
| `fracht/story-001` (Complete) | Epic `simulationskern` | Kern-Story 001, 002 | Klammer „Wertbaum-Kodierer, Festkomma“. Ohne Verengung schloss die neue Kante 046 → `fracht/030` → `fracht/001` → Epic einen Zyklus |
| `liniennetz/story-004` | Epics `weltdaten`, `spielstand` | `weltdaten/story-007`, `simulationskern/story-010` | `hat_kennung` (AC-52, Titel von weltdaten/007); Fake-Speicher auf der Kern-Seite (AC-58, Kontext von simulationskern/010); Spielstand-Teile laut Out of Scope nicht Teil der Story |
| `schiffe/story-003` | Epic `weltdaten` | `weltdaten/story-006`, `007` | Implementation Notes: Klassen mit `geschwindigkeit` aus der Weltdaten-Lesesicht; Feld in 006, `klassen()` in 007 |
| `spielstand/story-030` | Epic `weltdaten` (Lader) | `weltdaten/story-010` und neu `simulationskern/story-049` | Lader = `src/welt/lader.gd` (Endstand weltdaten/010); „Benötigt den echten Kern“ (Engine Notes), 049 nennt 030 unter Unlocks |
| `simulationskern/story-046` | — | neu `fracht/story-030`, `wirtschaft/story-028` | Review: AC-7 offen bis `BEKANNT` leer; beide Stories nennen 046 unter Unlocks |

Nicht verengt, weil die Stories auch danach nicht frei würden oder der Beleg nicht eindeutig ist: `liniennetz/026`, `schiffe/006`, `008`, `010`, `012`, `029`, `031`, `035`, `fracht/014`, `host/006` (Klasse-B-Lader: Zielstory nicht eindeutig) und die übrigen Host-Kanten. Vorschläge für die nächste Runde: `schiffe/008` → `spielstand/story-007` (Wertbaum-Einbindung), `schiffe/010` → `weltdaten/story-007` (`hat_kennung`). Für „Distanzen“ (`fracht/014`, `schiffe/012`, `035`) ist zu klären, ob Code (weltdaten/007 `distanz_paare`) oder der Datenbestand (weltdaten/026, Blocked) gemeint ist.

Hinweis zum Prüfskript: Es erkennt nur „Epic x“, nicht „Epics x, y“. Die Kanten in `fracht/005`, `017`, `025`, `027`, `028`, `029`, `host/009`, `spielstand/040` zählt es nicht mit.

## Konflikte

### Nutzerentscheidung zu `simulationskern/story-051` gegen bestehende Regeln

AC-6 ist eingetragen: Eine Gründung aus „Sichern hängt“ gilt als neuer Kern und verlässt den Zustand, nicht nach Pausiert. Dagegen stehen:

- Die Control-Manifest-Regel in derselben Story: „nach Fristablauf verlässt nur Neuladen Pausiert“. AC-6 ist so formuliert, dass die Gründung als neuer Kern zählt; der Wortlaut des Manifests muss trotzdem nachgezogen werden (V4).
- Die Implementation Note in 051: „Der Vorschlag aus dem Review von 042 … ist eine Entscheidung des Nutzers und nicht Teil dieser Story.“ Sie ist jetzt veraltet. Die Schreibfreigabe deckte nur das AC; die Note bleibt bis zu einer Freigabe stehen.
- `src/kern/kern_zustand.gd` (`zur_rueckfrage` greift heute bei „Sichern hängt“ nicht) fehlt im Abschnitt Files von 051. Die Änderung ist wahrscheinlich.
- GDD und ADR sagen zum Fall nichts. Nachtrag in ADR-0001/ADR-0003 und GDD durch technical-director und game-designer.

### Kette bis `simulationskern/story-051`

051 braucht 049 und den Abschluss von 028; 028 braucht 037 und 038. Die Kette 037 → 038 → 028 → 051 hat vier Glieder hintereinander. Fällt eines aus, rückt S10-08 in Sprint 11. Option für den technical-director: 051 nennt AC-77 Fall 2 selbst Out of Scope; die Kante 051 → 028 ließe sich auf den gebauten `JournalFrist`-Teil lösen. Nicht geändert, weil die Freigabe nur Epic-Verengungen und die 046-Kante umfasste.

### `fracht/story-030` gegen GDD Fracht

Die Story folgt ADR-0005 und streicht den eigenen Fehlerzähler F, den GDD und `fracht/story-002`, `020` noch nennen (V3).

### ADR-0002 Nachtrag `journal_ersetzen`

Die Freigabe des neuen Port-Aufrufs `SpeicherAdapter.journal_ersetzen` steht beim Nutzer aus (`spielstand/story-019`). Der Brückenlauf in S10-G belegt das Verhalten, ersetzt die Freigabe nicht.

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S10-01 (Laden), S10-07 (`klein_schreiben` beim Öffnen, laut Review von 028), S10-08 (Gründung, Journalweg) | **hart** | Reihenfolge S10-01 → S10-07 → S10-08, nie parallel |
| `src/kern/laden.gd` | S10-01 | weich | nur S10-01 |
| `src/kern/kern_zustand.gd`, `gruendung_ablauf.gd`, `ereignis_lauf.gd` | S10-08 | weich | nach S10-07 |
| `src/kern/besuch.gd`, `fenster.gd`, `zwischenstand.gd` | S10-05, S10-06 | Abhängigkeit | S10-05 vor S10-06 |
| `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` (`BEKANNT`) | S10-02, S10-03, S10-04 | **hart** | S10-02 → S10-03 → S10-04 |
| `src/systeme/wirtschaft/` | S10-03 (`geld_rechnung.gd`, `konto.gd`, `summe_seit_beginn.gd`), S10-12 (`wirtschaft.gd` neu) | weich | S10-03 vor S10-12, falls die Modulhülle Konto anfasst |
| `src/systeme/liniennetz/` | S10-10 (`liniennetz_abschnitt.gd`), S10-13 (`liniennetz.gd`) | Abhängigkeit | S10-10 vor S10-13 |
| `src/spielstand/ersetzen.gd` | S10-14 | weich | S10-G (e) liest `idb_bruecke.js`, kein Konflikt |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-034` (S9-11) | für 048 aus Sprint 9 genommen | 1 h (S10-09) |
| `simulationskern/story-028` | AC-77 Fall 2 wartet auf 037/038 | 0,5 h (S10-07) |
| `simulationskern/story-046` | AC-7 wartet auf `fracht/030`, `wirtschaft/028` | 0,5 h (S10-04) |
| `simulationskern/story-024` | Lücke L4 offen | 0 h, nur geführt |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| `kern.gd` als Engpass: drei Stories nacheinander auf derselben Datei. | hoch | hoch | Feste Reihenfolge; S10-01 am ersten Tag beginnen. |
| Lange Kette bis S10-08 (vier Glieder). | mittel | mittel | S10-05 parallel zu S10-01 beginnen; S10-08 ist bedingt. |
| Geräteblock fällt zum vierten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V2); alle Läufe gebündelt. |
| 049 ist „S, oberer Rand“; 1 h ist knapp. | mittel | mittel | Läuft S10-01 über 2 h, zuerst S10-12, dann S10-11 zurückstellen. |
| V3 oder V4 nicht entschieden. | mittel | mittel | S10-02 und S10-08 warten; S10-09 bis S10-12 rücken vor. |
| L4 offen: `simulationskern/story-024` und `050` bleiben gesperrt. | hoch | mittel | Entscheidung mit game-designer und technical-director (Umschnitt von AC-31). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; V1 offen. | hoch | mittel | Wie in Sprint 9. |

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Code reviewed and merged
- [ ] `simulationskern/story-046` und `028` sind Complete; `BEKANNT` ist leer
- [ ] S10-01, S10-07, S10-08 nacheinander auf `kern.gd` gemergt
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen
