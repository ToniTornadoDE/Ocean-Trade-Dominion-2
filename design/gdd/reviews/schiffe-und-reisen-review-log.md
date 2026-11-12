# Review-Log: Schiffe und Reisen

## Review — 2026-11-12 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L (fünf Formeln, fünf harte Abhängigkeiten, Kai-Schnittstelle zu einem noch fehlenden GDD; vor der Sprintplanung vom producer prüfen lassen)
Specialists: keine (Lean-Modus, Einzelanalyse)
Blocking items: 0 | Recommended: 6
Summary: Erstes Review. Das GDD ist vollständig, genau und umsetzbar. Alle Formeln, Beispiele und AC-Tabellen sind nachgerechnet und stimmen: `reise_s`, `liegezeit_s`, `halt_s`, `e_schiff_max`, `flotte_grenze` (267), Umlauf- und Bedarfstabelle, Kai-Anläufe 18 und 32, Transport 370 gegen 101 TEU, Zuteilungsfolgen und Zeitpläne in AC-13 bis AC-34, Grenzwerte in AC-42, AC-50, AC-54 und AC-60. Es bleiben sechs Empfehlungen; vier betreffen veraltete Verweise und fehlende Prüfungen, keine einen Widerspruch in den Regeln. Die abrundende Division in `e_schiff_max` und `flotte_grenze` ist kein Mangel: Der Simulationskern verlangt nur Ganzzahlen (Regel 7), und AC-4 und AC-5 prüfen die Ganzzahldivision ausdrücklich.
Prior verdict resolved: First review
Completeness: 6/6 Pflichtabschnitte bei `standard` (Overview, Detailed Design, Formulas, Edge Cases, Dependencies, Acceptance Criteria; Formulas Pflicht, weil das System Zeiten und Grenzen festlegt). Player Fantasy und Tuning Knobs fehlen; bei `standard` ist das nur eine Empfehlung.
Dependency graph: simulationskern.md, weltdaten.md, liniennetz-und-takt.md und fracht-und-nachfrage.md sind vorhanden. Engpass und Grundsätze, Wirtschaft und Abrechnung, Investitionen und Netzstile, Brennpunkte und Maßnahmen, KI-Reederei, Karte und Netzdarstellung, Entscheidungs-Oberfläche und Nachweis sind noch nicht entworfen; das GDD führt sie als offen und kennzeichnet die betroffenen ACs als „vorläufig“.
Registry values: Gesucht wurden alle 32 Registry-Namen (Muster mit `[_ ]`, ohne Groß- und Kleinschreibung); 70 Zeilen. Kein Widerspruch: `reise_s` [720, 1 200 000], `liegezeit_s` [600, 83 600], `halt_s` [624, 83 600], `flotte_grenze` [0, 450 000], `e_etappe` 3, `zeit_faktor_pm` 500, Küstenfrachter 120 / 1200, Hochseefrachter 300 / 1800, `ereignisse_je_sekunde_max` 7000, `schiffe_bedarf` [1, 29].
Lean-Vermerke: Die Vermerke „nicht konsultiert, von Hand prüfen“ in Detailed Design und Edge Cases deckt dieses Review ab. UI Requirements sind nur auf Widersprüche geprüft, nicht vom `ux-designer`.
Findings:
- [RECOMMENDED] Dependencies: Zwei Aussagen sind veraltet. „Nachzuziehen in Liniennetz und Takt: `e_etappe` 3 statt 4, `halt_s` je Klasse, `reise_s` mit `zeit_faktor_pm`“ ist erledigt (Liniennetz und Takt Formulas, Registry `schiffe_bedarf` [1, 29] seit 2026-11-10) und widerspricht Cross-References („nachgezogen am 2026-11-10“). „im Index nachtragen“ bei Investitionen und Netzstile, Brennpunkte und Maßnahmen und KI-Reederei ist erledigt; alle drei Zeilen des Systemindex nennen Schiffe und Reisen. Behebung: den Absatz „Nachzuziehen“ streichen und die Spalte auf „vorhanden“ setzen.
- [RECOMMENDED] Cross-References, Zeile Fracht und Nachfrage: nennt Regeln 9, 10, 17 bis 19, aber nicht Regel 4 mit `linie_bedient` (Fracht und Nachfrage Regel 15) und Regel 16. Behebung: ergänzen und auf `design/gdd/fracht-und-nachfrage.md` verweisen.
- [RECOMMENDED] Acceptance Criteria / Regel 4: Kein eigenes AC prüft den Ruf `linie_bedient`. Nur Fracht und Nachfrage AC-70 und AC-75 prüfen ihn mit dem echten System. Behebung: in AC-18 (soll 0), AC-20 (0, dann 2) und AC-31 (Auflösen) die erwarteten Einträge im Protokoll des `FN-Double` nennen, je genau ein `linie_bedient(L, nein)` beziehungsweise `ja`.
- [RECOMMENDED] Regel 16: Überführung fehlt. Regel 6 führt Überführung als eigene Gruppe neben „fährt“; Regel 16 nennt nur „am Kai oder in Fahrt“. Behebung: „am Kai, in Überführung oder in Fahrt werden `ausscheidend`“, passend zum Edge Case „Schiff in Überführung scheidet aus“.
- [RECOMMENDED] Regel 10 / Edge Case „mehr als `frei` oder Ausstiegshafen außerhalb der Hafenfolge“: Gültig ist nicht festgelegt. Ein Posten mit dem aktuellen Hafen oder einem Hafen hinter dem Schiff als Ausstieg liegt in der Hafenfolge und würde eine ganze Runde mitfahren. Behebung: gültig ist ein Hafen der Linie, der in der Fahrtrichtung nach dem aktuellen Hafen liegt (am Wendehafen in der Richtung der nächsten Abfahrt); dazu eine Zeile in AC-33.
- [RECOMMENDED] Player Fantasy und Tuning Knobs (Empfehlung bei `standard`): Game Feel deckt das Gefühl ab. Die Stellschrauben (`zeit_faktor_pm`, `grund_s`, `je_teu_s`, `fuell_plan_pm`, `flotte_max`, `anteil_schiffe_pm`) stehen verstreut in den Variablentabellen; eine Tabelle mit Bereich, Wirkung im Spiel und Zusammenhang wie in Fracht und Nachfrage würde den Zeitraffertest erleichtern.
- [NICE-TO-HAVE] Formulas „Hinweise für andere Systeme“: 370 gegen 101 TEU rechnen mit `halt_s` (Planungsfüllung 50 %), nicht mit voller Liegezeit; das sollte dastehen. Fracht und Nachfrage rechnet für den Küstenfrachter auf 65 sm mit voller Liegezeit (etwa 420 TEU je Richtung und Tag).
- [NICE-TO-HAVE] Formulas `flotte_grenze`: als Entwurfsgrenze für den Datenwert `flotte_max` kennzeichnen (keine Laufzeitformel), damit niemand sie in den Zustand rechnet.
- [NICE-TO-HAVE] Detailed Design, Edge Cases, UI Requirements: Die Lean-Vermerke „vor der Produktion von Hand prüfen“ können für Detailed Design und Edge Cases auf dieses Review verweisen.
Hinweis für Fracht und Nachfrage (nicht Teil dieses GDD): Wird ein Schiff am Kai `ausscheidend`, gehen frisch geladene Posten über `ladung_zurueck` an denselben Hafen zurück (Edge Case „Schiff am Kai `ausscheidend`“). Fracht und Nachfrage Regeln 10 und 11 setzen dabei `warten_seit` auf jetzt; die Ladung verliert ihren Platz in der Reihenfolge. Ob das gewollt ist, entscheidet der Nutzer; eine Änderung gehört in Fracht und Nachfrage.
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 302e1961e48500eb4ec2728bc1d817345ec26543
Reviewed-Content-Hash: design/registry/entities.yaml 0e292d3e586570740b63068a65642e1f2ca13a0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2e92f3ff36998270ea450b3ef8da8192f1d8ee9b
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 7a00be9dfb71e8140bd0229222900f103d17b275
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md a16f3d04673d844f68b2afb7d02112be396b9bc0

## Freigabe — 2026-11-12 — kein Review
Der Nutzer hat das Verdikt APPROVED angenommen. Statuszeile des GDD und Zeile 5 im Systemindex stehen auf Approved. Die sechs Empfehlungen, drei Kleinigkeiten und der Hinweis für Fracht und Nachfrage sind offen. Die Stempel oben gelten für den Inhalt vor der Änderung von Statuszeile und Systemindex.

## Überarbeitung — 2026-11-12 — kein Review
Alle sechs Empfehlungen und drei Kleinigkeiten des Reviews eingearbeitet, auf Wunsch des Nutzers und ohne neuen Lauf.
- Dependencies: Absatz „Nachzuziehen in Liniennetz und Takt“ gestrichen; Investitionen und Netzstile, Brennpunkte und Maßnahmen, KI-Reederei auf „vorhanden“.
- Cross-References: Zeile Fracht und Nachfrage mit Regeln 4 und 16, `linie_bedient` und Verweis auf Fracht und Nachfrage Regeln 9 bis 11 und 15.
- AC-18, AC-20, AC-31: erwartete `linie_bedient`-Einträge im Protokoll des `FN-Double`.
- Regel 16: Schiffe in Überführung werden `ausscheidend`; die Überführung endet an ihrem Ziel.
- Regel 10, Edge Case, AC-33: gültig ist ein Ausstiegshafen in Fahrtrichtung nach dem aktuellen Hafen; neue Prüfung in AC-33.
- Neue Abschnitte Player Fantasy und Tuning Knobs.
- Kleinigkeiten: 370 gegen 101 TEU mit Planungsfüllung benannt; `flotte_grenze` als Entwurfsgrenze gekennzeichnet; Lean-Vermerke in Detailed Design und Edge Cases verweisen auf dieses Review.
Status bleibt Approved. Offen bleibt nur der Hinweis für Fracht und Nachfrage (`warten_seit` bei zurückgegebener Ladung).

## Überarbeitung — 2026-11-12 — kein Review
Hinweis für Fracht und Nachfrage umgesetzt (Entscheidung des Nutzers): Dort behält Ladung, die an ihrem Ladehafen zurückgegeben wird, ihr `warten_seit` (Fracht und Nachfrage Regel 11, AC-76). Hier ergänzt der Edge Case „Schiff am Kai `ausscheidend`“ den Verweis. Status bleibt Approved; aus dem Review ist nichts mehr offen.
