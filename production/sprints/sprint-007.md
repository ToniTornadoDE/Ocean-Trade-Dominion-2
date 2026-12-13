# Sprint 7 — 2027-03-08 to 2027-03-21

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant. Sprint 4 bis 6 hatten empfohlen, ein Milestone anzulegen; das ist nicht geschehen (siehe Risiken).
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 6 und aus dem Lauf des Prüfskripts `tools/produktion/story_graph.py` abgeleitet.
> **QA Plan:** Für Sprint 7 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`; für Sprint 2 bis 6 wurde keiner geschrieben). `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5 und 6. Vorlage ist `production/sprints/sprint-006.md`; Aufbau, Kapazität, Risiken und Definition of Done sind von dort übernommen.
> **Story-Anzahl über dem Band:** Der Sprint plant 12 Stories (10 Must und Should, 2 Could). Das liegt über dem Band von `story_granularity: balanced` (6 bis 10). Die Größe wie in Sprint 3 bis 6 hat der Nutzer ausdrücklich verlangt; Sprint 3 bis 6 schafften je alle 12.
> **Auswahl:** Die 12 Stories sind vom Auftrag fest vorgegeben. Grundlage ist der Lauf `python3 -I tools/produktion/story_graph.py . --frei` nach Commit `d1b5f7e4` („narrow epic-wide story dependencies to break cycles“). Das Skript fand genau diese 12 freien Stories und 0 Zyklen bei 290 Stories und 60 Epic-Kanten. Alle 12 stehen in ihrer Story-Datei auf Ready, und ihre Abhängigkeiten im Abschnitt Dependencies sind in `production/sprint-status.yaml` alle `done`.
> **Abweichung von der Auswahlregel aus Sprint 6:** Sprint 6 ließ jede Story aus, deren Text einen noch nicht gebauten Baustein fachlich voraussetzt, und erlaubte keine Kette innerhalb des Sprints. `simulationskern/story-012` (S7-05) nennt im Abschnitt Dependencies „fachlich auch `production/epics/weltdaten/EPIC.md` (Lader für `R1`)“. Der vollständige Lader entsteht erst mit `weltdaten/story-010` (S7-01) in diesem Sprint. Weil die Liste fest ist, bleibt S7-05 im Sprint; sie hängt aber an S7-01 und beginnt erst nach deren Merge. Das ist die einzige Kette innerhalb des Sprints (siehe Risiken).
> **Gerätepflicht:** S7-07 (`spielstand/story-029`) verlangt im Beleg einen Handlauf auf dem iPhone. Sie ist in `production/sprint-status.yaml` mit [iPhone] markiert und bildet den Geräteblock dieses Sprints. Alle anderen Stories laufen headless oder mit Fakes.
> **ADR-Nachträge:** Alle ADR-Nachträge vom 2026-12-13 sind vom Nutzer freigegeben (Commit `4cb121d3`). Aus ihnen ergibt sich keine offene Vorbedingung.

## Sprint Goal

Sprint 7 vollendet den Weltdaten-Lader und öffnet damit den Weg in die Core-Schicht. Im Simulationskern kommen „Journal vor Wirkung“ als Tor zum Lade- und Journalweg, das Standardszenario `SZ` als Grundlage der Integrationstests, die Uhr-Plausibilität und der Architektur-Scan dazu. Im Spielstand folgen der Export `LWEX`, die Formatmigration, die Tab- und App-Erkennung und der erste Web-Testbau gegen den echten `IdbAdapter`. Dazu kommen die Formel `abstand_s` als einzige freie Core-Story, die Land-Kollision im Bauwerkzeug und der HausfarbenLeser.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 6 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2 bis 6. Die Stunden kann nur der Nutzer angeben. Der Zähler „Prüfpunkt A, ab Setup-Ende“ steht weiter auf 0 von 40 h, obwohl sechs Sprints umgesetzt sind. | Nutzer |
| V2 | Das iPhone ist für den Handlauf von S7-07 verfügbar. | Das AC von `spielstand/story-029` verlangt einen Handlauf auf dem iPhone im Beleg. Ohne Gerät kann die Story nicht schließen. | Nutzer |

Aus Sprint 6 erledigt: Die ADR-Nachträge sind freigegeben (Commit `4cb121d3`). Weiter offen und nicht blockierend für diesen Sprint ist die Klärung der gegenseitigen API-Abhängigkeit von Schiffe und Engpass (siehe Risiken). V1 und V2 blockieren den Sprintstart nicht; V2 blockiert nur den Abschluss von S7-07.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Logik-, Integrations- und Datenstories S7-01 bis S7-06 und S7-08 bis S7-12 | None: Tests unter `tests/unit/` und `tests/integration/` sowie ein Smoke-Check für S7-05, nichts zu zeigen außer Testläufen |
| Weltdaten-Lader bis Stufe 2 mit Bereichen, Kennungen und Verweisen (für S7-01) | exists (aus `weltdaten/story-008` und `009`) |
| Vollständiger Lader für die Regeldaten `R1` (für S7-05) | entsteht in S7-01; S7-05 beginnt erst danach |
| Zustandsmaschine des Kerns, `FakeSpeicher` und Kommando-Log (für S7-02, S7-09, S7-10) | exists (aus `simulationskern/story-010`, `018`, `019`) |
| Journal mit Kürzen, Datenprüfsumme und Fehlerinjektion im `FakeAdapter` (für S7-03) | exists (aus `spielstand/story-005`, `008`, `013`) |
| Abschnittsmigration in der Ladepipeline (für S7-04) | exists (aus `spielstand/story-014`) |
| `IdbAdapter` und asynchrones `FakeAdapter.oeffnen` (für S7-07 und S7-08) | exists (aus `spielstand/story-027`) |
| Preset „Testbau“ in `export_presets.cfg` (für den Chromium-Lauf von S7-07) | exists (`name="Testbau"`, aus `host/story-002`) |
| Fixture `platz_st.bin` aus dem Format `LWSS` (für S7-07) | exists (aus `spielstand/story-006`) |
| Regeldaten von Fracht (für S7-06) | exists (aus `fracht/story-004`) |
| Darstellung-Leser (für S7-12) | exists (aus `weltdaten/story-012`) |
| Umrissprüfung und Zerlegung in Strecken, Fixture `geometrie_k.gd` (für S7-11) | exists (aus `weltdaten/story-016`) |
| Playwright-Plugin `playwright@claude-plugins-official` für den Chromium-Lauf | exists (in Sprint 3 bis 6 benutzt) |
| iPhone für den Handlauf von S7-07 | V2 |

## Capacity

Die Kapazität ist wie in Sprint 1 bis 6 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 6 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. S7-07 bekommt 1,5 h, weil sie einen Web-Export, einen Chromium-Lauf und einen Handlauf auf dem iPhone enthält, wie S6-03 und S6-09. S7-11 bekommt 2 h, weil ihre Story-Datei als einzige dieses Sprints die Größe M trägt; das ist der obere Rand der Spanne.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **10,5 h** erwartet
  - Must Have: 6 × 1 h = 6,0 h
  - Should Have: 1 × 1,5 h + 3 × 1 h = 4,5 h
- Nice to Have: 3,0 h (1 × 2 h + 1 × 1 h). Bis zur verfügbaren Kapazität sind 2,3 h frei. S7-11 passt hinein; S7-12 nur, wenn Must und Should unter ihrer Schätzung bleiben.
- Neue Stories: 12, über dem Band von `story_granularity: balanced` (6 bis 10), auf ausdrücklichen Wunsch des Nutzers
- Carryover: keine

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Genau eine Story hängt von einer anderen Story dieses Sprints ab: S7-05 beginnt erst, wenn S7-01 gemergt ist. Drei Gruppen teilen sich Dateien oder Testgrundlagen und laufen jeweils nacheinander, siehe Risiken:

- Weltdaten: S7-01, S7-12 (Lader und Leser in `src/welt/`), danach S7-05, das den Lader nutzt.
- Simulationskern: S7-02, S7-09 (beide am Kern und an der Zustandsmaschine), danach S7-10, weil der Architektur-Scan auf dem entstandenen Kern laufen soll.
- Spielstand: S7-04, S7-03, S7-08, S7-07 (Ladepipeline, Export, Adapter und `FakeAdapter`).

Fracht (S7-06) und das Bauwerkzeug (S7-11) können parallel zu allen anderen laufen.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S7-01 | **Kritischer Pfad (Lader).** Lader Stufe 2, Tabellen und feste Prüfreihenfolge — `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` | godot-gdscript-specialist | 1 h | weltdaten 009 (Complete) | Eine fehlende oder doppelte Distanzzeile und `hafen_a` ≥ `hafen_b` ergeben `distanz_tabelle`, eine Region ohne Hafen ergibt `region_ohne_hafen`, eine leere Distanztabelle ergibt `tabelle_leer`; ein Katalog mit je einem Verstoß jeder der acht Arten meldet in der Reihenfolge aus Regel 13 jeweils die erste Art; `M` in verwürfelter Reihenfolge liefert Kennungen aufsteigend und die Paare (1,2) bis (3,4), und die Reihenfolge der Datei ändert den Abdruck nicht. Test: `tests/unit/weltdaten/weltdaten_lader_tabellen_test.gd` |
| S7-02 | **Kritischer Pfad (Kern).** Journal vor Wirkung — `production/epics/simulationskern/story-027-journal-vor-wirkung.md` | godot-gdscript-specialist | 1 h | simulationskern 010, 018, 019 (Complete) | AC-18: Ein abgelehntes Kommando liefert einen Grund und lässt Log und Prüfsumme unverändert, ein angenommenes erhält den nächsten Log-Index, und das Spielerkommando liegt beim Rücksprung im Fake-Speicher; AC-60: scheitert das Journal-Schreiben, lautet die Ablehnung `nicht_gesichert`, und Log, Zähler und Prüfsumme bleiben unverändert; AC-74: bei offenem Journal-Eintrag lautet die Ablehnung für ein zweites Spielerkommando `wartet_auf_sicherung`. Test: `tests/integration/simulationskern/simulationskern_journal_vor_wirkung_test.gd` |
| S7-03 | **Kritischer Pfad (Spielstand).** Export `LWEX` aus gespeicherten Bytes — `production/epics/spielstand/story-016-export-lwex.md` | godot-gdscript-specialist | 1 h | spielstand 005, 008, 013 (Complete) | AC-27: Mit den Plätzen 5 und 6 und den Journal-Einträgen 101 bis 104 (103 beschädigt, ein weiterer 102 mit kleinerer Generation), einem scheiternden Weltdaten-Lader und ohne Kern ergibt der Export den in der Story festgelegten Block; ohne gültigen Platz entsteht ein Rohexport beider Plätze und des Journals; während eines Platzschreibens ohne Antwort gelingt der Export ohne Warten mit dem neuesten bestätigten Platz. Test: `tests/integration/spielstand/spielstand_export_test.gd` |
| S7-04 | **Kritischer Pfad (Spielstand).** Ladepipeline Schritt 4 — Formatmigration — `production/epics/spielstand/story-015-formatmigration.md` | godot-gdscript-specialist | 1 h | spielstand 014 (Complete) | AC-25: Eine ältere Formatversion bei gleicher Schema-Version läuft durch die Formatmigration vor allen Abschnittsmigrationen, und fehlt dem älteren Kopf die Sicherungszeit, trägt der migrierte Platz 0, angezeigt als „unbekannt“; eine neuere Formatversion ergibt das in der Story festgelegte Ergebnis („Bitte aktualisieren“, Hinweis aus dem Review von `spielstand/story-014`). Test: `tests/integration/spielstand/spielstand_formatmigration_test.gd` |
| S7-05 | **Kritischer Pfad (Kern, nach S7-01).** Standardszenario `SZ` als Fixture — `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md` | godot-gdscript-specialist | 1 h | simulationskern 011 (Complete); **fachlich S7-01** (vollständiger Lader für `R1`) | `sz_bauen()` liefert einen Kern mit festem Seed, Regeldaten `R1`, Fake-Uhr, Fake-Scheibe, Fake-Speicher, Testsystemen und KI-Stub; das feste Kommando-Log und die Zeitleiste liegen unter `tests/fixtures/simulationskern/`, und zweimal gebaut ergeben sie dieselbe Prüfsumme; `R2` und eine geänderte Klasse-B-Datei liegen als Fixture vor. Typ Config/Data, Evidenz: Smoke-Check (`/smoke-check`), dazu der Doppelbau-Vergleich der Prüfsumme |
| S7-06 | **Kritischer Pfad (Core).** Formel `abstand_s` — `production/epics/fracht/story-008-formel-abstand-s.md` | godot-gdscript-specialist | 1 h | fracht 004 (Complete) | AC-8: T aus `auf_eff` folgt der Tabelle der Story (480 → 6300, 720 → 4200, 2000 → 1800 geklemmt, 17 → 172 800 geklemmt und die übrigen Zeilen); AC-9: bei `auf_eff` 480 sind `T_lo` 3150 und `T_hi` 9450, und `abstand_s` ist 7551 bei `w2` = 3000000000, 3150 bei `w2` = 0 und 9450 bei `w2` = 2^32 − 1. Test: `tests/unit/fracht/fracht_abstand_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S7-07 | [iPhone] Web-Testbau gegen `IdbAdapter` — AC-38, Teil ohne Kern — `production/epics/spielstand/story-029-web-testbau-adapter.md` | godot-specialist | 1,5 h | spielstand 006, 010, 012, 027 (Complete); host 002 (Complete); V2 | AC-38 (Teil): Die Prüfungen aus AC-16 und AC-37 bestehen gegen den IndexedDB-Adapter im Web-Build; AC-38 (Block): der Web-Testbau baut `ST` mit der Fake-Uhr `U`, der Block gleicht `platz_st.bin` byteweise, 2^62+1 kommt bitgleich zurück; AC-38 (Datenbank): die Datenbank ist eine andere als `/userfs`; die Läufe sind über das Playwright-Plugin dokumentiert, und ein Handlauf auf dem iPhone steht im Beleg. Evidenz: `production/qa/evidence/spielstand-web-testbau.md`, Skripte `tests/web/testgeruest_web.gd` und `tests/web/spielstand_web_test.gd` |
| S7-08 | Tab- und App-Erkennung, `persist()` und `storage.estimate` — `production/epics/spielstand/story-028-tab-app-erkennung.md` | godot-gdscript-specialist | 1 h | spielstand 027 (Complete) | Der Spielstand prüft beim Start über den Adapter, ob das Spiel als Home-Screen-App läuft (`display-mode: standalone`), im Fake über einen Schalter; in der App fragt er bei jedem Start `persist()` an, bis die Antwort true ist, im Tab bleibt der Zustand „Probe im Browser“; der Adapter stellt `navigator.storage.estimate` bereit, und fehlt die Browser-Speicher-API, gilt das Spiel als Tab. Die Anzeige des Bands gehört zu `spielstand/story-037` und ist nicht Teil dieser Story. Test: `tests/unit/spielstand/spielstand_tab_app_test.gd` |
| S7-09 | Uhr-Plausibilität und Rückfrage — `production/epics/simulationskern/story-020-uhr-plausibilitaet-und-rueckfrage.md` | godot-gdscript-specialist | 1 h | simulationskern 013, 019 (Complete) | AC-25: Liegt die Uhr genau `uhr_plausibel_s` nach der Spielzeit, rechnet der Kern; beim Wert + 1 bleibt er in Laden mit 0 Ereignissen und fragt, „Ja“ holt vollständig nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut; AC-59: aus Live oder Pausiert mit Uhr `uhr_plausibel_s` + 1 wechselt der Kern nach Laden, rechnet 0 Ereignisse und stellt die Rückfrage. Test: `tests/unit/simulationskern/simulationskern_uhr_rueckfrage_test.gd` |
| S7-10 | Architektur-Scan des Kern-Quelltexts — `production/epics/simulationskern/story-021-architektur-scan.md` | godot-gdscript-specialist | 1 h | simulationskern 019 (Complete); empfohlen nach S7-02 und S7-09 | AC-02: Der Scan findet im Kern 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale oder transzendente Funktionen und 0 Bezüge auf UI-Klassen; AC-58: in Kern und Fachsystemen und im Zustand nach `SZ` findet er 0 Tag-Listen und 0 Vorkommen von `tags_gekappt` und `tags_je_objekt_max`. Test: `tests/unit/simulationskern/simulationskern_architektur_scan_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S7-11 | Bauwerkzeug, Land-Kollision der Bögen — `production/epics/weltdaten/story-017-bau-land-kollision.md` | godot-gdscript-specialist | 2 h | weltdaten 016 (Complete) | Der Bogen 1–2 mit Kontrollpunkt (160,300) und der gerade Bogen 3–4 brechen den Build mit dem Paar ab; der Bogen 1–2 mit Kontrollpunkt (40,300) und der Bogen 1–3 mit Kontrollpunkt (110,210) lassen ihn weiterlaufen, der zweite berührt Land nur innerhalb von `hafen_freiraum`; der Bogen 1–3 mit Kontrollpunkt (130,230) bricht ab. Test: `tests/unit/weltdaten_bau/weltdaten_bau_land_test.gd` |
| S7-12 | HausfarbenLeser (schmale Teilsicht für den Kern) — `production/epics/weltdaten/story-013-hausfarben-leser.md` | godot-gdscript-specialist | 1 h | weltdaten 012 (Complete) | `hex(&"minze")` liefert für einen gültigen Schlüssel den Eintrag, etwa `"#B884F0"`, ein unbekannter Schlüssel liefert `""`; ein Eintrag, der nicht `#` plus genau sechs Hex-Ziffern ist, liefert `""` und einen Protokolleintrag, die übrigen bleiben lesbar; fehlt `hausfarben.json` ganz, liefert jeder Schlüssel `""`, und die Regeldaten laden. Test: `tests/unit/weltdaten/weltdaten_hausfarben_test.gd` |

### Warum diese Reihenfolge

- **S7-01** ist der vollständige Lader. Laut Story-Datei schaltet sie `weltdaten/story-011`, `023` und `024` frei. Fachlich warten außerdem `host/story-006`, `simulationskern/story-012` (S7-05), `liniennetz/story-001` und `schiffe/story-001` auf den Lader. An `host/story-006` hängen `host/story-007` bis `023`, an `liniennetz/story-001` die `LiniennetzApi` und `wirtschaft/story-001`, an der `LiniennetzApi` wiederum `fracht/story-002` und `schiffe/story-007`. Damit ist S7-01 der Schlüssel zur Core-Kette und zur ganzen Host-Kette.
- **S7-02** schaltet `simulationskern/story-028`, `029` und `030` frei. Über `029` und `030` hängt der Lade- und Journalweg des Kerns daran und mit ihm `spielstand/story-030`.
- **S7-03** schaltet `spielstand/story-017`, `018` und `022` frei; über `018` auch `019`, über `022` auch `030`.
- **S7-04** ist Vorgängerin von `spielstand/story-030`, der Zusammenführung von Ladepipeline und Kern. Sie steht hinter S7-03, weil S7-03 mehr Folgestories freischaltet, wird aber vor S7-03 bearbeitet, wenn beide dieselbe Ladepipeline berühren (siehe Risiken).
- **S7-05** schaltet `simulationskern/story-023` (Nachholen in Scheiben) und `043` (Golden Run) frei. Alle Integrationstests des Kerns ab `023` laufen auf `SZ`. Sie steht erst an fünfter Stelle, weil sie den Lader aus S7-01 braucht.
- **S7-06** ist die einzige freie Core-Story und schaltet `fracht/story-012` (Ereignis „Fracht entsteht“) frei. Sie hält die Core-Schicht in Bewegung, bis die Folgen von S7-01 frei sind.
- **S7-07** schaltet `spielstand/story-036` frei und prüft den echten Speicherweg im Browser zum ersten Mal mit dem vollen Block. Sie ist Should, weil sie das Gerät braucht (V2).
- **S7-08** schaltet `spielstand/story-037` und `042` frei. `037` hängt zusätzlich am fehlenden Epic „Presentation“ und bleibt darum gesperrt; nur `042` wird tatsächlich erreichbar.
- **S7-09** und **S7-10** schalten keine Story frei. S7-10 steht am Ende der Kern-Gruppe, weil der Scan laut Story auf dem entstandenen Kern laufen soll; je später er läuft, desto mehr Quelltext prüft er.
- **S7-11** schaltet `weltdaten/story-018` und `022` frei. Ihr Weg endet wie in Sprint 6 am Datenbestand `weltdaten/story-026`, der blockiert ist, bis die Arbeit am GDD Karte und Netzdarstellung die Bögen festlegt.
- **S7-12** schaltet keine Story frei. Ihre Anforderung stammt aus ADR-0004 §4 und aus Reederei-Identität Regel 10; es gibt keinen Eintrag im TR-Registry und kein Epic zur Reederei-Identität.

Bewusst nicht eingeplant:

- **In-Sprint-Ketten**, die erst nach Stories dieses Sprints frei würden: `weltdaten/story-011`, `023`, `024`, `host/story-006`, `liniennetz/story-001`, `schiffe/story-001` (nach S7-01), `simulationskern/story-028`, `029` (nach S7-02), `simulationskern/story-023`, `043` (nach S7-05), `spielstand/story-017`, `018`, `022` (nach S7-03), `fracht/story-012` (nach S7-06), `spielstand/story-036` (nach S7-07), `spielstand/story-042` (nach S7-08), `weltdaten/story-018` (nach S7-11). Sie kommen frühestens über `/sprint-plan update` als Nachrücker in Frage.
- **Abhängigkeiten auf nicht vorhandene Epics** (vom Prüfskript als unaufgelöste Bezüge gemeldet): `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“. Diese Stories bleiben gesperrt, bis die Epics existieren.

## Carryover from Previous Sprint

Keine. Alle 12 Stories aus Sprint 6 stehen in `production/sprint-status.yaml` auf `done` und in ihren Story-Dateien auf Complete.

| Task | Reason | New Estimate |
|------|--------|-------------|
| — | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Kette innerhalb des Sprints: S7-05 hängt an S7-01.** `simulationskern/story-012` braucht die Regeldaten `R1` aus dem vollständigen Lader. Verzögert sich S7-01, verschiebt sich S7-05 und mit ihr der Start von `simulationskern/story-023` und `043` im nächsten Sprint. Die Auswahlregel aus Sprint 6 hätte S7-05 ausgeschlossen; der Auftrag gibt die Liste fest vor. | mittel | mittel | S7-01 als erste Story bearbeiten und mergen. S7-05 beginnt erst danach. Hängt S7-01 länger als einen Tag, S7-05 mit `/sprint-plan update` in Sprint 8 schieben statt `R1` an einem halbfertigen Lader vorbei zu bauen. |
| **Abhängigkeiten auf nicht vorhandene Epics.** Das Prüfskript meldet drei unaufgelöste Bezüge: `host/story-018` → „Epic Karte“, `spielstand/story-031` → „Epic identitaet“, `spielstand/story-037` → „Epic Presentation“. Diese Stories und alle ihre Folgestories können nie frei werden. S7-08 schaltet `037` nur scheinbar frei. | hoch | mittel | Vor Sprint 8 entscheiden, ob die drei Epics angelegt werden (`/create-epics`) oder ob die Bezüge auf vorhandene Stories umgestellt werden. Bis dahin plant kein Sprint eine Story, deren Weg über diese Bezüge läuft. |
| **Feature- und Präsentations-Epics fehlen noch.** Unter `production/epics/` liegen nur die Epics engpass, fracht, host, liniennetz, schiffe, simulationskern, spielstand, weltdaten und wirtschaft, also Foundation und Core. Es gibt kein Epic für die Feature-Schicht und keines für die Präsentation (Karte, Reederei-Identität, Oberfläche). Nach dem Lader und dem Lade- und Journalweg läuft der Backlog ohne diese Epics leer, und nichts davon ist für einen Spieler sichtbar. | hoch | hoch | Vor Sprint 8 die Feature- und Präsentations-Epics aus den GDDs ableiten (`/create-epics`, danach `/create-stories`). Davor die ADR zur Web-Plattform schreiben (nächste Zeile). Ein Milestone legt fest, ab wann die Foundation-Schicht „genug“ ist und die Präsentation beginnt. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch | mittel | Weiter offen aus Sprint 3 bis 6. Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). Kein Sprint plant bis dahin Presentation-Stories. |
| **Gemeinsame Spielstand-Dateien.** S7-03, S7-04, S7-07 und S7-08 bauen eigene Dateien, berühren aber wahrscheinlich auch `src/spielstand/spielstand.gd`, die Ladepipeline, den `IdbAdapter` und den `FakeAdapter`. Andere Instanzen setzen Stories parallel um; parallele Arbeit führt zu Konflikten. | mittel | niedrig | Reihenfolge S7-04, S7-03, S7-08, S7-07, nacheinander mergen. Vor jedem Commit `git log -5 --oneline` und `git status` prüfen; bearbeitet eine andere Session dieselbe Datei, anhalten und melden. |
| **Gemeinsamer Kern-Quelltext.** S7-02 und S7-09 ändern beide die Annahme und die Zustandsmaschine des Kerns; S7-10 scannt den Kern-Quelltext und kann an Änderungen aus S7-02 und S7-09 scheitern. | mittel | niedrig | S7-02, dann S7-09, dann S7-10 nacheinander mergen. Findet der Scan einen Verstoß, wird er in der Story behoben, die ihn eingebracht hat. |
| **Lader und Leser in denselben Dateien.** S7-01 ändert den Lader in `src/welt/lader.gd`; S7-12 baut den HausfarbenLeser neben dem Darstellung-Leser, der vom Lader als Teil von `LadeBefund` gebaut wird. Die Story-Datei von `weltdaten/story-013` ist am 2026-12-13 im Arbeitsbaum bereits geändert; eine andere Instanz arbeitet offenbar daran. | mittel | niedrig | S7-01 vor S7-12 mergen. Vor Beginn von S7-12 mit `git status` und `git log` prüfen, ob die andere Instanz die Story schon umsetzt; dann nichts doppelt bauen. |
| **Chromium-Lauf und Handlauf von S7-07.** Die Story braucht Web-Export, Testbau, Playwright-Plugin und das iPhone. Der Smoke-Antwortzähler der Brücke war ein offener Hinweis aus dem Review von `spielstand/story-026`; S6-03 sollte ihn prüfen. | mittel | mittel | Den Weg aus `spielstand/story-027` wiederverwenden. Den Handlauf in einem Geräteblock bündeln (V2). Fehlt das Gerät, schließt S7-07 nicht; die Chromium-Läufe werden trotzdem ausgeführt und im Beleg festgehalten. |
| **Land-Kollision ist größer als die übrigen Stories.** `weltdaten/story-017` ist als M geschätzt, alle anderen als S. Die Geometrie (Bogen gegen Küste, Freiraum um Häfen) kann über die angesetzten 2 h gehen. | mittel | niedrig | S7-11 ist Could und kommt nur aus der Restzeit. Läuft sie über 2 h, wird sie mit `/sprint-plan update` nach Sprint 8 geschoben; ihr Weg endet ohnehin am blockierten `weltdaten/story-026`. |
| **`kern_regeln.json` mit roher JSON-Zahl.** `tests/fixtures/simulationskern/kern_regeln.json` führt Zahlen als JSON-Zahl und wird mit `int()` gelesen; das widerspricht ADR-0004 §2. S7-05 legt neue Fixtures unter `tests/fixtures/simulationskern/` an (Kommando-Log, Zeitleiste, `R2`, Klasse-B-Datei). Folgen sie dem alten Muster, wächst die Abweichung. | mittel | niedrig | Empfehlung an `/dev-story` für S7-05: alle neuen Zahlen als Text führen und über `Ganzzahl.lesen` lesen. Die Umstellung der bestehenden Werte bleibt beim Leser des Abschnitts `kern`; ohne Besitzer-Story mit `/create-stories` eine kleine Story anlegen. |
| **Zu neue Platzformate in S7-04.** Das Review von `spielstand/story-014` hat festgehalten, dass `015` ein Platzformat, das neuer ist als der Build, mit „Bitte aktualisieren“ behandeln soll. | niedrig | niedrig | `/story-readiness` für S7-04 prüft, dass das AC-25 diesen Fall abdeckt und mit der Regel für Abschnittsversionen aus S6-04 übereinstimmt. |
| **Gegenseitige API-Abhängigkeit Schiffe und Engpass.** Sprint 6 verlangte die Klärung vor Sprint 7, ob `schiffe/story-007` gegen eine abstrakte `EngpassApi` ohne fertige `engpass/story-003` gebaut werden darf (ADR-0005 §1, `apis_verdrahten`). Nach Commit `d1b5f7e4` meldet das Prüfskript 0 Zyklen; eine dokumentierte fachliche Entscheidung dazu gibt es nicht. | mittel | hoch (später) | Kein Task in diesem Sprint, weil keine Schiffe- oder Engpass-Story eingeplant ist. Vor der Planung von `schiffe/story-007` mit technical-director klären und die Entscheidung als ADR-Nachtrag festhalten. |
| **Nur genau 12 Stories frei.** Fällt eine Story aus (Blocker in `/story-readiness`), gibt es keinen Nachrücker. | mittel | mittel | S7-01 und S7-02 zuerst. Nach ihrem Abschluss mit `/sprint-plan update` die frei gewordenen Stories (`weltdaten/story-011`, `023`, `024`, `host/story-006`, `simulationskern/story-028`, `029`) als Nachrücker prüfen. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). `production/hours.md` hat keine Buchung für die Bauarbeit von Sprint 1 bis 6; Prüfpunkt A steht auf 0 von 40 h. Liegt die Ist-Zeit darüber, ist auch dieser Plan zu groß. | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. Bei Überschreitung `/estimate` und `/sprint-plan update`; dann zuerst die Could-Stories, danach S7-10 und S7-09 verschieben. |
| **Kein Milestone und kein Risk Register.** Weiter offen aus Sprint 3 bis 6. Die Vorbedingungen und Risiken wandern von Plan zu Plan, und ohne Milestone gibt es keinen Maßstab, wann die Foundation-Schicht „genug“ ist. | hoch | mittel | Vor dem Sprintstart ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. Die Risiken dieses Plans sind der erste Inhalt. |
| **Kein QA-Plan seit Sprint 1.** Für Sprint 2 bis 6 wurde `/qa-plan sprint` nicht ausgeführt, obwohl jeder Plan es verlangte. | hoch | mittel | `/qa-plan sprint` vor der ersten Story dieses Sprints. Die Definition of Done verlangt den QA-Plan. |
| Sprint 1 bis 6 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten (hängt an V1). |
| 12 Stories liegen über dem Band von `story_granularity: balanced` (6 bis 10). | mittel | niedrig | Must und Should zusammen sind 10 Stories und 10,5 h, unter den verfügbaren 12,8 h. Die zwei Could-Stories kommen nur aus der Restzeit von 2,3 h. |

## Dependencies on External Factors

- **Stundenbuchung** durch den Nutzer (V1).
- **iPhone** für den Handlauf von S7-07 (V2).
- **Entscheidung über die fehlenden Epics** Karte, identitaet und Presentation sowie über die Feature-Epics, vor Sprint 8 (kein Blocker für diesen Sprint).
- **Klärung der gegenseitigen API-Abhängigkeit** von Schiffe und Engpass durch technical-director, vor der Planung von `schiffe/story-007` (kein Blocker für diesen Sprint).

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
- [ ] Die Ist-Personenzeit von Sprint 1 bis 7 steht in `production/hours.md`
- [ ] S7-01 ist gemergt, bevor S7-05 beginnt
- [ ] S7-05: Zwei Bauvorgänge von `SZ` ergeben dieselbe Prüfsumme, und der Smoke-Check ist bestanden
- [ ] S7-07: Chromium-Protokoll und Handlauf auf dem iPhone liegen in `production/qa/evidence/spielstand-web-testbau.md`
- [ ] Es gibt eine Entscheidung, wie mit den drei Bezügen auf nicht vorhandene Epics und mit den fehlenden Feature- und Präsentations-Epics umgegangen wird

## Nachrücker

- weltdaten/story-011 (Startbudget des Laders) ist durch den Abschluss von S7-01 frei geworden und in diesem Sprint headless umgesetzt (Commit e041ed03). Der Messlauf auf dem iPhone fehlt; die Story bleibt In Progress.
