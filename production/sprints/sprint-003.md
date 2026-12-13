# Sprint 3 — 2027-01-11 to 2027-01-24

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert. Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant.
> **Risk Register:** Es gibt kein Risk Register. Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 und 2 und aus den offenen Punkten nach dem Abschluss von Sprint 2 abgeleitet.
> **QA Plan:** Für Sprint 3 gibt es noch keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`). Phase-5-Antwort war [A]: `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Story-Anzahl über dem Band:** Der Sprint plant 12 Stories (10 Must und Should, 2 Could). Das liegt über dem Band von `story_granularity: balanced` (6 bis 10). Die Anzahl von 10 bis 12 hat der Nutzer ausdrücklich verlangt; Sprint 1 und 2 schafften je 10 Stories.
> **Auswahlregel:** Geplant sind nur Stories mit Status Ready, deren Abhängigkeiten am 2026-12-13 alle Complete sind. Einzige Ausnahme ist die Could-Story S3-12 (`spielstand/story-024`), die auf S3-10 im selben Sprint aufbaut und den Geräteblock vervollständigt.

## Sprint Goal

Sprint 3 führt den Simulationskern über das Kern-Gerüst hinaus (Spielzeit und Zielzeit, Ereignisschlüssel und Warteschlange, Prüfsumme, Planungsformeln), öffnet das nach dem bestandenen WebKit-Rollback-Test freigegebene Spielstand-Epic (FakeAdapter, Binärformat LWSS, Sicherungsformeln) und startet die Weltdaten-Grundlagen (Schema, Fixture `M`); die einzige gerätegebundene Story, die Prüfbrücke A, liegt gebündelt im Geräteblock.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 und Sprint 2 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2. `production/hours.md` hat keine Zeile für die Bauarbeit von Sprint 1 und 2; der Topf Prüfpunkt A steht auf 0 h. Ohne Buchung bleibt der Satz von 1 h je Story unkalibriert. | Nutzer |
| V2 | ADR-0003 §3 korrigieren: Dort steht noch `Time.get_time_zone_from_system()`, umgesetzt ist `Date.getTimezoneOffset` (`host/story-005`, folgt TR-messung-002 und ADR-0002 §6). | Die ADR widerspricht dem Code. Stories, die gegen ADR-0003 geprüft werden, stoßen sonst auf den Widerspruch. Es gibt keine Story dafür; die Korrektur ist keine Sprint-Aufgabe. | Nutzer mit technical-director |
| V3 | Die Schnittstelle für die sichtbaren Fristen (`journal_frist_ms`, `platz_frist_ms`, `nachhol_sicherung_s`; Nachtrag zu ADR-0003 und ADR-0001) ist vor `host/story-014` entschieden. | `host/story-014` ist in diesem Sprint nicht eingeplant; die Vorbedingung gilt für jeden späteren Sprint, der sie aufnimmt. S3-07 (`spielstand/story-011`) rechnet `platz_frist_abgelaufen` und berührt dieselben Werte, siehe Risiken. | Nutzer mit technical-director |
| V4 | Ein iPhone mit Safari ist für den Geräteblock (S3-10, S3-12) erreichbar, und ein Termin dafür steht, möglichst in der zweiten Sprintwoche nach den Chromium-Läufen. | Ohne Gerät erreichen S3-10 und S3-12 nicht Complete. Der Nutzer macht die Gerätetests gebündelt. | Nutzer |

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Kern-, Spielstand- und Weltdaten-Stories S3-01 bis S3-09 und S3-11 | None: Logik und Daten mit Unit-Tests unter `tests/unit/`, nichts zu zeigen außer Testläufen |
| Preset „Testbau“ in `export_presets.cfg` (für den Chromium- und iPhone-Lauf von S3-10 und S3-12) | exists (`[preset.2]` `name="Testbau"`, aus `host/story-002`) |
| Testgerüst-Szene `tests/web/testgeruest_web.tscn` als Startpunkt im Testbau | exists (aus `host/story-002`) |
| Prüfszene und Brücken-Code für den Rundweg GDScript → JS → IndexedDB → JS → GDScript | built by spielstand-023 (S3-10) |
| HTTPS-Auslieferung im Heimnetz (Secure Context für Godot-Web am iPhone) | exists aus dem Rollback-Test (`tools/versuchsprotokoll-server/`, Spike-Zertifikat); ob das Zertifikat am 2027-01-11 noch gilt, ist nicht geprüft |
| iPhone mit Safari für den Geräteteil von S3-10 und S3-12 | **missing** — externes Gerät, kein Projektartefakt; siehe Risiken und V4 |

## Capacity

Die Kapazität ist wie in Sprint 1 und 2 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 und 2 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. Die Stories im Geräteblock bekommen 1,5 h, weil sie einen Chromium-Lauf und einen Handlauf am iPhone enthalten.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **10,5 h** erwartet
  - Must Have: 6 × 1 h = 6,0 h
  - Should Have: 3 × 1 h + 1 × 1,5 h = 4,5 h
- Nice to Have: 2,5 h (1 h + 1,5 h), zuerst aus den freien 2,3 h bis zur verfügbaren Kapazität, danach aus dem Puffer, und nur, wenn Must und Should fertig sind
- Neue Stories: 12, über dem Band von `story_granularity: balanced` (6 bis 10), auf ausdrücklichen Wunsch des Nutzers
- Carryover: keine

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Foundation zuerst: Kern-Gerüst (S3-01), weil es die meisten Folgestories freischaltet (Simulationskern 015, 017, 019, 020, 042), dann die Warteschlange (S3-02), die zusammen mit S3-01 Simulationskern 017 freischaltet, dann die Prüfsumme (S3-03), die `spielstand/story-008` freischaltet. Der Geräteblock hat seine eigene Reihenfolge: zuerst der gerätefreie Chromium-Teil in der ersten Woche, dann der gebündelte Handlauf am iPhone.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S3-01 | **Kritischer Pfad.** Kern-Gerüst, Spielzeit und Zielzeit — `production/epics/simulationskern/story-013-spielzeit-und-zielzeit.md` | godot-gdscript-specialist | 1 h | simulationskern 002, 006, 007, 008, 009 (alle Complete) | ACs der Story. **Hinweis:** `Kern._init` friert die `KernEinstellungen` bereits ein (vorgezogen aus dieser Story). Das Einfrieren existiert schon und wird nicht doppelt angelegt; die Story prüft es nur und baut darauf auf. Test: `tests/unit/simulationskern/simulationskern_spielzeit_test.gd` |
| S3-02 | **Kritischer Pfad.** Ereignisschlüssel und Warteschlange — `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md` | godot-gdscript-specialist | 1 h | simulationskern 006 (Complete) | AC-04: Schlüssel (459288576040, 73014444035) für t = 1794096000, Phase 40, Quelle 17, Nummer 3, Abarbeitung unabhängig von der Einfügefolge; AC-05: Ereignis mit Schlüssel ≤ laufendem Schlüssel wird nicht geplant, E steigt um 1. Test: `tests/unit/simulationskern/simulationskern_warteschlange_test.gd` |
| S3-03 | Prüfsumme des Simulationszustands — `production/epics/simulationskern/story-014-pruefsumme.md` | godot-gdscript-specialist | 1 h | simulationskern 001, 002, 008 (alle Complete) | AC-16: h1 von [5, 7] = 1431104176, [] ergibt 2^31 + 1, jede Einzelwortänderung ändert die Summe; AC-17: Spielstände, die sich nur in den ausgenommenen Verwaltungsfeldern unterscheiden, haben dieselbe Prüfsumme. Test: `tests/unit/simulationskern/simulationskern_pruefsumme_test.gd` |
| S3-04 | Planungsformeln der Klasse B — `production/epics/simulationskern/story-022-planungsformeln.md` | godot-gdscript-specialist | 1 h | simulationskern 002, 005 (Complete) | AC-27: `scheiben_budget` 8667, `scheiben_anzahl` an den Grenzen wie in der Story; AC-28: `nachhol_wandzeit` 3850077, `nachhol_tempo` 44929, `kontroll_rechenzeit` 8039948 bei k = 3 und 0 bei k = 0, `prognose_rechenzeit` 93332. Test: `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd` |
| S3-05 | SpeicherAdapter-Schnittstelle und FakeAdapter — `production/epics/spielstand/story-004-fake-adapter-kern.md` | godot-gdscript-specialist | 1 h | spielstand 003 (Gate „bestanden“, Complete) | `SpeicherAdapter` hat genau die Signale und Funktionen aus ADR-0002 Key Interfaces; Stores `klein`, `journal`, `plaetze` mit 8-Byte-Big-Endian-Schlüsseln, `waechter` und `ersetzen_offen` vorn; `beanspruchen` erhöht die Generation in einer Transaktion über drei Stores. Test: `tests/unit/spielstand/spielstand_fake_adapter_test.gd` |
| S3-06 | Binärformat LWSS — Kopf, Abschnittsrahmen und Fixture `ST` — `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md` | godot-gdscript-specialist | 1 h | spielstand 003 (Complete), simulationskern 001 (Complete) | AC-02: umgekehrte Einfügefolge ergibt byteweise gleiche Blöcke `platz_st.bin`; AC-03: Platz beginnt mit `4C 57 53 53` und zehn int64-Feldern; Fixture `ST` mit fester Fake-Uhr `U`. Test: `tests/unit/spielstand/spielstand_lwss_kopf_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S3-07 | Sicherungsformeln — `platz_faellig`, Uhr, Frist und Platzwechsel — `production/epics/spielstand/story-011-sicherungsformeln.md` | godot-gdscript-specialist | 1 h | spielstand 003 (Complete) | AC-07: `platz_faellig` für (130 s, 3), (20 s, 8), (20 s, 3), (119 s, 7), (120 s, 0) wie in der Story; AC-08: Rücksprung der Uhr setzt `t_platz_ok`; AC-10: `platz_frist_abgelaufen` bei 4999 ms falsch, bei 5000 ms wahr. Test: `tests/unit/spielstand/spielstand_sicherungsformeln_test.gd` |
| S3-08 | Schema der Regeldaten und Trennung von Darstellungsdaten — `production/epics/weltdaten/story-006-regeldaten-schema.md` | godot-gdscript-specialist | 1 h | keine | Feldliste entspricht genau der Art Regeldaten und Kopf der Feldtabelle; kein Besitz-, Wegpunkt-, Karten- oder Darstellungsfeld; je Zahlenfeld Einheit, `skala` und Bereich (`distanz` 30 bis 1000, `kapazitaet` 20 bis 2000, `geschwindigkeit` 300 bis 3000, `start_kais` 1 bis 4). Test: `tests/unit/weltdaten/weltdaten_schema_test.gd` |
| S3-09 | Fixture `M` (welt_mini) als konstante Daten — `production/epics/weltdaten/story-002-fixture-welt-mini.md` | godot-gdscript-specialist | 1 h | keine | `welt_mini.gd` liefert 2 Regionen, 4 Häfen, 6 Distanzzeilen (60, 80, 100), 2 Schiffsklassen mit Geld-Platzhaltern; verwürfelte Variante gleich nach Normalisierung; unabhängige Kopien je Aufruf. Test: `tests/unit/weltdaten/weltdaten_fixture_test.gd` |

#### Geräteblock iPhone (gebündelt)

Die Stories in diesem Block sind nur mit dem iPhone vollständig nachweisbar. Safari am iPhone ist nicht über Playwright-WebKit ersetzbar. Der gerätefreie Teil (Chromium über das Playwright-Plugin `playwright@claude-plugins-official`) läuft in der ersten Woche, der Handlauf am Gerät gebündelt in der zweiten Woche (V4).

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S3-10 | **[iPhone]** Prüftest Brücke A — Puffer-Übergabe und int64-Rundweg — `production/epics/spielstand/story-023-pruefbruecke-puffer.md` | godot-specialist | 1,5 h | spielstand 003 (Complete); Preset Testbau (exists) | **Gerätefrei:** Block mit 2^62+1 und 2^63−1 geht GDScript → JS → IndexedDB → JS → GDScript bytegleich zurück, je Weg (Puffer und Base64) 100 Rundwege ohne Abweichung in Chromium. **Gerät:** derselbe Lauf am iPhone. Der Beleg legt fest, welcher Weg für `IdbAdapter` gilt (Pufferweg scheitert → Base64). Evidenz: `production/qa/evidence/spielstand-pruefbruecke-puffer.md` (Chromium- und iPhone-Protokoll) |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S3-11 | Reservierte Abschnitte und `EigenabschnittQuelle` — `production/epics/spielstand/story-009-eigenabschnitte.md` | godot-gdscript-specialist | 1 h | spielstand 003 (Complete) | AC-13: Anmeldung der reservierten Schlüssel `log`, `verwaltung`, `messung`, `einstieg`, `logbuch` scheitert mit Nennung; `EigenabschnittQuelle` als `@abstract`-Klasse nach ADR-0002; `wert_lesen()` beim Platzbau, `laden(wert)` erst nach gelungenem Laden. Test: `tests/unit/spielstand/spielstand_eigenabschnitte_test.gd` |
| S3-12 | **[iPhone, Geräteblock]** Prüftest Brücke B — binäre Schlüssel, `getBigInt64`, `res://`-Laden, Base64 — `production/epics/spielstand/story-024-pruefbruecke-schluessel-res.md` | godot-specialist | 1,5 h | **S3-10 (im selben Sprint, einzige Kette)** | Journal-Schlüssel aus Log-Index und Generation (8 Byte Big Endian) kommen in Chromium und am iPhone numerisch geordnet zurück, `waechter` und `ersetzen_offen` davor; Längen aus AC-11 (n = 0, 1, 2, 3, 4, 1000 → 0, 4, 4, 4, 8, 1336) gelten im Web-Build und am iPhone. Evidenz: `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`. Nur im selben Gerätetermin wie S3-10 sinnvoll; fällt S3-10 aus, entfällt S3-12. |

Bewusst nicht eingeplant:

- **Frei, aber über dem Band von 12 Stories:** `weltdaten/story-003` (Abdruck mit SHA-256), `weltdaten/story-014` und `weltdaten/story-020` (Bauwerkzeug). Sie sind die ersten Kandidaten für ein `/sprint-plan update`, falls Kapazität frei wird, oder für Sprint 4.
- **`host/story-006` und `simulationskern/story-012`:** Das Skript sieht keine offene Story-Abhängigkeit, beide nennen aber im Text den Weltdaten-Lader (Klasse-B-Lader bzw. Lader für `R1`). Der Lader entsteht erst mit `weltdaten/story-007` bis `010`. Beide gelten deshalb nicht als frei.
- **In-Sprint-Ketten**, die erst nach Stories dieses Sprints frei würden: Simulationskern 015 und 017 (nach S3-01, S3-02), `spielstand/story-005` (nach S3-05), `spielstand/story-007` und `008` (nach S3-06, S3-03), `weltdaten/story-007` (nach S3-08, S3-09). Die Auswahlregel dieses Sprints lässt sie aus.
- **Host 020, 022, 023 (Gerät):** warten auf `host/story-012`, `013` und `016` und sind nicht erreichbar.
- **`simulationskern/story-021` (Architektur-Scan):** wartet auf `simulationskern/story-019`.
- **`host/story-014`:** wartet auf V3 und auf `host/story-013`.

## Carryover from Previous Sprint

Keine. Alle 20 Stories aus Sprint 1 und 2 stehen in `production/sprint-status.yaml` auf `done` und in ihren Story-Dateien auf Complete.

| Task | Reason | New Estimate |
|------|--------|-------------|
| — | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). `production/hours.md` hat keine Buchung für die Bauarbeit von Sprint 1 und 2; Prüfpunkt A steht auf 0 h. Liegt die Ist-Zeit darüber, ist auch dieser Plan zu groß. | mittel | hoch | V1 vor dem Sprintstart schließen. Bei Überschreitung `/estimate` und `/sprint-plan update`; dann zuerst die Could-Stories, danach S3-09 und S3-08 verschieben. |
| **Geräteblock.** Das iPhone ist im Sprintzeitraum nicht verfügbar, oder der Termin rutscht. S3-10 erreicht dann nicht Complete, S3-12 entfällt. | mittel | mittel | Chromium-Teil in der ersten Woche fertigstellen, Termin früh festlegen (V4). Fehlt das Gerät, geht S3-10 mit fertigem Chromium-Teil als Carryover in Sprint 4. Kein Must hängt am Gerät. |
| Die Prüfbrücke A zeigt, dass der Pufferweg am iPhone nicht trägt. Dann gilt laut Story Base64, und `IdbAdapter` (`spielstand/story-027`) baut darauf. | niedrig bis mittel | mittel | Das ist der Zweck des Prüftests. Das Ergebnis steht im Beleg und wird dem Nutzer gemeldet; es ändert keine ADR selbst. |
| Das HTTPS-Zertifikat aus dem Rollback-Test ist abgelaufen oder passt nicht mehr zum Heimnetz; ohne Secure Context startet Godot-Web am iPhone nicht. | niedrig bis mittel | mittel | Bei S3-10 vor dem Gerätetermin prüfen und notfalls ein neues selbst signiertes Zertifikat für den Server unter `tools/` erzeugen. |
| **Doppeltes Einfrieren.** `Kern._init` friert die `KernEinstellungen` schon ein (vorgezogen aus `simulationskern/story-013`). Die Story-Datei weiß davon nichts; `/dev-story` könnte das Einfrieren ein zweites Mal anlegen. | mittel | niedrig | Hinweis in S3-01. `/story-readiness` für S3-01 prüft den bestehenden Code zuerst; die Story ergänzt nur den Test und baut darauf auf. |
| **ADR-0003 §3 widerspricht dem Code** (`Time.get_time_zone_from_system()` statt `Date.getTimezoneOffset`). Prüfungen gegen ADR-0003 melden einen falschen Befund oder führen zu einem Rückbau. | hoch | niedrig | V2: Korrektur der ADR durch Nutzer und technical-director. Bis dahin gilt der Code mit TR-messung-002 und ADR-0002 §6. |
| **Kern-Scan unvollständig.** Der Scan-Test des Kerns prüft nicht ganz `src/kern/`. Neue Dateien aus S3-01 bis S3-04 können verbotene Aufrufe (Float, Zeitquellen) enthalten, ohne dass ein Test anschlägt. | mittel | mittel | Code-Review von S3-01 bis S3-04 prüft die neuen Dateien von Hand gegen das Control Manifest. Der vollständige Scan kommt mit `simulationskern/story-021`, die auf `story-019` wartet; bis dahin bleibt die Lücke offen und wird bei jeder Kern-Story im Review genannt. |
| **Fristen-Schnittstelle offen (V3).** S3-07 rechnet `platz_frist_abgelaufen` mit festen Werten (5000 ms). Ändert die Entscheidung zur Schnittstelle Namen oder Quelle von `platz_frist_ms`, muss S3-07 nachgezogen werden. | mittel | niedrig | S3-07 nimmt die Werte als injizierte Tuning-Werte, nicht hartkodiert. V3 vor `host/story-014` entscheiden, möglichst vor S3-07. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. Nicht in diesem Sprint, aber Sprint 4 oder 5 kann darauf stoßen. | hoch (später) | mittel | Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). Bis dahin plant kein Sprint Presentation-Stories. |
| **Kein Milestone und kein Risk Register.** Sprints werden ohne Zielmarke geplant; Risiken leben nur in den Sprint-Plänen und gehen zwischen Sprints verloren. | hoch | mittel | Vor Sprint 4 ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. |
| Sprint 1 und 2 wurden vor ihren eigenen Startdaten umgesetzt (Commits bis 2026-12-13). Die Sprintdaten beschreiben den Plan und nicht die Arbeitszeit; Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten (hängt an V1). Die Daten von Sprint 3 bleiben wie vorgegeben. |
| 12 Stories liegen über dem Band von `story_granularity: balanced` (6 bis 10). | mittel | niedrig | Must und Should zusammen sind 10 Stories und 10,5 h, unter den verfügbaren 12,8 h. Die zwei Could-Stories kommen nur aus Restzeit und Puffer. |

## Dependencies on External Factors

- **iPhone mit Safari** für den Geräteteil von S3-10 und S3-12. Safari am iPhone ist nicht über Playwright-WebKit ersetzbar (Guardrail des Control Manifest).
- **HTTPS im Heimnetz** mit selbst signiertem Zertifikat für die Auslieferung an das iPhone.
- **Entscheidungen von Nutzer und technical-director** zu V2 (ADR-0003 §3) und V3 (Fristen-Schnittstelle).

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
- [ ] Die Ist-Personenzeit von Sprint 1, 2 und 3 steht in `production/hours.md`
- [ ] Geräteblock: Chromium-Protokoll von S3-10 liegt vor; das iPhone-Protokoll liegt vor oder S3-10 steht als Carryover mit Grund im nächsten Plan
