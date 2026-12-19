# Sprint 21 — 2026-12-16 to 2026-12-22

> **Daten:** Ab Sprint 21 echte Kalenderdaten (Nutzerentscheidung 2026-12-19). Die Papierdaten waren 2027-09-20 bis 2027-10-03; sie entstanden, weil jeder Sprint zwei Wochen auf Sprint 1 (2026-12-14) addierte. Sprint 1 bis 20 behalten ihre Papierdaten; real liefen sie vom 2026-12-12 bis 2026-12-16. Folgesprints beginnen am Tag nach dem Ende des Vorgängers und dauern höchstens eine Woche.

> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Milestone, Risk Register:** fehlen weiter (wie in Sprint 20). Kein Ordner `production/milestones/`: Planung allein nach dem Story-Vorrat. Risiken nur aus dem Sprintinhalt bewertet.
> **QA-Plan:** fehlt. Es gibt nur `production/qa/qa-plan-sprint-001-2026-12-12.md`. Entscheidung nach Empfehlung [A]: `/qa-plan sprint` vor der ersten Story laufen lassen (S21-A4).
> **Planungsmodus:** Eigenständig nach Nutzervorgabe; jede Frage mit der Empfehlung beantwortet. Vorlage `sprint-020.md`.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-16 nach Commit `3a2956ea` und nach dem Anlegen der sechs neuen Stories: 371 Stories, 7 Epic-Kanten, **0 Zyklen**. Story-Dateien: **347 Complete**, 19 Ready, 5 In Progress, 0 Blocked. Frei ohne Gerät: `engpass/037`, `simulationskern/063`, `065`; dahinter `simulationskern/064` (nach 063), `066` und `host/027` (nach `engpass/037`). Frei mit Gerät: `brennpunkte/018` (Safari), `simulationskern/044`, `schiffe/034`, `wirtschaft/029`, `fracht/026`, `spielstand/028`, `029`, `weltdaten/011`.
> **Neue Stories (2026-12-16):** `engpass/037` (ADR-0005 Nachtrag 2026-12-16), `simulationskern/063`, `064` (ADR-0005 Nachtrag 2026-12-16, B4), `simulationskern/065` (B11), `simulationskern/066` (B6), `host/027` (B18, B8). Alle mit Manifest Version 2026-12-12; siehe Risiken.
> **Gerätevorgabe:** Der Nutzer will vorerst keine Gerätetests. Gerätestories bekommen keinen Platz in der Kapazität. Höchstens eine optionale Gerätesitzung S21-G am Sprintende. Chromium-Läufe über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 21 schließt die größte Beweislücke vor Prüfpunkt A: Ein Test durch den echten Kern belegt Live, Nachholen, Laden und Fork mit allen produktiven Systemen samt E2E-Kette bis zum Erlös (`simulationskern/066`). Vorher holt Engpass die `WirtschaftApi` über das Register, damit der Fork bei `wertvoll` wie der Hauptverlauf ordnet (`engpass/037`). Ein Laden mit Öffnen stellt den Besuch fest (`simulationskern/065`). Daneben entsteht das Epic Einstieg mit Stories, damit `systeme_starten` einen Produktionsaufrufer bekommt.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Keine Szene: Das Ziel ist Logik und Integrationstests, nichts Sichtbares | None: the goal has nothing to run or show |
| Standardszenario SZ-M mit produktiven Systemen (`simulationskern/066`) | exists: `tests/fixtures/weltdaten/sz_m.gd`, `tests/support/sz_fabrik.gd` |
| Registerweg für `WirtschaftApi` (`simulationskern/066`) | built by `engpass/037` |
| Web-Export Messbau für den Chromium-Nachweis (`host/027`, AC-3) | exists: Messbau-Preset in `export_presets.cfg`; die Messszenen baut `host/027` selbst |
| Vorschlag für das Epic Einstieg (S21-A1) | exists: `production/sprints/sprint-020-vorschlag-epic-einstieg.md` |

## Offene Entscheidungen

| ID | Frage | Wer |
|----|-------|-----|
| V1 | `engpass/037`: Bleibt `Engpass.wirtschaft_setzen` als Test-Naht, oder stellen die Bestandstests auf ein Test-`ApiRegister` um? | lead-programmer, beim Start von S21-01 |
| V2 | Termin für eine optionale Gerätesitzung S21-G. Ohne Termin läuft sie nicht. | Nutzer |
| V3 | Epic Einstieg: Freigabe des Epic-Zuschnitts aus `/create-epics` (Vorschlag liegt vor) | Nutzer (nach Entwurf) |

## Capacity

Wie Sprint 20: 16 h, 20 % Puffer, 12,8 h verfügbar. Geplant sind **6 Story-Dateien, 1 Übertrag ohne Kapazität und 5 Aufgaben** in **2 Code-Bahnen und 1 Doku-Bahn**. Die Stories summieren sich auf 10 h (M mit 2 h, S mit 1 h), die Aufgaben auf 2,25 h, zusammen **12,25 h**, also 0,55 h unter 12,8 h. `brennpunkte/018` braucht nur den Safari-Teil und steht ohne Kapazität in S21-G.

`story_granularity` sieht bei `rigor: standard` 6 bis 10 Stories vor. Der Plan nimmt den ganzen Vorrat ohne Gerät (6 Stories). Mehr gibt es erst nach `/create-stories einstieg` (S21-A1); neue Einstieg-Stories rücken nur als Nachrücker nach, wenn Kapazität bleibt.

## Bahnen

Eine Bahn je Dateibereich; keine zwei Bahnen schreiben dieselbe Datei.

- **Bahn K** (Kern: `src/kern/**`, `tests/unit/simulationskern/**`, `tests/integration/simulationskern/**` außer der neuen Datei von S21-02): S21-03 → S21-04 → S21-05, danach der Nachrücker S21-07; für S21-07 gehören zusätzlich `src/spielstand/abschnitt_migration.gd` und die Bestandstests `tests/unit/spielstand/spielstand_platz_versionen_test.gd`, `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd`, `tests/integration/spielstand/spielstand_abschnitt_kern_test.gd` zu Bahn K. Hart seriell: 063 und 064 schreiben `src/kern/ereignis_lauf.gd`, 065 schreibt `src/kern/kern.gd`; 064 hängt fachlich an 063.
- **Bahn E** (Engpass und Host: `src/systeme/engpass/**`, `src/host/**`, `export_presets.cfg`, `tests/unit/engpass/**`, `tests/integration/engpass/**`, `tests/integration/host/**`, nur die neue Datei `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd`, **`tests/support/**`**, dazu die Bestandstests, die `engpass/037` nachzieht: `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd`, `tests/integration/fracht/fracht_wegplan_integration_test.gd`): S21-01 → S21-02 → S21-06. Seriell: `engpass/037` und `host/027` schreiben beide `src/host/host_start.gd`; `simulationskern/066` hängt an `engpass/037`, weil der Test sonst noch über `wirtschaft_setzen` verdrahtet und bricht, sobald 037 landet. `tests/support/` gehört nur Bahn E.
- **Bahn D** (Doku, keine Code-Bahn: `production/epics/einstieg/**`, `production/epics/index.md`, `docs/architecture/control-manifest.md`, `design/gdd/**`, `production/qa/**`): S21-A1 bis S21-A5. Vorher `git status`; schreibt eine andere Session dort, anhalten und melden.
- **Gemeinsame Verwaltungsdateien:** `production/sprint-status.yaml` und die EPIC.md-Tabellen schreibt nur `/story-done`, eine Story nach der anderen; zwei Bahnen schließen nie gleichzeitig ab.
- **Fremde Systeme:** Findet Bahn E in S21-02 einen Fehler in `src/systeme/fracht`, `schiffe`, `liniennetz` oder `wirtschaft`, hält sie an und meldet ihn. Keine Bahn schreibt dort ohne Absprache. Braucht `engpass/037` für AC-3 (Startablehnung) eine Änderung unter `src/kern/` (etwa `src/kern/modul/api_register.gd`), hält Bahn E an und meldet; `src/kern/**` gehört Bahn K.
- **Gerätesitzung S21-G** (Bahn P, `prototypes/` und Nachweis): optional, am Sprintende, nur mit Termin V2

## Tasks

### Must Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S21-01 | `engpass/037` Engpass holt `WirtschaftApi` über `apis_verdrahten`, auch im Fork | E | godot-gdscript-specialist | 2 h | keine | AC-1 bis AC-5 der Story |
| S21-02 | `simulationskern/066` Determinismus durch den echten Kern, mit E2E-Kette | E | godot-gdscript-specialist | 2 h | S21-01 | AC-1 bis AC-4 der Story |
| S21-03 | `simulationskern/065` Ein Laden mit Öffnen stellt den Besuch fest | K | godot-gdscript-specialist | 2 h | keine | AC-1 bis AC-4 der Story |

### Should Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S21-04 | `simulationskern/063` Geplante Zeit eines verschobenen Eintrags festhalten (Spike) | K | godot-gdscript-specialist | 1 h | S21-03 (Bahn) | AC-1 bis AC-4 der Story |
| S21-06 | `host/027` Messbau lädt Klasse-B-Werte und baut die Kostensonde | E | godot-gdscript-specialist | 2 h | S21-01 (Datei `host_start.gd`), S21-02 (Bahn) | AC-1, AC-2 headless; AC-3 Chromium über das Playwright-Plugin |

### Nice to Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S21-05 | `simulationskern/064` Kern-Diagnose `folgeplan_verlegung_verworfen` | K | godot-gdscript-specialist | 1 h | S21-04 | AC-1 bis AC-4 der Story |

### Nachrücker (2026-12-16, nach TD-Einordnung und Nutzerfreigabe Variante A „Abschnitt `fenster` v2“)

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S21-07 | `simulationskern/067` Laden baut das Nachweis-Fenster wieder auf, und ein Öffnen beendet es an der Zielzeit (Befund B11, B11-F; `sprint-021-td-fensterzustand.md`) | K | godot-gdscript-specialist | 2 h | S21-03 (065), S21-05 (Bahn); ADR-0001/0002 Nachtrag 2026-12-16 | AC-1 bis AC-5 der Story; schreibt nicht in `tests/support/**` |

### Aufgaben (keine Story-Datei)

| ID | Aufgabe | Owner | Est. | Dependencies |
|----|---------|-------|------|--------------|
| S21-A1 | Epic Einstieg mit `/create-epics` anlegen (Vorschlag `production/sprints/sprint-020-vorschlag-epic-einstieg.md`, Freigabe V3), danach `/create-stories einstieg`. Ziel: `systeme_starten` bekommt einen Produktionsaufrufer (B2, B23), dazu der Test `HostSysteme.bauen` gegen den echten Kern (B32). Rest von S20-A5. | producer | 0,5 h | keine |
| S21-A2 | **Erster Slot.** Control Manifest mit `/create-control-manifest` neu erzeugen. Version 2026-12-12 ist veraltet: Die ADR-0005-Nachträge vom 2026-12-14, 2026-12-15 und 2026-12-16 fehlen. Danach `Manifest Version` der sechs neuen Stories vor ihrem Start prüfen (`/story-readiness`). | technical-director | 0,25 h | keine |
| S21-A3 | GDD-Nachzüge (Übertrag S20-A4): Schiffe-Übergangstabelle Am Kai → Fährt (B3), Engpass AC-30 Tag 12 gegen 14,7 (B5), Fracht Z. 228, Wirtschaft, Brennpunkte AC-8 gegen AC-17; dazu Startsekunden-Regel Wirtschaft (B30) und Erlöszeile gegen „Periodennummer“ (B31, mit technical-director). Vorher `git status`; schreibt eine andere Session in `design/gdd/`, anhalten und melden. | game-designer | 0,75 h | keine |
| S21-A4 | `/qa-plan sprint` vor der ersten Story; vor Sprintende Smoke-Check mit Bericht `production/qa/smoke-[Datum].md` und `/team-qa sprint` (Übertrag S20-A8) | qa-lead | 0,5 h | keine |
| S21-A5 | Sprintende-Befunde aus `sprint-020.md` ohne Story einordnen: B27 und B28 (Engpass-Verdacht `engpass_freigabe_ohne_kai`, Vorrang mittel), B32 (Kern-Invariante „kein Ereignis vor der Laufzeit“). Ergebnis: Story-Vorschläge, keine Codeänderung. | technical-director | 0,25 h | keine |

### Gerätesitzung S21-G (optional, außerhalb der Kapazität, nur mit Termin V2)

Nur wenn der Nutzer eine iPhone-Sitzung ansetzt, am Sprintende: `brennpunkte/018` AC-23 Safari; `wirtschaft/029`; `schiffe/034`; `simulationskern/044` (sinnvoll erst nach `host/027`, damit im Messbau gemessen wird); `fracht/026` AC-B3; `spielstand/028`, `029`; `weltdaten/011`; dazu die echte Messung `host/020` Safari für Prüfpunkt A. Ohne Termin entfällt S21-G; keine Story des Sprints wartet darauf.

## Carryover from Previous Sprint

| Task | Reason | New Estimate |
|------|--------|-------------|
| `brennpunkte/018` (S20-09) | Headless und Chromium bestanden; offen nur der Safari-Teil von AC-23. Nur in S21-G. | Handzeit am Gerät |
| S20-A4 → S21-A3 | GDD-Nachzüge nicht angefasst (parallele Session in `design/`) | 0,75 h |
| S20-A8 → S21-A4 | QA-Plan und `/team-qa sprint` nicht gelaufen | 0,5 h |
| S20-A5 (Rest) → S21-A1 | Epic Einstieg nicht angelegt, nur der Vorschlag | 0,5 h |
| `fracht/026`, `spielstand/028`, `029`, `weltdaten/011`, `simulationskern/044`, `schiffe/034`, `wirtschaft/029` | Gerät; kein Platz, nur S21-G | Handzeit am Gerät |

## Reihenfolge und Parallelität

| Slot | Bahn K | Bahn E | Bahn D |
|------|--------|--------|--------|
| 1 | S21-03 | S21-01 | S21-A4 (QA-Plan), S21-A2 |
| 2 | S21-04 | S21-02 | S21-A1, S21-A3 |
| 3 | S21-05 | S21-06 | S21-A5 |
| 4 | S21-07 (Nachrücker) | — | S21-A4 (Smoke-Check, `/team-qa`); S21-G optional |

Parallel ohne gemeinsame Dateien laufen nur die drei Bahnen gegeneinander. Innerhalb jeder Bahn ist alles seriell.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| `engpass/037` zieht mehr Bestandstests nach als gelistet (jeder Test, der Engpass im echten Kern ohne Wirtschaft startet) | mittel | mittel | Bahn E besitzt `tests/support/` und die gelisteten Tests; ein Test außerhalb dieser Liste wird gemeldet, nicht still mitgeändert |
| `simulationskern/066` findet einen Fehler in einem Fachsystem | mittel | hoch | anhalten und melden; Bahn E schreibt nicht in `src/systeme/` außer Engpass |
| Die sechs neuen Stories tragen Manifest Version 2026-12-12; das Manifest kennt die Nachträge vom 2026-12-14 bis 2026-12-16 nicht | hoch | niedrig | S21-A2 im ersten Slot; `/story-readiness` vor jeder Story |
| `simulationskern/063` findet keinen Weg ohne Wirkung auf Prüfsumme oder Spielstand | niedrig | mittel | Spike mit Entscheidung im Completion-Abschnitt; 064 fällt dann als Nice to Have |
| `host/027` AC-3 scheitert am Web-Export (Feature-Tag `messbau`, Preset) | mittel | mittel | AC-1 und AC-2 headless zuerst; Engine-Referenz vor dem Bau prüfen |
| Nach Sprint 21 ist der Vorrat ohne Gerät wieder leer | hoch | hoch | S21-A1 (Einstieg) und S21-A5 liefern Stories; Epics Nachweis, Prognose, Investitionen brauchen `/create-stories` |
| Prüfpunkt A ruht auf Annahmen (host/020 Safari, Safari-Maximum `fracht/029`) | hoch | mittel | echte Messungen in der ersten iPhone-Sitzung; Timer-Sicherung aus host/022 bleibt Pflicht |
| GDD-, Manifest- und Epic-Aufgaben kollidieren mit einer parallelen Session in `design/`, `docs/` oder `production/epics/` | mittel | niedrig | `git status` vorher, anhalten und melden |

## Dependencies on External Factors

- Freigabe des Epic-Zuschnitts Einstieg durch den Nutzer (V3).
- Optionale iPhone-Sitzung nur mit Termin des Nutzers (V2).

## Ausblick bis MVP

371 Stories, 347 Complete, **24 offen**. Davon hängen 18 am Gerät oder am Epic Presentation: die 16 aus Sprint 20, dazu `wirtschaft/029` und der Safari-Teil von `brennpunkte/018`. Die übrigen 6 sind die neuen Stories; dieser Sprint plant sie ganz.

**Die Zahl taugt weiter nicht als Ausblick.** Einstieg, Investitionen, Nachweis, Prognose, KI-Reederei, Test-Messung, Karte, Zeitraffer und Logbuch sowie Presentation haben höchstens eine Modulhülle als Story. Eine belastbare Zahl gibt es erst nach `/create-stories` für diese Epics.

## Definition of Done

- [ ] Must Have erledigt: S21-01, S21-02, S21-03
- [ ] Alle Logic- und Integration-Stories mit grünen Tests; Suite 0 Fehler
- [ ] E2E-Test durch den echten Kern liegt vor (S21-02, offener DoD-Punkt aus Sprint 19)
- [ ] Control Manifest neu erzeugt (S21-A2)
- [ ] Epic Einstieg angelegt, Stories geschrieben (S21-A1)
- [ ] QA-Plan (`production/qa/qa-plan-sprint-021-*.md`, aus `/qa-plan sprint`), Smoke-Check mit Bericht, `/team-qa sprint` (S21-A4)
- [ ] Keine S1- oder S2-Bugs in den gelieferten Features
- [ ] Designdokumente bei Abweichungen nachgezogen (S21-A3)
- [ ] Retained Screenshot in `production/qa/evidence/` für jede Story mit sichtbarer Änderung (geplant ist keine; `host/027` legt einen Chromium-Nachweis ab)
- [ ] `story_graph.py` weiter 0 Zyklen
