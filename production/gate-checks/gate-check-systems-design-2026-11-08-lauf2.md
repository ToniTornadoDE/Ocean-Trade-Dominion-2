# Gate Check: Concept → Systems Design (zweiter Lauf)

**Date**: 2026-11-08
**Checked by**: gate-check skill
**Modes**: workflow standard, review lean, team individual
**Vorheriger Lauf**: `production/gate-checks/gate-check-systems-design-2026-11-08.md`, Verdikt CONCERNS

## Required Artifacts: 1/1 present

- [x] `design/gdd/game-concept.md` vorhanden, mit Inhalt, keine Platzhalter

## Recommended: 3/3 present

- [x] Säulen: 5 Säulen plus Anti-Säulen im Konzept
- [x] Visual Identity Anchor im Konzept
- [x] Prototyp mit PROCEED: `prototypes/linienwerk-tiefe-concept/REPORT.md`

## Quality Checks: 4/4 passing, one with a caveat

- [x] Konzept reviewt, letztes Verdikt APPROVED. Alle Stempel im Review-Log lauten beim Gate auf UNCHANGED (Konzept, Registry, Skill, Systemindex, Art Bible). Einschränkung: Das Review vermerkt selbst, dass es nicht unabhängig war, und lässt 9 Empfehlungen offen.
- [x] Core Loop beschrieben
- [x] Zielgruppe benannt
- [x] Anker mit einer visuellen Regel und 3 Prinzipien

## Blockers

Keine. Kein Check ist NOT ASSESSED.

## Director Panel (2 of 4, `workflow: standard`)

Creative- und Art-Perspektive wurden nicht befragt. Für das volle Panel `modes.rigor` auf `full` setzen.

**Technical Director: READY.** Für den Eintritt ist nichts mehr offen. Die Machbarkeit des Simulationskerns auf GDScript/WASM bleibt unbewiesen. Das blockiert nicht, weil die Freigabe von `simulationskern.md` an den Headless-Spike gebunden ist. Aufgaben in der Phase:

1. Headless-Spike: harte Bedingung für die Freigabe von `simulationskern.md`. Ohne Spike-Ergebnis besteht das Gate zu Technical Setup aus Sicht des technical-director nicht.
2. Definition „Ergebnis je Eingriff“: Bedingung für den Start des Spike-Codes.
3. Referenzgerät: Bedingung für die Gültigkeit der Spike-Messung. Der Nutzer muss es vor dem Spike benennen.
4. Quellen zu Web-Speicher (`user://`, IndexedDB): Bedingung für den Start des Spielstand-GDD.
5. Spike-Stunden: Empfehlung, sie als Bau zu zählen und Prüfpunkt A nach dem Spike neu zu bewerten.
6. Kleine Textreste in `design/gdd/systems-index.md` (Zeilen 86, 107, 188, 190) und die fehlende Zustandskopie in den 10 Bedingungen des Konzepts: beim nächsten Bearbeiten beheben, ohne erneutes Gate.

**Producer: CONCERNS.** Eintritt in die GDD-Phase ist vertretbar, keine offene Eintrittsbedingung. Alle Punkte sind Aufgaben innerhalb der Phase:

1. Kein harter Stopp mehr. Das frühere „9 Monate oder 300 Stunden“ hatte eine Kalendergrenze, jetzt gibt es nur Bau-Stunden und ein offenes Design-Budget. Frist: vor Freigabe des ersten GDD. Empfehlung: Stopp am 31. Oktober 2027, Design höchstens 90 Stunden.
2. Spike-Stunden keinem Topf zugeordnet, Schätzung 40 bis 70 Stunden für drei Spikes. Frist: vor der ersten Spike-Stunde. Empfehlung: als Bau zählen, Design und Bau ab der ersten Stunde getrennt mitschreiben.
3. Prüfpunkt A bei 40 Bau-Stunden sehr wahrscheinlich zu knapp: Zwei von drei Spikes kosten 27 bis 47 Stunden, für Prognose, Spielstand, Android und 8 Tage Pause bleiben minus 7 bis plus 13 Stunden. Folge des Überschreitens ist nicht festgelegt. Frist: vor Spike-Ende. Vorschlag: Prüfentscheidung statt Abbruch.
4. Zeitschätzung nur umbenannt, nicht neu gerechnet. Mit den MVP-Punkten 12 und 13 rund 273 bis 307 Stunden gegen den Deckel von 300, Reserve 27 Stunden bis gar keine. Frist: direkt nach dem Spike, mit Messwerten.
5. `design/gdd/systems-index.md` Zeile 86 nennt noch „Deckel 9 Monate oder 300 Stunden“. Frist: vor dem ersten GDD.

Alle Zahlen sind ungemessene Schätzungen mit niedriger Konfidenz. Es gibt keine Velocity-Daten.

## Next step (user, 2026-11-08)

Offene Punkte klären: Stopp-Regel und Topf für die Spike-Stunden entscheiden, danach Konzept und Index korrigieren.

## Verdict: CONCERNS

Stage bleibt `Concept`. Risiken wurden nicht als akzeptiert erklärt.

Chain-of-Verification: 5 questions checked — verdict unchanged
