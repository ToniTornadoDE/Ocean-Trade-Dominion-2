# Review-Log: KI-Reederei

## Review — 2026-11-16 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 2 | Recommended: 5
Summary: Regeln, Formeln und Registry-Werte sind stimmig. Die meisten Rechenbeispiele der ACs sind nachgerechnet und stimmen: Prüfleiter, `quelle`, Reserve, Kreditlücke, Ruhezeit und Rechenbudget. Auch der Frühpfad ist plausibel, weil die Fracht um 5 % je Tag wächst. Beide Blocker liegen in den Acceptance Criteria: Vier Kriterien ziehen bei `linie_kaufen` den Schiffspreis von der Kasse ab, und AC-13 übersieht, dass S4 vor S6 greift. Die Nachzüge zum gescheiterten KI-Kauf stimmen im Ergebnis überein, nicht aber in der Begründung. `quelle_erschoepft` ist im Simulationskern nachgezogen und passt.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Acceptance Criteria AC-11, AC-12e, AC-15, AC-22 (Zeilen 480, 481, 490–492, 500): Die Kasse nach `linie_kaufen` zieht den Schiffspreis mit ab. `linie_kaufen` bucht aber nur `linie_preis` 2 000 000 (Investitionen AC-8, eigener Frühpfad). Richtig sind AC-11 28 000 000 statt 20 800 000; AC-12e 25 600 000 statt 1 600 000; AC-15 +10 800 20 800 000, +14 400 13 600 000, +18 000 13 600 000 statt 13 600 000 / 6 400 000 / 6 400 000; AC-22 +10 800 8 800 000 statt 1 600 000.
- [BLOCKING] Acceptance Criteria AC-13 (Zeile 482): Die Linien kommen vom `KI-Double` ohne Schiffe. Jede hat Fehlbestand, und bei `kasse` 100 000 000 greift S4 (`schiff_kaufen`) vor S6. Die Vorbedingung „alle Linien voll bedient“ (Fehlbestand 0) fehlt.
- [RECOMMENDED] Nachzug Investitionen und Netzstile: Regel 3 (Zeile 35) begründet den regulären KI-Fall mit „Stichtag derselben Sekunde“. Der Edge Case in Zeile 224 („KI-Kauf vor Phase 50 geprüft“) kann mit `ki_zug` in Phase 60 nicht eintreten. Das widerspricht KI-Reederei Regel 10 und Edge Cases sowie Wirtschaft Zeile 296. Das Ergebnis (ohne Wirkung, ohne Fehlerzähler) stimmt überall.
- [RECOMMENDED] Nachzug Wirtschaft und Abrechnung, Edge Case Kauf (Zeile 296): Der Nachzug hat das Ergebnis des Programmfehlers gestrichen (Buchung trotzdem, Fehlerzähler + 1, Dispo). Regel 3 (Zeile 39), die Zustandstabelle (Zeile 82) und AC-15 verweisen weiter darauf. Das Ergebnis wieder in den Edge Case schreiben.
- [RECOMMENDED] Nachzug Simulationskern, `quelle_erschoepft` (Edge Case Zeile 414): passt zu KI Edge Cases und AC-37, die Arithmetik stimmt (letzte `quelle` 25 165 823). Es fehlen ein Kern-AC und die Rangfolge gegenüber anderen Ablehnungsgründen. Der Grund steht nur in den Edge Cases.
- [RECOMMENDED] Acceptance Criteria AC-12: Der Zeitpunkt des Seams `kasse` 30 000 000 ist mehrdeutig. 19 200 000 ergibt sich nur, wenn der Seam nach dem Zug +3600 liegt.
- [RECOMMENDED] Formulas `ki_klasse` und Dependencies: „Vorsprung höchstens 9,7 %“ stimmt nicht (1000 sm: 10,6 %, Grenzwert 12,5 %). Weltdaten und Prognose nennen die KI-Reederei nicht. Player Fantasy und Tuning Knobs fehlen; bei `standard` ist das nur ein Hinweis.
Reviewed-Content-Hash: design/gdd/ki-reederei.md 0a3ca714553287f77844844c8e883e4c78ea7ebe
Reviewed-Content-Hash: design/registry/entities.yaml 67be356603f7b58682eb429315d0e8d7ed4c038e
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md b54ff2f637e3799c038c37653bf852c30cadb52f
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 18815a7c94d506c8938926824a2ea4b52d4ab117
Reviewed-Content-Hash: design/gdd/simulationskern.md da612b610fa5233e35063f14f32526fa9b3ee8aa
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 6adea206f7362acc4dfc8777c6a65b21cb28ff9b
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 671c002ffa8f508e0384e8f805ba3cb869084889
Reviewed-Content-Hash: design/gdd/nachweis.md 18e6372ad3c745fe47c45fab31487b33fc94dd79

## Review — 2026-11-17 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 0 | Recommended: 5
Summary: Re-Review nach den Fixes in Commit 60046a1. Beide Blocker sind behoben. Die Kasse nach `linie_kaufen` zieht jetzt nur `linie_preis` ab (AC-11 28 000 000, AC-12e 25 600 000, AC-15 20 800 000 / 13 600 000 / 13 600 000, AC-22 8 800 000). AC-13 schließt S1 bis S5 aus, und alle drei Hub-Fälle gehen auf. Nachgerechnet und stimmig sind außerdem AC-9, AC-18, AC-23, AC-25, AC-34, AC-35, AC-39, AC-48 und der Frühpfad. Alle fünf Empfehlungen des ersten Reviews sind umgesetzt: Investitionen Regel 3 und Edge Case Stichtag, Wirtschaft Edge Case Kauf, Kern-AC-79 mit Rangfolge von `quelle_erschoepft`, Seam-Zeitpunkt in AC-12, Vorsprung `ki_klasse` sowie Weltdaten und Prognose. Die Registry-Werte stimmen (`ki_zug_phase` 60, `ki_takt_s` 3600, `ki_heimathaefen` [5], Ersatz 1, `ki_name`, Preise, `startkapital`, `deckel_teu`, `frachtberg_pm`, `stau_dauer_s`, `kais_max`, `linien_max`). Die Registry hat sich nur durch Einträge der Karte geändert.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Acceptance Criteria AC-46 (Zeile 536): Dort steht noch „Maß: vorläufig, Open Question 6“. Open Question 6 ist beantwortet: 2 dp in Fremd 1 (Karte und Netzdarstellung, Regel 3). Das Kriterium kann jetzt eine messbare Breite nennen.
- [RECOMMENDED] Dependencies, nachgelagert (Zeile 361): Ereignisse (klein) steht noch auf „in Arbeit“. `ereignisse.md` ist Designed und nennt die KI-Reederei (Regel 13).
- [RECOMMENDED] Dependencies, vorgelagert (Zeile 341): Weltdaten steht dort und im Systemindex auf Approved. Der Kopf von `weltdaten.md` sagt aber „In Review“. Die Abweichung liegt bei Weltdaten, nicht in diesem GDD; zu klären beim nächsten Nachzug der Weltdaten.
- [RECOMMENDED] Player Fantasy und Tuning Knobs fehlen weiter. Bei `standard` ist das nur ein Hinweis. Die Knöpfe stehen verteilt in den Variablentabellen der Formulas.
- [RECOMMENDED] Open Questions 1 (`quelle` des KI-Kontos, `q(K2)`) und 3 (Seam `wartend_setzen`) sind noch offen. Sie blockieren das Design nicht, müssen aber vor dem Code des Spikes beziehungsweise vor den ersten KI-Tests geklärt sein.
Reviewed-Content-Hash: design/gdd/ki-reederei.md 8f608344e2a735d6a954a27e6f9a33c3654fa238
Reviewed-Content-Hash: design/registry/entities.yaml 71dea262747f22171c8444e8c3b5300f85c36241
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 4a36938c50a3194937aa597564e09e30265dedc7
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 494230a4c6a1ae774c3a37667a753abf1aa5e2e1
Reviewed-Content-Hash: design/gdd/simulationskern.md 0fa579857206e02534af05d23a706f0ffbb8fb1f
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md d1592a1b316f67804d10fc65fbec4176019b5024
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md cb03ed4b2e18e6331d81687d8d92c40ee0fa194d
Reviewed-Content-Hash: design/gdd/nachweis.md 2194659da1a57fbb7f0c35438695d8f78e0dd960
Reviewed-Content-Hash: design/gdd/weltdaten.md a6486f1d682b6f26947fdce599bd2f645c66c54e
Reviewed-Content-Hash: design/gdd/prognose.md d22975ad03f5b2b59ebbc6cd3a670b0fa6035331
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md 6a5a1f633ff90437425c7953416f924929c3a820
Reviewed-Content-Hash: design/gdd/ereignisse.md 9af52346cb67e475ed607223cae474a7a7b4cadd
Reviewed-Content-Hash: design/gdd/spielstand.md 9379823b77771da5d795d4a41a75dea35721ae0d
