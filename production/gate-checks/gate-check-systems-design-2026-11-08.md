# Gate Check: Concept → Systems Design

**Date**: 2026-11-08
**Checked by**: gate-check skill
**Modes**: workflow standard, review lean, team individual

## Required Artifacts: 1/1 present

- [x] `design/gdd/game-concept.md` vorhanden, mit Inhalt, keine Platzhalter

## Recommended: 3/3 present

- [x] Säulen: 5 Säulen plus Anti-Säulen im Konzept
- [x] Visual Identity Anchor im Konzept
- [x] Prototyp mit PROCEED: `prototypes/linienwerk-tiefe-concept/REPORT.md`

## Quality Checks: 4/4 passing, one with a caveat

- [x] Konzept reviewt, letztes Verdikt APPROVED. Einschränkung: Das Dokument wurde danach geändert (Zeile 194 Rumpffarbe, MVP-Punkte 12 und 13). Der Review-Stempel lautet auf `520d16b…`, die Arbeitskopie hatte beim Gate `e957d0a…`.
- [x] Core Loop beschrieben
- [x] Zielgruppe benannt
- [x] Anker mit einer visuellen Regel und 3 Prinzipien. Die Art Bible hat Regel und Prinzip 3 geschärft, das Konzept nennt die frühere Fassung.

## Blockers

Keine.

## Director Panel (2 of 4, `workflow: standard`)

Creative- und Art-Perspektive wurden nicht befragt. Für das volle Panel `modes.rigor` auf `full` setzen.

**Technical Director: CONCERNS.** Technisch bereit für GDDs. Headless-Spike parallel: erst Entwurf des Simulationskern-GDD, dann Spike, erst danach Freigabe; Messung auch im Web-Build auf dem iPhone. Dem Index fehlten Zustandskopie, Tag-Schema und Besitzer-Zuordnung. Abhängigkeiten von Nachweis, Karte und KI waren zu korrigieren. `docs/engine-reference/godot/` enthält keine Quellen zu Web-Speicher, WASM und `Dictionary`-Reihenfolge. Empfehlung: `nachweis: full`. Hauptrisiko laut eigener, ungemessener Einschätzung: interpretiertes GDScript auf WASM gegen „48 h unter 2 s“ und „Prognose unter 100 ms“.

**Producer: CONCERNS.** Eintritt in die GDD-Phase ist tragfähig. Etwa 45 Design-Sitzungen, geschätzt 45 bis 90 Stunden, waren gegen den Deckel ungeklärt. Prüfpunkt A (40 Stunden) verlangt Prognose und Spielstand, die in der GDD-Reihenfolge weit hinten stehen. Die Zeitschätzung wurde nach den MVP-Punkten 12 und 13 nicht neu gerechnet. Konfidenz niedrig, keine Velocity-Daten.

## Decisions after the verdict (user, 2026-11-08)

- Design-Stunden zählen zusätzlich, der Deckel von 300 Stunden gilt nur für den Bau. Folge: grob 6 bis 11 Wochen später als Anfang August 2027.
- Korrekturen des technical-director in `design/gdd/systems-index.md` übernommen, `nachweis: full` in `project.yaml` gesetzt.

## Open

- Design-Review des geänderten Konzepts, danach dieses Gate erneut.
- Zeitschätzung neu rechnen, Prüfpunkte A und B gegen die GDD-Reihenfolge prüfen.

## Verdict: CONCERNS

Stage bleibt `Concept`. Risiken wurden nicht als akzeptiert erklärt.

Chain-of-Verification: 5 questions checked — verdict unchanged
