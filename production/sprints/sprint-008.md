# Sprint 8 — 2027-03-22 to 2027-04-04

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant. Sprint 4 bis 7 hatten empfohlen, ein Milestone anzulegen; das ist nicht geschehen (siehe Risiken).
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 7 und aus dem Lauf des Prüfskripts `tools/produktion/story_graph.py` abgeleitet.
> **QA Plan:** Für Sprint 8 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`; für Sprint 2 bis 7 wurde keiner geschrieben). `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 bis 7. Vorlage ist `production/sprints/sprint-007.md`; Aufbau, Kapazität, Risiken und Definition of Done sind von dort übernommen.
> **Auswahl:** Grundlage ist der Lauf `python3 -I tools/produktion/story_graph.py . --frei` am 2026-12-13 nach Commit `1875cee9`. Das Skript meldet 290 Stories, 60 Epic-Kanten, 0 Zyklen und 11 freie Stories. Davon stehen **6 auf Ready**; sie bilden diesen Sprint vollständig. Ausgelassen sind die zwei Blocked-Stories `weltdaten/story-023` und `024` sowie die drei In-Progress-Stories mit offenem Gerätenachweis `weltdaten/story-011`, `spielstand/story-028` und `spielstand/story-029`. Die drei stehen nur als Übertrag unter „Offen aus Sprint 7“.
> **Story-Anzahl unter dem Ziel:** Der Auftrag erlaubte bis zu 13 Stories; frei sind nur 6. Das liegt im Band von `story_granularity: balanced` (6 bis 10), aber deutlich unter der Größe von Sprint 3 bis 7 (je 12) und unter der Schwelle von 8 freien Stories. Das ist das Hauptrisiko dieses Plans (siehe Risiken).
> **Priorisierung:** Must, Should und Could folgen der Abhängigkeitswirkung. Maßstab ist, wie viele Stories durch den Abschluss **sofort** frei werden, ergänzt um die Zeile `Unlocks:` der Story-Datei. Die Zahl der indirekten Folgestories taugt nicht als Maßstab: Über Epic-weite Kanten („Epic `simulationskern`“) hängen an jeder Simulationskern-Story dieselben rund 45 Stories aus Fracht, Host, Liniennetz und Schiffe.
> **Gerätepflicht:** Keine neue Story dieses Sprints braucht ein Gerät. Alle drei Übertragsstories warten nur auf den Gerätenachweis am iPhone (V2).
> **ADR-Nachträge:** Die ADR-Nachträge aus Sprint 7 sind vom Nutzer freigegeben (Commit `1875cee9`). Aus ihnen ergibt sich keine offene Vorbedingung.

## Sprint Goal

Sprint 8 öffnet den Lade- und Nachholweg des Kerns: Nachholen in Zeitscheiben, Laden mit Platzwahl und Schreibfehlern und die Journal-Frist mit „Sichern hängt“. Im Spielstand kommen Export-Text und Dateiname sowie die Zustände „Ohne Speicher“, „Gesperrt“ und „Speicher voll“ dazu, im Bauwerkzeug die Prüfung von Bogenzahl, Knick und Überlauf. Daneben werden die Gerätenachweise der drei Übertragsstories aus Sprint 7 nachgeholt.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 7 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2 bis 7. Die Stunden kann nur der Nutzer angeben. Der Zähler „Prüfpunkt A, ab Setup-Ende“ steht weiter auf 0 von 40 h. | Nutzer |
| V2 | Das iPhone ist für die Handläufe von Ü-1, Ü-2 und Ü-3 verfügbar. | Alle drei Übertragsstories bleiben In Progress, bis der Lauf am Gerät im Beleg steht. | Nutzer |
| V3 | Entscheidung, ob vor oder während des Sprints die Feature-Epics angelegt werden (`/create-epics layer: feature`, danach `/create-stories`). | Nur 6 Stories sind frei; ohne neue Epics läuft der Backlog in Sprint 9 erneut knapp (siehe Risiken). | Nutzer |

V1 und V3 blockieren den Sprintstart nicht. V2 blockiert nur den Abschluss der Übertragsstories.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Logik- und Integrationsstories S8-01 bis S8-06 | None: Tests unter `tests/unit/` und `tests/integration/`, nichts zu zeigen außer Testläufen |
| Standardszenario `SZ`, Prüfsumme, Terminkalender, Zustandsmaschine, Planungsformeln (für S8-01) | exists (aus `simulationskern/story-012`, `014`, `017`, `019`, `022`) |
| Fake-Speicher, Zustandsmaschine, Journal vor Wirkung (für S8-02 und S8-06) | exists (aus `simulationskern/story-010`, `019`, `027`); Fakes für Uhr, Scheibe und Sichtbarkeit aus `simulationskern/story-009` |
| Export `LWEX`, `HostUhr` und Zeitzonenversatz (für S8-03) | exists (aus `spielstand/story-016`, `host/story-004`, `005`) |
| `FakeAdapter` mit Fehlerinjektion, Ladepipeline, Platzschreiben, Export (für S8-05) | exists (aus `spielstand/story-005`, `010`, `012`, `016`) |
| Kartenlänge, Startwert und Land-Kollision im Bauwerkzeug (für S8-04) | exists (aus `weltdaten/story-014`, `017`) |
| Playwright-Plugin `playwright@claude-plugins-official` für die Browserläufe der Übertragsstories | exists (in Sprint 3 bis 7 benutzt) |
| iPhone für die Handläufe von Ü-1 bis Ü-3 | V2 |

## Capacity

Die Kapazität ist wie in Sprint 1 bis 7 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 7 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. Alle sechs Story-Dateien tragen die Größe S; die drei Simulationskern-Stories nennen „S (bis 4 h)“. Für den Übertrag sind je 0,5 h für den restlichen Gerätenachweis angesetzt.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **4,0 h** erwartet
  - Must Have: 2 × 1 h = 2,0 h
  - Should Have: 2 × 1 h = 2,0 h
- Nice to Have: 2,0 h (2 × 1 h)
- Übertrag aus Sprint 7 (Gerätenachweis): 3 × 0,5 h = 1,5 h
- Summe aller Posten: 7,5 h. Bis zur verfügbaren Kapazität sind **5,3 h frei**. Sie sind für Nachrücker aus diesem Sprint vorgesehen (siehe „Nachrücker-Kandidaten“) oder für das Anlegen der Feature-Epics (V3).
- Neue Stories: 6, im Band von `story_granularity: balanced` (6 bis 10)
- Carryover: 3 Stories, nur Gerätenachweis

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Keine Story hängt laut Abschnitt Dependencies von einer anderen Story dieses Sprints ab. Zwei Gruppen teilen sich Dateien und laufen jeweils nacheinander, siehe Risiken:

- Kern: S8-01, S8-02, S8-06. Die Story-Dateien nennen nur neue Dateien (`src/kern/nachholen.gd`, `laden.gd`, `journal_frist.gd`). Alle drei müssen aber in die Zustandsmaschine in `src/kern/kern.gd` eingehängt werden: S8-01 ersetzt dort sicher den Platzhalter für das Nachholen, S8-02 (Laden) und S8-06 (Wechsel nach Pausiert) ändern die Datei wahrscheinlich. S8-02 und S8-06 berühren wahrscheinlich auch den Journalweg (`src/kern/journal_weg.gd`, `src/kern/kommando_dienst.gd`).
- Spielstand: S8-03, S8-05. S8-03 ändert `src/spielstand/export.gd`, S8-05 wahrscheinlich auch (AC-36: „der Export gelingt“); S8-05 ändert laut Story-Datei `src/spielstand/spielstand.gd` und dazu wahrscheinlich `src/spielstand/spielstand.gd`, `src/spielstand/lade_pipeline.gd` (Wiederholversuch beim Beanspruchen) und wahrscheinlich `src/spielstand/adapter/fake_adapter.gd` (Quota-Fehler).

Das Bauwerkzeug (S8-04) kann parallel zu allen anderen laufen.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S8-01 | **Kritischer Pfad (Kern).** Nachholen in Zeitscheiben — `production/epics/simulationskern/story-023-nachholen-in-scheiben.md` | godot-gdscript-specialist | 1 h | simulationskern 012, 014, 017, 019, 022 (Complete) | Wie in der Story-Datei: Nachholen in Scheiben ohne Teilung eines Ereignisses; Abwesenheit 0 ergibt 0 Scheiben und sofort Live; leere Warteschlange mit Abwesenheit über 0 springt mit einer Scheibe zur Uhr; Live und Nachholen ergeben im `testbau` dieselben Invarianten; der Zustandsteil von AC-58 läuft auf `SZ` mit. Ersetzt den Platzhalter für das Nachholen in `src/kern/kern.gd`. Test: `tests/integration/simulationskern/simulationskern_nachholen_scheiben_test.gd` |
| S8-02 | **Kritischer Pfad (Kern).** Laden, Platzwahl und Schreibfehler — `production/epics/simulationskern/story-029-laden-und-platzwahl.md` | godot-gdscript-specialist | 1 h | simulationskern 010, 019, 027 (Complete) | Wie in der Story-Datei, darunter AC-75: Bestätigt der Fake-Speicher das Schreiben des zweiten Platzes nicht, bleiben die enthaltenen Journal-Einträge erhalten, bis beide Schreibvorgänge bestätigt sind. Der Kern führt die Schritte 7 bis 10 der Ladereihenfolge aus; jeder Fehlerfall-Test hat eine Gegenprobe ohne Fehler. Test: `tests/integration/simulationskern/simulationskern_laden_platzwahl_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S8-03 | Export-Text (Base64) und Dateiname — `production/epics/spielstand/story-017-base64-dateiname.md` | godot-gdscript-specialist | 1 h | spielstand 016, host 004, 005 (Complete) | Wie in der Story-Datei: Export als Base64-Text und Dateiname mit Datum aus den Sekunden der Fake-Uhr plus Zeitzonenversatz, ohne Zugriff auf `Time` oder `OS`; der Wert 1336 für n = 1000 gilt unverändert (eine Abweichung von Godot ist ein Befund für ADR-0002). Test: `tests/unit/spielstand/spielstand_export_text_test.gd` |
| S8-04 | Bauwerkzeug, Bogenzahl, Knick und Überlauf-Warnung — `production/epics/weltdaten/story-018-bau-bogenzahl-knick-ueberlauf.md` | godot-gdscript-specialist | 1 h | weltdaten 014, 017 (Complete) | Wie in der Story-Datei: `tools/weltdaten/bogen_pruefung.gd` mit `bogenzahl_pruefen`, `knick_pruefen` und `ueberlauf_pruefen`; der Winkel am Verbindungspunkt wird in Double gerechnet und mit `knick_max` 5 verglichen. Test: `tests/unit/weltdaten_bau/weltdaten_bau_boegen_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S8-05 | Zustände „Ohne Speicher“, „Gesperrt“ und „Speicher voll“ — `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md` | godot-gdscript-specialist | 1 h | spielstand 005, 010, 012, 016 (Complete); empfohlen nach S8-03 | AC-34 (Teil): leerer `FS` meldet „leer“ ohne Fehlermeldung, `FS` ohne Datenbank meldet L10 `nicht_verfuegbar` mit 0 Schreibvorgängen; AC-35 (Teil): ein Quota-Fehler beim Platzschreiben ergibt „Speicher voll“ mit Vorrang vor „Nicht gesichert“; AC-36: in Gesperrt und Laden gescheitert zeigt das Protokoll 0 Schreibvorgänge, und der Export gelingt. Test: `tests/integration/spielstand/spielstand_zustaende_test.gd` |
| S8-06 | Journal-Frist und „Sichern hängt“ — `production/epics/simulationskern/story-028-journal-frist-und-sichern-haengt.md` | godot-gdscript-specialist | 1 h | simulationskern 009, 027 (Complete); empfohlen nach S8-01 und S8-02 | AC-73: Beantwortet der Fake-Speicher einen Journal-Eintrag nie, ist der Kern nach `journal_frist_ms` in Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; beim Neuladen wirkt das Kommando genau dann, wenn sein Eintrag im Journal steht. AC-77: Wird der kleine Eintrag mit der Zielzeit nie beantwortet, rechnet der Kern 0 Ereignisse und ist nach der Frist in Pausiert; wird er nie bestätigt, endet das Fenster nach Neuladen an derselben Zielzeit. Test: `tests/integration/simulationskern/simulationskern_journal_frist_test.gd` |

### Warum diese Reihenfolge

- **S8-01** schaltet sofort `simulationskern/story-024`, `026` und `043` frei; die Story-Datei nennt außerdem `040`. `043` ist der Golden Run, `026` der Fork und `024` der Ereignisstrom. Alle späteren Integrationstests des Kerns laufen über das Nachholen.
- **S8-02** schaltet sofort `simulationskern/story-030`, `032` und `042` frei. An `030` hängen `031`, `037` und `038` sowie `spielstand/story-030`, die Zusammenführung von Ladepipeline und Kern. Damit ist S8-02 der Schlüssel zum Ladeweg. Sie steht hinter S8-01, weil beide `src/kern/kern.gd` ändern und S8-01 den Platzhalter ersetzt, auf dem der Wechsel von Laden nach Nachholen aufsetzt.
- **S8-03** schaltet sofort `spielstand/story-018` (Import-Vergleich) frei; daran hängen `019`, `020`, `034` und `039`.
- **S8-04** schaltet sofort `weltdaten/story-022` (Lauf des Bauwerkzeugs) frei. Ihr Weg endet wie in Sprint 6 und 7 am Datenbestand `weltdaten/story-026`.
- **S8-05** schaltet keine Story sofort frei. Ihre Folgestories `spielstand/story-030`, `035` und `038` brauchen weitere Vorgänger, darunter S8-02 für `030`. Sie ist Could, steht aber vor S8-06, weil sie drei Folgestories hat.
- **S8-06** nennt `Unlocks: None`. Sie zählt nur für das Epic-weite Tor des Simulationskerns (siehe Risiken) und steht am Ende der Kern-Gruppe, weil sie den Wechsel nach Pausiert ergänzt, den S8-01 und S8-02 berühren.

Bewusst nicht eingeplant:

- **Blocked:** `weltdaten/story-023` (braucht Host und Spielstand mit zwei Plätzen) und `weltdaten/story-024` (braucht `SZ`, Nachholen und Kern-Laden). Für `024` sind mit S8-01 und S8-02 zwei der genannten Bausteine in diesem Sprint; der Blocker wird nach deren Abschluss mit `/story-readiness` neu geprüft.
- **Abhängigkeiten auf nicht vorhandene Epics** (vom Prüfskript als unaufgelöste Bezüge gemeldet): `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“. Diese Stories bleiben gesperrt, bis die Epics existieren.

### Nachrücker-Kandidaten

Werden durch Stories dieses Sprints sofort frei und kommen über `/sprint-plan update` in Frage, sobald ihre Vorgängerin gemergt ist:

| Nach | Wird frei |
|------|-----------|
| S8-01 | `simulationskern/story-024`, `026`, `043` (`043` nennt fachlich das Host-Epic für Web-Build und Preset `testbau`) |
| S8-02 | `simulationskern/story-030`, `032`, `042` |
| S8-03 | `spielstand/story-018` |
| S8-04 | `weltdaten/story-022` |

Das sind 8 mögliche Nachrücker für die 5,3 h freie Kapazität. Alle teilen sich Dateien mit der Gruppe ihrer Vorgängerin.

## Offen aus Sprint 7

Drei Stories aus Sprint 7 sind headless umgesetzt und reviewt, bleiben aber In Progress, weil der Gerätenachweis fehlt. Sie werden nicht neu eingeplant; offen ist nur der Nachweis.

| ID | Story | Offen | Rest-Est. |
|----|-------|-------|-----------|
| Ü-1 | `production/epics/weltdaten/story-011-lader-startbudget-messung.md` (Nachrücker aus Sprint 7, Commit `e041ed03`) | Messlauf im Testbau unter Chromium und auf dem iPhone; außerdem die Entscheidung, ob CI `tools/ci/weltdaten_startbudget.gd` aufruft | 0,5 h |
| Ü-2 | `production/epics/spielstand/story-028-tab-app-erkennung.md` (S7-08) | Brücken-Skript im echten Browser und als Home-Screen-App auf dem iPhone ausführen | 0,5 h |
| Ü-3 | `production/epics/spielstand/story-029-web-testbau-adapter.md` (S7-07) | Handlauf auf dem iPhone (AC 4); den Chromium-Lauf mit dem Playwright-Plugin wiederholen, weil er über das Chrome-DevTools-Protokoll lief | 0,5 h |

## Carryover from Previous Sprint

Siehe „Offen aus Sprint 7“; keine weitere Übertragsstory. In `production/sprint-status.yaml` stehen `spielstand-028` und `spielstand-029` weiter im Block von Sprint 7 (Status jetzt `in-progress`); `weltdaten-011` hatte als Nachrücker keinen Eintrag und ist im Block von Sprint 8 als Übertrag eingetragen, damit `/story-done` die Story findet.

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Nur 6 freie Stories, weniger als 8.** Der Sprint nutzt 7,5 h von 12,8 h. Die Foundation-Epics laufen aus: Von 212 nicht abgeschlossenen Stories sind nur 6 frei, und mehr als die Hälfte des Backlogs hängt hinter den Epic-weiten Toren. Ohne neue Epics hat Sprint 9 nur die Nachrücker aus diesem Sprint. | hoch | hoch | **Empfehlung:** die Feature-Epics anlegen (`/create-epics layer: feature`, danach `/create-stories`), danach die Presentation-Epics. Bis dahin die freie Kapazität mit den Nachrückern füllen (siehe „Nachrücker-Kandidaten“). Entscheidung V3. |
| **Epic-weites Tor des Simulationskerns.** Fracht, `host/story-006`, Liniennetz und Schiffe hängen über „Epic `simulationskern`“ am ganzen Epic. Die Core-Schicht bleibt gesperrt, bis jede Simulationskern-Story bis `043` Complete ist, auch Stories ohne fachlichen Bezug wie S8-06. Das ist dieselbe Art Kante, die Commit `d1b5f7e4` vor Sprint 7 verengt hat. | hoch | hoch | Mit technical-director prüfen, welche Core-Stories wirklich das ganze Epic brauchen, und die Bezüge auf einzelne Stories verengen. Danach `story_graph.py --frei` erneut laufen lassen. |
| **Gemeinsamer Kern-Quelltext.** S8-01 ändert sicher `src/kern/kern.gd` (Platzhalter für das Nachholen), S8-02 und S8-06 wahrscheinlich ebenfalls (Laden, Pausiert). S8-02 und S8-06 berühren wahrscheinlich zusätzlich den Journalweg; Commit `3754ea85` hat dort zuletzt `src/kern/kommando_dienst.gd` geändert. Andere Instanzen setzen parallel um. | hoch | mittel | S8-01, dann S8-02, dann S8-06 nacheinander mergen. Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden. Danach den Architektur-Scan (`simulationskern/story-021`) erneut laufen lassen. |
| **Gemeinsame Spielstand-Dateien.** S8-03 ändert `src/spielstand/export.gd`, S8-05 wahrscheinlich auch. S8-05 ändert zusätzlich `src/spielstand/spielstand.gd`, wahrscheinlich `src/spielstand/lade_pipeline.gd` und `src/spielstand/adapter/fake_adapter.gd`. Den Adapter hat Ü-2 (Commit `f772921c`) zuletzt geändert; findet der Gerätenachweis von Ü-2 oder Ü-3 einen Fehler, trifft die Korrektur dieselben Dateien. | mittel | niedrig | S8-03 vor S8-05 mergen. Korrekturen aus den Gerätenachweisen vor S8-05 einspielen. |
| **Gerätenachweise wandern von Sprint zu Sprint.** Drei Stories stehen seit Sprint 7 headless fertig auf In Progress. Ohne Geräteblock bleiben sie offen und verfälschen die Zählung der abgeschlossenen Stories. | mittel | mittel | Einen Geräteblock zu Sprintbeginn einplanen (V2) und alle drei Läufe bündeln. Browserläufe nur über das Playwright-Plugin. |
| **Größe der Kern-Stories.** Die drei Simulationskern-Stories nennen „S (bis 4 h)“; angesetzt ist 1 h je Story. | mittel | niedrig | Die freien 5,3 h decken eine Überschreitung. Läuft eine Kern-Story über 2 h, zuerst die Nachrücker zurückstellen, dann S8-06. |
| **Abhängigkeiten auf nicht vorhandene Epics.** Weiter offen aus Sprint 7: `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“. | hoch | mittel | Mit den Feature- und Presentation-Epics (V3) anlegen oder die Bezüge auf vorhandene Stories umstellen. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch | mittel | Weiter offen aus Sprint 3 bis 7. Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). |
| **Gegenseitige API-Abhängigkeit Schiffe und Engpass.** Eine dokumentierte Entscheidung, ob `schiffe/story-007` gegen eine abstrakte `EngpassApi` gebaut werden darf, fehlt weiter. | mittel | hoch (später) | Kein Task in diesem Sprint. Vor der Planung von `schiffe/story-007` mit technical-director klären und als ADR-Nachtrag festhalten. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). Prüfpunkt A steht auf 0 von 40 h. | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. |
| **Kein Milestone und kein Risk Register.** Weiter offen aus Sprint 3 bis 7. Gerade jetzt fehlt der Maßstab, wann die Foundation-Schicht „genug“ ist und die Feature-Schicht beginnt. | hoch | mittel | Vor dem Sprintstart ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. |
| **Kein QA-Plan seit Sprint 1.** | hoch | mittel | `/qa-plan sprint` vor der ersten Story dieses Sprints. |
| Sprint 1 bis 7 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity über `production/hours.md` messen (hängt an V1). |

## Dependencies on External Factors

- **Stundenbuchung** durch den Nutzer (V1).
- **iPhone** für die Gerätenachweise von Ü-1 bis Ü-3 (V2).
- **Entscheidung über die Feature-Epics** und die fehlenden Epics Karte, identitaet und Presentation (V3).
- **Verengung der Epic-weiten Kanten** auf den Simulationskern durch technical-director.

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
- [ ] Die Ist-Personenzeit von Sprint 1 bis 8 steht in `production/hours.md`
- [ ] S8-01, S8-02 und S8-06 sind nacheinander gemergt, und der Architektur-Scan besteht danach
- [ ] Ü-1 bis Ü-3: Gerätenachweise liegen im jeweiligen Beleg, Browserläufe über das Playwright-Plugin
- [ ] Es gibt eine Entscheidung zu den Feature-Epics (V3)
