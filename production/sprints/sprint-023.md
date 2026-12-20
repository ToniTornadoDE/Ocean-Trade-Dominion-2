# Sprint 23 — 2026-12-21 to 2026-12-27

> **Daten:** echte Kalenderdaten, Sprint höchstens eine Woche (Nutzerentscheidung 2026-12-19). Sprint 22 endete real am 2026-12-20; der Nutzer hat Sprint 23 am 2026-12-20 freigegeben („Ja, Sprint 23“).
> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Milestone, Risk Register:** fehlen weiter. Die Planung folgt allein dem Story-Vorrat; Risiken sind nur aus dem Sprintinhalt bewertet.
> **QA-Plan:** fehlt. Es gibt nur `production/qa/qa-plan-sprint-001-2026-12-12.md`. Entscheidung nach Empfehlung [A]: `/qa-plan sprint` läuft vor der ersten neuen Story (S23-A5).
> **Planungsmodus:** Eigenständig durch den Koordinator nach Nutzervorgabe. Vorlage `sprint-022.md` und `sprint-021.md`.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` nach Commit `d008f77b`: 476 Stories, 7 Epic-Kanten, **0 Zyklen**; Story-Dateien **416 Complete, 60 Ready**. Sofort frei: identitaet/010, identitaet/014, investitionen/002, nachweis/002, nachweis/003, prognose/014, prognose/019, prognose/022, simulationskern/069, spielstand/049, web-plattform/004.
> **Bereits begonnen am 2026-12-20:** simulationskern/069, spielstand/049, prognose/022, web-plattform/004. Sie stehen hier als „In Progress“; ihre Story-Dateien führen noch „Ready“.
> **Gerätevorgabe:** Keine Gerätetests in der Kapazität. Geräteprüfungen am iPhone werden nicht gemessen und als „vom Nutzer am 2026-12-15 als erfolgreich angenommen“ vermerkt. Chromium-Läufe über das Playwright-Plugin `playwright@claude-plugins-official`.
> **Ist-Stunden:** werden nach Nutzervorgabe nicht erfasst.

## Sprint Goal

Sprint 23 baut die Nachweis-Schnittstellen aus ADR-0015 in Kern und Spielstand ein (`simulationskern/069` bis `072`, `spielstand/049`) und führt den Nachweis vom Testgerüst über Modulhülle, Eintrag, Fensterlebenslauf und Zustandsautomat bis zu den Zuständen Gesehen und Im Logbuch (`nachweis/019`, mit `host/028`). Im Host schließen nacheinander `identitaet/010` das Gründungsblatt und `investitionen/002` die Regeldaten der Investitionen an.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Nachweis-Ports aus ADR-0015 (`sichten`, `kontrolle_gestartet`, `besuch_begonnen`, `Wirkung.alter_wert`) | built by `simulationskern/069` |
| `SpeicherPort` mit Zwischenstand-Datensätzen und Versuchsmarke | built by `spielstand/049` |
| Modulhülle des Nachweises und Anmeldung im Produktionsstart | built by `nachweis/003` |
| Schließzeiten des Nachweises als Klasse B mit Lader | exists: `nachweis/001` (Complete) |
| Startbedingung Teil 2 im Einstieg (für `host/028`) | exists: `einstieg/009` (Complete) |
| Gründungsblatt-Szene (für `identitaet/010`, sichtbar) | exists: `src/anzeige/identitaet/gruendungsblatt.tscn`, `src/host/host_gruendung.gd` |
| Lesesicht `wert_kumuliert` der Wirtschaft (für `nachweis/005`) | exists: `wirtschaft/030` (Complete) |
| Sichtbarer Nachweis auf der Karte oder im Logbuch | None: Das Ziel endet bei Zustand und Lesesicht; Karte, Zeitraffer und Logbuch haben noch kein Epic |

## Capacity

Die Stundenkapazität aus Sprint 21 (16 h, 20 % Puffer, 12,8 h) bildet das Tempo nicht mehr ab: Sprint 22 plante 10 Stories mit 17 h und lieferte in zwei Kalendertagen 33 Stories. Sprint 21 lieferte 36 Stories, davon rund zehn Geräte-Stories mit Headless- oder Chromium-Belegen. Der Plan rechnet deshalb in Stories nach Velocity: **rund 30 Stories je Woche** als vorsichtiger Wert, weil Sprint 23 mehr Integration (Host, Kern, Spielstand) und weniger reine Formeln enthält als Sprint 22.

Geplant sind **36 Stories** (17 Must, 13 Should, 6 Could) und 6 Aufgaben. Die Schätzgrößen ergeben 35 h Must, 22 h Should und 13 h Could (S 1 h, M 2 h, L 4 h). Must und Should zusammen sind 30 Stories und entsprechen der Velocity; die Could-Stories rücken nur nach, wenn ihre Bahn frei ist. `story_granularity` sieht bei `rigor: standard` 6 bis 10 Stories vor; der Plan liegt bewusst darüber, weil die gemessene Velocity das Dreifache trägt.

## Bahnen

Eine Bahn je Dateibereich; keine zwei Bahnen schreiben dieselbe Datei. Innerhalb jeder Bahn ist alles seriell.

| Bahn | Dateibereich | Stories in Reihenfolge |
|------|--------------|------------------------|
| **K** Kern | `src/kern/**`, `tests/unit/simulationskern/**`, `tests/integration/simulationskern/**` | simulationskern/069 (läuft) → 070 → 072 → 071 (071 erst nach spielstand/049) |
| **S** Spielstand | `src/spielstand/**`, `tests/**/spielstand/**` | spielstand/049 (läuft); danach frei für Bahn K bei 071, die `src/spielstand/` im Platz mitändert |
| **H** Host | `src/host/host.gd`, `src/host/host_start.gd`, `tests/integration/host/**` | nachweis/003 → host/028 → identitaet/010 → investitionen/002 → identitaet/011 (Should) |
| **N** Nachweis-Zustand | `src/systeme/nachweis/**` außer der Formeldatei, `tests/**/nachweis/**` außer den Formeltests | nachweis/002 → 005 → 006 (nach 003) → 008 → 009 → 004 → 018 → 019 (nach host/028 und 069); danach 007 (nach 070), 015 (Could) |
| **F** Nachweis-Formeln | die Formeldatei des Nachweises und ihre Tests (Name laut Abschnitt Files der Story) | nach nachweis/002 und 005: 010 → 013 (nach 004) → 011 → 014 (nach 009) → 012 (Could) |
| **P** Prognose | `src/systeme/prognose/**`, `tests/**/prognose/**` | prognose/022 (läuft) → 014 → 019 → 017 (Could) → 018 (Could) |
| **W** Web und Eingabe | `src/host/web*`, Web-Shell, `src/anzeige/identitaet/**` | web-plattform/004 (läuft) → identitaet/014 (nach identitaet/010, falls beide die Gründungsblatt-Szene ändern) |
| **I** Investitionen | `src/systeme/investitionen/**`, `tests/**/investitionen/**` | nach investitionen/002 (Bahn H): 003 → 004 → 006 (Could) → 005 (Could) |
| **D** Doku | `docs/architecture/**`, `production/epics/messung/**`, `production/qa/**` | S23-A1 bis S23-A6 |

- **Host nacheinander:** `nachweis/003`, `host/028`, `identitaet/010` und `investitionen/002` ändern alle `src/host/host.gd`. Sie laufen nur in Bahn H, eine nach der anderen. `nachweis/003` steht vorn, weil es auf der kritischen Kette liegt.
- **Bahnen N und F:** Beide schreiben unter `src/systeme/nachweis/`. Die Trennung gilt nur, wenn die Formel-Stories eine eigene Datei bekommen; nennt eine Story im Abschnitt Files dieselbe Datei wie Bahn N, rückt sie in Bahn N.
- **Gemeinsame Verwaltungsdateien:** `production/sprint-status.yaml` und die EPIC.md-Tabellen schreibt nur `/story-done`, eine Story nach der anderen.
- **Fremde Systeme:** Findet eine Bahn einen Fehler in einem System außerhalb ihres Bereichs, hält sie an und meldet ihn.

## Kritische Kette

1. `simulationskern/069` → `070` → `nachweis/007`
2. `simulationskern/069` und `spielstand/049` → `072` → `071`
3. `nachweis/003` → `host/028` → `nachweis/019`
4. `nachweis/002` → `005` → `008` → `009` → `018` → `019` (mit `006` nach `003` und `004` vor `018`)

Kette 4 ist die längste: acht Stories seriell in Bahn N. Bei der Geschwindigkeit von Sprint 22 sind das zwei bis drei Arbeitstage.

## Tasks

### Must Have (Critical Path)

| ID | Task | Bahn | Agent/Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------------|------|--------------|---------------------|
| S23-01 | `simulationskern/069` Port-Erweiterung Nachweis (läuft) | K | godot-gdscript-specialist | 2 h | – | ACs der Story |
| S23-02 | `spielstand/049` `SpeicherPort` mit Zwischenständen und Versuchsmarke (läuft) | S | godot-gdscript-specialist | 2 h | – | ACs der Story |
| S23-03 | `simulationskern/070` Fachsysteme setzen `Wirkung.alter_wert`, kein Eingriff bucht Erlös | K | godot-gdscript-specialist | 2 h | S23-01 | ACs der Story |
| S23-04 | `simulationskern/072` Kontrollversuch zählt erst mit bestätigter Marke | K | godot-gdscript-specialist | 2 h | S23-01, S23-02 | ACs der Story |
| S23-05 | `simulationskern/071` Kontrollverwaltung im Platz und Zwischenstand-Datensätze | K | godot-gdscript-specialist | 4 h | S23-01, S23-02, S23-04 (Bahn) | ACs der Story |
| S23-06 | `nachweis/003` Modulhülle, `NachweisPort` und Anmeldung durch den Host | H | godot-gdscript-specialist | 2 h | – | ACs der Story |
| S23-07 | `host/028` Host leitet `nachweis_folge_begonnen` weiter und bindet `gesehen` an den Einstieg | H | godot-gdscript-specialist | 1 h | S23-06 | ACs der Story |
| S23-08 | `identitaet/010` Gründungsblatt an Host und Einstieg anschließen | H | godot-gdscript-specialist | 2 h | S23-07 (Bahn, `host.gd`) | ACs der Story; Screenshot aus Chromium in `production/qa/evidence/` |
| S23-09 | `investitionen/002` Regeldaten-Abschnitt `investitionen` laden und prüfen | H | godot-gdscript-specialist | 2 h | S23-08 (Bahn, `host.gd`) | ACs der Story |
| S23-10 | `nachweis/002` Testgerüst NW-1 und Doubles | N | godot-gdscript-specialist | 2 h | – | ACs der Story |
| S23-11 | `nachweis/005` Messwerte eines Verlaufs mit `messwerte_lesen` | N | godot-gdscript-specialist | 2 h | S23-10 | ACs der Story |
| S23-12 | `nachweis/006` Eintrag bei Annahme eines Eingriffs und Kontrollaufträge | N | godot-gdscript-specialist | 2 h | S23-06, S23-10 | ACs der Story |
| S23-13 | `nachweis/008` Fensterlebenslauf und Sichern des Hauptwerts | N | godot-gdscript-specialist | 2 h | S23-11, S23-12 | ACs der Story |
| S23-14 | `nachweis/009` Werte am Halt, „nicht ermittelt“ und Freigabe je Fenster | N | godot-gdscript-specialist | 2 h | S23-13 | ACs der Story |
| S23-15 | `nachweis/004` Stellschrauben des Nachweises als Klasse B | N | godot-gdscript-specialist | 2 h | S23-06 | ACs der Story |
| S23-16 | `nachweis/018` Zustandsautomat bis Bereit und Halten von `nachweis_fenster_max` Fenstern | N | godot-gdscript-specialist | 2 h | S23-14, S23-15, S23-01 | ACs der Story |
| S23-17 | `nachweis/019` Zustände Gesehen und Im Logbuch | N | godot-gdscript-specialist | 2 h | S23-16, S23-07, S23-01 | ACs der Story |

### Should Have

| ID | Task | Bahn | Agent/Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------------|------|--------------|---------------------|
| S23-18 | `prognose/022` Forks eines Laufs werden nach `lauf_verwerfen` und Abschluss frei (läuft) | P | godot-gdscript-specialist | 2 h | – | ACs der Story |
| S23-19 | `web-plattform/004` Schriftfaktor `schrift_faktor_pm` und `schrift_system_lesbar` (läuft) | W | godot-gdscript-specialist | 1 h | – | ACs der Story |
| S23-20 | `nachweis/007` Alter Wert und `erl_ti` im Eintrag | N | godot-gdscript-specialist | 1 h | S23-12, S23-03 | ACs der Story |
| S23-21 | `nachweis/010` Formeln `fenster_delta`, Ergebnis, Rest und `basis` | F | godot-gdscript-specialist | 2 h | S23-10, S23-11 | ACs der Story |
| S23-22 | `nachweis/013` Formel `erklaerwert_rang` | F | godot-gdscript-specialist | 2 h | S23-15, S23-21 | ACs der Story |
| S23-23 | `nachweis/011` Formeln `stufe`, `vergleich` und Messpunkt für `sp` | F | godot-gdscript-specialist | 2 h | S23-21 | ACs der Story |
| S23-24 | `nachweis/014` `wert_gueltig` und Grund „Wert ungültig“ | F | godot-gdscript-specialist | 1 h | S23-14, S23-22 | ACs der Story |
| S23-25 | `prognose/014` Abschlüsse begrenzen und verwerfen | P | godot-gdscript-specialist | 1 h | S23-18 (Bahn) | ACs der Story |
| S23-26 | `prognose/019` Determinismus und keine Wirkung nach außen | P | godot-gdscript-specialist | 2 h | S23-25 (Bahn) | ACs der Story |
| S23-27 | `identitaet/014` Namensfeld mit Bildschirmtastatur und Blatt über der Tastatur | W | ui-programmer | 2 h | S23-19 (Bahn); nach S23-08, falls dieselbe Szene | ACs der Story; Chromium-Screenshot; iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| S23-28 | `identitaet/011` Abbrechen und die Wege über „neue Welt“ | H | godot-gdscript-specialist | 2 h | S23-08, S23-09 (Bahn) | ACs der Story; Screenshot |
| S23-29 | `investitionen/003` Formeln `kaufpreis_von`, `region_preis` und Stilmaß `hub_pm` | I | godot-gdscript-specialist | 2 h | S23-09 | ACs der Story |
| S23-30 | `investitionen/004` Ziel-Doubles, Aufrufprotokoll und Fixtures | I | godot-gdscript-specialist | 2 h | S23-09, S23-29 (Bahn) | ACs der Story |

### Nice to Have (Could)

| ID | Task | Bahn | Agent/Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------------|------|--------------|---------------------|
| S23-31 | `prognose/017` Stehende Strichelung (`strich_m`) | P | godot-gdscript-specialist | 2 h | S23-25 | ACs der Story |
| S23-32 | `prognose/018` Gleiche Forks und ungültiger Messpunkt | P | godot-gdscript-specialist | 1 h | S23-31 | ACs der Story |
| S23-33 | `nachweis/012` Prognose-Ablage beim Fertigstellen lesen | F | godot-gdscript-specialist | 2 h | S23-23 | ACs der Story |
| S23-34 | `nachweis/015` Fertigstellen eines Fensters: Ergebnisse, Rest-Karte, „zusammen“ | N | godot-gdscript-specialist | 2 h | S23-14, S23-33 und weitere laut Story | ACs der Story |
| S23-35 | `investitionen/006` Startzustand nach Regel 15 | I | godot-gdscript-specialist | 2 h | S23-09, S23-29 und weitere laut Story | ACs der Story |
| S23-36 | `investitionen/005` Kommando `schiff_kaufen` und gemeinsamer Kaufrahmen | I | godot-gdscript-specialist | 4 h | S23-29, S23-30 | ACs der Story |

### Aufgaben (keine Story-Datei)

| ID | Aufgabe | Priorität | Owner | Est. | Dependencies |
|----|---------|-----------|-------|------|--------------|
| S23-A1 | `/story-readiness` für die am 2026-12-20 angelegten Stories, jeweils vor ihrem Start (nachweis/002 bis 029, investitionen/002 bis 017, simulationskern/069 bis 072, spielstand/049, host/028, prognose/022, web-plattform/004); Manifest Version gegen das Manifest vom 2026-12-20 prüfen | Should | qa-lead | 0,5 h | – |
| S23-A2 | Rest des Control Manifests: Prüfschritte 5.5 und 5.6 für ADR-0009, ADR-0010 und ADR-0012 nachholen (Übertrag aus Sprint 21 und 22) | Should | technical-director | 0,5 h | – |
| S23-A3 | Epic Test-Messung mit `/create-stories messung` in Stories zerlegen; das Epic hat noch keine Story | Should | producer | 0,5 h | – |
| S23-A4 | ADR-0015: Zeile „Depends On“ nachziehen (nennt noch die vorläufige Formel `log_beginn` und simulationskern/055 AC-B7 als offen) | Could | technical-director | 0,25 h | – |
| S23-A5 | `/qa-plan sprint` vor der ersten neuen Story; vor Sprintende Smoke-Check mit Bericht `production/qa/smoke-[Datum].md` | Should | qa-lead | 0,5 h | – |
| S23-A6 | Restlichen MVP-Umfang zerlegen: `/create-stories ki` (KI-Reederei hat nur die Modulhülle) und `/create-epics` für Karte und Netzdarstellung, Zeitraffer/Rückkehr/Logbuch und Entscheidungs-Oberfläche | Could | producer | 1 h | – |

## Carryover from Previous Sprint

| Task | Reason | New Estimate |
|------|--------|-------------|
| – | Sprint 22 schloss alle 10 geplanten Stories und 23 Nachrücker ab; kein Story-Übertrag | – |
| Control-Manifest-Rest (ADR-0009, 0010, 0012) | seit Sprint 21 offen | S23-A2, 0,5 h |
| QA-Plan und Smoke-Check | seit Sprint 21 nicht gelaufen | S23-A5, 0,5 h |

## Reihenfolge und Parallelität

| Slot | K | S | H | N | F | P | W | I | D |
|------|---|---|---|---|---|---|---|---|---|
| 1 | 069 | 049 | nachweis/003 | nachweis/002 | – | 022 | web/004 | – | A5, A1 |
| 2 | 070 | – | host/028 | 005, 006 | 010 | 014 | – | – | A2 |
| 3 | 072 | – | identitaet/010 | 008, 009 | 011 | 019 | identitaet/014 | – | A3 |
| 4 | 071 | – | investitionen/002 | 004, 018 | 013, 014 | 017 | – | – | A4 |
| 5 | – | – | identitaet/011 | 019, 007 | 012 | 018 | – | 003, 004 | A6 |
| 6 | – | – | – | 015 | – | – | – | 006, 005 | A5 (Smoke) |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Bahn H ist ein Flaschenhals: vier Stories nacheinander in `host.gd` | hoch | mittel | `nachweis/003` zuerst; `identitaet/010` und `investitionen/002` rücken erst danach; investitionen/003 und 004 warten nur auf 002 |
| `simulationskern/071` (L) ändert Kern und Platz zugleich und kollidiert mit Bahn S | mittel | hoch | 071 erst nach Abschluss von spielstand/049; Bahn S ist danach leer |
| Bahnen N und F schreiben in denselben Ordner | mittel | mittel | Datei laut Abschnitt Files prüfen; bei Überschneidung rückt die Story in Bahn N |
| Die neuen Stories sind noch nicht über `/story-readiness` gelaufen | hoch | mittel | S23-A1 vor jedem Start |
| `investitionen/002` warnte bei der Anlage vor ungesicherten Änderungen in `src/host/host.gd` | niedrig | mittel | `git status` vor dem Start; heute ist `host.gd` sauber |
| Parallele Sessions schreiben in dieselben Dateien | mittel | mittel | vor jedem Commit `git log -5 --oneline` und `git status`; bei Überschneidung anhalten und melden |
| Prüfpunkt A ruht weiter auf Annahmen statt Gerätemessungen | hoch | mittel | Nutzervorgabe: iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen; `prognose/021` (Messung an Prüfpunkt A) bleibt außerhalb dieses Sprints |

## Dependencies on External Factors

- Keine Nutzerentscheidung offen. Gerätesitzungen finden nach Nutzervorgabe nicht statt.

## Ausblick bis MVP

**Restmenge.** Offen sind 60 Ready-Stories im MVP-Umfang. Noch ohne Stories sind fünf MVP-Systeme aus `design/gdd/systems-index.md`: KI-Reederei (49 ACs im GDD, nur die Modulhülle als Story), Test-Messung (29 ACs), Karte und Netzdarstellung (44 ACs), Zeitraffer/Rückkehr/Logbuch (38 ACs) und Entscheidungs-Oberfläche (48 ACs); für die letzten drei fehlt sogar das Epic. Bei den zuletzt zerlegten Epics kamen 0,36 bis 0,64 Stories auf ein AC (Nachweis 29 zu 80, Prognose 22 zu 52, Investitionen 17 zu 37, Identität 14 zu 22). Mit 0,45 ergeben 208 ACs etwa 95 weitere Stories, als Spanne 75 bis 130. Die Restmenge liegt damit bei rund 155 Stories (135 bis 190).

**Velocity.** Sprint 21 lieferte 36 Stories, Sprint 22 33 Stories. Für die Schätzung gelten 30 Stories je Wochensprint, weil die übrigen Systeme UI-lastig sind: Jede sichtbare Story braucht einen Screenshot als Beleg, und die Zerlegung mit `/create-epics` und `/create-stories` kostet zusätzlich Zeit.

**Schätzung.** Mit Sprint 23 sind noch **5 bis 7 Sprints** bis zum MVP-Ziel nötig, also bis etwa Sprint 27 bis 29 (Ende Januar bis Mitte Februar 2027). Sprint 23 und 24 tragen Nachweis, Investitionen und den Rest der Prognose. Ab Sprint 25 folgen KI-Reederei, Test-Messung und die drei UI-Systeme. Die Spanne wird erst belastbar, wenn die fünf Systeme in Stories zerlegt sind (S23-A3, S23-A6).

## Definition of Done

- [ ] Must Have erledigt: S23-01 bis S23-17
- [ ] Alle Logic- und Integration-Stories mit grünen Tests; volle Suite vor jedem Commit grün
- [ ] Jede Story mit unabhängigem Review (`caveman:cavecrew-reviewer`), Befunde behoben
- [ ] QA-Plan (`production/qa/qa-plan-sprint-023-*.md`, aus `/qa-plan sprint`) und Smoke-Check mit Bericht (S23-A5)
- [ ] Retained Screenshot aus Chromium in `production/qa/evidence/` für jede Story mit sichtbarer Änderung (`identitaet/010`, `011`, `014`)
- [ ] Geräteprüfungen als „nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen“ vermerkt
- [ ] Keine S1- oder S2-Bugs in den gelieferten Features
- [ ] Designdokumente bei Abweichungen nachgezogen
- [ ] `story_graph.py` weiter 0 Zyklen
