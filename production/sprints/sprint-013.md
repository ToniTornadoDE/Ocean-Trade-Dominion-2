# Sprint 13 — 2027-05-31 to 2027-06-13

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten stammen aus diesem Sprint, aus Sprint 1 bis 12 und aus dem Lauf von `tools/produktion/story_graph.py`.
> **QA Plan:** Für Sprint 13 gibt es keinen QA-Plan. `/qa-plan sprint` läuft vor Beginn der Umsetzung (Option [A], Empfehlung).
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 12, ohne Rückfragen (Nutzervorgabe: zügig weiter, jeweils die Empfehlung). Vorlage ist `production/sprints/sprint-012.md`.
> **Auswahl:** Grundlage ist `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-14 nach Commit `48cff22d`: 303 Stories, **18 Epic-Kanten, 1 Zyklus** (11 Stories, alle Complete, siehe Versteckte Zyklen), 21 freie Stories (davon 4 In Progress, 3 Blocked). Stand der Story-Dateien: 139 Complete, 5 In Progress, 5 Blocked, 154 Ready. Nachtrag: Während der Planung hat eine parallele Session `spielstand/034` abgeschlossen (Commits `fd21406a`, `1276c322`); danach 141 Complete, 4 In Progress, 5 Blocked, 153 Ready, und Sprint 12 ist vollständig geliefert. `spielstand/046` hat dabei AC-4 bekommen (Kern-Frist an `frist_abgelaufen`).
> **Pflichtstories (Koordinator):** `spielstand/046` ist eingeplant (S13-01, Live ist bis dahin blockiert). `simulationskern/050` mit AC-B1 und AC-B2 ist **nicht** eingeplant: ihre Abhängigkeit `simulationskern/024` ist In Progress (Lücke L4), die Story ist also nicht frei (siehe Bewusst nicht eingeplant).
> **Abhängigkeiten innerhalb des Sprints:** `liniennetz/012` (nach `liniennetz/011`), `wirtschaft/012` (nach `wirtschaft/011`). Jede steht in der Spalte Dependencies als „im Sprint“.
> **Priorisierung:** (1) Pfad zum lauffähigen Kern: Pflichtstory S13-01 (Regel 9 für Live-Kommandos, Abschnitt `log`), danach S13-02 (zweite Instanz, passt zu L11) und S13-03 (Regelwechsel im Ladeweg); (2) Simulationskern ohne `kern.gd` (`035`, `040`); (3) Liniennetz `018`, `011`; (4) Fracht `007`, `009`, `010`; (5) Wirtschaft `011`; (6) Engpass `003` und Nachrücker; (7) Geräteblock S10-G aus Sprint 10 bis 12.
> **Gerätepflicht:** Der Geräteblock S10-G braucht das iPhone. **Der Nutzer muss das iPhone dafür bedienen.** Browserläufe unter Chromium laufen über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 13 schließt den Kern für Live ab: Der Kern schreibt den Abschnitt `log` und prüft Live-Kommandos nach Regel 9, eine zweite Instanz geht nach Pausiert und meldet „woanders geöffnet“, und geänderte Regeldaten beim Laden verwerfen Zwischenstände und offene Kontrollverläufe. Dazu bekommt der Simulationskern Kontingente und den Nachweis-Vorlauf, das Liniennetz die Wirkung von `linie_aufloesen` und `abfahrt_reservieren`, Fracht die Formeln `menge`, `anziehung` und `nachfrage_faktor` und Wirtschaft das Kommando `kredit_aufnehmen`. Der Geräteblock S10-G kommt unverändert mit.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Abschnitt `kern`, Journal-Log am Kern (`spielstand/044`, `033`) | exists (Complete) |
| `Kern` mit Zustand Pausiert, `kern_status()`, Ladeweg (`src/kern/kern.gd`, `laden.gd`, `kern_status.gd`) | exists; erweitert durch S13-01, S13-02, S13-03 |
| Fixtures `R1`, `R2` (Story 012) | exists |
| `RechenPlaner` (`simulationskern/039`) | exists; Verdrahtung in `Kern.bild()` erst mit `simulationskern/050` AC-B2 (nicht im Sprint) |
| Testgerüste Fracht, Liniennetz, Wirtschaft, Simulationskern | exists |
| Szene oder Startsetting | None: das Ziel ist mit Unit- und Integrationstests headless belegt, es gibt nichts im Spiel zu zeigen |

Kein Bedarf ist **missing**. Hinweis: S13-05 (Nachweis-Vorlauf) wird am `RechenPlaner` belegt, nicht über `Kern.bild()`; die Kern-Verdrahtung bringt `simulationskern/050` AC-B2.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Erledigt: `spielstand/034` ist Complete (Commit `fd21406a`). | Gleiche Spielstand-Dateien wie S13-01. | — |
| V2 | Entscheidung zu `simulationskern/050`: (a) offenen Teil von `024` (AC-31, Logbuch-Zusammenfassungen) schließen, oder (b) AC-B1 und AC-B2 in eine eigene Story auslagern (`/create-stories`). | AC-B1 und AC-B2 brauchen fachlich nichts aus `024`; die Story ist nur über die Kante gesperrt. | game-designer, technical-director |
| V3 | Kantenverengung für den Zyklus (siehe Kanten). | Der DoD-Punkt „0 Zyklen“ fällt sonst. | technical-director |
| V4 | Ist-Personenzeit von Sprint 1 bis 12 in `production/hours.md` buchen. | Weiter offen seit Sprint 2. | Nutzer |
| V5 | Ein Termin für den Geräteblock S10-G. Der Nutzer bedient das iPhone. | Sonst bleiben `spielstand/028`, `029`, `weltdaten/011` den siebten Sprint In Progress. | Nutzer |

V1 ist erfüllt. V2 und V3 blockieren den Sprintstart nicht.

## Capacity

Die Kapazität ist in **Personenstunden** gerechnet (Spalte „Est. Days“ führt Stunden), unkalibriert bei 1 h je S-Story, weil V4 offen ist. Sprint 12 hat alle zwölf Stories samt beiden Nachrückern geliefert (`spielstand/034` zuletzt mit Commit `fd21406a`). S13-01 ist durch AC-4 am oberen Rand von S.

- Total: 2 Wochen zu je 8 h = **16 h**
- Buffer (20 %): **3,2 h**
- Available: **12,8 h**
- Must Have: 6 × 1 h = **6,0 h**
- Should Have: 5 × 1 h = **5,0 h**
- Geräteblock S10-G: **1,5 h** (die Handzeit am iPhone zählt beim Nutzer)
- Summe: **12,5 h**, 0,3 h unter der verfügbaren Kapazität
- Nice to Have: 1 × 1 h, Nachrücker 2 × 1 h = 3,0 h, **über der Kapazität**
- Neue Stories: 12 (davon 1 Nice to Have), dazu 2 Nachrücker und der Geräteblock

## Tasks

Bearbeitungsreihenfolge und Bahnen (siehe Datei-Hotspots):

- **Bahn K (`src/kern/kern.gd`, hart seriell, genau 3 Stories):** S13-01 → S13-02 → S13-03.
- **Bahn P (Kern-Planer ohne `kern.gd`):** S13-04 (`kontroll_planer.gd`) und S13-05 (`nachweis_vorlauf.gd`, liest `RechenPlaner`) parallel.
- **Bahn N (Liniennetz):** S13-06 und S13-07 parallel (getrennte Dateien; `liniennetz.gd` nur S13-07); danach Nachrücker S13-13 (nach S13-07, `abfahrt_reservierung.gd`).
- **Bahn F (Fracht):** S13-08, S13-09, S13-10 parallel (getrennte Formeldateien).
- **Bahn W (Wirtschaft):** S13-11, danach Nachrücker S13-14 (`wirtschaft.gd`).
- **Bahn E (Engpass):** S13-12, unabhängig.
- **Geräteblock:** S10-G jederzeit, sobald V5 steht.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S13-01 | **Kritischer Pfad (Pflicht). Live ist blockiert, bis sie erledigt ist.** Log-Abschnitt am Kern und Regel 9 für Live-Kommandos — `production/epics/spielstand/story-046-kern-log-abschnitt-und-regel-9-live.md` | godot-gdscript-specialist | 1 h | spielstand 033, 034, 044 (Complete) | Wie in der Story-Datei (`kern.gd`: `_stand_pruefen`, `_nachhol_sichern`, Abschnitt `log`) |
| S13-02 | Zweite Instanz und Generation — `production/epics/simulationskern/story-031-zweite-instanz-und-generation.md` | godot-gdscript-specialist | 1 h | simulationskern/030 (Complete); nach S13-01 mergen (`kern.gd`) | Wie in der Story-Datei; „woanders geöffnet“ in `kern_status()`; schaltet `spielstand/035` frei |
| S13-03 | Geänderte Regeldaten beim Laden — `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md` | godot-gdscript-specialist | 1 h | simulationskern 032, 036, 038 (Complete); nach S13-02 mergen (`kern.gd`) | Wie in der Story-Datei (AC-47, AC-69) |
| S13-06 | Wirkung von `linie_aufloesen` — `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md` | godot-gdscript-specialist | 1 h | liniennetz 007, 009 (Complete) | Wie in der Story-Datei |
| S13-07 | `abfahrt_reservieren`: Abfahrtszeit je Richtung — `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md` | godot-gdscript-specialist | 1 h | liniennetz 002, 003, 005 (Complete) | Wie in der Story-Datei; schaltet `liniennetz/012` frei |
| S13-08 | Formel `menge` und Deckel — `production/epics/fracht/story-007-formel-menge-und-deckel.md` | godot-gdscript-specialist | 1 h | fracht 004, 006 (Complete) | Wie in der Story-Datei |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S13-04 | Kontingente, Ergebnis je Eingriff und Rest — `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md` | godot-gdscript-specialist | 1 h | simulationskern 022, 033 (Complete) | Wie in der Story-Datei („S, oberer Rand“; `kontroll_planer.gd`) |
| S13-05 | Nachweis-Vorlauf und Fensterende bei langer Abwesenheit — `production/epics/simulationskern/story-040-nachweis-vorlauf-und-fensterende.md` | godot-gdscript-specialist | 1 h | simulationskern 023, 038, 039 (Complete) | Wie in der Story-Datei. Darf `kern.gd` nicht ändern; braucht sie es doch, geht sie nach Sprint 14 (Bahn K ist mit drei Stories voll) |
| S13-09 | Formel `anziehung` und Welle — `production/epics/fracht/story-009-formel-anziehung-und-welle.md` | godot-gdscript-specialist | 1 h | fracht 004, 005 (Complete) | Wie in der Story-Datei |
| S13-10 | `nachfrage_faktor` — `production/epics/fracht/story-010-nachfrage-faktor.md` | godot-gdscript-specialist | 1 h | fracht 002, 004, 005 (Complete) | Wie in der Story-Datei |
| S13-11 | Kommando `kredit_aufnehmen` — `production/epics/wirtschaft/story-011-kredit-aufnehmen.md` | godot-gdscript-specialist | 1 h | wirtschaft 005, 008, 010, simulationskern 018 (Complete) | Wie in der Story-Datei; schaltet `wirtschaft/012` frei |

### Geräteblock (eine Aufgabe, Übertrag aus Sprint 10 bis 12, unverändert)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S10-G | **Geräteblock iPhone. Der Nutzer bedient das iPhone.** (a) Golden-Run aufbauen und laufen lassen — `production/epics/simulationskern/story-043-golden-run.md`; (b) Gerätenachweis `production/epics/spielstand/story-028-tab-app-erkennung.md` (Brücke im Browser und als Home-Screen-App); (c) Handlauf AC 4 `production/epics/spielstand/story-029-web-testbau-adapter.md`; (d) Messlauf `production/epics/weltdaten/story-011-lader-startbudget-messung.md`; (e) Brückenlauf `journal_ersetzen` aus `idb_bruecke.js` (offen aus `spielstand/story-019`, kein AC) | godot-gdscript-specialist (Aufbau), Nutzer (Bedienung am Gerät) | 1,5 h | simulationskern 012, 023 (Complete); V5 | Golden-Run headless, Chromium und Safari am iPhone mit gleichem Ergebnis; je Nachweis Beleg in der Story-Datei und Screenshot in `production/qa/evidence/`. Chromium-Läufe über das Playwright-Plugin. Danach `/story-done` für 043, `spielstand/028`, `029`, `weltdaten/011` |

### Nice to Have (über der Kapazität)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S13-12 | Modulhülle `Engpass`, `EngpassApi` und Anmeldung beim Kern — `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` | godot-gdscript-specialist | 1 h | simulationskern 007, 008, engpass 001, schiffe 007 (Complete) | Wie in der Story-Datei; nutzt `modul_registrieren`, ändert `kern.gd` nicht; schaltet `engpass/005`, `024` frei |
| S13-13 | **Nachrücker.** Kennung der Abfahrt und Fehlaufrufe von `abfahrt_reservieren` — `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md` | godot-gdscript-specialist | 1 h | S13-07 (im Sprint, `abfahrt_reservierung.gd`) | Wie in der Story-Datei |
| S13-14 | **Nachrücker.** Kommando `kredit_tilgen` — `production/epics/wirtschaft/story-012-kredit-tilgen.md` | godot-gdscript-specialist | 1 h | S13-11 (im Sprint, `wirtschaft.gd`) | Wie in der Story-Datei |

### Bewusst nicht eingeplant

- **`simulationskern/story-050`** (Kern-Zusammenführung Fork, Strom, Sonde, mit AC-B1 Fork-Zufall und AC-B2 `RechenPlaner` in `Kern.bild()`): **nicht frei.** Sie hängt an `simulationskern/024`, und 024 ist In Progress (Lücke L4: AC-31, Logbuch-Zusammenfassungen fehlen im Kern). AC-B1 und AC-B2 brauchen fachlich nichts aus 024. Entscheidung V2. Kein AC verschoben, keine Story angelegt. Bräuchte zudem `kern.gd`; mit 050 müsste S13-03 nach Sprint 14.
- **`fracht/story-011`** (Ereignis `nachfrage_wandel`): wird mit S13-09 und S13-10 frei, über der Kapazität. Kandidat für Sprint 14.
- **`engpass/005`, `024`, `spielstand/035`**: werden mit S13-12 bzw. S13-02 frei. Kandidaten für Sprint 14.
- **`wirtschaft/story-014`**: weiter mehrere Sprints entfernt (Schiffe-Kette, Kante an `wirtschaft/009`, siehe Sprint 12).
- **`weltdaten/023`, `024`, `026`**: Blocked (Host, Kern-Laden, GDD Karte).

## Kanten

In dieser Planung wurde **keine Kante geändert.** Vorschlag (Muster wie Commit `d1b5f7e4`):

| Story | Heute | Vorschlag | Grund |
|-------|-------|-----------|-------|
| `schiffe/story-005` | Epic `simulationskern` (Besitzer und `quelle`, Stammobjekt-Regeln) | die konkreten Simulationskern-Stories für Besitzer, `quelle` und Stammobjekt | Die Epic-Kante schließt mit `simulationskern/053 → schiffe/007` einen Zyklus. |
| `weltdaten/story-003` | Wertbaum-Kodierer „aus dem Epic simulationskern (dessen Stories sind noch nicht angelegt)“ | die konkrete Story des Wertbaum-Kodierers `src/gemeinsam/wertbaum/` | Gleicher Zyklus; der Vermerk ist veraltet, die Stories sind angelegt. |
| `simulationskern/story-053` | `schiffe/007` | unverändert lassen | 053 nutzt die echte Schiffe-Hülle im Test; die Kante ist echt. |

Aus Sprint 12 weiter offen: `wirtschaft/009` (Aufrufer `fracht/020` als Abhängigkeit), `schiffe/008` (Epic `spielstand`), `schiffe/010` (Epic `weltdaten`).

## Versteckte Zyklen (Schritt 4)

`story_graph.py` meldet **einen Zyklus mit 11 Stories**, neu seit Sprint 12 (damals 0): `simulationskern/053 → schiffe/007 → schiffe/005 → Epic simulationskern (enthält 053)`, ebenso über `fracht/002 → liniennetz/005 → 004 → 001 → weltdaten/010 → 009 → 008 → 003 → Epic simulationskern`. **Alle elf Stories sind Complete**; der Zyklus sperrt keine offene Story. Ein AC-Bn passt nicht, weil keine spätere offene Story beteiligt ist. **Kein AC verschoben.** Lösung über die Kantenverengung oben (V3).

Unter den eingeplanten Stories wurde kein versteckter Zyklus gefunden. Geprüft: S13-02 ↔ S13-01 (031 braucht nichts aus 046, nur die Datei), S13-05 ↔ `simulationskern/050` (040 belegt am `RechenPlaner`; die Verdrahtung in `Kern.bild()` ist 050 AC-B2, nicht umgekehrt), S13-12 ↔ Schiffe (zwei Phasen nach ADR-0005 §1, `schiffe/007` Complete).

## Konflikte

### `kern.gd` ohne Files-Angabe (nachgetragen)

`simulationskern/031` und `041` nannten `src/kern/kern.gd` nicht unter Files, obwohl ihre ACs die Datei brauchen: 031 (AC-45: Kern geht nach Pausiert, „woanders geöffnet“ in `kern_status()`), 041 (der Kern ruft `kontrolle_nicht_ermittelt(..., &"regeldaten_geaendert")` nach `zuruecksetzen`). **In beiden Story-Dateien unter Files ergänzt** (2026-12-14). `spielstand/046` nennt die Datei schon. `simulationskern/040` bleibt ohne `kern.gd` (siehe S13-05).

### Offen aus Sprint 10 bis 12 (Stand nicht geprüft)

- ADR-0005 §8 Port `UmlaufQuelle`; Control Manifest und ADR-0001/-0003 zu „Gründung aus Sichern hängt“; ADR-0002 Nachtrag `journal_ersetzen`.
- Lücke L4: `simulationskern/024` In Progress, `050` gesperrt.
- GDD-Lücke Einstieg Regel 2 und Spielstand Regel 11 (L11, L12).

### Datei-Hotspots in diesem Sprint

| Datei | Stories | Art | Regel |
|-------|---------|-----|-------|
| `src/kern/kern.gd` | S13-01, S13-02, S13-03 | **hart** | seriell in dieser Reihenfolge, nie parallel, höchstens drei Sprint-13-Stories |
| `src/kern/laden.gd`, `kern_status.gd` | S13-02, S13-03 möglich | weich | folgt Bahn K |
| `src/spielstand/spielstand.gd`, `lade_pipeline.gd` | S13-01 | weich | nur S13-01 (`spielstand/034` ist gemergt) |
| `src/kern/kontroll_planer.gd` | S13-04 | weich | nur S13-04 |
| `src/kern/nachweis_vorlauf.gd`, `rechen_planer.gd` (lesend) | S13-05 | weich | nur S13-05 |
| `src/systeme/liniennetz/liniennetz.gd` | S13-07 | weich | nur S13-07 |
| `src/systeme/liniennetz/abfahrt/abfahrt_reservierung.gd` | S13-07, S13-13 | Abhängigkeit | S13-07 → S13-13 |
| `src/systeme/liniennetz/wirkung/linie_aufloesen_wirkung.gd` | S13-06 | weich | nur S13-06 |
| `src/systeme/fracht/formeln/` | S13-08, S13-09 (getrennte Dateien) | weich | parallel |
| `src/systeme/fracht/nachfrage_faktor.gd` | S13-10 | weich | nur S13-10 |
| `src/systeme/wirtschaft/wirtschaft.gd` | S13-11, S13-14 | Abhängigkeit | S13-11 → S13-14 |
| `src/systeme/engpass/` | S13-12 | weich | nur S13-12 |

Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden.

## Carryover from Previous Sprint

| Story | Reason | New Estimate |
|-------|--------|--------------|
| `simulationskern/story-043` | Geräteblock S10-G nicht gelaufen (V5) | in S10-G |
| `spielstand/story-028`, `029`, `weltdaten/story-011` | Gerätenachweis offen | in S10-G |
| Brückenlauf `journal_ersetzen` | Teil von S10-G | in S10-G |
| `simulationskern/story-024` | Lücke L4 offen | 0 h, nur geführt |

`spielstand/story-034` ist während der Planung Complete geworden und kein Übertrag mehr. Die Übertragsstories behalten ihre bestehenden Einträge in `production/sprint-status.yaml`; der Sprint-13-Block legt sie nicht doppelt an. `simulationskern/053` (Commit `48cff22d`) ist im Sprint-12-Block als `done` nachgetragen.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| `kern.gd` als Engpass: S13-01 → S13-02 → S13-03; S13-01 hat mit AC-4 (Kern-Frist) mehr Umfang bekommen. | mittel | hoch | Feste Reihenfolge; Bahnen P, N, F, W, E laufen parallel ohne `kern.gd`. |
| S13-05 braucht doch `kern.gd` (Nachweis-Vorlauf im Übergang Nachholen → Live). | mittel | mittel | Dann nach Sprint 14, zusammen mit `simulationskern/050` AC-B2; nie vier `kern.gd`-Stories. |
| `simulationskern/050` bleibt an L4 gesperrt; Fork-Zufall und `RechenPlaner` sind am Kern nicht verdrahtet. | hoch | hoch | Entscheidung V2 vor Sprint 14. |
| Zyklus mit 11 Stories (`053 → schiffe/007`, Epic-Kanten `schiffe/005`, `weltdaten/003`). | sicher | niedrig | Kantenverengung V3; sperrt nichts, verletzt aber DoD „0 Zyklen“. |
| S13-04 ist „S, oberer Rand“. | mittel | niedrig | Läuft sie über 2 h, S13-12 zurückstellen. |
| Drei unaufgelöste Bezüge (`host/018 → Epic Karte`, `spielstand/031 → Epic identitaet`, `spielstand/037 → Epic Presentation`). | sicher | mittel | Epics anlegen oder Kanten korrigieren (Koordinator). |
| Geräteblock fällt zum siebten Mal aus. | hoch | mittel | Termin mit dem Nutzer vor Sprintstart (V5). |
| Kein Milestone, kein Risk Register, kein QA-Plan seit Sprint 1; Personenzeit offen. | hoch | mittel | Wie in Sprint 12. |

## Dependencies on External Factors

- iPhone-Termin mit dem Nutzer (S10-G).
- Entscheidung zu `simulationskern/050` und L4 (V2).

## Definition of Done for this Sprint

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
- [ ] S13-01, S13-02, S13-03 nacheinander auf `kern.gd` gemergt
- [ ] Live-Kommandos nach Regel 9 geprüft, Abschnitt `log` geschrieben (S13-01)
- [ ] S10-G: Belege und Screenshots in `production/qa/evidence/`, Chromium über das Playwright-Plugin
- [ ] `story_graph.py` zeigt 0 Zyklen (nach V3)
