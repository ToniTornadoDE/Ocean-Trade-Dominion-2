# Gate Check: Systems Design → Technical Setup (dritter Lauf)

**Date**: 2026-11-23
**Checked by**: gate-check skill
**Modes**: workflow standard (system_overrides: simulationskern, prognose, nachweis = full), review lean, team individual, qa.level standard, performance.enforce warn
**Ausgangslage**: `project.stage` = `Concept`. Lauf 2 am 2026-11-22: CONCERNS, keine Risiken akzeptiert (`production/gate-checks/gate-check-technical-setup-2026-11-22.md`). Seitdem: ecbc288, d5885f1, 4f00e7e, 77c4ca5 (Vorläufig-Vermerke, Stundenliste, Setup-Grenze 35 h, Warnungen des Cross-Reviews eingeordnet und behoben, D5 Option a1).

## Required Artifacts: 2/2 present

- [x] `design/gdd/systems-index.md`: 20 MVP-Systeme, alle Approved; Kopf Approved
- [x] Alle 20 MVP-GDDs mit Review-Logs; kein Verdikt MAJOR REVISION NEEDED

## Recommended (standard): 1/1 present

- [x] Cross-GDD-Review `design/gdd/gdd-cross-review-2026-11-21.md`. „Urteil: FAIL“ bleibt als Protokoll stehen; „Nachtrag 2026-11-22: Stand der Blocker“ nennt alle 7 Blocker mit Commit, „Einordnung der Warnungen (2026-11-22)“ ordnet jede Warnung ein. Vom technical-director stichprobenartig bestätigt

## Quality Checks: 5/6 passing

- [x] GDD-Struktur: 3 Systeme mit 8 Abschnitten (full), 17 mit den Standard-Abschnitten; Ausgabe unverändert
- [x] `system_overrides`: alle drei Schlüssel passen
- [x] MVP-Stufe definiert
- [x] Cross-GDD-Befunde behoben oder eingeordnet; Rest mit Frist bei Kern-ADR (S1-c, S2-a, S2-b, A9, A15) oder Prüfpunkt A (D4, D6, D7, G2, G3, P5)
- [x] Abhängigkeiten: A1–A8, A10–A13, A16 nachgetragen; A9 und A15 bei der Kern-ADR
- [ ] Keine veralteten Stellen: Sätze „Kern noch nicht freigegeben“ in `fracht-und-nachfrage.md:379`, `schiffe-und-reisen.md:106, 281, 486`, `wirtschaft-und-abrechnung.md:463`, `engpass-und-grundsaetze.md:498`; dazu 82 AC-Tags „vorläufig: X“ in 11 GDDs (Fracht 27, Schiffe 26), die als „Abhängigkeit von einem noch fehlenden GDD“ definiert sind, obwohl die Ziel-GDDs Approved sind

Registry: 122 Einträge, `registry.sh validate` 0 in jeder Prüfzeile.

## Blockers

Keine. Kein Check ist NOT ASSESSED.

## Director Panel (2 of 4, `workflow: standard`)

**Technical Director: CONCERNS.** Eintritt technisch nicht blockiert. Aus Lauf 2 erledigt: 1, 4, 5, 6, 7; teilweise 3 (A9, A15 bei der Kern-ADR); offen mit gültiger Frist: 2, 8, 9, 10.

1. Veraltete Sätze „Kern noch nicht freigegeben“ und die „vorläufig: X“-Tags (siehe Quality Checks). Verhindert READY. Fix: Definition umformulieren oder Tags streichen, wo das Ziel-GDD Approved ist; „vorläufig, Spike“ bleibt. Frist: vor dem Setzen der Stage.
2. D5: Rechenzeit für 6 Kontrollverläufe (≈ 2 525 ms bei 48 h) nur hochgerechnet, Basis ohne echte Fachsysteme; spürbar eher 5 s. Funktional tragfähig, für den Eintritt akzeptiert. Frist: Messung im Spike (Prüfpunkt A), vor Accepted der Kern-ADR und der ADR zu Nachweis; über 2 s → Vorschlag `investitionen_nachweis_max` 1.
3. D5: Worst Case 72 s je 48 h (`simulationskern.md:498`), relevant für Akku und Wärme. Frist: Dauerlast im Spike; Kern-ADR regelt Zurückstellen bei niedrigem Akku oder Drosselung.
4. Invariante „beide Grenzen zusammen ≤ 5“ ohne Lader-Prüfung und ohne AC. Frist: Kern-ADR, als Prüfregel und AC.
5. S1-c, S2-a, S2-b, A9, A15 im Kern-Vertrag. Frist: Kern-ADR vor Accepted.
6. WebKit-Rollback NOT SOURCEABLE. Frist: vor Accepted der Speicher-ADR.
7. Zustandskopie fehlt in den 10 Bedingungen des Konzepts. Frist: mit der Kern-ADR. Empfehlung.
8. Tag-Listen-Entscheidung. Frist: Kern-ADR.
9. Zurückgestellte Messungen D4, D6, D7, G2, G3, P5. Frist: Prüfpunkt A, als Messauftrag in der Spike-Planung.

**Producer: READY.** Bedingungen aus Lauf 2 erfüllt (1a, 2, 6; Nutzerentscheidung zu 5). Scope-Creep durch die Entscheidungen vom 2026-11-22/23 gering (≤ 5 % Bau, nur D5 fügt Mechanik hinzu). Restpunkte mit Frist, keiner blockiert:

1. Stundeneintrag der laufenden Sitzung (seit 2026-11-22 22:27) fehlt; Überschrift „Einordnung der Warnungen (2026-11-22)“ trägt das Datum der Entscheidung, der Commit 4f00e7e ist vom 2026-11-23. Frist: Ende dieser Sitzung.
2. Schätzung veraltet (Safari-Recheck „fällig“, Android in Zeilen 88, 91, 148, 167), Start der 8-Tage-Pause nicht geplant; Nutzerfrage, ob die 8-Tage-Pause mit dem echten Build für Prüfpunkt A Pflicht bleibt. Frist: vor der ersten Setup-Stunde.
3. Acht Messungen auf Prüfpunkt A ohne Stundenbudget. Empfehlung: Messliste mit Zeitbox 3 bis 5 h. Frist: vor `/create-epics`.
4. Kein Puffer zum Stopp am 31. Oktober 2027 im pessimistischen Fall. Fortlaufend über den Wochenabgleich.
5. Untracked `design/gdd/production/session-logs/` darf nicht in einen Commit geraten. Frist: vor dem nächsten Commit löschen oder bewusst ignorieren.

Panel: 2 of 4. Creative- und Art-Perspektive wurden nicht befragt. Für das volle Panel `modes.workflow` auf `full` setzen.

## Recommendations

1. Veraltete Sätze „Kern noch nicht freigegeben“ streichen, „vorläufig: X“-Tags mit Approved-Ziel entfernen oder neu definieren
2. Stundeneintrag für 2026-11-22 abends bis 2026-11-23
3. Schätzung bereinigen; 8-Tage-Pause klären; Messliste für Prüfpunkt A mit Zeitbox
4. Danach Stage-Entscheidung

## Verdict: CONCERNS

Chain-of-Verification: 5 questions checked (2 mit Grep: `fracht-und-nachfrage.md:379`, `schiffe-und-reisen.md:106`, Zählung der „vorläufig:“-Tags) — verdict unchanged

## Nachtrag 2026-11-23: Bereinigung und Stage

- Befund 1 des technical-director behoben: veraltete Sätze „Kern noch nicht freigegeben“ und 69 von 82 „vorläufig: X“-Tags gestrichen, 13 mit offenem Bezug behalten (c8be63b). Producer-Punkte 1 und 2 erledigt (b957266); die 8-Tage-Pause entfällt für Prüfpunkt A (Entscheidung des Nutzers).
- Stage auf `Technical Setup` gesetzt (`project.yaml`, `production/stage.txt`). Damit gilt auch das offene CONCERNS des Gates Concept → Systems Design vom 2026-11-08 als akzeptiert.

### Accepted Risks

Vom Nutzer am 2026-11-23 akzeptiert, jeweils mit Frist:

1. D5-Rechenzeit (6 Kontrollverläufe) nur hochgerechnet — Messung im Spike an Prüfpunkt A, vor Accepted der Kern-ADR und der ADR zu Nachweis
2. Worst Case 72 s je 48 h — Dauerlast im Spike messen; Kern-ADR regelt Zurückstellen bei niedrigem Akku oder Drosselung
3. Invariante „beide Nachweis-Grenzen zusammen ≤ 5“ ohne Prüfung — Kern-ADR, als Lader-Prüfung und AC
4. S1-c, S2-a, S2-b, A9, A15 und Tag-Listen — Kern-ADR vor Accepted
5. WebKit-Rollback NOT SOURCEABLE — vor Accepted der Speicher-ADR
6. Zustandskopie fehlt in den 10 Bedingungen des Konzepts — mit der Kern-ADR
7. Acht Messungen (D1, D3, D4, D6, D7, G2, G3, P5) an Prüfpunkt A ohne Stundenbudget — Messliste mit Zeitbox vor `/create-epics`
8. Kein Puffer zum Stopp am 31. Oktober 2027 im pessimistischen Fall — Wochenabgleich der Stundenliste, Setup-Grenze 35 h

### Nachtrag 2026-11-23: Messliste

Risiko 7 ist mit `production/estimates/pruefpunkt-a-messliste.md` aufgelöst. Zeitbox höchstens 5 h Bau. Auf Entscheidung des Nutzers vom 2026-11-23 gelten neue Fristen, weil die nötigen Systeme an Prüfpunkt A noch nicht gebaut sind:

- Prüfpunkt A: D5-Rechenzeit (Risiko 1), Dauerlast (Risiko 2) und Prognose-Laufzeit (S2-b)
- Prüfpunkt B: D1, D3, D4, D7, G3 im kopflosen 14-Tage-Lauf
- Prüfpunkt C oder Echtzeit-Test: D6, P5, G2

Die Kern-ADR bleibt bis zur gemessenen D5-Rechenzeit Proposed; der Bau bis A stützt sich auf den Entwurf.
