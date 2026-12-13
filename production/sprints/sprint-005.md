# Sprint 5 — 2027-02-08 to 2027-02-21

> **PR-SPRINT:** übersprungen — Lean mode (`review_mode: lean` aus `modes.rigor: standard`). Es wurde kein Producer-Gate gestartet.
> **Milestone:** Es ist kein Milestone definiert (`production/milestones/` fehlt). Der Sprint ist allein gegen den Story-Backlog unter `production/epics/` geplant. Sprint 4 hatte empfohlen, vor Sprint 5 ein Milestone anzulegen; das ist nicht geschehen (siehe Risiken).
> **Risk Register:** Es gibt kein Risk Register (`production/risk-register/` fehlt). Die Risiken unten sind aus dem Inhalt dieses Sprints, aus Sprint 1 bis 4 und aus den offenen Punkten der ADR-Nachträge vom 2026-12-13 (Commit `af75a220`) abgeleitet.
> **QA Plan:** Für Sprint 5 gibt es keinen QA-Plan (vorhanden ist nur `production/qa/qa-plan-sprint-001-2026-12-12.md`; auch für Sprint 2 bis 4 wurde keiner geschrieben). Phase-5-Antwort war [A], autonom nach der Empfehlung gewählt: `/qa-plan sprint` läuft vor Beginn der Umsetzung.
> **Planungsmodus:** Der Nutzer hat eigenständige Planung verlangt („eigenständig arbeiten und die Empfehlung nehmen“). Rückfragen dieses Laufs sind mit der Empfehlung beantwortet und nicht gestellt worden.
> **Story-Anzahl über dem Band:** Der Sprint plant 12 Stories (10 Must und Should, 2 Could). Das liegt über dem Band von `story_granularity: balanced` (6 bis 10). Die Größe wie in Sprint 3 und 4 hat der Nutzer ausdrücklich verlangt; Sprint 3 und Sprint 4 schafften je alle 12.
> **Auswahlregel:** Geplant sind nur Stories mit Status Ready, deren Abhängigkeiten im Abschnitt Dependencies am 2026-12-13 alle Complete sind, geprüft in `production/sprint-status.yaml` und in der Story-Datei. Eine Story, deren Text einen noch nicht gebauten Baustein fachlich voraussetzt (etwa den Weltdaten-Lader), gilt wie in Sprint 3 und 4 nicht als frei. Es gibt keine Ausnahme und keine Kette innerhalb des Sprints. **Geändert gegenüber Sprint 4:** Die Reihenfolge folgt zuerst dem Kritischen Pfad (wie viele und welche Folgestories eine Story freischaltet und ob deren Weg offen ist), erst danach der Schicht. Sprint 4 nahm alle freien Foundation-Stories vor Core. Am 2026-12-13 sind 15 Stories frei; drei Foundation-Stories des Bauwerkzeugs bleiben draußen, weil ihr Weg am blockierten `weltdaten/story-026` endet (siehe „Bewusst nicht eingeplant“).
> **Gerätepflicht:** Keine der 12 Stories braucht das iPhone. Es ist keine Story mit [iPhone] markiert und es gibt in diesem Sprint keinen Geräteblock. S5-05 läuft nur in Chromium.

## Sprint Goal

Sprint 5 baut die ersten Glieder der drei Foundation-Ketten, die Sprint 4 geöffnet hat: das Kommando-Log im Simulationskern, den Weltdaten-Lader Stufe 1 und die Spielstand-Wege Ladepipeline, Platzschreiben und Brücke Schreiben und Lesen. Dazu kommen die Datenmodelle der Core-Systeme Liniennetz, Wirtschaft, Schiffe und Fracht, die jeweils deren Modulhülle vorbereiten.

## Vorbedingungen vor dem Sprintstart

| ID | Vorbedingung | Warum | Wer entscheidet |
|----|--------------|-------|-----------------|
| V1 | Ist-Personenzeit von Sprint 1 bis 4 in `production/hours.md` buchen (Umsetzung, `/code-review`, `/story-done`) und gegen die Schwelle 0,4 h je Story halten. Liegt sie darüber, fällt vor dem Sprintstart eine Entscheidung über den Umfang (`/estimate`), und dieser Plan wird mit `/sprint-plan update` angepasst. | Weiter offen aus Sprint 2, 3 und 4. Die Stunden kann nur der Nutzer angeben. Der Zähler „Prüfpunkt A, ab Setup-Ende“ steht weiter auf 0 von 40 h, obwohl vier Sprints umgesetzt sind. | Nutzer |
| V9 | **Erledigt 2026-12-13: vom Nutzer freigegeben.** Die ADR-Nachträge V2 bis V8 aus Sprint 4 (Commit `af75a220`) freigeben: ADR-0004 Mantel (V2), GDD `pruefsumme` (V3), ADR-0001 Zeit und `PlatzKopf` (V4), ADR-0002 Journal-Schlüssel, `lesen_alle` und Base64 (V5), ADR-0003 Zeitzone (V6), Fristen über `sichtbare_zeit_setzen` (V7), `SpeicherAdapter.oeffnen` (V8). | Die Inhalte gelten als Arbeitsgrundlage, weil sie festhalten, was der Code tut. S5-02 baut auf V2, S5-05 auf V5, S5-07 auf V7, S5-03 und S5-07 auf V8 (S5-03 und S5-07 nutzen den `FakeAdapter`). Ein abgelehnter Nachtrag bedeutet Nacharbeit in genau diesen Stories. | Nutzer |
| V10 | **Besitz in der Prüfsumme:** Entscheiden, ob die Zähler von `Besitz` (Stammobjekte, Eingriffs-IDs, Bewegungsobjekte) unter dem Abschnitt `kern` oder als eigener Abschnitt `besitz` in die Prüfsumme eingehen, und die GDD-Formel `pruefsumme` sowie `Pruefsumme.ZAEHLENDE_ABSCHNITTE` danach ausrichten. | ADR-0001 (Key Interfaces, Kommentar zu `src/kern/besitz.gd`) legt die Entscheidung in die Story, die `Besitz` in den Kern einhängt. Das ist S5-01: Sie merkt Eingriffs-ID und Stammobjekt-IDs vor und erhöht die Zähler bei der Annahme. S5-01 liegt auf dem Kritischen Pfad. | Nutzer mit technical-director und game-designer |

V10 gilt, bevor S5-01 schließt. S5-01 darf vorher beginnen, schreibt aber keine Annahme über den Abschnitt fest. V9 blockiert keinen Sprintstart, siehe Risiken.

Aus Sprint 4 erledigt: Die Vorbedingungen V2 bis V8 sind als Nachträge eingetragen (Commit `af75a220`); offen ist nur ihre Freigabe (hier V9). Der Include-Filter für Plattform-Skripte ist gesetzt: Das Preset Testbau hat `include_filter="tests/web/*,src/*.js"`, das Preset Spieler `include_filter="src/*.js"`, und der Beleg von `spielstand/story-025` liegt in `production/qa/evidence/spielstand-bruecke-oeffnen.md`.

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| Kern-, Weltdaten-, Spielstand- und Core-Stories S5-01 bis S5-04 und S5-06 bis S5-12 | None: Logik und Integration mit Tests unter `tests/unit/` und `tests/integration/`, nichts zu zeigen außer Testläufen |
| Preset „Testbau“ in `export_presets.cfg` (für den Chromium-Lauf von S5-05) | exists (`name="Testbau"`, aus `host/story-002`) |
| `src/spielstand/adapter/idb_bruecke.js` im exportierten Paket des Testbaus | exists (`include_filter="tests/web/*,src/*.js"`; Skript aus `spielstand/story-025`) |
| Smoke-Szene der Brücke `tests/web/bruecke_smoke.tscn` | exists (aus `spielstand/story-025`; S5-05 erweitert den Smoke-Lauf um Schreiben, Lesen und Löschen) |
| Playwright-Plugin `playwright@claude-plugins-official` für den Chromium-Lauf | exists (in Sprint 3 und 4 benutzt) |
| `LadeErgebnis` für S5-03 | exists (`src/kern/lade_ergebnis.gd`) |
| `Spielstand.sichtbare_zeit_setzen(ms)` für die Frist in AC-19 von S5-07 | **missing** als Code; die Schnittstelle steht in ADR-0001 (Nachtrag V7), der Test ruft sie direkt als Fake-Fristgeber. Keine Story nennt sie in ihrer Dateiliste; die Umsetzung nennt nur `host/story-014`, `simulationskern/story-028` und `030`. Siehe Risiken. |

**Zur fehlenden Spielstand-Seite der Frist:** Der Plan löst die Lücke nicht. Möglich sind drei Wege. Erstens klärt `/story-readiness` für S5-07, ob der Spielstand-Teil von V7 (Zählerstand annehmen und mit `platz_frist_ms` vergleichen) zu `spielstand/story-012` gehört; die Datei `src/spielstand/spielstand.gd` steht in ihrer Dateiliste, und AC-19 verlangt die Frist. Zweitens mit `/create-stories` eine kleine Spielstand-Story „sichtbare Zeit und Platzfrist“ schreiben und vor S5-07 einplanen. Drittens AC-19 in S5-07 auf das Hindernis „offener Journal-Eintrag“ beschränken und den Fristteil nachziehen. Empfohlen ist der erste Weg, weil ADR-0001 die Zuständigkeit für `platz_frist_ms` dem Spielstand gibt und die Story den Ort schon nennt.

## Capacity

Die Kapazität ist wie in Sprint 1 bis 4 in **Personenstunden** gerechnet, nicht in Tagen (`production/estimates/mvp-estimate-2026-11-21.md`: 1 h je Story, Spanne 0,5 h bis 2 h). Die Spalte „Est. Days“ führt Stunden. Weil die Ist-Zeit von Sprint 1 bis 4 nicht gebucht ist (V1), bleibt der Satz unkalibriert bei 1 h je Story. S5-05 bekommt 1,5 h, weil sie einen Web-Export und einen Chromium-Lauf enthält, wie S4-07.

- Total days: 2 Wochen zu je 8 h = **16 h**
- Buffer (20%): **3,2 h** für ungeplante Arbeit und Fehlerbehebung
- Available: **12,8 h**
- Geplant (Must Have + Should Have): **10,5 h** erwartet
  - Must Have: 1 × 1,5 h + 5 × 1 h = 6,5 h
  - Should Have: 4 × 1 h = 4,0 h
- Nice to Have: 2,0 h (2 × 1 h), aus den freien 2,3 h bis zur verfügbaren Kapazität, und nur, wenn Must und Should fertig sind
- Neue Stories: 12, über dem Band von `story_granularity: balanced` (6 bis 10), auf ausdrücklichen Wunsch des Nutzers
- Carryover: keine

Die Stunden laufen im Topf Bau und zählen gegen die 40 h von Prüfpunkt A (Zähler ab 2026-12-14, `production/hours.md`).

## Tasks

Die Reihenfolge der IDs ist die empfohlene Bearbeitungsreihenfolge innerhalb jeder Gruppe. Keine Story dieses Sprints hängt von einer anderen Story dieses Sprints ab. Die Dateilisten überschneiden sich mit einer Ausnahme nicht: S5-03 und S5-07 nennen beide `src/spielstand/spielstand.gd` (siehe Risiken). Alle anderen können parallel laufen.

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S5-01 | **Kritischer Pfad (Kern).** Kommando-Log, wirkungsfreie Prüfung und Annahme — `production/epics/simulationskern/story-018-kommando-log-und-annahme.md` | godot-gdscript-specialist | 1 h | simulationskern 011, 015, 017 (Complete); V10 vor dem Abschluss | AC-21: zwei Kommandos derselben Sekunde, das zweite sieht das Ergebnis des ersten, Folgeereignisse frühestens bei t + 1; AC-57: Log-Index des KI-Kommandos vor dem des Spielerkommandos; AC-79: bei erschöpfter `quelle` (25 165 823) lehnt der Kern mit `quelle_erschoepft` ab, ohne Log-Eintrag und Objekt, E bleibt gleich; Grund des Zielsystems hat Vorrang; Spielerkommando aus Bereich 0 nicht betroffen. Test: `tests/unit/simulationskern/simulationskern_kommando_log_test.gd` |
| S5-02 | **Kritischer Pfad (Lader).** Lader Stufe 1 und Anfang Stufe 2 (Abdruck, leer, Felder, Zahlen) — `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md` | godot-gdscript-specialist | 1 h | weltdaten 001, 002, 003, 006, 007 (Complete); Nachtrag V2 (Mantel, eingetragen) | Distanz ohne angepassten Abdruck ist ungültig mit `abdruck`, ohne `Regeldaten`-Objekt; `"65.5"` ungültig mit `nicht_ganzzahlig` und Kennung des Paars, `"65.0"` gültig als 65; Schiffsklasse ohne `kaufpreis` ergibt `feld_fehlt`, leere Tabelle `tabelle_leer`. Laut ADR-0004 §1 (Nachtrag V2) packt der Lader den Mantel aus und gleicht `WeltSchema` und Fixture `M` an den Mantel an, oder führt sie ausdrücklich als „Abschnitt samt Kopf“. Test: `tests/unit/weltdaten/weltdaten_lader_pflichtfelder_test.gd` |
| S5-03 | **Kritischer Pfad (Spielstand).** Ladepipeline Schritte 1 bis 3 — Beanspruchen, Plätze lesen, Platz wählen — `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md` | godot-gdscript-specialist | 1 h | spielstand 004, 005, 006, 008, 009, simulationskern 005 (Complete); `LadeErgebnis` (exists) | AC-22: Beanspruchen vor dem ersten Lesen, Stub-Systeme erhalten für Plätze mit falscher Kennung oder Länge 0 Aufrufe; AC-45: bei gleicher Sicherungsnummer gilt Generation 6, bei gleicher Generation Platz A; AC-37: bricht ein Platzschreiben beim Verstecken ab oder schreibt halb, gilt der andere Platz. Test: `tests/integration/spielstand/spielstand_lade_plaetze_test.gd` |
| S5-04 | **Kritischer Pfad (Core).** Datenmodell Konto, Periode, Kaufmarke und Hauptbuch — `production/epics/wirtschaft/story-006-datenmodell-konto-und-hauptbuch.md` | godot-gdscript-specialist | 1 h | wirtschaft 002, simulationskern 015 (Complete) | `konto_quelle` ergibt für Besitzer 1 und 2 die Werte 16 777 215 und 25 165 823, für Besitzer 0 keine Quelle; zwei `erloes` und ein `kauf` ergeben genau eine `erloes`-Zeile (155 000, 15 TEU) und eine `kauf`-Zeile; `erloes` und `kredit` erhöhen, die übrigen vier Arten senken die Kasse, Beträge immer positiv; `kasse` −1, 0, 1 ergibt „Im Dispo“, „Gedeckt“, „Gedeckt“; Zeilenklasse ohne Tags und ohne `tags_gekappt`. Test: `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd` |
| S5-05 | **Kritischer Pfad (IdbAdapter).** Brücken-Skript — Schreiben, Lesen, Löschen und Bestätigung — `production/epics/spielstand/story-026-bruecke-schreiben-lesen.md` | godot-specialist | 1,5 h | spielstand 025 (Complete); V5 (eingetragen); Include-Filter (exists) | `schreiben` liest zuerst die Wächterkopie desselben Stores und schreibt nur bei nicht höherer Generation, sonst `abort()` und `woanders_geoeffnet`; `ok` nur aus `oncomplete`, `onerror` und `onabort` ergeben `gescheitert`, Quota-Fehler `speicher_voll`; `loeschen_bis` und `lesen_alle` je auf einem Store, Journal überspringt `waechter` und `ersetzen_offen`; jede Callback-Funktion hat genau einen Parameter `args: Array`, Generationen nur über `getBigInt64`. 16-Byte-Journal-Schlüssel und Format von `lesen_alle` nach ADR-0002 (Nachtrag V5). Evidenz: Chromium-Lauf über das Playwright-Plugin `playwright@claude-plugins-official` im Preset Testbau, `production/qa/evidence/spielstand-bruecke-schreiben.md` |
| S5-06 | **Kritischer Pfad (Core).** Zustandsklasse der Linie und tiefe Kopie — `production/epics/liniennetz/story-003-linie-zustandsklasse-und-kopie.md` | godot-gdscript-specialist | 1 h | keine | AC-3: Linie [1, 2, 3] ergibt `hin` [1, 2, 3] und `zurueck` [3, 2, 1], Wendehäfen 1 und 3, Folgen mit 2 und 4 Häfen darstellbar; AC-6 (Teil Zustand): nach Änderung von `takt_stufe` und Status ist `haefen` unverändert, die Hafenliste der Kopie ein eigenes Objekt; Kopie verändert, Original bytegleich; neue Linie mit −1 in `takt_seit`, `letzte_abfahrt`, `letzte_gefahren` und leeren `abstaende`; keine Felder für Eingriffs-ID oder Tags. Test: `tests/unit/liniennetz/liniennetz_zustand_test.gd` |

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S5-07 | Platzschreiben — Bestätigung, eine Transaktion, „nicht gesichert“ — `production/epics/spielstand/story-012-platzschreiben.md` | godot-gdscript-specialist | 1 h | spielstand 005, 007, 011, simulationskern 005 (Complete); V7 (eingetragen); `Spielstand.sichtbare_zeit_setzen` (**missing**, siehe Goal Prerequisites) | AC-16: `oncomplete`, `onerror`, `onabort` ergeben bestätigt, gescheitert, gescheitert; vor `oncomplete` nie gesichert; eine Transaktion je Platz, außer dem Beanspruchen je Transaktion genau ein Store; AC-19: bei offenem Journal-Eintrag oder laufendem Platzschreiben innerhalb der Frist beginnt kein Schreiben, am ersten Ereignisrand danach beginnt es, nie zwei offene Platztransaktionen. Test: `tests/integration/spielstand/spielstand_platzschreiben_test.gd` |
| S5-08 | Datenmodell Schiff, Posten, Zustand und Reise — `production/epics/schiffe/story-005-datenmodell-schiff-posten-reise.md` | godot-gdscript-specialist | 1 h | Epic simulationskern: Besitzer und `quelle` (simulationskern 015, Complete) | Neues Schiff hat alle Felder aus Regel 1 mit `linie` 0, Zustand Unzugeteilt, `planungsnummer` 0 und `ausscheidend` falsch; genau sechs Zustände, nur „Am Kai“ mit Kai; AC-34 (Teil): bei 110 TEU an Bord und `kapazitaet` 100 ist `frei` 0 und alle Posten bleiben, nach Löschen von 60 TEU ist `frei` 50. `kapazitaet` ist ein Feld, kein Wert aus dem Lader. Test: `tests/unit/schiffe/schiffe_datenmodell_test.gd` |
| S5-09 | Ladung, Kennung und Zustandsobjekt — `production/epics/fracht/story-001-ladung-kennung-zustand.md` | godot-gdscript-specialist | 1 h | Epic simulationskern: Wertbaum-Kodierer, Festkomma (Complete); keine Story des Fracht-Epics | Eine Ladung trägt genau Kennung, `herkunft`, `ziel`, `menge`, `besitzer`, `hafen`, `warten_seit`, `lade_hafen` und keine Tag-Liste; alle Ladungslisten nach Kennung geordnet, auch nach Einfügen in beliebiger Reihenfolge; Test-Seam `ladung_anlegen(...)` ohne Regel 7, Lesezugriff auf Index n, Kennungszähler je Hafen und Fehlerzähler F. Test: `tests/unit/fracht/fracht_ladung_test.gd` |
| S5-10 | Verifikation JSON-Strings und SHA-256 (headless) — `production/epics/weltdaten/story-004-verifikation-json-und-hash-headless.md` | godot-gdscript-specialist | 1 h | weltdaten 003 (Complete) | `JSON.parse_string` liefert für `{"d": "65", "e": 65}` den Text `"65"` mit `TYPE_STRING` und `65` mit Zahlentyp, beide unterscheidbar; `HashingContext` SHA-256 liefert für leer, `abc` und 1 MiB Nullbytes die bekannten Werte in Kleinbuchstaben-Hex; `Abdruck.rechnen` über eine feste Eingabe ergibt einen Abdruck, den der Test als Konstante einträgt (Referenz für Story 005). Test: `tests/unit/weltdaten/weltdaten_engine_verifikation_test.gd` |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| S5-11 | Formeln Schwere, Kai-Last und kurze Liegezeit — `production/epics/engpass/story-002-formeln-schwere-last-liegezeit.md` | godot-gdscript-specialist | 1 h | engpass 001, simulationskern 002 (Complete) | AC-2: `schwere_pm` nach der GDD-Tabelle, darunter 21599 s mit 0, 21654 und 21653 s mit 1003 und 1002, w 602 mit 1003, w 599 mit 0; AC-4 (Teil Rechnung): bei `kurz_teu` 60 ergibt `liegezeit_kurz_s` für (300, 300) 3360, (120, 120) 2280, (100, 40) 2040, (0, 0) 1200; AC-8: `kai_last_pm` 1667, 833, 556, 417 für 48 und 3000 mit 1 bis 4 Kais, 313 für 312,5. `rund_div` und `ab_div` aus dem Festkomma-Modul; je Formel prüfen, ob die AC Runden oder Abschneiden verlangen. Test: `tests/unit/engpass/engpass_formeln_test.gd` |
| S5-12 | Bauwerkzeug, Abdrücke je Version und Kennungsliste — `production/epics/weltdaten/story-021-bau-abdruecke-kennungen.md` | godot-gdscript-specialist | 1 h | weltdaten 003 (Complete) | Geänderter Regeldaten-Wert bei gleicher Version bricht den Build ab, mit neuer Version besteht er und ergänzt `abdruecke.json`; geänderte Darstellungsdaten, Texte, Werkzeug-Konstanten und Reihenfolge bestehen bei gleicher Version; eine entfernte und neu vergebene Kennung in `kennungen.json` bricht ab, neue Kennungen bestehen und werden ergänzt. Test: `tests/unit/weltdaten_bau/weltdaten_bau_version_test.gd` |

### Warum diese Reihenfolge

- **S5-01** schaltet `simulationskern/story-019` (Zustandsmaschine und Annahmeregeln), `026` (Fork, tiefe Kopie), `027` (Journal vor Wirkung) und `033` (Kontrollverlauf) frei. Daran hängt fast der ganze restliche Kern, über `019` auch der Architektur-Scan `021`. Sie ist die Story mit den meisten Folgestories.
- **S5-02** ist der erste Lader-Schritt und schaltet `weltdaten/story-009` frei. Erst mit `009` und `010` werden `host/story-006`, `simulationskern/story-012`, `liniennetz/story-001` und `schiffe/story-001` frei. Der Lader bleibt damit der längste offene Weg; S5-02 ist das erste Glied.
- **S5-03** schaltet `spielstand/story-014`, `015`, `022` und `030` frei.
- **S5-04** ist seit S4-01 und S4-12 frei und schaltet `wirtschaft/story-007`, `008` (Modulhülle) und `009` frei. Sie steht im Must statt `spielstand/story-012` (S5-07), weil ihr keine Voraussetzung fehlt.
- **S5-05** schaltet `spielstand/story-027` (`IdbAdapter`) und `029` frei. Mit `027` entsteht der echte Speicherweg im Browser. Sprint 4 hatte die Vorgängerin S4-07 noch als Should geführt, weil V5 offen war; V5 ist jetzt eingetragen.
- **S5-06** beginnt die Kette `liniennetz/story-003`, `004`, `005`. `005` baut die `LiniennetzApi`, auf die `fracht/story-002` wartet. Ohne sie bleiben Fracht und große Teile des Liniennetzes zu.
- **S5-07** schaltet `spielstand/story-013`, `020`, `022` und `032` frei, mit S5-03 zusammen `022`. Nach der Zahl der Folgestories gehört sie in den Must. Sie ist Should, weil ihre Spielstand-Seite der Frist fehlt (Goal Prerequisites), wie S4-07 in Sprint 4 wegen des Include-Filters. Kein Must hängt an der Lücke. Sie ist die erste Should-Story.
- **S5-08** ist seit S4-01 frei und schaltet `schiffe/story-007` (Modulhülle), `008` und `010` frei.
- **S5-09** schaltet `fracht/story-003` frei; `fracht/story-002` wartet zusätzlich auf die `LiniennetzApi` (nach S5-06, `004` und `005`).
- **S5-10** schaltet nur `weltdaten/story-005` frei (Verifikation im Web-Export). Sie ist Foundation und klärt die JSON- und Hash-Annahmen von ADR-0004 headless; sie steht deshalb am Ende der Should-Gruppe.
- **S5-11 und S5-12** schalten Stories frei, deren Weg noch an anderen offenen Bausteinen hängt: S5-11 die Lesesichten `engpass/story-019` und `021`, S5-12 die `weltdaten/story-022`, die zusätzlich `015`, `018` und `019` braucht und am blockierten `weltdaten/story-026` endet.

Bewusst nicht eingeplant:

- **Frei, aber nach dem Kritischen Pfad zurückgestellt:** `weltdaten/story-015` (Toleranzband und Dreiecksregel), `016` (Umrissprüfung und Zerlegung) und `019` (Hafenabstand und Referenzraum). Sie sind Foundation und frei seit `weltdaten/story-014`. Ihr Weg führt über `weltdaten/story-022` zum Datenbestand `weltdaten/story-026`, der blockiert ist, bis die Arbeit am GDD Karte und Netzdarstellung die Bögen festlegt. Nach der Regel von Sprint 4 („alle freien Foundation-Stories vor Core“) wären sie vor S5-06 bis S5-09 gekommen. Sie sind die ersten Kandidaten für ein `/sprint-plan update`, falls Kapazität frei wird; `016` zuerst, weil sie die Kette `017`, `018` öffnet.
- **Nicht frei, weil der Text den Weltdaten-Lader verlangt:** `host/story-006`, `simulationskern/story-012`, `liniennetz/story-001`, `schiffe/story-001`. Der Lader entsteht mit `weltdaten/story-008` bis `010`; in diesem Sprint nur `008`. `simulationskern/story-035` wartet zusätzlich auf `033`.
- **Nicht frei aus anderen Gründen:** `schiffe/story-006` braucht `EngpassApi` und `FrachtApi`, `fracht/story-002` die `LiniennetzApi`.
- **In-Sprint-Ketten**, die erst nach Stories dieses Sprints frei würden: `simulationskern/story-019`, `026`, `027`, `033` (nach S5-01), `weltdaten/story-009` (nach S5-02), `spielstand/story-014`, `015`, `030` (nach S5-03), `013`, `020`, `032` (nach S5-07), `022` (nach S5-03 und S5-07), `spielstand/story-027` und `029` (nach S5-05), `liniennetz/story-004` (nach S5-06), `wirtschaft/story-007` bis `009` (nach S5-04), `schiffe/story-007`, `008`, `010` (nach S5-08), `fracht/story-003` (nach S5-09), `weltdaten/story-005` (nach S5-10). Die Auswahlregel lässt sie aus.
- **Host 007 bis 023:** hängen alle an `host/story-006` und sind nicht erreichbar. Damit gibt es in diesem Sprint keine freie Host-Story.

## Carryover from Previous Sprint

Keine. Alle 12 Stories aus Sprint 4 stehen in `production/sprint-status.yaml` auf `done` und in ihren Story-Dateien auf Complete (Abschluss mit Commit `5087b605`). `fracht/story-001` und `liniennetz/story-003` waren in Sprint 4 als erste Nachrücker genannt, aber nicht eingeplant; sie sind hier neue Arbeit (S5-09 und S5-06), kein Carryover.

| Task | Reason | New Estimate |
|------|--------|-------------|
| — | — | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| **Spielstand-Seite der Frist fehlt (Goal Prerequisite missing).** AC-19 von S5-07 verlangt „innerhalb der Frist“. Nach ADR-0001 (Nachtrag V7) prüft der Spielstand `platz_frist_ms` über `Spielstand.sichtbare_zeit_setzen(ms)`. Die Methode gibt es nicht, und keine Story nennt sie als Umsetzungsort. | hoch | mittel | `/story-readiness` für S5-07 klärt, ob der Spielstand-Teil von V7 zu `spielstand/story-012` gehört (empfohlen, siehe Goal Prerequisites). Sonst mit `/create-stories` eine kleine Story schreiben und mit `/sprint-plan update` einplanen. Der Test ruft die Methode direkt als Fake-Fristgeber; der Host ruft sie erst mit `host/story-014`. S5-07 ist deshalb Should; kein Must hängt an der Lücke. Ohne Klärung geht S5-07 als Carryover in Sprint 6. |
| **Besitz in der Prüfsumme offen (V10).** S5-01 hängt `Besitz` in den Kern. Ob die Zähler unter `kern` oder als Abschnitt `besitz` zählen, ändert die Kern-`pruefsumme` und damit jeden späteren Golden-Run-Wert. | hoch | hoch | V10 vor dem Abschluss von S5-01 entscheiden (Nutzer mit technical-director und game-designer). S5-01 schreibt bis dahin keine Annahme über den Abschnitt fest. Ist V10 bis zur Sprintmitte (2027-02-14) offen, schließt S5-01 nicht und geht als Carryover in Sprint 6. |
| **Nachträge V2 bis V8 nicht freigegeben (V9).** Die Inhalte gelten als Arbeitsgrundlage. Lehnt der Nutzer einen Nachtrag ab, müssen S5-02 (V2, Mantel), S5-05 (V5, Schlüssel und `lesen_alle`), S5-07 (V7, Frist) sowie S5-03 und S5-07 (V8, `oeffnen`) nachgearbeitet werden. | mittel | hoch | Freigabe in der ersten Sprintwoche. Bis dahin beginnen die betroffenen Stories trotzdem, weil die Nachträge den bestehenden Code beschreiben. Das Code-Review nennt die Abhängigkeit vom Nachtrag in seinem Bericht. |
| **Mantel-Angleichung in S5-02 nicht im Story-Text.** ADR-0004 §1 (Nachtrag V2) weist die Angleichung von `WeltSchema.EINTRAEGE[&"welt"]` und Fixture `M` (`tests/fixtures/weltdaten/welt_mini.gd`) dem Lader zu. Die Story-Datei nennt den Mantel nicht. Fixtures und Tests aus `weltdaten/story-002`, `003` und `007` müssen dann mitgezogen werden. | hoch | mittel | `/story-readiness` für S5-02 nimmt die Angleichung aus der ADR in die Prüfung auf; die Story-Datei ändert dieser Plan nicht. Die Schätzung kann von 1 h auf 1,5 h steigen; das deckt der Puffer. Die Alternative der ADR („ausdrücklich als Abschnitt samt Kopf geführt“) hält den Umfang klein. |
| **`FakeAdapter.oeffnen` wird asynchron (V8).** `spielstand/story-027` stellt `FakeAdapter.oeffnen()` von synchron mit `bool` auf `fertig(auftrag_id, ergebnis, daten)` um, samt aller Tests, die es nutzen. 027 ist nicht in diesem Sprint (Kette nach S5-05). S5-03 und S5-07 schreiben neue Tests gegen den heutigen Fake. | hoch | mittel | Empfehlung an `/dev-story` für S5-03 und S5-07: die Aufrufe von `oeffnen` in den neuen Tests an einer Stelle bündeln, damit die Umstellung in 027 klein bleibt. Die Wahl trifft die Umsetzung. Die Schätzung von `spielstand/story-027` wächst; bei ihrer Planung in Sprint 6 die zusätzlichen Tests aus S5-03 und S5-07 mitzählen. |
| **`kern_regeln.json` mit roher JSON-Zahl.** `tests/fixtures/simulationskern/kern_regeln.json` führt `ereignisse_je_sekunde_max` als Zahl und wird mit `int()` gelesen. Das widerspricht ADR-0004 §2 (Zahlen als Text, nur über `Ganzzahl.lesen`). Keine Story dieses Sprints besitzt die Umstellung. | mittel | niedrig | Kein Task in diesem Sprint. Die Umstellung gehört nach ADR-0001 zum Leser des Abschnitts `kern` (spätestens dort). Empfohlen: beim Schreiben der Story für den `kern`-Leser die Umstellung der Fixture in deren Dateiliste aufnehmen, oder mit `/create-stories` eine kleine Story anlegen. S5-02 liest nur den Abschnitt `welt` und ist nicht betroffen. |
| **Gemeinsame Datei `src/spielstand/spielstand.gd`.** S5-03 und S5-07 nennen sie beide. Parallele Arbeit führt zu Konflikten. | mittel | niedrig | S5-03 vor S5-07 bearbeiten und nacheinander mergen. Vor jedem Commit `git log -5 --oneline` und `git status` prüfen. |
| **Chromium-Lauf von S5-05.** Der Lauf braucht Web-Export, Testbau und Playwright-Plugin. In Sprint 4 hat S4-07 diesen Weg bestanden. Ein Quota-Fehler (`speicher_voll`) ist im Browser schwer zu erzwingen. | mittel | niedrig | Den Weg aus `spielstand/story-025` wiederverwenden (`tests/web/bruecke_smoke.tscn`). Für `speicher_voll` reicht die Abbildung des Fehlernamens in der Brücke, belegt mit einem gezielt geworfenen Fehler; das Protokoll nennt die Methode. |
| **Kern-Scan unvollständig.** Der Scan-Test prüft nicht ganz `src/kern/`. Neue Dateien aus S5-01 (`kommando_log.gd`, `kommando_dienst.gd`) können verbotene Aufrufe enthalten, ohne dass ein Test anschlägt. | mittel | mittel | Code-Review von S5-01 prüft die neuen Dateien von Hand gegen das Control Manifest. Der vollständige Scan kommt mit `simulationskern/story-021`, die nach S5-01 über `019` erreichbar wird. |
| **Rundung in S5-11.** Die Engpass-Formeln nutzen `rund_div` und `ab_div`. In `simulationskern/story-022` standen Runden und Abschneiden schon einmal im Widerspruch. | niedrig | niedrig | Das Review von S5-11 prüft je Formel gegen die GDD-Tabelle, ob gerundet oder abgeschnitten wird. Die Grenzwerte der AC (1003 und 1002, 312,5 zu 313) machen eine Verwechslung sichtbar. |
| Die Schwelle von 0,4 h je Story ist weiter nicht gemessen (V1). `production/hours.md` hat keine Buchung für die Bauarbeit von Sprint 1 bis 4; Prüfpunkt A steht auf 0 von 40 h. Liegt die Ist-Zeit darüber, ist auch dieser Plan zu groß. | mittel | hoch | V1 vor dem Sprintstart schließen; die Stunden gibt nur der Nutzer an. Bei Überschreitung `/estimate` und `/sprint-plan update`; dann zuerst die Could-Stories, danach S5-10 und S5-09 verschieben. |
| **Kein Milestone und kein Risk Register.** Weiter offen aus Sprint 3 und 4; Sprint 4 empfahl, beides vor Sprint 5 anzulegen. Die Vorbedingungen wandern von Plan zu Plan, und ohne Milestone gibt es keinen Maßstab, wann die Foundation-Schicht „genug“ ist. | hoch | mittel | Vor dem Sprintstart ein Milestone aus `.claude/docs/templates/milestone-definition.md` und ein Risk Register aus `.claude/docs/templates/risk-register-entry.md` anlegen. Die Risiken dieses Plans sind der erste Inhalt. |
| **Kein QA-Plan seit Sprint 1.** Für Sprint 2 bis 4 wurde `/qa-plan sprint` nicht ausgeführt, obwohl jeder Plan es verlangte. | hoch | mittel | `/qa-plan sprint` vor der ersten Story dieses Sprints. Die Definition of Done verlangt den QA-Plan. |
| **Keine ADR zur Web-Plattform** vor den Presentation-Epics. | hoch (später) | mittel | Weiter offen aus Sprint 3 und 4. Vor der Planung des ersten Presentation-Epics eine ADR zur Web-Plattform schreiben (`/architecture-decision`). Kein Sprint plant bis dahin Presentation-Stories. |
| Sprint 1 bis 4 wurden vor ihren Startdaten umgesetzt (Commits bis 2026-12-13). Velocity über Sprintdaten ist verzerrt. | hoch | niedrig | Velocity und Prüfpunkt A werden über `production/hours.md` gemessen, nicht über die Sprintdaten (hängt an V1). |
| 12 Stories liegen über dem Band von `story_granularity: balanced` (6 bis 10). | mittel | niedrig | Must und Should zusammen sind 10 Stories und 10,5 h, unter den verfügbaren 12,8 h. Die zwei Could-Stories kommen nur aus der Restzeit. |

## Dependencies on External Factors

- **Freigabe der Nachträge V2 bis V8** durch den Nutzer (V9 dieses Plans).
- **Entscheidung von Nutzer, technical-director und game-designer** zu Besitz in der Prüfsumme (V10).
- **Stundenbuchung** durch den Nutzer (V1).
- **Kein iPhone nötig.** Keine Story dieses Sprints braucht das Gerät. S5-05 läuft nur in Chromium über das Playwright-Plugin.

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
- [ ] Die Ist-Personenzeit von Sprint 1 bis 5 steht in `production/hours.md`
- [ ] V10 (Besitz in der Prüfsumme) ist entschieden, bevor S5-01 schließt
- [ ] S5-02: `WeltSchema` und Fixture `M` folgen dem Mantel aus ADR-0004 §1, oder die Story hält ausdrücklich fest, dass sie als „Abschnitt samt Kopf“ geführt werden
- [ ] S5-05: Chromium-Protokoll liegt in `production/qa/evidence/spielstand-bruecke-schreiben.md`
