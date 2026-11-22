# Gate Check: Systems Design → Technical Setup (zweiter Lauf)

**Date**: 2026-11-22
**Checked by**: gate-check skill
**Modes**: workflow standard (system_overrides: simulationskern, prognose, nachweis = full), review lean, team individual, qa.level standard, performance.enforce warn
**Ausgangslage**: `project.stage` = `Concept`. Erster Lauf dieses Gates am 2026-11-20: CONCERNS, keine Risiken akzeptiert (`production/gate-checks/gate-check-technical-setup-2026-11-20.md`). Das Gate Concept → Systems Design ergab am 2026-11-08 CONCERNS, Risiken nicht akzeptiert.

## Required Artifacts: 2/2 present

- [x] `design/gdd/systems-index.md`: 29 Systeme, davon 20 MVP, alle Approved; MVP-Stufe definiert
- [x] Alle 20 MVP-GDDs in `design/gdd/`, je mit Review-Log in `design/gdd/reviews/`; kein Verdikt MAJOR REVISION NEEDED

## Recommended (standard): 1/1 present

- [x] Cross-GDD-Review `design/gdd/gdd-cross-review-2026-11-21.md` (Fokus full). Verdikt FAIL mit 7 Blockern (K1–K5, S1-a, S1-b). Alle 7 danach mit Freigabe des Nutzers behoben (5ed9a53, db13caa, f5b7eb9, a6e69d3 und Folgecommits); vom technical-director stichprobenartig 7/7 bestätigt. Kein erneuter Lauf, kein Abschlussvermerk im Bericht. Bei `standard` empfohlen, daher CONCERNS, kein Blocker

## Quality Checks: 3/6 passing

- [x] GDD-Struktur (`gdd-structure-check.sh`): Simulationskern, Prognose, Nachweis mit allen 8 Abschnitten (full); die übrigen 17 mit den 5 Standard-Abschnitten, Formulas wo numerisch (Einstieg ohne Formulas, im ersten Lauf bestätigt)
- [x] `system_overrides`: alle drei Schlüssel passen zu einem GDD
- [x] MVP-Stufe definiert
- [ ] Cross-GDD-Verdikt nicht FAIL: dem Wortlaut nach nicht erfüllt (Bericht endet auf FAIL), inhaltlich sind die Blocker behoben. Warnungen W1–W19, D1–D7, S1-c, S2-a/b, S3-a/b weder behoben noch akzeptiert; offen bestätigt u. a. W19 (`ereignisse.md:322`, 00:00 statt 22:20) und W6 (`wirtschaft-und-abrechnung.md:343`)
- [ ] Keine veralteten Stellen:
  - `design/gdd/systems-index.md:3` noch „Status: Draft“
  - `design/gdd/simulationskern.md:430` und `design/gdd/weltdaten.md:266`: „alle Schnittstellen sind vorläufig“
  - `design/gdd/engpass-und-grundsaetze.md:107` „Kern (vorläufig, In Review)“, `:493` und AC-12 „vorläufig: Nachzug …“
  - `design/gdd/reederei-identitaet.md:178-179`, `design/gdd/karte-und-netzdarstellung.md:130`: alte Nachzug-Vermerke
- [ ] Abhängigkeiten in beide Richtungen: teilweise. Erledigt seit dem ersten Lauf: Spielstand nennt Reederei-Identität, Brennpunkte nennt Zeitraffer, Weltdaten ↔ Prognose begründet in `prognose.md:363`. Offen: Kern nennt Reederei-Identität und Einstieg nicht, Kern führt die Entscheidungs-Oberfläche als „keine direkte Abhängigkeit“ (Zeile 446), obwohl sie Kommandos sendet; Spielstand nennt die Entscheidungs-Oberfläche nicht; KI-Reederei nennt Zeitraffer nicht. Als CONCERNS gewertet, siehe Director Panel

## Blockers

Keine. Kein Check ist NOT ASSESSED.

## Director Panel (2 of 4, `workflow: standard`)

**Technical Director: CONCERNS.** Eintritt nicht blockiert. Stand der 9 Punkte vom 2026-11-20: 1, 5, 7, 8 erledigt; 2, 3, 6, 9 teilweise; 4 gelaufen (FAIL), Blocker behoben.

1. Cross-Review-Bericht steht auf FAIL. Delta-Prüfung der 7 Fixes oder Abschlussvermerk je Blocker. Frist: vor Status Accepted der ersten ADR (Kern).
2. Widersprüche im Kern-Vertrag S1-c (Kern Z. 97 gegen Nachweis Z. 250, 371, AC-55, AC-71), S2-a (Kern Z. 422 gegen Nachweis Z. 252), S2-b (Rangfolge Regel 25, 15,5 s je Prognose-Lauf). Frist: Kern-ADR entscheidet alle drei vor Accepted.
3. Abhängigkeiten Kern und Spielstand (Bedingung 2 vom 2026-11-20) teilweise offen, dazu unvollständige Liste der Kommando-Sender im Kern. Frist: vor Accepted der Kern- und der Spielstand-ADR.
4. Veraltete Sätze in `simulationskern.md:430` und `weltdaten.md:266`. Frist: vor der Kern-ADR, reine Textkorrektur.
5. Warnungen des Cross-Reviews einordnen (beheben oder akzeptieren). Fristen: W1, W2, W4 vor der ADR zu Nachweis und Verwaltungsdaten; W19 vor der ersten Ereignisse-Story; W6, W7, W9 vor der ersten Wirtschaft-Story; übrige vor `/create-epics`.
6. Index-Kopf `Status: Draft`. Frist: vor dem Setzen der Stage.
7. KI-Reederei nennt Zeitraffer nicht. Frist: spätestens vor `/create-epics`. Empfehlung.
8. Rollback abgebrochener WebKit-Transaktionen NOT SOURCEABLE. Frist: vor Accepted der Speicher-ADR; Abbruch-Test auf dem iPhone oder ADR nimmt das Risiko mit Journal und zwei Plätzen an.
9. Zustandskopie fehlt in den 10 Bedingungen des Konzepts. Frist: mit der Kern-ADR. Empfehlung.
10. Tag-Listen-Entscheidung liegt bei der Kern-ADR (Nutzer, 2026-11-22). Zulässig; die Kern-ADR muss sie enthalten.

**Producer: CONCERNS.** Eintritt aus Produktionssicht vertretbar. Stand der 9 Concerns vom 2026-11-20: 1, 2, 3, 5 erledigt; 4 entfallen (Android aus Prüfpunkt A gestrichen); 6 gelaufen mit Rest; 7, 8 offen; 9 teilweise.

1. (a) Abschlussvermerk im Cross-Review-Bericht oder Re-Run nur der Konsistenzprüfung, vor `/create-architecture` — vor READY beheben. (b) Jede Warnung einordnen, Vorläufig-Vermerke bereinigen, vor den Epics — akzeptierbar mit Frist.
2. Stundenliste seit 2026-11-21 nicht geführt (am 2026-11-22 drei Sitzungen ohne Eintrag). Frist: Ende dieser Sitzung — vor READY beheben.
3. Technical Setup ohne Obergrenze, Prüfpunkt A zählt erst ab Setup-Ende. Empfehlung: 35 h als Auslöser für eine neue Prüfung. Frist: Beginn von Technical Setup.
4. Schätzung nach dem Android-Wegfall teilweise veraltet (Risiko- und Abhängigkeitszeilen Android, Safari-Recheck); Start der 8-Tage-Pause nicht geplant. Frist: vor der ersten Setup-Stunde.
5. Stage weiter `Concept`, Systems Design nie gesetzt. Nutzerentscheidung mit diesem Gate.
6. Index-Kopf `Status: Draft` — vor READY beheben, Formsache.

Für READY im nächsten Lauf: 1a, 2 und 6 erledigt. Größtes Einzelrisiko für B und C bleibt die Leistung auf dem iPhone mit echten Fachsystemen (technical-director).

Panel: 2 of 4. Creative- und Art-Perspektive wurden nicht befragt. Für das volle Panel `modes.workflow` auf `full` setzen.

## Recommendations

1. Abschlussvermerk im Cross-Review-Bericht: K1–K5, S1-a, S1-b je mit Commit
2. Stundenliste nachtragen (2026-11-21 ab 22:41 und 2026-11-22), Wochenabgleich ansetzen
3. Index-Kopf auf Approved; veraltete Vorläufig-Sätze in Kern, Weltdaten, Engpass, Reederei-Identität, Karte bereinigen
4. Obergrenze 35 h für Technical Setup festlegen; Schätzung bereinigen, Start der 8-Tage-Pause planen
5. Warnungen des Cross-Reviews je einordnen (Fristen siehe Technical Director Punkt 5)
6. Danach `/gate-check technical-setup` erneut ausführen

## Verdict: CONCERNS

## Stage decision (user, 2026-11-22)

Stage bleibt `Concept`. Keine Risiken akzeptiert. Erst die Punkte für READY abarbeiten, dann das Gate neu laufen lassen.

Chain-of-Verification: 5 questions checked — verdict unchanged
