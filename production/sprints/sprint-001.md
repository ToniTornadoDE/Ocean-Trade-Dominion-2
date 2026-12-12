# Sprint 1 — 2026-12-14 to 2026-12-27

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert. Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register. Die Risiken unten sind nur aus dem Inhalt dieses Sprints und aus `production/estimates/` abgeleitet.
> **QA Plan:** `production/qa/qa-plan-sprint-001-2026-12-12.md` (erzeugt mit `/qa-plan sprint` am 2026-12-12, vor Beginn der Umsetzung; Phase-5-Antwort war [A]).

## Sprint Goal

Sprint 1 legt das headless mit gdUnit4 getestete Fundament des Simulationskerns (Wertbaum-Kodierer, Festkomma-Arithmetik, Zufall, Ports, Kern-Einstellungen und Fachsystem-Basis) und beginnt den Host mit der `HostUhr` und den Web-Export-Presets.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| None: the goal has nothing to run or show. Das Ziel besteht nur aus Logik und Tests; es braucht keine Szene und kein `run/main_scene`. | — |

Ergänzend geprüft (keine Prerequisites im Sinn des Ziels, aber Voraussetzungen der gewählten Stories):

- Das Testgerüst steht. `addons/gdUnit4/` ist installiert, `tests/unit/` und `tests/integration/` existieren, und `tools/ci/run-tests.sh` lief am 2026-12-12 mit 3 Testfällen, 0 Fehlern und Exit-Code 0. Eine Einrichtungsaufgabe über `/test-setup` ist deshalb nicht nötig.
- Die Web-Exportvorlagen für Story `host/story-001` liegen unter `.godot-sdk/editor_data/export_templates/4.7.2.stable/` (unter anderem `web_nothreads_release.zip` und `web_nothreads_debug.zip`).

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet, nicht in Tagen. Das folgt der MVP-Schätzung (`production/estimates/mvp-estimate-2026-11-21.md`): Agenten schreiben den Code, und gezählt wird nur die Zeit der entwickelnden Person für Readiness, Freigabe, Diff-Review und Tests. Die Schätzung setzt dafür 1 h je Story an (optimistisch 0,5 h, pessimistisch 2 h). Die Größe „S (bis 4 h)“ in den Story-Dateien ist eine Größenklasse der Story und keine Personenzeit. Die Spalte „Est. Days“ unten führt deshalb Stunden.

- Total days: 2 Wochen zu je 8 h = **16 h** (Konzept: 8 bis 10 h je Woche, „effektiv eher 8“)
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant: **10 h erwartet** (10 Stories zu je 1 h), Spanne 5 h bis 20 h

Die Stunden dieses Sprints laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A, die ab dem Ende von Technical Setup gezählt werden (`production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge. Sie beginnt mit dem kritischen Pfad 005 → 006 → 008, weil diese Kette am längsten ist und Story 006 als einzige ein Teilungsrisiko trägt. Der Wertbaum-Kodierer (Story 001) steht vor Story 008, weil deren Implementation Notes `AbschnittSchreiber` und `AbschnittLeser` auf dem Wertbaum aufbauen, auch wenn ihr Dependencies-Abschnitt Story 001 nicht nennt.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S1-01 | **Kritischer Pfad.** Ports `UhrPort`, `ScheibenPort`, `SpeicherPort` — `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` | godot-gdscript-specialist | 1 h | keine | Alle drei Ports sind `@abstract` und erben von `RefCounted`; `SpeicherPort` trägt die Methoden aus ADR-0002; ein Test-Scan findet in `src/kern/ports/` keinen Bezug auf `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge`. Test: `tests/unit/simulationskern/simulationskern_ports_hinein_test.gd` |
| S1-02 | **Kritischer Pfad.** Ports `KommandoPort`, `PrognosePort`, `LesesichtPort`, `EreignisstromPort`, `NachweisPort` und Datentypen — `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md` | godot-gdscript-specialist | 1 h | S1-01 | Signaturen laut ADR-0001 Key Interfaces und Entscheidung 3; `KontrollAuftrag` mit den dort genannten Feldern; jeder Port `@abstract`; derselbe Scan wie S1-01. Test: `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` |
| S1-03 | `KernEinstellungen`: Bauschalter `testbau` und `messbau` — `production/epics/simulationskern/story-007-kern-einstellungen.md` | godot-gdscript-specialist | 1 h | keine | Beide Schalter gesetzt lässt den Start scheitern; jeder andere Fall startet und reicht die Werte unverändert weiter; nach dem Start sind die Werte nur lesbar. Test: `tests/unit/simulationskern/simulationskern_kern_einstellungen_test.gd` |
| S1-04 | Wertbaum-Kodierer — `production/epics/simulationskern/story-001-wertbaum-kodierer.md` | godot-gdscript-specialist | 1 h | keine (wird von S1-05 implizit gebraucht, siehe Risiken) | Spielstand AC-01, AC-02 und der Kodierer-Teil von AC-04 (Typmarken, kanonische Schlüsselfolge, Fehler bei gemischten Schlüsseln und Fließkomma). Test: `tests/unit/simulationskern/simulationskern_wertbaum_kodierer_test.gd` |
| S1-05 | **Kritischer Pfad.** Basisklasse `Fachsystem`, Systemordnung und `modul_registrieren` — `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` | godot-gdscript-specialist | 1 h | S1-02, S1-03, S1-04 (implizit: laut Implementation Notes bauen `AbschnittSchreiber` und `AbschnittLeser` auf dem Wertbaum aus Story 001 auf) | Schreiben, Ableiten und Invariantenprüfung laufen immer in Systemordnung; unbesetzte Stelle, doppelter Schlüssel oder fremder Schlüssel lassen den Start scheitern; Standardrümpfe der fünf Hooks. Test: `tests/unit/simulationskern/simulationskern_modul_registrieren_test.gd` |
| S1-06 | Festkomma-Arithmetik mit Fehlerzähler — `production/epics/simulationskern/story-002-festkomma-arithmetik.md` | godot-gdscript-specialist | 1 h | keine | AC-07, AC-08 und AC-09 aus `design/gdd/simulationskern.md` (`rund_div`, `fest_mul`, Sättigung, Division durch 0, Fehlerzähler E). Test: `tests/unit/simulationskern/simulationskern_festkomma_test.gd` |
| S1-07 | Zufall: `zufall_wert` und `zufall_bereich` — `production/epics/simulationskern/story-003-zufall-wert-und-bereich.md` | godot-gdscript-specialist | 1 h | S1-06 (Fehlerzähler) | AC-11 (MurmurHash3-Testvektoren bitgenau, `mul32(7, 0xCC9E2D51)` = 2555591991) und AC-12. Test: `tests/unit/simulationskern/simulationskern_zufall_test.gd`, Fixture `tests/fixtures/simulationskern/murmur3_vektoren.json` |
| S1-08 | Zufall: Ziehungsindex, Wiederholung und Unabhängigkeit — `production/epics/simulationskern/story-004-zufall-index-pruefung.md` | godot-gdscript-specialist | 1 h | S1-07 | AC-13, AC-14 und AC-15 aus `design/gdd/simulationskern.md`. Test: `tests/unit/simulationskern/simulationskern_zufall_index_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S1-09 | `HostUhr` — `production/epics/host/story-004-host-uhr.md` | godot-gdscript-specialist | 1 h | S1-01 (`UhrPort`; die Story-Datei nennt noch „Stories noch nicht geschrieben“, gemeint ist Story 005) | `HostUhr extends UhrPort`, ganzzahlige UTC-Sekunden abgerundet; austauschbare Zeitquelle (x,999 liefert x); kein Plausibilitätsfilter bei Rücksprüngen. Test: `tests/unit/host/host_uhr_test.gd` |
| S1-10 | Export-Presets Spieler und Messbau — `production/epics/host/story-001-export-presets-spieler-messbau.md` | godot-specialist | 1 h | keine | Zwei Web-Presets mit `variant/thread_support=false`, `variant/extensions_support=false` und Renderer Compatibility; nur „Messbau“ trägt das Feature-Tag `messbau` (Test prüft beide Richtungen); `tests/` ist ausgeschlossen; beide exportieren headless mit Exit-Code 0 außerhalb des Repos. Evidenz: `production/qa/smoke-[Datum].md` (ADVISORY, Config/Data) |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------|
| — | Keine. Der Sprint liegt mit 10 Stories am oberen Rand von `story_granularity: balanced` (6 bis 10). | — | — | — | — |

## Carryover from Previous Sprint

| Task | Reason | New Estimate |
|------|--------|-------------|
| Keine. Dies ist der erste Sprint; `production/sprints/` existierte vorher nicht. | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Die Personenzeit je Story liegt über 1 h. Im pessimistischen Fall (2 h je Story) braucht der Sprint 20 h und überschreitet die 16 h Kapazität. | mittel | mittel | Die Should-Have-Stories S1-09 und S1-10 werden zuerst verschoben. Nach diesen 10 Stories ist laut MVP-Schätzung die Neuberechnung mit der Ist-Zeit aus `production/hours.md` fällig; dieser Sprint liefert dafür die erste Messung. Verbindliche Schwelle (Nutzerentscheidung 2026-12-12): Liegt die gemessene Personenzeit nach Sprint 1 über 0,4 h je Story, fällt vor der Planung von Sprint 2 eine Entscheidung über den Umfang. |
| Der Sprint liegt über Weihnachten (24. bis 26. Dezember 2026); die Wochenkapazität kann unter 8 h fallen. | mittel | mittel | Der kritische Pfad S1-01, S1-02, S1-04, S1-05 läuft in der ersten Woche. Fällt Kapazität aus, werden zuerst S1-10, dann S1-09 verschoben. |
| Story 006 (S1-02) hat laut Story-Datei die Datentypen als Streitpunkt und soll bei Überschreitung geteilt werden. Eine Teilung verzögert S1-05. | mittel | mittel | Bei Überschreitung die Story über `/create-stories` teilen und den Teil mit den Port-Signaturen zuerst abschließen, weil S1-05 nur ihn braucht. |
| Der headless Export von S1-10 ist ohne Hauptszene nicht erprobt (`project.godot` lässt `run/main_scene` bewusst leer). Die Story sieht dafür einen Platzhalter-Eintrag für `src/host/host.tscn` vor, den erst Host-Story 008 füllt. Ob der Export mit diesem Platzhalter Exit-Code 0 liefert, ist ungeprüft. | niedrig bis mittel | niedrig | Früh einen Probeexport fahren. Scheitert er an der fehlenden Szene, entscheidet die nutzende Person, ob S1-10 verschoben oder eine Story für eine Platzhalter-Szene über `/create-stories` angelegt wird. Dieser Plan baut die Szene nicht. |
| Die Abhängigkeitsangabe in `host/story-004` ist veraltet („Stories noch nicht geschrieben“). `/story-readiness` könnte die Story deshalb als nicht bereit einstufen. | niedrig | niedrig | Die Kante S1-01 → S1-09 ist im Plan eingetragen. Die Story-Datei wird nicht von diesem Plan geändert; die Korrektur gehört zur Readiness-Prüfung. |
| Story 008 nennt die implizite Abhängigkeit auf Story 001 (Wertbaum) nur in den Implementation Notes, nicht im Dependencies-Abschnitt. Wer nach dem Dependencies-Abschnitt plant, startet 008 womöglich vor 001. | niedrig | niedrig | Die Reihenfolge im Plan setzt S1-04 (Story 001) vor S1-05 (Story 008). Die Story-Datei wird nicht von diesem Plan geändert. |
| Die Stories 005 bis 008 haben kein GDD-AC und stützen sich nur auf ADR-0001, ADR-0002 und ADR-0005. Abweichungen zwischen ADR und späteren Fachsystem-Stories fallen erst spät auf. | niedrig | mittel | Die Port-Tests prüfen die Signaturen wörtlich gegen die Key Interfaces der ADRs. |

## Dependencies on External Factors

- Keine externen Abhängigkeiten. Alle Stories laufen headless mit gdUnit4 und brauchen keine Handmessung am iPhone. Die gerätegebundenen Stories (Host 020, 022, 023; Spielstand 001 bis 003 und 040 bis 043; Schiffe 033 und 034; Wirtschaft 017) sind bewusst nicht in diesem Sprint.
- Die Messungen von Prüfpunkt A (`production/estimates/pruefpunkt-a-messliste.md`) brauchen die Fachsysteme von Netz, Fracht und Schiffen und fallen nicht in diesen Sprint.

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`production/qa/qa-plan-[sprint-slug]-[date].md`, from `/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
