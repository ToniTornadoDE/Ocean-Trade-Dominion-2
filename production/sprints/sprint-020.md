# Sprint 20 — 2027-09-06 to 2027-09-19

> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Milestone, Risk Register:** fehlen weiter (wie in Sprint 19). Kein Ordner `production/milestones/`: Planung allein nach dem Story-Vorrat. Risiken nur aus dem Sprintinhalt bewertet.
> **QA-Plan:** fehlt. Es gibt nur `production/qa/qa-plan-sprint-001-2026-12-12.md`. Entscheidung nach Empfehlung [A]: `/qa-plan sprint` vor der ersten Story laufen lassen (S20-A8).
> **Planungsmodus:** Eigenständig nach Nutzervorgabe; jede Frage mit der Empfehlung beantwortet. Vorlage `sprint-019.md`.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-15 nach Commit `a3cab55c`: 364 Stories, 7 Epic-Kanten, **0 Zyklen**. Story-Dateien: **336 Complete**, 24 Ready, 4 In Progress, 0 Blocked. Frei: `brennpunkte/017`, `wirtschaft/026`, `host/021`, `simulationskern/044` (Gerät), `fracht/026`, `spielstand/028`, `029`, `weltdaten/011` (alle Gerät). Keine neuen Stories angelegt.
> **Gerätevorgabe:** Der Nutzer will vorerst keine Gerätetests. Gerätestories bekommen keinen Platz in der Kapazität. Höchstens eine optionale Gerätesitzung S20-G am Sprintende. Chromium-Läufe über das Playwright-Plugin `playwright@claude-plugins-official`.

## Sprint Goal

Sprint 20 prüft Brennpunkte und Wirtschaft mit den echten Systemen: Brennpunkte bleiben stabil und folgen dem Schwellenwechsel (`brennpunkte/017`), und eine Ablieferung bucht den Erlös (`wirtschaft/026`). Sobald der technical-director die Kante `wirtschaft/017` → `simulationskern/044` entschieden hat (S20-A1), läuft die Wirtschaft-Kette von `wirtschaft/017` bis `023`: Stichtag, Dispo, Abschnitt, Nachholen, Fork und Regeldatenwechsel.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Keine Szene: Das Ziel ist Logik und Integrationstests, nichts Sichtbares | None: the goal has nothing to run or show |
| Fixture `WP` mit `W1` (`wirtschaft/026`) | exists: `tests/support/fracht/fracht_schiffe_aufbau.gd`, `tests/fixtures/wirtschaft/weltdaten_w1.gd` |
| Netz BM-1 (`brennpunkte/017`, `018`) | exists: `tests/fixtures/brennpunkte_und_massnahmen/bm1_netz.gd` |
| Entscheidung zur Kante `wirtschaft/017` → `simulationskern/044` | **missing**: keine Story baut sie; Aufgabe S20-A1 für den technical-director |

Zum fehlenden Punkt gibt es drei Wege: (1) Der technical-director lockert die Kante und trennt die Messung zu TR-wirtschaft-004 als Prüfpunkt-A-Teil ab (S20-A1, empfohlen). (2) `simulationskern/044` am Gerät messen; das ist ohne iPhone-Sitzung nicht möglich. (3) Das Ziel auf `brennpunkte/017`, `018`, `wirtschaft/026` und `host/021` kürzen. Bleibt S20-A1 aus, gilt Weg 3.

## Offene Entscheidungen

| ID | Frage | Wer |
|----|-------|-----|
| V1 | Kante `wirtschaft/017` → `simulationskern/044`: lockern, und die Messung zu TR-wirtschaft-004 („Messung zu TR-wirtschaft-004“ in `wirtschaft/017`) an Prüfpunkt A verlegen? Daran hängen `wirtschaft/017` bis `023` und `027`. | technical-director (S20-A1); fasst er die Story an, braucht es die Freigabe des Nutzers |
| V1 erledigt | 2026-12-15: Die Kante war ein Zuordnungsfehler. Sie zeigt jetzt auf `simulationskern/047`, die Mess-AC liegt in der neuen Gerätestory `wirtschaft/029` (Option 2 des technical-director, nach Nutzervorgabe die Empfehlung übernommen). `wirtschaft/017` ist frei. | – |
| host/022, host/023 | 2026-12-16: Der Nutzer verzichtet auf die echten Messungen am Gerät. Beide Stories bleiben auf der Annahme aus Sprint 19 geschlossen und fallen aus S20-G. | – |
| V2 | Freigabe des ADR-Nachtrags zu `wert_ersatz` (§8), Entwurf S20-A7 (aus Sprint 19: V4, S19-A6). | Nutzer (nach Entwurf) |
| V3 | Termin für eine optionale Gerätesitzung S20-G. Ohne Termin läuft sie nicht. | Nutzer |

V6 aus Sprint 19 (Ist-Personenzeit) entfällt: Der Nutzer erfasst keine Ist-Stunden je Story.

## Capacity

Wie Sprint 19: 16 h, 20 % Puffer, 12,8 h verfügbar. Geplant sind **9 Story-Dateien, 1 Übertrag, 2 Nachrücker und 8 Aufgaben** in **3 parallelen Bahnen**. Die Stories samt Übertrag summieren sich auf 11,25 h (M-Stories mit 2 h wie in Sprint 18, S je 1 h), die Aufgaben auf 2,6 h, zusammen 13,85 h. **Der Plan liegt 1,05 h über 12,8 h.** S20-09 ist deshalb Nice to Have und fällt zuerst; ohne S20-09 sind es 11,85 h.

`story_granularity` sieht bei `rigor: standard` 6 bis 10 Stories vor. Der Vorrat ohne Gerät ist kleiner: Frei sind nur `brennpunkte/017`, `wirtschaft/026` und `host/021`; `brennpunkte/018` folgt auf 017. Die sieben Wirtschaft-Stories hängen an S20-A1. Der Plan nimmt den ganzen Vorrat und füllt nichts auf.

## Bahnen

Eine Bahn je Dateibereich; keine zwei Bahnen schreiben dieselbe Datei. Die drei Bahnen haben keine Abhängigkeiten untereinander und laufen von Anfang an parallel.

- **Bahn B** (`tests/integration/brennpunkte/**`, `production/qa/evidence/brennpunkte-*`; `src/systeme/brennpunkte/**` nur bei einem Befund): S20-01 → S20-09
- **Bahn W** (`src/systeme/wirtschaft/**`, `tests/unit/wirtschaft/**`, `tests/integration/wirtschaft/**`, dazu `tests/support/`): S20-02 (erster Slot, braucht S20-A1 nicht) → S20-03 (nach S20-A1) → S20-04 → S20-05 → S20-06 → S20-07 → S20-08 → Nachrücker S20-N1, S20-N2. Hart seriell: Alle Wirtschaft-Stories schreiben in `wirtschaft.gd`.
- **Bahn H** (`src/host/**`, `assets/data/stellschrauben/vorgaben.json`): S20-10 nach S20-A3 (Befund B24)
- **Fremde Systeme:** Findet Bahn B oder W einen Fehler in `src/systeme/fracht`, `schiffe`, `liniennetz` oder `engpass`, hält sie an und meldet ihn. Keine Bahn schreibt dort ohne Absprache.
- **Aufgaben** (keine Code-Bahn): S20-A1 im ersten Slot, die übrigen ohne feste Reihenfolge; S20-A8 vor der ersten Story.
- **Gerätesitzung S20-G** (Bahn P, `prototypes/` und Nachweis): optional, am Sprintende, nur mit Termin V3

## Tasks

### Must Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S20-01 | `brennpunkte/017` Integration: liegen bleiben, Schwellenwechsel, aufgelöste Linie | B | godot-gdscript-specialist | 2 h | keine | AC-14, AC-28, AC-29 der Story |
| S20-02 | `wirtschaft/026` Integration: Ablieferung durch Fracht, Schiffe und Liniennetz bucht Erlös | W | godot-gdscript-specialist | 1 h | keine | AC-43 der Story |
| S20-03 | `wirtschaft/017` Ereignis `stichtag`: Planung je Konto, Reihenfolge | W | godot-gdscript-specialist | 1 h | S20-A1, S20-02 (Bahn) | AC-20, AC-22, AC-23; Messung zu TR-wirtschaft-004 nach Entscheidung S20-A1 |

### Should Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S20-04 | `wirtschaft/018` Stichtagssekunde, Dispo-Übergänge und Verlauf ohne Schiffe | W | godot-gdscript-specialist | 1 h | S20-03 | ACs der Story |
| S20-05 | `wirtschaft/019` Abschnitt `wirtschaft` Version 1 schreiben, lesen und kopieren | W | godot-gdscript-specialist | 1 h | S20-03 | ACs der Story |
| S20-06 | `wirtschaft/020` Live gegen Nachholen und Determinismus | W | godot-gdscript-specialist | 1 h | S20-04 | ACs der Story |
| S20-07 | `wirtschaft/022` Fork und Kontrollverlauf | W | godot-gdscript-specialist | 1 h | S20-05 | ACs der Story |
| S20-08 | `wirtschaft/023` Neue Regeldaten-Version beim Laden | W | godot-gdscript-specialist | 1 h | S20-05 | ACs der Story |

### Nice to Have

| ID | Task | Bahn | Owner | Est. | Dependencies | Acceptance Criteria |
|----|------|------|-------|------|--------------|---------------------|
| S20-09 | `brennpunkte/018` Integration: Determinismus über alle Befundarten, headless und Chromium | B | godot-gdscript-specialist | 2 h | S20-01 | AC-23 headless, AC-23 Web in Chromium, Scan; der Safari-Teil von AC-23 nur in S20-G. Ohne S20-G bleibt die Story In Progress. |

### Nachrücker

| ID | Task | Dependencies |
|----|------|--------------|
| S20-N1 | `wirtschaft/021` Nachholen über 101 Tage: 202 Stichtage je Konto | S20-06 |
| S20-N2 | `wirtschaft/027` Integration: Betriebskosten und Kauf mit echtem Schiffe und Reisen | S20-03; vorher Befund B1 klären (`flotte_quelle` null, `kaufpreis` fehlt) |

### Aufgaben (keine Story-Datei)

| ID | Aufgabe | Owner | Est. | Dependencies |
|----|---------|-------|------|--------------|
| S20-A1 | **Vorrang, erster Slot.** Kante `wirtschaft/017` → `simulationskern/044` prüfen (Übertrag S19-A1). Vorschlag: Die Messung zu TR-wirtschaft-004 geht an Prüfpunkt A, die Logik-ACs bleiben in 017. Dabei den Widerspruch klären: `schiffe/033` ist Complete, die Abhängigkeit `simulationskern/044` steht auf Ready. | technical-director | 0,25 h | keine |
| S20-A2 | Kern- und Systembefunde aus Sprint 19 einordnen: B4, B6, B7, B9, B11, B12, B15 (`sprint-019.md`, Abschnitt Sprintende-Befunde). Ergebnis: Story-Vorschläge für `/create-stories`, keine Codeänderung. | technical-director | 0,5 h | keine |
| S20-A3 | Messbefunde entscheiden: Schwellen aus `schiffe/033` (B22), Profil von `fracht_entsteht` in Chromium (B21), `kern_klasse_b.json` im Host und Messbau-Preset (B18), Urteil der Messseite zu `host/020` bei 9,8 Hz (B24, vor S20-10) | technical-director | 0,5 h | keine |
| S20-A4 | GDD-Nachzüge: Schiffe-Übergangstabelle Am Kai → Fährt (B3), Engpass AC-30 Tag 12 gegen 14,7 (B5); dazu die Übertragsaufgaben S19-A3 (Fracht Z. 228), S19-A4 (Wirtschaft), S19-A5 (Brennpunkte AC-8 gegen AC-17). Vorher `git status`; schreibt eine andere Session in `design/gdd/`, anhalten und melden. | general-purpose als game-designer | 0,5 h | keine |
| S20-A5 | Epic Einstieg anlegen und `/create-stories einstieg` vorschlagen, damit `systeme_starten` einen Produktionsaufrufer bekommt (B2, B23); `simulationskern/EPIC.md` („Alle 52 Stories“) und `production/epics/index.md` nachziehen (Übertrag S19-A2) | producer | 0,25 h | keine |
| S20-A6 | `simulationskern/043`: alte Abschnitte „bleibt In Progress“ in den Completion Notes als überholt kennzeichnen (B25) | producer | 0,1 h | keine |
| S20-A7 | ADR-Nachtrag zu `wert_ersatz` (§8) entwerfen, Vorlage für V2 (Übertrag S19-A6). Vorher `git status` in `docs/`. | technical-director | 0,25 h | keine |
| S20-A8 | `/qa-plan sprint` vor der ersten Story; vor Sprintende Smoke-Check und `/team-qa sprint` (Übertrag S19-A11) | qa-lead | 0,25 h | keine |

### Gerätesitzung S20-G (optional, außerhalb der Kapazität, nur mit Termin V3)

Nur wenn der Nutzer eine iPhone-Sitzung ansetzt, am Sprintende: `brennpunkte/018` AC-23 Safari; `simulationskern/044` (Messung Nachholen und Scheibe); `fracht/026` AC-B3; `spielstand/028`, `029`; `weltdaten/011`; dazu die echte Messung `host/020` Safari für Prüfpunkt A. `host/022` und `host/023` brauchen keine Messung am Gerät mehr (Nutzerentscheidung vom 2026-12-16); ihre Annahme aus Sprint 19 gilt. Ohne Termin entfällt S20-G; keine Story des Sprints wartet darauf außer dem Safari-Teil von S20-09.

## Carryover from Previous Sprint

| Task | Reason | New Estimate |
|------|--------|-------------|
| S20-10 `host/021` Rückfallregel `low_processor_usage_mode` (Bahn H) | Hing an `host/020`. Der Bericht sagt „voller Takt“ (Safari angenommen), also schließt `/story-done` die Story laut eigenem AC als „nicht nötig“. Vorher S20-A3 zu Befund B24. Kippt das Urteil, wird sie gebaut (bis 4 h, dann Nachrücker). | 0,25 h |
| `fracht/026` | AC-B3 am Gerät; kein Platz, nur S20-G | Handzeit am Gerät |
| `spielstand/028`, `029` | Gerätenachweis; kein Platz, nur S20-G | Handzeit am Gerät |
| `weltdaten/011` | Messung des Startbudgets am Gerät; kein Platz, nur S20-G | Handzeit am Gerät |

## Reihenfolge und Parallelität

| Slot | Bahn B | Bahn W | Bahn H | Aufgaben |
|------|--------|--------|--------|----------|
| 1 | S20-01 | S20-02 | — | S20-A8, dann S20-A1, S20-A3 |
| 2 | S20-09 | S20-03 (nach S20-A1) | S20-10 (nach S20-A3) | S20-A2, S20-A4, S20-A5, S20-A6, S20-A7 |
| 3 | — | S20-04 → S20-05 | — | — |
| 4 | — | S20-06 → S20-07 → S20-08 | — | — |
| 5 | — | S20-N1, S20-N2 | — | S20-G optional |

Parallel ohne Abhängigkeit und ohne gemeinsame Dateien laufen nur die drei Bahnen gegeneinander: Bahn B (`brennpunkte`-Tests), Bahn W (`wirtschaft`) und Bahn H (`host`). Innerhalb von Bahn W ist alles seriell. 018 und 019 hängen beide nur an 017, schreiben aber beide `wirtschaft.gd`; ebenso 022 und 023 nach 019.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| S20-A1 bleibt aus; sieben Wirtschaft-Stories stehen, der Sprint schrumpft auf vier Stories | mittel | hoch | S20-A1 im ersten Slot; Bahn W beginnt mit S20-02, das nicht daran hängt |
| Fehlende Ziel-Voraussetzung: Entscheidung zur Kante `wirtschaft/017` → `simulationskern/044` (siehe Goal Prerequisites) | mittel | hoch | wie oben; sonst Ziel auf Weg 3 kürzen |
| Der freie Vorrat ohne Gerät ist nach Sprint 20 leer. Offen bleiben dann nur Gerätestories und Stories hinter dem Epic Presentation. | hoch | hoch | S20-A2 und S20-A5 liefern Vorschläge für `/create-stories` (Einstieg, Kern-Befunde); Epics ohne Stories planen |
| Integrationstests mit echten Systemen finden Fehler in Fracht, Schiffe oder Liniennetz | mittel | mittel | anhalten und melden; keine Bahn schreibt in fremde Systemordner |
| `wirtschaft/027` scheitert an `flotte_quelle` null und fehlendem `kaufpreis` (B1) | hoch | mittel | als Nachrücker; vorher B1 klären oder Story-Vorschlag umsetzen |
| Prüfpunkt A ruht auf Annahmen (host/020 Safari, host/022, host/023, Safari-Maximum `fracht/029`) | hoch | mittel | echte Messungen in der ersten iPhone-Sitzung für host/020 und fracht/029; host/022 und host/023 bleiben nach Nutzerentscheidung vom 2026-12-16 ohne Messung; Timer-Sicherung bleibt Pflicht |
| GDD- und ADR-Aufgaben kollidieren mit einer parallelen Session in `design/` und `docs/` | mittel | niedrig | `git status` vorher, anhalten und melden |

## Dependencies on External Factors

- Entscheidung des technical-director zu S20-A1; berührt sie die Story-Datei `wirtschaft/017`, braucht es die Freigabe des Nutzers.
- Optionale iPhone-Sitzung nur mit Termin des Nutzers (V3).
- Freigabe des `wert_ersatz`-Nachtrags durch den Nutzer (V2).

## Ausblick bis MVP

364 Stories, 336 Complete, **28 offen**. Davon hängen 12 am Gerät (`fracht/026`, `spielstand/028`, `029`, `040`, `041`, `042`, `043`, `weltdaten/011`, `simulationskern/044`, `045`, `schiffe/034`, `liniennetz/028`). Weitere 4 hängen am Gerät oder am Epic Presentation (`spielstand/036` bis `039`). Die übrigen 12 plant dieser Sprint ganz.

**Die Zahl taugt nicht mehr als Ausblick.** Nach Sprint 20 ist der Vorrat ohne Gerät leer. Investitionen, Nachweis, Prognose, KI-Reederei und Test-Messung haben ein GDD, aber höchstens eine Modulhülle als Story. Karte, Einstieg, Zeitraffer und Logbuch sowie Presentation haben kein Epic mit Stories. Bei 20 bis 30 Stories je Epic kommen 180 bis 270 Stories dazu, also 8 bis 16 Sprints. Eine belastbare Zahl gibt es erst nach `/create-stories` für diese Epics.

## Definition of Done

- [ ] Must Have erledigt: S20-01, S20-02, S20-03 (nach S20-A1)
- [ ] S20-A1 entschieden und im Plan vermerkt
- [ ] Alle Logic- und Integration-Stories mit grünen Tests; Suite 0 Fehler
- [ ] QA-Plan (`production/qa/qa-plan-sprint-020-*.md`, aus `/qa-plan sprint`), Smoke-Check, `/team-qa sprint` (S20-A8)
- [ ] Keine S1- oder S2-Bugs in den gelieferten Features
- [ ] Designdokumente bei Abweichungen nachgezogen (S20-A4)
- [ ] Retained Screenshot in `production/qa/evidence/` für jede Story mit sichtbarer Änderung (geplant ist keine)
- [ ] `story_graph.py` weiter 0 Zyklen

## Abschluss (2026-12-16)

**Sprintziel erreicht.** Brennpunkte bleiben mit den echten Systemen stabil und folgen dem Schwellenwechsel (`brennpunkte/017`). Eine Ablieferung durch Fracht, Schiffe und Liniennetz bucht den Erlös (`wirtschaft/026`). Nach V1 lief die Wirtschaft-Kette von `wirtschaft/017` bis `023` ganz durch, dazu die Nachrücker `wirtschaft/021` und `027`. Offen bleiben drei Punkte. Erstens ist `brennpunkte/018` In Progress: headless und Chromium bestanden, der Safari-Teil von AC-23 fehlt. Zweitens sind QA-Plan und `/team-qa sprint` nicht gelaufen. Drittens sind die GDD-Nachzüge (S20-A4) nicht gemacht.

- **Bearbeitet und Complete:** **11 Story-Dateien**, gezählt aus dem Status der Story-Dateien zwischen `4bf8e8a0` und `3a2956ea`. Gesamtstand **347 von 365 Complete**, 13 Ready, 5 In Progress, 0 Blocked. Die 365. Datei ist `wirtschaft/029` (Gerätestory, angelegt mit V1).
- **Geplant und Complete (8 von 9):** brennpunkte/017; wirtschaft/026, 017, 018, 019, 020, 022, 023. Nicht Complete: brennpunkte/018 (S20-09, Nice to Have).
- **Nachrücker und Complete (2 von 2):** wirtschaft/021, 027.
- **Übertrag, Complete (1):** host/021, als „nicht nötig“ geschlossen (`d3ab435e`). Grundlage ist der Fall ohne Zeichnen in Chromium nach S20-A3 (B24); Safari bleibt Annahme bis Prüfpunkt A.
- **In Progress (1):** brennpunkte/018. Headless und Chromium bitgleich (`c22239e0`); offen nur der Safari-Teil von AC-23 in einer Gerätesitzung.
- **Im Sprint angelegt (1):** wirtschaft/029 (Ready, Gerät): Messung zu TR-wirtschaft-004, abgetrennt aus `wirtschaft/017` (`60774faa`).
- **Übertragen (Gerät, ohne Platz):** fracht/026, spielstand/028, 029, weltdaten/011 (In Progress); simulationskern/044, schiffe/034, wirtschaft/029 (Ready). Die optionale Gerätesitzung S20-G hatte keinen Termin (V3) und lief nicht.
- **Blockiert:** 0.
- **Fehlerfixes:** Brennpunkte melden Fracht-Ziele auch für Häfen ohne wartende Ladung (`786d35f8`). B1: Wirtschaft liest Flotte und Preise aus dem echten Schiffe und den Weltdaten (`0e83c474`). Ein vom Kern wegen `ereignisse_je_sekunde_max` verschobener Stichtag rechnet jetzt, statt das Konto ohne weiteren Stichtag zu lassen (`bd63a55e`, Befund des technical-director).
- **Entscheidungen:** V1 erledigt (Kante zeigt auf `simulationskern/047`, Mess-AC in `wirtschaft/029`). host/022 und host/023 ohne Gerätemessung (Nutzer 2026-12-16, `ff93a2ad`). V2 und der zweite Nachtrag: beide ADR-0005-Nachträge vom Nutzer freigegeben und übernommen (`3a2956ea`; Entwurf `production/sprints/sprint-020-adr-entwuerfe.md`). V3 ohne Termin.
- **Aufgaben:** erledigt S20-A1, S20-A2 und S20-A3 (`production/sprints/sprint-020-td-befunde.md`), S20-A5 nur im Doku-Teil (Index und Vorschlag `production/sprints/sprint-020-vorschlag-epic-einstieg.md`, `4b108400`; das Epic selbst ist nicht angelegt), S20-A6 (`4b108400`), S20-A7 (`production/sprints/sprint-020-adr-entwuerfe.md`). S20-A8 teilweise: Smoke-Check mit Suite 3312 Fälle grün und Web-Export Exit 0, das Spiel wurde nicht im Browser gestartet; ein Bericht `production/qa/smoke-2026-12-16.md` liegt nicht vor. QA-Plan und `/team-qa sprint` nicht gelaufen. Offen und nach Sprint 21 übertragen: S20-A4 (GDD-Nachzüge in `design/`, nicht angefasst wegen einer parallelen Session), S20-A8 (QA-Plan, `/team-qa`), Epic Einstieg anlegen (Rest von S20-A5).
- **Suite:** zuletzt 3312 Fälle, 0 Fehlschläge (`bd63a55e`; Sprint 19: 3195).
- **Graph:** `story_graph.py --frei` am 2026-12-16 bei `3a2956ea`: 365 Stories, 7 Epic-Kanten, 0 Zyklen. Unaufgelöst wie bisher: `host/018` → Epic Karte, `spielstand/037` → Epic Presentation. Frei sind nur noch brennpunkte/018 und Gerätestories.
- **Commits:** 18, von `4bf8e8a0` (ausschließlich) bis `3a2956ea`.
- **`sprint-status.yaml`:** geprüft, nichts nachgetragen. Alle genannten Stories stehen schon auf `done`: brennpunkte-017, wirtschaft-017 bis -023, -026, -027 und host-021 (Eintrag aus Sprint 19). brennpunkte-018 bleibt `in-progress`.
- **Offen in der DoD:** QA-Plan und `/team-qa sprint`; GDD-Nachzüge (S20-A4). Erfüllt: Must Have, S20-A1, Suite 0 Fehler, 0 Zyklen.
- **Geschwindigkeit:** 11 Story-Dateien (8 geplant, 2 Nachrücker, 1 Übertrag). Danach ist der Vorrat ohne Gerät leer; Sprint 21 lebt von neuen Stories aus den Befunden.

### Sprintende-Befunde

Quelle: Sammelliste ab der Gerätesitzung 2026-12-15 (Commit `a3cab55c`). Befunde, die schon in Sprint 19 eine Nummer hatten, behalten sie; neue zählen ab B26.

| # | Befund | Stand 2026-12-16 | Empfänger |
|---|--------|------------------|-----------|
| B19 | `host/022` Teillauf: 2 von 3 Wechseln mit `visibilitychange_hidden`, 0 `pagehide`, iOS lädt verworfene Tabs neu. | durch Nutzerentscheidung ohne Messung geschlossen (2026-12-16) | keiner; Timer-Sicherung bleibt Pflicht |
| B20 | `host/020`, `host/023`: Safari nicht gemessen; 30-Hz-Deckel bleibt Reserve. | host/023 ohne Messung geschlossen; host/020 Safari offen | Prüfpunkt A (host/020) |
| B21 | `fracht_entsteht`: Chromium Maximum 19 000 µs über `c_max_us` 2000; Safari nur mit 1-ms-Auflösung. | eingeordnet als offenes Risiko (S20-A3), Profil fehlt | Backlog (Fracht-Story „Profil“, nach der Host-Messbau-Story) |
| B22 | `schiffe/033`: `ereignisse_pro_tag` 40,4 gegen 26 000, `anteil_schiffe_pm` 1000 gegen 700. | entschieden (S20-A3): Schwellen bleiben vorläufig, endgültig mit `simulationskern/044` | Prüfpunkt A |
| B23 | `fracht/029` AC-B2: Aufruf des Startwegs im Host fehlt. | offen, gleiche Ursache wie B2 | producer (Epic Einstieg) |
| B24 | `host/020`: Messseite nennt 9,8 Hz mit Zeichnen „voller Takt“; der Fall mit Deckel trennt nichts. | entschieden (S20-A3): Urteil nicht belastbar, host/021 auf den Fall ohne Zeichnen geschlossen | nächste Gerätesitzung (Bezug je Fall ohne `low_processor_mode` messen) |
| B25 | `simulationskern/043`: alte Abschnitte „bleibt In Progress“. | **erledigt** (S20-A6, als überholt gekennzeichnet) | keiner |
| B26 | Commit `786d35f8`: Design-Zeile nennt `design/gdd/brennpunkte.md`, richtig ist `brennpunkte-und-massnahmen.md`. | kein Handlungsbedarf am Commit | producer (falls eine Story-Datei den Pfad trägt) |
| B27 | `brennpunkte/018`: 1000 Lesungen nur nach jedem 50. Ereignis (Laufzeit); Engpass erst nach dem Lauf angelegt. | offen; AC-Abweichung, Safari offen | technical-director (Folge-AC „Engpass entsteht während des Laufs“ nach B28) |
| B28 | Möglicher Fehler: Ein während des Laufs angelegter Stau lässt echte Schiffe `engpass_freigabe_ohne_kai` melden (E steigt, Häfen 3 und 4). | Verdacht, nicht reproduziert | Backlog (Story-Vorschlag Engpass, Vorrang mittel, `sprint-020-td-befunde.md` Teil 3) |
| B29 | Brennpunkte: `takt_teile` des Adapters ist leer, Takt-Brennpunkt mit Schwere 0. | offen, derselbe Befund wie B10 | Backlog (Brennpunkte-Adapter im Host, nach Epic Einstieg) |
| B30 | GDD Wirtschaft: Startsekunden-Regel fehlt (Ablieferung bei +0 zählt nicht, sonst AC-30 980 000 statt 840 000); aus `wirtschaft/020`. | offen | game-designer (GDD-Nachzug, Übertrag S20-A4) |
| B31 | Wirtschaft Code gegen GDD: `fracht_abgeliefert` bucht die Erlöszeile sofort ins Hauptbuch; GDD „Periodennummer“ (Z. ~267) lässt Zeilen erst in Schritt 5 des Stichtags entstehen. AC-31 „41 719 bis 41 732“ gilt nur ohne Ablieferung nach dem letzten Stichtag; aus `wirtschaft/021`. | offen | game-designer und technical-director |
| B32 | `wirtschaft/027`: Ein Stichtag aus der Vergangenheit meldet `wirtschaft_flotte_zeit` und rechnet Betrieb ohne Flotte. Test `HostSysteme.bauen` gegen den echten Kern fehlt. | eingeordnet: so lassen (`sprint-020-adr-entwuerfe.md`, Einordnung); Kern-Invariante als Vorschlag, Vorrang niedrig. Host-Test offen | technical-director (Invariante, Backlog); producer (Host-Test im Epic Einstieg) |
| B1 | Wirtschaft: `flotte_quelle` null im Host, `kaufpreis` fehlt. | **erledigt** in `0e83c474` | keiner |
