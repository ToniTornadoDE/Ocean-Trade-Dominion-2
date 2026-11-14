# Review-Log: Prognose

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 3 | Recommended: 6
Summary: Alle 8 Abschnitte sind vorhanden. Die Registry-Werte stimmen: Bei 16 Einträgen und 92 Trefferzeilen gibt es keinen Konflikt. Die Formeln mit ihren Beispielen rechnen richtig. Blockierend sind drei Punkte. Ein Abschluss, der beim Verstecken des Tabs abbricht, lässt eine Strichelung in einer frühen Stufe stehen, obwohl der Nachweis „ohne Prognose“ meldet. Das trifft genau den Kernmoment des Konzepts: die Prognose vom Abend, die am Morgen zum Nachweis wird. AC-13 und PG-1 setzen linear wachsende Erlöse voraus, Wirtschaft bucht sie aber je Ablieferung. AC-23 erwartet +2 statt +3.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Regeln 11, 14, Edge Cases: Wird der Tab nach dem Bestätigen versteckt, bricht der Abschluss ab. Bis er fertig ist, vergehen etwa 1,6 bis 4 s mit Spike-Werten und 7,7 bis 19 s mit Platzhaltern. Die Strichelung bleibt dann in der letzten Stufe stehen, zum Beispiel „Minus · groß“ nach 1 h, während der Nachweis „ohne Prognose“ meldet.
- [BLOCKING] Acceptance Criteria AC-13, Fixture PG-1, Beispiel `erl`/`be`: Die Erlöse sind als linear angenommen. Laut Wirtschaft Regel 5 wird der Erlös je Ablieferung gebucht. Ein echter Fork erfüllt das AC deshalb nicht. Open Question 7 deckt nur den anteiligen Betrieb ab.
- [BLOCKING] Acceptance Criteria AC-23: Erwartet wird +2. Wegen 9·10^18 ≥ 400 · 9·10^15 ist richtig +3.
- [RECOMMENDED] Formulas `stufe`, Game Feel: Die frühen Messpunkte springen stark. Beim „zweiten Schiff“ geht die Stufe innerhalb von Sekunden von Minus · groß zu Plus · groß.
- [RECOMMENDED] States and Transitions: Es fehlt der Übergang Fertig → Verworfen. Für Nicht-Live gibt es keinen Zustand, und AC-30 nennt ein Anzeigewort als Zustand.
- [RECOMMENDED] Regel 2, AC-2: Bei mehr als 3 gelieferten Kandidaten ist offen, welche gerechnet werden.
- [RECOMMENDED] Formulas, Performance: Der Speicher für bis zu 10 Zustandskopien im Web-Build ist nicht beziffert.
- [RECOMMENDED] Regel 12: Die Grenze von 3 Abschlüssen gilt nur je Fenster. Schließt ein neuer Besuch ein Fenster, können weitere hinzukommen.
- [RECOMMENDED] Cross-References (Nachweis Regel 13): Dort ist `linie_kaufen` mit einer Messing-Prognose geführt. Das widerspricht Prognose Regel 2 und gehört im Nachweis behoben.
- [NICE-TO-HAVE] Dependencies: Der Status von Spielstand und Nachweis ist veraltet. Der Satz „Weltdaten nennt Prognose nicht“ ist falsch.
Nicht gewertet: Die Nachzüge aus den Open Questions 1 bis 4 und der Kern-Wert „höchstens 2880“ gehören nicht zum Review. Den Vergleichs-Messpunkt (höchstens Fensterlänge) hat der Nutzer entschieden (Notiz `nachweis-messwert-2026-11-14.md`, Punkt 9).
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/nachweis.md 4875b4e35e15785c21552d2bd2777f600a1783f6
Reviewed-Content-Hash: design/gdd/simulationskern.md 58e839c3b35aa4d792abbeb922b200cd6f7bc355
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 1112f46edaf959e2d56a2ae6900661ac15768a91
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md e789eab71473ac861e90dafdb4b18269913720de
Reviewed-Content-Hash: design/gdd/weltdaten.md d79f3c32c4d987d84101309da60f385d3c3e2176
Reviewed-Content-Hash: design/gdd/spielstand.md f497d8241df9e808c26c319af39aceac43bb72f1
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/registry/entities.yaml 446813fdf46311ed0c3604f9169e2b520608ca70

Hinweis zum Stempel: `design/gdd/prognose.md` ist absichtlich nicht gestempelt. Das Review galt der Fassung vor der Überarbeitung, und davon gibt es keine Kopie, weil die Datei nicht versioniert ist. Ein Stempel der überarbeiteten Fassung würde beim nächsten Lauf fälschlich „unverändert seit NEEDS REVISION“ melden. Der Registry-Stempel gilt für den Stand nach dem neuen Eintrag `abschluesse_max`.

### Nachtrag — 2026-11-14 — Überarbeitung nach Entscheidung des Nutzers
- B1: Abschlüsse rechnen jetzt vor dem sichtbaren Lauf (Regel 11, AC-29, AC-47, Game Feel, `lauf_rechenzeit`). Endet ein Abschluss unvollständig, entfällt die stehende Strichelung, und der Nachweis erscheint ohne Vorstrich (Regel 14, Visual/Audio, Edge Cases, neuer AC-48).
- B2: AC-13 prüft nur noch die Formel mit einem linearen `WA-Double`. Neu ist AC-49, ein Integrationstest mit dem echten Fork: Die Erlöse sind dort die Summe der Ablieferungen. Beispiel und PG-1 sind als illustrativ und lineare Annahme gekennzeichnet.
- B3: AC-23 erwartet jetzt +3.
- R2: Neuer Zustand Wartet, und Fertig geht nach Verworfen. R3: Gerechnet werden die ersten 3 in Lieferreihenfolge. R5: Neuer Knob `abschluesse_max` (3, Registry), Überlaufregel und AC-50. R4 und R1 stehen als Open Questions 14 und 15 im GDD. R6 ging als Notiz an den Nachweis (`prognose-review-an-nachweis-2026-11-14.md`). Die Kleinigkeiten sind nachgezogen.
- Status: In Review. Ein Re-Review steht aus; höchstens eines ist vorgesehen.

## Review — 2026-11-14 (Re-Review) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 1 | Recommended: 4
Summary: Alle 8 Abschnitte sind vorhanden. Bei 16 Registry-Begriffen und 139 Trefferzeilen gibt es keinen Konflikt. Alle Formel-Beispiele und AC-Zahlen sind nachgerechnet und stimmen. Die Blocker B1 bis B3 und die Empfehlungen R2, R3 und R5 sind behoben. Neu und blockierend ist N1: Der stehende Strich zeigt am Morgen die zuletzt festgehaltene Stufe, meist die bei 48 h. Der Nachweis vergleicht aber die Stufe am letzten Messpunkt, der höchstens so lang wie das Fenster ist, bei 10 h also 4 h. Damit widersprechen sich Karte und Nachweis im Kernmoment. Der Nutzer hat Lösung A gewählt: Der Strich folgt der vergangenen Zeit.
Prior verdict resolved: Yes (B1, B2, B3)
Findings:
- [BLOCKING] Regel 14, Visual/Audio, AC-45 gegen Nachweis `vergleich` (`sp`) und Nachweis „Halten“: Strich und Vergleich nutzen verschiedene Stufen. Im Beispiel „zweites Schiff“ zeigt die Karte Plus · groß, verglichen wird Minus · mittel.
- [RECOMMENDED] Cross-References, Open Questions: Der Nachzug im Nachweis zu Regel 14 („ohne Vorstrich“ bei unvollständigem Abschluss) und zu `linie_kaufen` in Nachweis Regel 13 ist nur als Notiz vermerkt, nicht im GDD.
- [RECOMMENDED] Acceptance Criteria AC-44: Das GIVEN hat 4 bestätigte Bahnen auf einer Route. Erlaubt sind höchstens 3 bestätigte und 1 gewählte.
- [RECOMMENDED] Acceptance Criteria AC-42: Die festen Endstufen +3, −2 und 0 lassen sich mit `PG-1` nicht erzeugen; ein Double fehlt.
- [RECOMMENDED] Regel 11, AC-47: Wer bestätigt und die App sofort schließt, erhält einen unvollständigen Abschluss (etwa 1,6 s je Abschluss mit Spike-Werten, 7,7 s mit Platzhaltern). Die Häufigkeit wird nicht erfasst.
- [NICE-TO-HAVE] States and Transitions: Für Wartet fehlen die Übergänge bei Pausiert und bei Lieferung durch eine andere Oberfläche.
- [NICE-TO-HAVE] Edge Cases: Der Satz zu `abschluesse_max` steht im Fall „ohne eigenen Nachweis“.
- [NICE-TO-HAVE] Formulas `erl`/`be`: Der Text nennt „Geld“, die Tabelle zeigt Rohwerte.
- [NICE-TO-HAVE] Formulas `stufe`: Der Satz „die Stufe bei 1 h fällt anders aus“ ist falsch, denn mit dem Boden ergibt sich ebenfalls −3.
Nicht gewertet: die Nachzüge aus den Open Questions 1 bis 4. `wirtschaft-und-abrechnung.md` hat sich während des Laufs geändert, nur im Edge Case zu `kauf_buchen`. Für die Prognose ist das ohne Belang, gestempelt ist der neue Stand.
Reviewed-Content-Hash: design/gdd/prognose.md c93e91450c69308f648ba75a2fc98705d5c65c62
Reviewed-Content-Hash: design/registry/entities.yaml 446813fdf46311ed0c3604f9169e2b520608ca70
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/nachweis.md 4875b4e35e15785c21552d2bd2777f600a1783f6
Reviewed-Content-Hash: design/gdd/simulationskern.md 58e839c3b35aa4d792abbeb922b200cd6f7bc355
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md ea4fcf3ccf820b68c0f70687a3a39d39ea64b810
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md e789eab71473ac861e90dafdb4b18269913720de
Reviewed-Content-Hash: design/gdd/weltdaten.md d79f3c32c4d987d84101309da60f385d3c3e2176
Reviewed-Content-Hash: design/gdd/spielstand.md f497d8241df9e808c26c319af39aceac43bb72f1
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63

### Nachtrag — 2026-11-14 — Überarbeitung nach dem Re-Review
- N1: Lösung A nach Entscheidung des Nutzers. Der stehende Strich folgt der Spielzeit seit der Annahme und ist am Fensterende gleich `sp` (Regel 14, neue Formel `strich_m`, Visual/Audio, Game Feel, Edge Cases, AC-45, neuer AC-51). Den Nachzug im Nachweis führt Open Question 16; dazu gibt es die Notiz `prognose-rereview-an-nachweis-2026-11-14.md`.
- Empfehlungen: Nachweis-Nachzug in den Cross-References vermerkt; AC-44 mit 3 bestätigten und 1 gewählten Bahn; AC-42 mit neuem `Stufen-Double`; AC-47 mit drittem Durchgang zum Anteil unvollständiger Abschlüsse; Test-Messung liest das Flag „vollständig“.
- Kleinigkeiten: Übergänge von Wartet, Satz zu `abschluesse_max` in den Überlauf-Fall verschoben, Rohwerte im Beispiel `erl`, Satz im Beispiel `stufe` berichtigt.
- Der Stempel oben gilt der Fassung vor dieser Überarbeitung. Ein weiteres Re-Review ist nicht vorgesehen. Status: In Review; über Approved entscheidet der Nutzer.
