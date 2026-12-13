# Sprint 6 — 2027-02-22 to 2027-03-07

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt weiter). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant. Sprint 4 und 5 hatten empfohlen, ein Milestone anzulegen; das ist nicht geschehen (siehe Risiken).
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt weiter). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 5 und aus den offenen Hinweisen der Code-Reviews von Sprint 5 abgeleitet.
> **QA Plan:** Für Sprint 6 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`; für Sprint 2 bis 5 wurde keiner geschrieben). `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Eigenständige Planung wie in Sprint 5. Vorlage ist `production/sprints/sprint-005.md`; Aufbau, Kapazität, Auswahlregel, Risiken und Definition of Done sind von dort übernommen.
> **Story-Anzahl über dem Band:** Der Sprint plant 12 Stories (10 Must und Should, 2 Could). Das liegt über dem Band von `story_granularity: balanced` (6 bis 10). Die Größe wie in Sprint 3 bis 5 hat der Nutzer ausdrücklich verlangt; Sprint 3, 4 und 5 schafften je alle 12.
> **Auswahlregel:** Geplant sind nur Stories mit Status Ready, deren Abhängigkeiten im Abschnitt Dependencies am 2026-12-13 alle Complete sind, geprüft in `production/sprint-status.yaml` und in der Story-Datei. Eine Story, deren Text einen noch nicht gebauten Baustein fachlich voraussetzt (etwa den Weltdaten-Lader oder die `*Api`-Klasse eines anderen Fachsystems), gilt wie in Sprint 3 bis 5 nicht als frei. Es gibt keine Ausnahme und keine Kette innerhalb des Sprints. Die Reihenfolge folgt zuerst dem Kritischen Pfad (wie viele und welche Folgestories eine Story freischaltet und ob deren Weg offen ist), danach der Schicht. **Am 2026-12-13 sind nach dieser Regel genau 12 Stories frei; alle 12 sind eingeplant.** Damit kommen auch die drei Bauwerkzeug-Stories `weltdaten/story-015`, `016` und `019` in den Sprint, die Sprint 5 zurückgestellt hatte, weil ihr Weg am blockierten `weltdaten/story-026` endet. Sie stehen am Ende.
> **Abweichung von der Kandidatenliste des Auftrags:** Mehrere Stories, die beim Auftrag als „frei geworden“ genannt waren, sind nach der Prüfung nicht frei. Sie stehen mit der fehlenden Abhängigkeit unter „Bewusst nicht eingeplant“.
> **Gerätepflicht:** Keine der 12 Stories braucht das iPhone. Es ist keine Story mit [iPhone] markiert und es gibt in diesem Sprint keinen Geräteblock. S6-03 und S6-09 laufen nur in Chromium.

## Sprint Goal

Sprint 6 schließt die nächsten Glieder der Foundation-Ketten: die Zustandsmaschine des Simulationskerns als Tor zu Journal, Laden und Nachholen, den Weltdaten-Lader Stufe 2 als vorletzten Schritt vor dem vollständigen Lader, und im Spielstand den echten `IdbAdapter`, das Journal mit Kürzen, die Abschnittsmigration und die Gründung. Dazu kommen die Regeldaten von Fracht als einzige freie Core-Story, der Darstellung-Leser, die Web-Verifikation der Weltdaten und drei Prüfungen des Bauwerkzeugs.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 5 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2 bis 5. Die Stunden kann nur der Nutzer angeben. Der Zähler „Prüfpunkt A, ab Setup-Ende“ steht weiter auf 0 von 40 h, obwohl fünf Sprints umgesetzt sind. | Nutzer |

Aus Sprint 5 erledigt: V9 (Freigabe der ADR-Nachträge V2 bis V8) ist vom Nutzer freigegeben (Commit `0426917f`). V10 ist entschieden: Die Zähler von `Besitz` zählen unter dem Abschnitt `kern` der Prüfsumme. Damit gibt es außer V1 keine offene Vorbedingung. V1 blockiert den Sprintstart nicht, siehe Risiken.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Kern-, Weltdaten-, Spielstand- und Fracht-Stories S6-01, S6-02, S6-04 bis S6-08 und S6-10 bis S6-12 | None: Logik und Integration mit Tests unter `tests/unit/` und `tests/integration/`, nichts zu zeigen außer Testläufen |
| Preset „Testbau“ in `export_presets.cfg` (für die Chromium-Läufe von S6-03 und S6-09) | exists (`name="Testbau"`, aus `host/story-002`) |
| `src/spielstand/adapter/idb_bruecke.js` mit Öffnen, Beanspruchen, Schreiben, Lesen und Löschen (für S6-03) | exists (aus `spielstand/story-025` und `026`) |
| Smoke-Szene der Brücke `tests/web/bruecke_smoke.tscn` | exists (aus `spielstand/story-025`, erweitert in `026`); S6-03 legt daneben `tests/web/idb_adapter_smoke.gd` an |
| Headless-Referenzabdruck aus `weltdaten/story-004` (für S6-09) | exists (Konstante im Test `tests/unit/weltdaten/weltdaten_engine_verifikation_test.gd`) |
| Beispieldatei unter `assets/data/` (für S6-09) | zu prüfen in `/story-readiness`; fehlt sie, legt S6-09 sie an |
| `FakeUhr`, `FakeSichtbarkeit`, `FakeSpeicher` (für S6-01) | exists (aus `simulationskern/story-009` und `010`) |
| Playwright-Plugin `playwright@claude-plugins-official` für die Chromium-Läufe | exists (in Sprint 3 bis 5 benutzt) |

## Capacity

Die Kapazität ist wie in Sprint 1 bis 5 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 5 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. S6-03 und S6-09 bekommen je 1,5 h, weil sie einen Web-Export und einen Chromium-Lauf enthalten, wie S4-07 und S5-05.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **11,0 h** erwartet
  - Must Have: 1 × 1,5 h + 5 × 1 h = 6,5 h
  - Should Have: 1 × 1,5 h + 3 × 1 h = 4,5 h
- Nice to Have: 2,0 h (2 × 1 h). Bis zur verfügbaren Kapazität sind 1,8 h frei. Die erste Could-Story passt hinein; die zweite nur, wenn Must und Should unter ihrer Schätzung bleiben.
- Neue Stories: 12, über dem Band von `story_granularity: balanced` (6 bis 10), auf ausdrücklichen Wunsch des Nutzers
- Carryover: keine

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Keine Story dieses Sprints hängt von einer anderen Story dieses Sprints ab. Zwei Gruppen teilen sich Dateien oder Testgrundlagen: die Spielstand-Stories S6-03, S6-04, S6-05 und S6-08 (alle nutzen `FakeAdapter`, S6-03 stellt `oeffnen` um) und die Lader-Stories S6-02 und S6-07 (der Darstellung-Leser wird vom Lader gebaut). Beide Gruppen laufen nacheinander, siehe Risiken. Alle anderen können parallel laufen.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S6-01 | **Kritischer Pfad (Kern).** Zustandsmaschine und Annahme nach Zustand — `production/epics/simulationskern/story-019-zustandsmaschine-und-annahmeregeln.md` | godot-gdscript-specialist | 1 h | simulationskern 009, 010, 013, 018 (Complete) | AC-19: Spielerkommandos nur in Live angenommen, sonst `nicht_live` ohne Vormerkung, KI-Kommandos nach den Regeln der Zustände; AC-20: Rückstand `live_rueckstand_max_s` und Wert + 1 trennen „erst fällige Ereignisse, dann Kommando“ von der Ablehnung; AC-24: mit `FakeUhr` und `FakeSichtbarkeit` gelten Live, Nachholen und Pausiert (0 Ereignisse) in der richtigen Folge. Test: `tests/unit/simulationskern/simulationskern_zustandsmaschine_test.gd` |
| S6-02 | **Kritischer Pfad (Lader).** Lader Stufe 2, Bereiche, Kennungen und Verweise — `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md` | godot-gdscript-specialist | 1 h | weltdaten 008 (Complete) | Für jedes Zahlenfeld des Schemas sind Unter- und Obergrenze gültig und Grenze ±1 ungültig mit `bereich`, `geschwindigkeit` 0 und `start_kais` 0 ungültig, nie geklemmt; doppelte Kennung und Kennung 0 ergeben `kennung`, nicht auflösbarer Verweis ergibt `verweis`; bei `bereich` und `kennung` im selben Katalog meldet der Lader `bereich`. Test: `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd` |
| S6-03 | **Kritischer Pfad (IdbAdapter).** `IdbAdapter` — GDScript-Übersetzung zur Brücke — `production/epics/spielstand/story-027-idb-adapter.md` | godot-specialist | 1,5 h | spielstand 004, 026 (Complete); Nachtrag V8 (freigegeben) | `IdbAdapter` implementiert alle Funktionen von `SpeicherAdapter` mit Signalen wie `FakeAdapter`; alle Callbacks liegen in Mitgliedsvariablen mit genau einem `Array`-Parameter, ein Test prüft das über die Quelle; int64-Werte gehen nur als Puffer (oder Base64) über die Brücke, 2^62+1 kommt bitgleich zurück; `oeffnen(auftrag_id)` meldet über `fertig(auftrag_id, ergebnis, daten)` (V8), und `FakeAdapter.oeffnen` wird auf denselben asynchronen Weg umgestellt, samt aller Tests, die es nutzen. Evidenz: Chromium-Lauf über das Playwright-Plugin im Preset Testbau, `production/qa/evidence/spielstand-idb-adapter.md`, Smoke `tests/web/idb_adapter_smoke.gd` |
| S6-04 | **Kritischer Pfad (Spielstand).** Ladepipeline Schritt 5 — Abschnitte prüfen und migrieren — `production/epics/spielstand/story-014-abschnittsmigration.md` | godot-gdscript-specialist | 1 h | spielstand 006, 009, 010 (Complete) | AC-23: Plätze mit `alpha` Version 1 und Version 3, ohne `beta` mit und ohne vorgesehene Migration, ohne `messung`, ohne `logbuch`, ohne Eintrag `prognose` in `verwaltung` oder mit unbekanntem Abschnitt ergeben je das in der Story festgelegte Ergebnis. Test: `tests/integration/spielstand/spielstand_abschnittsmigration_test.gd` |
| S6-05 | **Kritischer Pfad (Spielstand).** Journal — Einträge anhängen, `log_beginn` und Kürzen — `production/epics/spielstand/story-013-journal-kuerzen.md` | godot-gdscript-specialist | 1 h | spielstand 004, 012 (Complete) | AC-09: Zwischenstände mit Start 40 und 95 und ein Auftrag mit Start 95 und `log_ende` 130 ergeben `log_beginn` 40 und 90 Einträge; AC-20: scheitert das zweite Platzschreiben nach bestätigtem ersten, bleiben alle Einträge, erst nach zwei Bestätigungen wird gekürzt; ein Journal-Eintrag trägt die Kommandoart als Text (`takt_setzen`), nicht als Nummer. Lebensdauer und Start der Auftrags-ID des Platzschreibers klären (Hinweis aus dem Review von `spielstand/story-012`). Test: `tests/integration/spielstand/spielstand_journal_test.gd` |
| S6-06 | **Kritischer Pfad (Core).** Regeldaten von Fracht laden und prüfen — `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md` | godot-gdscript-specialist | 1 h | fracht 001 (Complete); Epic weltdaten: Hafenkennungen über `hat_kennung` (aus `weltdaten/story-007`, Complete); der Datei-Lader ist laut Story Out of Scope | AC-7: `deckel_teu` 120 und 3000 werden angenommen, mit 120 ergibt AC-4 Zeile 1 bei `wartend_ij` 110 die Menge 10; AC-18 (Regeldaten): Dakar `basis` 40 mit amp 16 abgelehnt, mit amp 15 angenommen; AC-18 (Startwerte): `aufkommen` und `anziehung` je Hafenkennung wie in der Tabelle, eine unbekannte Hafenkennung lässt das Laden scheitern. Test: `tests/unit/fracht/fracht_regeldaten_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S6-07 | Darstellung-Leser und nicht blockierender Fehlerpfad — `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md` | godot-gdscript-specialist | 1 h | weltdaten 001, 002, 008 (Complete) | Fehlen die Darstellungsdaten oder ist ein Bogen fehlerhaft, liefert der Leser eine leere Bogenliste, das Paar steht in `darstellungsfehler` und das Protokoll hat einen Eintrag mit Art und Kennung; der Abdruck der Regeldaten ist mit und ohne Darstellungsdaten gleich; fehlt die Lage eines Hafens, gibt es keine Lage, und der Hafen bleibt in der Regeldaten-Liste. Test: `tests/unit/weltdaten/weltdaten_darstellung_test.gd` |
| S6-08 | Gründung — `welt_anlegen` auf dem Spielstand — `production/epics/spielstand/story-021-gruendung-welt-anlegen.md` | godot-gdscript-specialist | 1 h | spielstand 009, 012 (Complete) | Mit Bestätigung steigt die Generation, beide Plätze tragen den Startzustand mit Sicherungsnummer höchste lokale gültige + 1 und + 2, alte Journal-Einträge werden nicht wiedergegeben; ein zweiter Aufruf bei laufender Gründung und jeder Aufruf nach `gescheitert` liefert −1; jede `EigenabschnittQuelle` erhält `laden(neue_welt_wert())` vor `welt_angelegt` in Anmeldereihenfolge; ohne Datenbank `&"nicht_verfuegbar"`, bei Fehlern eines Platzes `&"gescheitert"`. Test: `tests/integration/spielstand/spielstand_gruendung_test.gd` |
| S6-09 | Verifikation im Web-Export (Chromium, Exportfilter) — `production/epics/weltdaten/story-005-verifikation-web-export.md` | godot-specialist | 1,5 h | weltdaten 004 (Complete) | Im Testbau gibt die Testgerüst-Szene für die feste Eingabe aus `weltdaten/story-004` denselben Abdruck aus wie der headless-Referenzwert; eine Beispieldatei unter `assets/data/` liegt im Web-Export byte-gleich und ohne `.import`-Umwandlung vor; je Lauf ein retained Beleg mit beiden Vergleichswerten. Evidenz: Chromium-Lauf über das Playwright-Plugin, `production/qa/evidence/weltdaten-web-verifikation.md` |
| S6-10 | Bauwerkzeug, Umrissprüfung und Zerlegung in Strecken — `production/epics/weltdaten/story-016-bau-umriss-segmentierung.md` | godot-gdscript-specialist | 1 h | weltdaten 014 (Complete) | Ein nicht geschlossener Umriss und ein Umriss mit Schleife brechen den Build ab und nennen die Landmasse, ein geschlossener Umriss besteht; ein Bogen wird in genau `segmente` Strecken zerlegt, deren Längensumme der Kartenlänge aus `weltdaten/story-014` entspricht. Fixture: `tests/fixtures/weltdaten/geometrie_k.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S6-11 | Bauwerkzeug, Toleranzband und Dreiecksregel — `production/epics/weltdaten/story-015-bau-toleranzband-dreiecksregel.md` | godot-gdscript-specialist | 1 h | weltdaten 014 (Complete) | `M`, Paar 1–4, Länge 10000, `toleranz_pm` 150: Distanzen 85 und 115 bestehen, 84 und 116 brechen ab; `D` mit d(1,2) = 185 und d(2,3) = 220: d(1,3) = 405 besteht, 406 bricht ab; `dreiecke_geprueft` nennt 660 bei 12 Häfen und 6900 bei 25 Häfen. Fixtures: `tests/fixtures/weltdaten/geometrie_d.gd`, `welt_katalog_fabrik.gd` |
| S6-12 | Bauwerkzeug, Hafenabstand und Referenzraum — `production/epics/weltdaten/story-019-bau-hafenabstand-referenzraum.md` | godot-gdscript-specialist | 1 h | weltdaten 014 (Complete) | Zwei Häfen im Abstand 39 dp brechen den Build ab, 40 dp nicht; x = 390 besteht, 391 bricht ab und nennt den Punkt, entsprechend y = 844 und 845; ein Verbindungspunkt außerhalb des Referenzraums bricht ab, ein Kontrollpunkt darf außerhalb liegen (x −250 bis 650, y −200 bis 1100). Test: `tests/unit/weltdaten_bau/weltdaten_bau_lage_test.gd` |

### Warum diese Reihenfolge

- **S6-01** schaltet `simulationskern/story-020`, `021` (Architektur-Scan), `027` (Journal vor Wirkung), `029` (Laden und Platzwahl) und `037` frei, mit weiteren Vorgängern auch `023`, `028`. Über `027` und `029` hängt der ganze Lade- und Journalweg des Kerns daran, über `029` und `030` auch `spielstand/story-030`. Sie ist die Story mit den meisten Folgestories.
- **S6-02** schaltet `weltdaten/story-010` frei. Mit `010` ist der Lader vollständig, und erst dann werden `host/story-006`, `simulationskern/story-012`, `liniennetz/story-001` und `schiffe/story-001` frei. An `liniennetz/story-001` hängen `liniennetz/story-004` und `005` (`LiniennetzApi`) sowie `wirtschaft/story-001`; an der `LiniennetzApi` wiederum `fracht/story-002` und `schiffe/story-007`. Der Lader bleibt der längste offene Weg in die Core-Schicht.
- **S6-03** schaltet `spielstand/story-028` und `029` frei und baut den echten Speicherweg im Browser. Sie steht vor S6-04 und S6-05, weil sie `FakeAdapter.oeffnen` asynchron macht; jede Spielstand-Story, die vorher neue Tests gegen den synchronen Fake schreibt, müsste danach nachgezogen werden.
- **S6-04** schaltet `spielstand/story-015` (Formatmigration) frei und ist Vorgängerin von `030`.
- **S6-05** schaltet `spielstand/story-016` (Export) frei, mit `018` auch `019`, sowie `033`. Über `016` hängen `017` und `022` daran.
- **S6-06** ist die einzige freie Core-Story. Laut Story-Datei schaltet sie `fracht/story-006` bis `010` und `013` frei, teils zusammen mit anderen offenen Vorgängern. Sie hält die Core-Schicht in Bewegung, solange der Lader fehlt.
- **S6-07** schaltet `weltdaten/story-013` (HausfarbenLeser) und `023` frei und ist Vorgängerin von `018`.
- **S6-08** ist Vorgängerin von `spielstand/story-031`, die zusätzlich auf `030` wartet.
- **S6-09** schaltet keine Story frei. Sie prüft die JSON- und Hash-Annahmen von ADR-0004 im Web-Export und schließt die Verifikationskette aus `weltdaten/story-004`.
- **S6-10 bis S6-12** sind Bauwerkzeug-Stories. Ihr Weg führt über `weltdaten/story-017`, `018` und `022` zum Datenbestand `weltdaten/story-026`, der blockiert ist, bis die Arbeit am GDD Karte und Netzdarstellung die Bögen festlegt. S6-10 steht vorn, weil sie die Kette `017`, `018` öffnet.

Bewusst nicht eingeplant:

- **Beim Auftrag als frei genannt, nach Prüfung nicht frei:**
  - `simulationskern/story-026` wartet auf `023`, `027` auf `019` (S6-01), `033` auf `026`. Von den vier durch `simulationskern/story-018` genannten Stories ist nur `019` frei.
  - `spielstand/story-015` wartet auf `014` (S6-04), `022` auf `016`, `030` auf `014`, `015`, `022` sowie `simulationskern/story-029` und `030`. Von den durch `spielstand/story-010` genannten Stories ist nur `014` frei.
  - `liniennetz/story-004` wartet auf `liniennetz/story-001`, und diese auf den vollständigen Lader (`weltdaten/story-010`).
  - `weltdaten/story-010` wartet auf `009` (S6-02).
  - `wirtschaft/story-007` wartet auf `wirtschaft/story-001`, diese auf `liniennetz/story-001`; `008` wartet auf `007`, `009` auf `003` und `008`. Keine Wirtschaft-Story ist frei.
  - `schiffe/story-008` und `010` warten auf `schiffe/story-007`; `010` zusätzlich auf `schiffe/story-001` (Lader).
- **Story-Abhängigkeiten erfüllt, aber fachlich ein ungebauter Baustein verlangt:**
  - `host/story-006`, `simulationskern/story-012`, `liniennetz/story-001`, `schiffe/story-001`: verlangen den Weltdaten-Lader (Klasse A oder B), der erst mit `weltdaten/story-010` vollständig ist.
  - `fracht/story-002`: verlangt die `LiniennetzApi` (nach `liniennetz/story-005`).
  - `schiffe/story-006`: verlangt `EngpassApi` und `FrachtApi`.
  - `schiffe/story-007`: verlangt die `*Api`-Klassen von Liniennetz, Fracht und Engpass; `engpass/story-003` wartet umgekehrt auf `schiffe/story-007`. Die gegenseitige Verdrahtung über `apis_verdrahten` (ADR-0005 §1) muss vor der Planung einer der beiden Stories geklärt sein, siehe Risiken.
- **In-Sprint-Ketten**, die erst nach Stories dieses Sprints frei würden: `simulationskern/story-020`, `021`, `027`, `029`, `037` (nach S6-01), `weltdaten/story-010` (nach S6-02), `spielstand/story-028`, `029` (nach S6-03), `spielstand/story-015` (nach S6-04), `spielstand/story-016` (nach S6-05), `fracht/story-008` (nach S6-06), `weltdaten/story-013`, `023` (nach S6-07), `weltdaten/story-017` (nach S6-10). Die Auswahlregel lässt sie aus.
- **Host 007 bis 023:** hängen alle an `host/story-006` und sind nicht erreichbar. Damit gibt es auch in diesem Sprint keine freie Host-Story.

## Carryover from Previous Sprint

Keine. Alle 12 Stories aus Sprint 5 stehen in `production/sprint-status.yaml` auf `done` und in ihren Story-Dateien auf Complete (letzter Commit `0426917f`). `weltdaten/story-015`, `016` und `019` waren in Sprint 5 als Nachrücker genannt, aber nicht eingeplant; sie sind hier neue Arbeit (S6-10 bis S6-12), kein Carryover.

| Task | Reason | New Estimate |
|------|--------|-------------|
| — | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **`FakeAdapter.oeffnen` wird asynchron (S6-03).** `spielstand/story-027` stellt `FakeAdapter.oeffnen()` von synchron mit `bool` auf `fertig(auftrag_id, ergebnis, daten)` um, samt aller Tests, die es nutzen. Dazu zählen die Tests aus S5-03 und S5-07 (`spielstand/story-010` und `012`) und alle neuen Tests von S6-04, S6-05 und S6-08. | hoch | mittel | S6-03 vor S6-04, S6-05 und S6-08 bearbeiten und mergen. Wer vorher beginnt, bündelt die Aufrufe von `oeffnen` in den neuen Tests an einer Stelle. Die zusätzliche Testumstellung kann S6-03 über 1,5 h treiben; das deckt der Puffer. |
| **Lebensdauer und Start der Auftrags-ID des Platzschreibers.** Das Review von `spielstand/story-012` hat offen gelassen, wie lange ein Platzschreiber lebt und bei welcher Auftrags-ID er beginnt. Das Journal (S6-05) zählt Bestätigungen je Platz und hängt davon ab; `spielstand/story-020` (nicht in diesem Sprint) ebenfalls. | mittel | mittel | `/story-readiness` für S6-05 nimmt die Frage auf; S6-05 legt Lebensdauer und Startwert fest und hält sie in der Story fest. Die Festlegung gilt dann für `020`. |
| **Gemeinsame Spielstand-Dateien.** S6-03, S6-04, S6-05 und S6-08 bauen eigene Dateien (`idb_adapter.gd`, `abschnitt_migration.gd`, `lade_pipeline.gd`, `journal.gd`, `gruendung.gd`), berühren aber wahrscheinlich auch `src/spielstand/spielstand.gd` und den `FakeAdapter`. Parallele Arbeit führt zu Konflikten. | mittel | niedrig | Reihenfolge S6-03, S6-04, S6-05, S6-08, nacheinander mergen. Vor jedem Commit `git log -5 --oneline` und `git status` prüfen. |
| **Lader und Darstellung-Leser in derselben Datei.** Der Darstellung-Leser (S6-07) wird vom Lader als Teil von `LadeBefund` gebaut; S6-02 ändert `src/welt/lader.gd`. | mittel | niedrig | S6-02 vor S6-07 bearbeiten und nacheinander mergen. |
| **Chromium-Läufe von S6-03 und S6-09.** Beide brauchen Web-Export, Testbau und Playwright-Plugin. Der Smoke-Antwortzähler der Brücke ist aus dem Review von `spielstand/story-026` als offener Hinweis übrig; zählt er Antworten falsch, meldet der Smoke-Lauf von S6-03 einen falschen Erfolg oder einen falschen Fehler. Für S6-09 ist offen, ob eine Beispieldatei unter `assets/data/` schon existiert. | mittel | mittel | Den Weg aus `spielstand/story-025` und `026` wiederverwenden. S6-03 prüft den Antwortzähler der Brücke zuerst und hält das Ergebnis im Protokoll fest. `/story-readiness` für S6-09 klärt die Beispieldatei. |
| **`kern_regeln.json` mit roher JSON-Zahl.** `tests/fixtures/simulationskern/kern_regeln.json` führt Zahlen als JSON-Zahl und wird mit `int()` gelesen. Das widerspricht ADR-0004 §2 (Zahlen als Text, nur über `Ganzzahl.lesen`). S6-01 braucht `live_rueckstand_max_s`, das heute weder in `src/` noch in `tests/fixtures/` steht; legt S6-01 den Wert in diese Fixture, wächst die Abweichung. | mittel | niedrig | Empfehlung an `/dev-story` für S6-01: einen neuen Wert in `kern_regeln.json` als Text führen und über `Ganzzahl.lesen` lesen, oder als Konstante im Test. Die Umstellung der bestehenden Werte bleibt beim Leser des Abschnitts `kern`; ohne Besitzer-Story mit `/create-stories` eine kleine Story anlegen. |
| **Zu neue Platzformate in `spielstand/story-015`.** Das Review hat festgehalten, dass `015` ein Platzformat, das neuer ist als der Build, mit „Bitte aktualisieren“ behandeln soll. `015` wird nach S6-04 frei und ist nicht in diesem Sprint. | niedrig | niedrig | Kein Task in diesem Sprint. Bei der Planung von `015` den Fall in `/story-readiness` aufnehmen. S6-04 legt für Abschnittsversionen keine eigene Regel fest, die dem widerspricht. |
| **Gegenseitige API-Abhängigkeit Schiffe und Engpass.** `schiffe/story-007` verlangt die `EngpassApi`, `engpass/story-003` wartet auf `schiffe/story-007`. Ohne Klärung bleiben beide und alle Folgestories auf Dauer gesperrt. | mittel | hoch (später) | Vor Sprint 7 mit technical-director klären, ob `schiffe/story-007` gegen eine abstrakte `EngpassApi` ohne fertige `engpass/story-003` gebaut werden darf (ADR-0005 §1, `apis_verdrahten`). Kein Task in diesem Sprint. |
| **Nur genau 12 Stories frei.** Fällt eine Story aus (Blocker in `/story-readiness`), gibt es keinen Nachrücker. Nach Sprint 6 hängt die Breite des Backlogs an S6-01 und S6-02. | mittel | mittel | S6-01 und S6-02 zuerst. Nach ihrem Abschluss mit `/sprint-plan update` die frei gewordenen Stories (`simulationskern/story-020`, `021`, `027`; `weltdaten/story-010`) als Nachrücker prüfen; die Auswahlregel schließt sie für den Plan aus, nicht für ein Update. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). `production/hours.md` hat keine Buchung für die Bauarbeit von Sprint 1 bis 5; Prüfpunkt A steht auf 0 von 40 h. Liegt die Ist-Zeit darüber, ist auch dieser Plan zu groß. | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. Bei Überschreitung `/estimate` und `/sprint-plan update`; dann zuerst die Could-Stories, danach S6-10 und S6-09 verschieben. |
| **Kein Milestone und kein Risk Register.** Weiter offen aus Sprint 3 bis 5. Die Vorbedingungen und Risiken wandern von Plan zu Plan, und ohne Milestone gibt es keinen Maßstab, wann die Foundation-Schicht „genug“ ist. | hoch | mittel | Vor dem Sprintstart ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. Die Risiken dieses Plans sind der erste Inhalt. |
| **Kein QA-Plan seit Sprint 1.** Für Sprint 2 bis 5 wurde `/qa-plan sprint` nicht ausgeführt, obwohl jeder Plan es verlangte. | hoch | mittel | `/qa-plan sprint` vor der ersten Story dieses Sprints. Die Definition of Done verlangt den QA-Plan. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch (später) | mittel | Weiter offen aus Sprint 3 bis 5. Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). Kein Sprint plant bis dahin Presentation-Stories. |
| Sprint 1 bis 5 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten (hängt an V1). |
| 12 Stories liegen über dem Band von `story_granularity: balanced` (6 bis 10). | mittel | niedrig | Must und Should zusammen sind 10 Stories und 11,0 h, unter den verfügbaren 12,8 h. Die zwei Could-Stories kommen nur aus der Restzeit von 1,8 h. |

## Dependencies on External Factors

- **Stundenbuchung** durch den Nutzer (V1).
- **Klärung der gegenseitigen API-Abhängigkeit** von Schiffe und Engpass durch technical-director, vor Sprint 7 (kein Blocker für diesen Sprint).
- **Kein iPhone nötig.** Keine Story dieses Sprints braucht das Gerät. S6-03 und S6-09 laufen nur in Chromium über das Playwright-Plugin.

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
- [ ] Die Ist-Personenzeit von Sprint 1 bis 6 steht in `production/hours.md`
- [ ] S6-03: `FakeAdapter.oeffnen` ist asynchron, alle Tests, die es nutzen, sind umgestellt und grün, und das Chromium-Protokoll liegt in `production/qa/evidence/spielstand-idb-adapter.md`
- [ ] S6-05: Lebensdauer und Start der Auftrags-ID des Platzschreibers sind in der Story festgehalten
- [ ] S6-09: Chromium-Protokoll mit beiden Vergleichswerten liegt in `production/qa/evidence/weltdaten-web-verifikation.md`
