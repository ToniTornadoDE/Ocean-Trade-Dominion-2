# Gate Check: Systems Design → Technical Setup

**Date**: 2026-11-20
**Checked by**: gate-check skill
**Modes**: workflow standard (system_overrides: simulationskern, prognose, nachweis = full), review lean, team individual, qa.level standard
**Ausgangslage**: `project.stage` = `Concept`. Das Gate Concept → Systems Design ergab am 2026-11-08 CONCERNS, Risiken nicht akzeptiert (`production/gate-checks/gate-check-systems-design-2026-11-08-lauf2.md`). Die Stage Systems Design wurde nie gesetzt.

## Required Artifacts: 2/2 present

- [x] `design/gdd/systems-index.md`: 29 Systeme, davon 20 MVP, alle mit Status Approved; MVP-Stufe definiert
- [x] Alle 20 MVP-GDDs liegen in `design/gdd/`, je mit Review-Log in `design/gdd/reviews/`; kein Verdikt MAJOR REVISION NEEDED. Nach der Nutzerregel (höchstens ein Re-Review, danach Rest-Blocker beheben und mit Freigabe Approved) stehen alle auf Approved

## Recommended (standard): 0/1 present

- [ ] Cross-GDD-Review `design/gdd/gdd-cross-review-*.md` fehlt, `/review-all-gdds` ist nie gelaufen. Bei `standard` empfohlen, daher CONCERNS, kein Blocker

## Quality Checks: 4/6 passing

- [x] GDD-Struktur (`gdd-structure-check.sh`): Simulationskern, Prognose, Nachweis mit allen 8 Abschnitten (full); die übrigen 17 mit den 5 Standard-Abschnitten. Einstieg ohne Formulas: Er leitet `einstieg_nachweis_warten_ms` nur aus Werten von Nachweis ab, das passt zu `standard` (technical-director bestätigt)
- [x] `system_overrides`: alle drei Schlüssel passen zu einem GDD
- [x] MVP-Stufe definiert
- [x] Cross-GDD-Verdikt nicht FAIL: kein Bericht vorhanden, siehe Recommended
- [ ] Keine veralteten Stellen:
  - `design/gdd/nachweis.md:365` setzt „Gesehen“ beim Auslöser, Zeile 384 (und 77, 383) erst nach dem Schließen; `design/gdd/einstieg.md:82` baut auf Zeile 365 auf
  - `design/gdd/weltdaten.md:3` noch „In Review“; Log endet APPROVED, danach 4 kleine Nachzüge (2026-11-13 bis 2026-11-17), Review-Hash weicht ab
  - `design/gdd/systems-index.md:3,5` noch „Status: Draft“, „Last Updated 2026-11-08“
- [ ] Abhängigkeiten in beide Richtungen (heuristische Prüfung der Dependencies-Abschnitte), 7 einseitige Einträge:
  - Simulationskern nennt Reederei-Identität nicht
  - Spielstand nennt Reederei-Identität und Entscheidungs-Oberfläche nicht
  - Weltdaten nennt Prognose und Nachweis nicht
  - KI-Reederei und Brennpunkte und Maßnahmen nennen Zeitraffer, Rückkehr, Logbuch nicht

## Blockers

Keine. Kein Check ist NOT ASSESSED.

## Director Panel (2 of 4, `workflow: standard`)

**Technical Director: CONCERNS.** Eintritt nicht blockiert; die Verträge des Simulationskerns sind festgelegt und durch Spikes auf dem Referenzgerät gestützt. Bedingungen vom 2026-11-08: Spike, „Ergebnis je Eingriff“, Referenzgerät, Web-Speicher-Quellen und Spike-Stunden erfüllt; Zustandskopie in den 10 Bedingungen des Konzepts fehlt weiter.

1. Widerspruch `nachweis.md:365` gegen `:384` beheben, Einstieg Regel 9 nachziehen. Bedingung vor der ersten Nachweis-Story und vor der ADR zu Nachweis und Spielstand-Verwaltungsdaten.
2. Dependencies von `simulationskern.md` (Reederei-Identität) und `spielstand.md` (Reederei-Identität, Entscheidungs-Oberfläche) ergänzen. Bedingung vor Freigabe der ADRs zu Kern und Spielstand.
3. Übrige einseitige Einträge beim nächsten Bearbeiten nachziehen. Empfehlung.
4. `/review-all-gdds` vor `/create-architecture`. Starke Empfehlung.
5. Weltdaten-Nachzüge bestätigen, Kopf auf Approved. Formsache, kein neues Review.
6. Recheck Safari-7-Tage-Limit (iPhone des Nutzers) und Rollback abgebrochener WebKit-Transaktionen (NOT SOURCEABLE). Bedingung vor Freigabe der Speicher-ADR.
7. Kein `performance`-Block in `project.yaml`; Budgets für Bildzeit, Ladezeit, Download und Speicher festlegen, Messweg für Speicher klären (gemessen: `index.wasm` 39,5 MB, gzip 9 MB, Start 2 650 ms). Empfehlung.
8. Engine-Referenz ohne Modul zu Web-Export, `JavaScriptBridge`, Single-Thread-Build, `user://`/IndexedDB; `VERSION.md` nicht in `CLAUDE.md` importiert. Empfehlung, erste Aufgabe in Technical Setup.
9. Index-Kopf und Zustandskopie im Konzept bereinigen. Empfehlung.

**Producer: CONCERNS.** Pflichtartefakte vollständig, nichts blockiert den Eintritt. Concerns vom 2026-11-08: 1, 2, 3, 5 erledigt; 4 (Neuschätzung) offen.

1. Neuschätzung überfällig: Die Spikes kosteten rund 2 h statt geschätzter 40 bis 70 h, die Reserve gegen 300 h ist nicht belastbar. Frist: vor der ersten Bau-Stunde. `/estimate` mit Spike-Werten, Prüfpunkte A bis C neu bewerten.
2. Design-Stunden nicht erfasst, Deckel 90 h nicht prüfbar. Frist: mit diesem Gate. Verbrauch schätzen, ab jetzt Stundenliste führen.
3. Kein Topf für die Stunden von Technical Setup. Frist: vor der ersten Setup-Stunde. Empfehlung: als Bau zählen.
4. Android-Referenzgerät für Prüfpunkt A nicht benannt. Frist: in Technical Setup.
5. Safari-Recheck seit 2026-11-17 fällig. Frist: vor der Spielstand-ADR.
6. Cross-GDD-Review fehlt. Frist: vor der ersten ADR.
7. Stage nicht der Reihe nach gesetzt; alter Concern 4 offen.
8. Viele offene Empfehlungen in den Review-Logs, Risiko Scope-Creep. Frist: vor den Epics.
9. Index- und Weltdaten-Kopf nicht nachgezogen.

Alle Zahlen sind ungemessene Schätzungen, Velocity-Daten gibt es nicht.

Panel: 2 of 4. Creative- und Art-Perspektive wurden nicht befragt. Für das volle Panel `modes.workflow` auf `full` setzen.

## Recommendations

1. `/review-all-gdds` ausführen, dabei den Widerspruch in Nachweis und die einseitigen Abhängigkeiten klären
2. `/estimate` für das MVP mit den Spike-Werten; Topf für Setup-Stunden festlegen; Design-Stunden nachtragen und ab jetzt erfassen
3. Köpfe von `weltdaten.md` und `systems-index.md` nachziehen
4. Safari-Recheck mit dem iPhone terminieren; Android-Referenzgerät benennen
5. Danach `/gate-check technical-setup` erneut ausführen

## Verdict: CONCERNS

## Stage decision (user, 2026-11-20)

Stage bleibt `Concept`. Keine Risiken akzeptiert, weder für dieses Gate noch für das Gate Concept → Systems Design. Erst die Concerns abarbeiten, dann das Gate neu laufen lassen.

Chain-of-Verification: 5 questions checked — verdict unchanged
