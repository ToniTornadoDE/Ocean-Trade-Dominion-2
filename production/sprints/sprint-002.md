# Sprint 2 — 2026-12-28 to 2027-01-10

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert. Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant (Concern 8 des Gate-Checks, angenommen).
> **Risk Register:** Es gibt kein Risk Register. Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 und aus `production/gate-checks/gate-check-production-2026-12-12.md` abgeleitet.
> **QA Plan:** Für Sprint 2 gibt es noch keinen QA-Plan. Phase-5-Antwort war [A]: `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Schwelle 0,4 h je Story: nicht messbar.** Die Accepted Risks des Gate-Checks verlangen vor der Planung von Sprint 2 eine Entscheidung über den Umfang, falls die gemessene Personenzeit nach Sprint 1 über 0,4 h je Story liegt. Diese Messung liegt nicht vor: `production/hours.md` hat keine Zeile für die Umsetzung von Sprint 1, und `/code-review` und `/story-done` der zehn Stories stehen noch aus. Die zehn Commits liegen am 2026-12-12 zwischen 22:56 und 23:21 Uhr, also vor dem Setup-Ende am 2026-12-13 und im Topf Setup. Das Commit-Fenster von rund 25 Minuten für 10 Stories ist eine Untergrenze und keine Messung. **Die Schwelle gilt deshalb nicht als bestanden.** Die Entscheidung ist Vorbedingung V1 unten und muss vor dem Sprintstart am 2026-12-28 fallen.

## Sprint Goal

Sprint 2 baut das Preset `testbau` mit Testgerüst-Szene und bereitet den WebKit-Rollback-Spike (Spielstand 001 bis 003) so weit vor, dass nur noch die Handversuche am iPhone fehlen, und führt die Foundation von Host und Simulationskern in Abhängigkeitsreihenfolge weiter (Versionskennung, Fakes).

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Bedingung aus den Accepted Risks des Gate-Checks vom 2026-12-12 | Nutzer |
| V2 | `/story-done` für `host/story-001` vor dem Start von S2-01 und `/story-done` für `simulationskern/story-005` vor dem Start von S2-06 und S2-08; für S2-10 zusätzlich `simulationskern/story-008`. | Die Abhängigkeiten dieser Stories stehen auf In Progress; `/story-readiness` sieht sie sonst als nicht erfüllt. | — (Reihenfolge im Plan) |
| V3 | Die Schnittstelle für die sichtbaren Fristen (`journal_frist_ms`, `platz_frist_ms`, `nachhol_sicherung_s`; Nachtrag zu ADR-0003 und ADR-0001) ist vor `host/story-014` entschieden. | Concern 3 des Gate-Checks. `host/story-014` ist in diesem Sprint nicht eingeplant; die Vorbedingung gilt für jeden späteren Sprint, der sie aufnimmt. | Nutzer mit technical-director |
| V4 | Ein iPhone mit Safari ist für die Handversuche von S2-03 und S2-04 erreichbar, und ein Termin dafür steht. | Ohne Gerät erreichen S2-03 und S2-04 nicht Complete. | Nutzer |

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Preset `testbau` in `export_presets.cfg` mit Hauptszene `tests/web/testgeruest_web.tscn` | built by host-002 (S2-01) |
| Web-Exportvorlagen Godot 4.7.2 ohne Threads | exists (`.godot-sdk/editor_data/export_templates/4.7.2.stable/web_nothreads_release.zip` und `web_nothreads_debug.zip`) |
| Rollback-Szene `tests/web/testgeruest_rollback.tscn` und Brücken-Skript `tests/web/rollback_bruecke.js` | built by spielstand-001 (S2-02) |
| Server für das Versuchsprotokoll mit HTTPS-Auslieferung unter `tools/versuchsprotokoll-server/` | built by spielstand-001 (S2-02) |
| HTTPS-Zertifikat für das Heimnetz (Godot-Web braucht einen Secure Context) | exists als Spike-Vorlage unter `prototypes/simulationskern-spike3-2026-11-09/cert`; ob es noch gilt und wiederverwendet werden darf, ist nicht geprüft |
| iPhone mit Safari für die Handversuche (Fall A: 50 Versuche, Fall B: 20 Versuche mit Wegwischen) | **missing** — externes Gerät, kein Projektartefakt; siehe Risiken und V4 |

Die Foundation-Stories S2-05 bis S2-10 sind Logik und Konfiguration. Sie haben nichts zu zeigen außer Tests und Smoke-Berichten.

## Capacity

Die Kapazität ist wie in Sprint 1 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. Die Spielstand-Spikes bekommen mehr, weil sie Handversuche des Nutzers am Gerät enthalten; Spike 3 brauchte dafür rund 70 Minuten.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Carryover + Must Have + Should Have): **12,0 h** erwartet
  - Carryover: 10 × 0,25 h = 2,5 h für `/code-review` und `/story-done`
  - Must Have: 7,5 h
  - Should Have: 2,0 h
- Nice to Have: 2,0 h, nur aus dem Puffer und nur, wenn Must und Should fertig sind
- Neue Stories: 10, am oberen Rand von `story_granularity: balanced` (6 bis 10)

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge. Zuerst schließen die Carryover-Stories ab, die als Vorgänger gebraucht werden (V2). Danach kommt der kritische Pfad host-002 → spielstand-001 → 002 → 003, weil er am Gerät hängt und am längsten ist. Die gerätefreien Teile der drei Spike-Stories laufen in der ersten Woche, damit die Handversuche am iPhone in der zweiten Woche Platz haben.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S2-01 | **Kritischer Pfad.** Export-Preset Testbau mit Testgerüst-Szene — `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md` | devops-engineer | 1 h | host-001 (Carryover, `/story-done` zuerst) | Drittes Web-Preset „Testbau“ mit Feature-Tag `testbau`, ohne `messbau`, Single-Thread-Optionen wie host-001; Hauptszene `tests/web/testgeruest_web.tscn` gibt „Testgerüst bereit“ aus; nur dieses Preset nimmt `tests/web/` auf, Spieler und Messbau schließen `tests/` aus (Test liest die Preset-Datei); headless Export mit Exit-Code 0. Evidenz: `production/qa/smoke-[Datum].md` (ADVISORY) |
| S2-02 | **Kritischer Pfad.** Spike-Aufbau: Rollback-Szene im Testbau und Versuchsprotokoll — `production/epics/spielstand/story-001-testbau-aufbau.md` | godot-specialist | 1 h | S2-01 | **Gerätefrei:** Rollback-Szene unter `tests/web/` startet über einen Startparameter aus der Platzhalter-Szene; eigene IndexedDB (nicht `/userfs`), alter Block mit gültiger Datenprüfsumme in Platz A; Server unter `tools/versuchsprotokoll-server/` schreibt das Protokoll je Versuch in eine Datei und liefert über HTTPS aus; Chromium über das Playwright-Plugin lädt die Szene ohne Fehler (Screenshot). **Gerät:** Der Export öffnet sich über HTTPS am iPhone. Evidenz: `production/qa/evidence/spielstand-webkit-rollback-aufbau.md` |
| S2-03 | **Kritischer Pfad.** Spike Fall A, ausdrücklicher Abbruch — `production/epics/spielstand/story-002-rollback-fall-a.md` | godot-specialist | 1,5 h | S2-02 | **Gerätefrei:** Funktion für Fall A im Brücken-Skript (Wächter und Block von rund 1 MB in mehreren `put`-Aufrufen, `tx.abort()`, neue Transaktion liest Platz A); Versuchsschleife mit Zähler, der vor dem nächsten Versuch an den Server geht; Probelauf in Chromium. **Gerät (Risiko):** 50 von 50 Versuchen in Safari ergeben den alten Block bytegleich und den Wächter unverändert; Beleg mit Gerät, iOS- und Safari-Version, Datum und Protokoll. Evidenz: `production/qa/evidence/spielstand-webkit-rollback-fall-a.md` |
| S2-04 | **Kritischer Pfad.** Spike Fall B, harter Abbruch, und Auswertung — `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` | godot-specialist | 2 h | S2-03 | **Gerätefrei:** Skript für ein Platzschreiben von rund 5 MB mit Startzeitpunkt im Protokoll, Anleitung für den Handversuch, Protokoll- und Auswertungsvorlage für beide Fälle. **Gerät (Risiko):** 20 von 20 Versuchen mit Wegwischen von Safari ergeben den alten oder neuen Block mit gültiger Datenprüfsumme, nie eine Mischung; Beobachtung zum zweiten Tab hinter einer hängenden Transaktion; Auswertung mit „bestanden“ oder „Befund“. Bei „Befund“ meldet `/dev-story` dem Nutzer, dass ADR-0002 erneut geöffnet werden muss. Evidenz: `production/qa/evidence/spielstand-webkit-rollback-fall-b.md` |
| S2-05 | Versionskennung im Export setzen — `production/epics/host/story-003-build-kennung-im-export.md` | devops-engineer | 1 h | host-001 (Carryover), S2-01 | Alle drei Presets setzen beim Export eine Kennung von höchstens 32 Byte UTF-8; der gewählte Weg steht in `production/qa/evidence/host-build-kennung-evidence.md` mit dem Vermerk „Eingabe für die ADR Build und Auslieferung“; ein Exportlauf zeigt den Wert im exportierten Projekt. Evidenz: `production/qa/smoke-[Datum].md` (ADVISORY) |
| S2-06 | Fakes `FakeUhr`, `FakeScheibe`, `FakeSichtbarkeit` — `production/epics/simulationskern/story-009-fakes-uhr-scheibe-sichtbarkeit.md` | godot-gdscript-specialist | 1 h | simulationskern-005 (Carryover) | ADR-0008 §3: `FakeUhr` mit gesetzter Sekunde und Sprüngen vorwärts, rückwärts und auf −1 und 2^33; `FakeScheibe` mit virtueller Zeit, festem Budget und einstellbarer Drosselung, zwei gleiche Läufe enden an denselben Ereignissen; `FakeSichtbarkeit` ohne Host; je Modus ein Test. Test: `tests/unit/simulationskern/simulationskern_fakes_uhr_scheibe_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S2-07 | Host-Eingänge Zeitzonen-Versatz und Build-Kennung — `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md` | godot-gdscript-specialist | 1 h | S2-05, host-004 (Carryover) | `HostEingaenge.zeitzone_versatz_s()` liefert im Web `-getTimezoneOffset() · 60` (+120 min → −7 200 s, −60 min → +3 600 s); fehlender oder unsinniger Wert ergibt 0; `build_kennung()` liefert höchstens 32 Byte oder leeren Text; JS- und Kennungsquelle injizierbar. **Diese Story entscheidet die Zeitzonenquelle** (offener Punkt: ADR-0003 §3 nennt `Time.get_time_zone_from_system()`, TR-messung-002 und ADR-0002 §6 nennen `Date.getTimezoneOffset`; die Story folgt dem TR). Test: `tests/unit/host/host_eingaenge_test.gd` |
| S2-08 | `FakeSpeicher` mit Fehlermodi — `production/epics/simulationskern/story-010-fake-speicher.md` | godot-gdscript-specialist | 1 h | simulationskern-005 (Carryover) | ADR-0008 §3: Modi normal, scheitern, nie antworten, verspätet bestätigen, Platz beschädigen je Aufruf einstellbar; zwei Kern-Instanzen teilen einen Fake und sehen die höhere Generation; Journal mit Log-Index und Generation; je Modus ein Test mit Gegenprobe. Test: `tests/unit/simulationskern/simulationskern_fake_speicher_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S2-09 | Ganzzahl-Parser und Zahlen-Grammatik — `production/epics/weltdaten/story-001-ganzzahl-parser.md` | godot-gdscript-specialist | 1 h | keine | GDD Weltdaten Regel 6, AC-14 und ADR-0004 AC-RD-06: gültige und ungültige Schreibweisen wie in der Story, Grenzen ±2^63 bitgleich, Felder mit `_milli`, nie gerundet; Architektur-Scan von `src/welt/ganzzahl.gd` findet 0 Aufrufe von `to_float`, `to_int`, `float(` und `int(`. Test: `tests/unit/weltdaten/weltdaten_ganzzahl_test.gd` |
| S2-10 | Testsysteme und KI-Stub — `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` | godot-gdscript-specialist | 1 h | simulationskern-008 (Carryover), S2-06 | `TestSystemTermine` plant Ereignisse und schreibt/liest einen Abschnitt über den Wertbaum; `TestSystemKommandos` lehnt A mit Grund ab und nimmt B mit `Wirkung` an; `KiStub` mit höchstens einem Kommando je Zug und Eingriffs-ID 0; Anmeldung über `Kern.modul_registrieren` in Systemordnung mit Leerstubs. Test: `tests/unit/simulationskern/simulationskern_testsysteme_test.gd` |

Bewusst nicht eingeplant:

- Host 020, 022, 023; Spielstand 040 bis 043; Schiffe 033, 034; Wirtschaft 017 warten auf das iPhone (Vorgabe für diesen Sprint).
- Spielstand ab Story 004: Story 003 ist das Gate des Epics; alle weiteren Stories setzen „bestanden“ voraus.
- `host/story-014`: wartet auf V3 und hängt außerdem an `host/story-013`, die noch nicht erreichbar ist.
- Weiter in Abhängigkeitsreihenfolge erreichbar, aber über dem Band von 10 Stories: Simulationskern 013, 014, 016, 022 sowie Weltdaten 002 und 006. Sie sind die ersten Kandidaten für Sprint 3 oder für ein `/sprint-plan update`, falls Kapazität frei wird.

## Carryover from Previous Sprint

Alle zehn Stories aus Sprint 1 sind committet, die Suite läuft grün (129 Tests). Sie stehen auf In Progress, weil `/code-review` und `/story-done` fehlen. Die neue Schätzung ist die Personenzeit für Review und Abschluss, nicht für Umsetzung. Die ersten vier Zeilen sind Vorgänger von Sprint-2-Stories und schließen zuerst ab (V2).

| Task | Reason | New Estimate |
|------|--------|-------------|
| host-001 — Export-Presets Spieler und Messbau (`production/epics/host/story-001-export-presets-spieler-messbau.md`) | `/code-review` und `/story-done` offen; Vorgänger von S2-01 und S2-05 | 0,25 h |
| simulationskern-005 — Ports `UhrPort`, `ScheibenPort`, `SpeicherPort` (`production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md`) | wie oben; Vorgänger von S2-06 und S2-08 | 0,25 h |
| simulationskern-008 — Basisklasse `Fachsystem`, Systemordnung, `modul_registrieren` (`production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`) | wie oben; Vorgänger von S2-10 | 0,25 h |
| host-004 — `HostUhr` (`production/epics/host/story-004-host-uhr.md`) | wie oben; Vorgänger von S2-07 | 0,25 h |
| simulationskern-006 — Ports Kommando, Prognose, Lesesicht, Ereignisstrom, Nachweis (`production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`) | `/code-review` und `/story-done` offen | 0,25 h |
| simulationskern-007 — `KernEinstellungen` (`production/epics/simulationskern/story-007-kern-einstellungen.md`) | wie oben | 0,25 h |
| simulationskern-001 — Wertbaum-Kodierer (`production/epics/simulationskern/story-001-wertbaum-kodierer.md`) | wie oben | 0,25 h |
| simulationskern-002 — Festkomma-Arithmetik (`production/epics/simulationskern/story-002-festkomma-arithmetik.md`) | wie oben | 0,25 h |
| simulationskern-003 — Zufall: `zufall_wert`, `zufall_bereich` (`production/epics/simulationskern/story-003-zufall-wert-und-bereich.md`) | wie oben | 0,25 h |
| simulationskern-004 — Zufall: Ziehungsindex (`production/epics/simulationskern/story-004-zufall-index-pruefung.md`) | wie oben | 0,25 h |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Die Schwelle von 0,4 h je Story ist nicht gemessen (V1). Liegt die Ist-Zeit darüber, war die Planung von Sprint 2 laut Accepted Risk zu früh, und der Umfang des MVP muss neu entschieden werden. | mittel | hoch | V1 vor dem Sprintstart schließen. Das Commit-Fenster von Sprint 1 (25 Minuten für 10 Stories) spricht für eine niedrige Zeit, ersetzt aber die Buchung nicht. Bei Überschreitung `/estimate` und `/sprint-plan update`. |
| **Geräteteil Spielstand 001 bis 003.** Das iPhone ist im Sprintzeitraum nicht verfügbar, oder die Handversuche (50 Versuche Fall A, 20 Versuche Fall B mit Wegwischen) passen nicht in die Zeit. S2-03 und S2-04 erreichen dann nicht Complete; S2-02 bleibt am Punkt „öffnet über HTTPS am iPhone“ offen. | mittel | hoch | Gerätefreie Teile in der ersten Woche fertigstellen, Termin für die Handversuche früh festlegen (V4). Fehlt das Gerät, gehen die drei Stories mit fertigem gerätefreiem Teil als Carryover in Sprint 3; die Stories werden nicht geteilt, außer der Nutzer entscheidet das über `/create-stories`. Das Spielstand-Epic bleibt bis dahin gesperrt. |
| Der Spike ergibt „Befund“ (Mischblock oder veränderter Block). ADR-0002 wird erneut geöffnet, und alle Spielstand-Stories ab 004 bleiben liegen. | niedrig bis mittel | hoch | Das ist der Zweck des Spikes (Concern 6). `/dev-story` meldet den Befund sofort an den Nutzer; die Story ändert den ADR-Status nicht selbst. Weitere Sprints planen dann ohne Spielstand, bis die ADR-Frage entschieden ist. |
| Das HTTPS-Zertifikat aus Spike 3 ist abgelaufen oder passt nicht mehr zum Heimnetz; ohne Secure Context startet Godot-Web am iPhone nicht. | niedrig bis mittel | mittel | Bei S2-02 früh prüfen und notfalls ein neues selbst signiertes Zertifikat für den Server unter `tools/` erzeugen. |
| Der Sprint liegt über Silvester und Neujahr (31. Dezember 2026 und 1. Januar 2027); die Wochenkapazität kann unter 8 h fallen. | mittel | mittel | Bei Kapazitätsausfall zuerst S2-10, dann S2-09, dann S2-08 verschieben. Die gerätefreien Teile des kritischen Pfads laufen zuerst. |
| Die Abhängigkeiten von S2-01, S2-05 bis S2-08 und S2-10 stehen auf In Progress. `/story-readiness` stuft die Stories als nicht bereit ein, solange die Sprint-1-Vorgänger nicht Complete sind. | hoch | niedrig | V2: `/story-done` der Vorgänger zuerst. Die Carryover-Tabelle ordnet sie entsprechend. |
| Die Engine Notes von `spielstand/story-001` sagen, `export_presets.cfg` existiere nicht. Seit host-001 existiert die Datei mit den Presets Spieler und Messbau. Die Notiz ist veraltet und kann `/dev-story` verwirren. | hoch | niedrig | Die Story-Datei ändert dieser Plan nicht. Die Korrektur gehört zu `/story-readiness`. |
| `host/story-005` (S2-07) hat einen offenen Widerspruch: ADR-0003 §3 nennt `Time.get_time_zone_from_system()`, TR-messung-002 und ADR-0002 §6 nennen `Date.getTimezoneOffset`. Folgt die Story dem TR, muss ADR-0003 §3 nachgezogen werden. | hoch | niedrig | Die Story entscheidet die Quelle und meldet das Ergebnis dem Nutzer. Ein Nachtrag zu ADR-0003 ist eine eigene Aufgabe und nicht Teil dieses Sprints. |
| Die Spielstand-Spikes stehen in der Personenzeit mit 1 h bis 2 h höher als der Satz von 1 h; die Handversuche können länger dauern (Spike 3: rund 70 Minuten mit Handversuchen). | mittel | mittel | Zwischen den geplanten 12,0 h und den verfügbaren 12,8 h liegen 0,8 h; dazu kommt der Puffer von 3,2 h, zusammen 4,0 h Spielraum. Wird er gebraucht, entfallen zuerst die Nice-to-Have-Stories. |
| Sprint 1 wurde am 2026-12-12 vor seinem eigenen Startdatum umgesetzt. Die Sprintdaten beschreiben deshalb den Plan und nicht die Arbeitszeit; die Messung von Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten. Die Daten von Sprint 2 bleiben wie vorgegeben. |

## Dependencies on External Factors

- **iPhone mit Safari** für S2-02 (Öffnen über HTTPS), S2-03 (50 Versuche) und S2-04 (20 Versuche mit Wegwischen). Safari am iPhone ist nicht über Playwright-WebKit ersetzbar (Guardrail des Control Manifest).
- **HTTPS im Heimnetz** mit selbst signiertem Zertifikat für die Auslieferung an das iPhone.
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
- [ ] Alle zehn Carryover-Stories aus Sprint 1 haben `/code-review` und `/story-done` durchlaufen
- [ ] Die Ist-Personenzeit von Sprint 1 und Sprint 2 steht in `production/hours.md`
