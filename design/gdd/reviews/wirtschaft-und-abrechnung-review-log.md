# Review-Log: Wirtschaft und Abrechnung

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (sieben Formeln, vier harte vorgelagerte Abhängigkeiten, die Kopplung von Kauf und Schiffsanlage braucht wahrscheinlich ein ADR; der producer sollte das vor der Sprintplanung prüfen)
Specialists: keine (Lean-Modus, Einzelanalyse; `creative-director` nicht konsultiert)
Blocking items: 1 | Recommended: 8
Summary: Erstes Review, unabhängig von der Entwurfshistorie. Das GDD ist vollständig, genau und gut umsetzbar. Nachgerechnet wurden per Skript AC-4, 20, 21, 26, 31, 35, 44, 46, 48, 55 und 56, von Hand AC-1 bis 7, 9, 10, 14, 17, 18, 24 bis 30, 33, 40, 45, 47 und 49 bis 52. Alle Werte stimmen, mit einer Ausnahme: AC-21 und AC-46 setzen die Flotten-Lesesicht nach dem Kauf nicht auf n_K = 2 und sind deshalb nicht eindeutig testbar. Die wichtigste Designfrage ist die Rolle des Kredits. Bei Startwerten lohnt er sich immer, weil er ohne Erlöse zinsfrei ist und es keinen Konkurs gibt, und damit wird eine der zwei Kernentscheidungen trivial.
Prior verdict resolved: First review
Completeness: 6/6 Pflichtabschnitte bei `standard`: Overview, Detailed Design, Formulas, Edge Cases, Dependencies und Acceptance Criteria. Formulas ist Pflicht, weil das System Preise, Raten und Grenzen festlegt. Player Fantasy und Tuning Knobs sind vorhanden, bei `standard` aber nur empfohlen.
Dependency graph: simulationskern.md, weltdaten.md, fracht-und-nachfrage.md, schiffe-und-reisen.md und engpass-und-grundsaetze.md sind vorhanden und nennen Wirtschaft in Gegenrichtung. Noch nicht entworfen sind Investitionen und Netzstile, Prognose, Nachweis, KI-Reederei, Entscheidungs-Oberfläche, Zeitraffer/Rückkehr/Logbuch, Spielstand und Einstieg. Das GDD führt sie als vorläufig.
Registry values: Gesucht wurden alle 46 Registry-Namen (Muster mit `[_ ]`, ohne Groß- und Kleinschreibung). Die Suche fand 69 Zeilen und keinen Widerspruch. Geprüft sind: Küstenfrachter 7 200 000 / 800 000, Hochseefrachter 24 000 000 / 2 600 000, `erloes_grund` 2 000, `erloes_je_sm` 50, `startkapital` 10 000 000, `perioden_max` 14, `skala_geld` 100, `stichtag_phase` 50, `erloes_je_teu` [0, 10^9].
Cross-document: Die Entscheidungen im Engpass-GDD stimmen in beiden Dokumenten überein: Ein Engpass kostet nur entgangene Erlöse, und „wertvoll“ ordnet vorerst nach `wert_ersatz`, umgestellt wird nach der Freigabe. Der Zeitanker `T_W` = 1 794 096 000 liegt auf 00:00 UTC.
Lean-Vermerke: Die Vermerke „nicht konsultiert, vor der Produktion manuell prüfen“ (creative-director, game-designer, art-director, ux-designer) deckt dieses Review nur auf Widersprüche ab, nicht als Fachurteil.
Findings:
- [BLOCKING] Acceptance Criteria, AC-21 und AC-46: Beide kaufen über `IN-Double` einen K, ohne `SR-Lesesicht-Double` auf n_K = 2 zu setzen. AC-14 tut das ausdrücklich. Bleibt n_K = 1, ist eine Kaufmarke kein Fehler, und die Formel liefert in AC-21 für Periode 41 532 `betrieb` 400 000 statt 800 000 und in AC-46 eine Fork-Kasse von 2 700 000 statt 2 500 000. Behebung: In beiden GIVEN ergänzen: „`SR-Lesesicht-Double` mit n_K = 2 ab dem Kauf“.
- [RECOMMENDED] Formulas / Tuning Knobs, Kredit: Ein Schiff bringt etwa 21 % je Tag, der Kredit kostet etwa 2 % je Tag. Ohne Erlöse fallen keine Zinsen an, und es gibt keinen Konkurs. Damit hat die „Wette“ aus der Player Fantasy kein Risiko, und der volle Rahmen ist immer richtig. Behebung: als Open Question oder als Prüfziel für den Zeitraffer-Spike aufnehmen, etwa „Gibt es eine Lage, in der Kredit falsch ist?“.
- [RECOMMENDED] Detailed Design Regel 9 und UI Requirements / AC-48: „Saldo“ heißt in Regel 9 Erlöse − Betrieb, im Abrechnungsbogen dagegen Kassenänderung seit dem letzten Besuch. Behebung: eine der beiden Größen umbenennen, etwa „Änderung seit letztem Besuch“.
- [RECOMMENDED] UI Requirements, Kredit- und Tilgen-Sheet: Für eine Basis ≤ 0 fehlt eine Regel. Der freie Rahmen wird negativ, wenn der Rahmen unter die Schuld sinkt (AC-33), und ist in AC-55 vor dem Stichtag 0. min(Schuld, Kasse) ist im Dispo negativ. Behebung: Sperrzustand mit Grund im Text festlegen, keine Null- oder Minus-Chips.
- [RECOMMENDED] UI Requirements / AC-48: Die Zeitzone der Anzeige ist nicht festgelegt. Stichtage liegen auf 06:00 und 18:00 UTC (Simulationskern Regel 1), aber die Anzeige kann UTC oder Gerätezeit zeigen. AC-48 erwartet „06:00“ und ist ohne feste Zeitzone in den Testvoraussetzungen nicht deterministisch.
- [RECOMMENDED] Visual/Audio Requirements, Mockup `wa-ui.png`: Das Mockup widerspricht dem GDD. Bild 1 zeigt „Betrieb · 4 Schiffe − 66 400“, höchstens möglich sind 52 000. „Saldo der Nacht + 94 400“ passt zu keiner Definition. Die Tilgung im Bild rechnet mit dem Saldo nach Zinsen. Das Kredit-Sheet zeigt „Zins ≈ 270“ als Betrag, die UI Requirements verlangen keinen Betrag. Die Chips heißen „25 %“, in AC-49 sind es Beträge. Die Datei liegt nur im ungetrackten `.playwright-mcp/`, und das GDD nennt keinen Pfad. Behebung: Mockup neu erzeugen und unter `design/` ablegen, Pfad im GDD nennen.
- [RECOMMENDED] Formulas, Nächster Stichtag / AC-2: Der Zeitbereich reicht hier bis 2^40, im Simulationskern bis 2^33−1. Die Registry-`output_range` von `naechster_stichtag` (1 099 511 670 000) liegt unter 2^40 + 43 200. Behebung: Bereich an den Kern angleichen und den Registry-Wert nachziehen.
- [RECOMMENDED] Formulas, Betriebskosten: Bei mehr Kaufmarken als n_c gilt `sekunden_c` = 0 für die ganze Klasse. Ein einzelner Programmfehler lässt so alle Schiffe dieser Klasse eine Periode gratis fahren. Behebung: überzählige Marken ignorieren und E + 1 zählen, statt die Klasse auf 0 zu setzen.
- [RECOMMENDED] Open Questions, Säule 5: Der Hub liegt 14 % hinter Direkt, und dazu kommen die offenen Fragen zu Kredit und Geldsenken. Das GDD vermerkt das ehrlich, es bleibt aber das größte Risiko vor Prüfpunkt A. Behebung: den Spike-Auftrag um die Frage zum Kredit erweitern.
- [NICE-TO-HAVE] Regel 1: „Jeder Besitzer ab 1 hat ein Konto“ widerspricht Besitzer 3 ohne Konto in den ACs. Behebung: „jeder angelegte Besitzer“.
- [NICE-TO-HAVE] Dependencies, Engpass: „gleiche Reihenfolge wie `wert_ersatz`“ gilt nur bei `erloes_je_sm` > 0, der erlaubte Bereich beginnt aber bei 0.
- [NICE-TO-HAVE] AC-30: Bei „zu jeder vollen Stunde“ ist offen, ob +0 dazugehört. Die Zahlen setzen voraus, dass +0 nicht zählt.
- [NICE-TO-HAVE] AC-41: Der Lauf im Web-Build ist eher Integration als Logic.
- [NICE-TO-HAVE] Fremde GDDs: Weltdaten führt `kaufpreis` und `betriebskosten_tag` noch als „offen“, Fracht und Nachfrage sowie Schiffe und Reisen nennen Wirtschaft „nicht entworfen“. Das ist ein Fall für `/consistency-check`. Die Ergänzung von Zeile 16 im Systemindex, um die der Abschnitt Dependencies bittet, übernimmt die Autor-Session.
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md c36303b2ebabd0f7af48368a86621e776a616dff
Reviewed-Content-Hash: design/registry/entities.yaml 622840f18bd4d76cd0dce4b68b9e491e1a9325c4
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/weltdaten.md 701795a486bd8814b83d4d20f8528d047e537b38
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md a8722617e0c83afd2a9c47eb802bbc0d9200a25f
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md c94dcafeb644cc7762beeb7f599713e377d98349
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 0a92def49185e75be0f169c8583b4195f28e902d
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2e92f3ff36998270ea450b3ef8da8192f1d8ee9b
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
