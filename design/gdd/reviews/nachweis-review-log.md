# Review-Log: Nachweis

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: keine (Lean-Modus); creative-director nicht konsultiert
Blocking items: 4 | Recommended: 9
Summary: Alle 8 Pflichtabschnitte sind vorhanden, Formeln und Grenzwerte sind sauber nachgerechnet, alle Beispielzahlen stimmen. Es blockieren zwei interne Widersprüche (Antippen von Kerbe und Karte; Aufbau der Rest-Karte mit „zusammen“), ein Leitbeispiel, das Regel 1 und der Kostenregel der Wirtschaft widerspricht (Δbetrieb ist bei Eingriffen strukturell fast immer 0), und der offene Registry-Konflikt bei `fenster_min_s`. Alle vier Blocker lassen sich lokal beheben. Das Prognose-GDD war bei diesem Review noch in Arbeit; fehlende Teile dort wurden nicht als Fehler des Nachweises gewertet.
Prior verdict resolved: First review
Findings:
- [BLOCKING] UI Requirements / Game Feel / Visual-Audio: Z. 462 und OQ 15 sagen „Karten nicht antippbar, Sprung von der Kerbe offen“. Game Feel Z. 433–436 legt dagegen Tipp auf Kerbe (Sheet), Tipp auf Ergebniskarte (Karte verschiebt sich) und Vorrang der Trefferflächen fest; Audio Z. 413 setzt antippbare Karten voraus. Eine Fassung muss gelten.
- [BLOCKING] Detailed Design Regel 11 / Edge Cases / Visual-Audio / UI: Die Rest-Karte ist mehrdeutig. Regel 11 gibt dem Rest eine eigene Stufe, Z. 401 setzt „zusammen“ vor die Pille, UI Z. 497 nennt eine zusätzliche Zeile „zusammen: …“; Edge Cases Z. 241/242 und AC-40 lassen offen, ob „zusammen“ immer oder nur bei gleichem Ziel erscheint. Festlegen, wann „zusammen“ erscheint und welche Pille Rest-Stufe bzw. Gesamtwirkung zeigt.
- [BLOCKING] Formulas (Beispiele `fenster_delta`, `erklaerwert_rang`) / AC-6, AC-19, AC-34, AC-63: Das Leitbeispiel „Kauf eines dritten Küstenfrachters“ ist `schiff_kaufen` mit ID 0 und damit kein Eingriff (Regel 1, Investitionen Regel 8). Als `schiffszahl_setzen` gelesen, kostet das Schiff auch im Kontrollverlauf Betrieb, weil Schiffe auf Reede Betriebskosten tragen (Wirtschaft Regel 11.1); dann ist Δbetrieb = 0 statt +266 667. Da kein Eingriff den eigenen Flottenbesitz ändert, ist Δbetrieb strukturell fast immer 0, und Ursache 2 („Der Betrieb kostete …“) tritt praktisch nie ein. Beispiel korrigieren und Ursache 2 behalten, begründen oder streichen.
- [BLOCKING] Tuning Knobs Z. 303, Testvoraussetzungen Z. 561, AC-60: `fenster_min_s` = 21 600 widerspricht Registry und Simulationskern (14 400). Der Nachzug im Kern (OQ 1) braucht vor der Umsetzung die Freigabe des Nutzers.
- [RECOMMENDED] Formulas `basis` / `vergleich`: Fensterlänge und Wahl des Messpunkts für `sp` messen ab `t_z`, nicht ab dem Eingriff. Für E2 und E3 eines Fensters verzerrt das Messpunkt, Basis und Trefferquote; Zeitbezug festlegen.
- [RECOMMENDED] Acceptance Criteria AC-20, AC-22 bis AC-25: Keine `basis` oder Ebene angegeben, obwohl Ebene 0 `ursache` = 0 erzwingt; AC-20 setzt `c_teu` direkt statt Δteu und m vorzugeben.
- [RECOMMENDED] Player Fantasy / Formulas / Visual-Audio: Beispiele sagen „holten … TEU mehr ab“, Messwert und Baustein lauten „abgeliefert“; „Takt 24 h → 12 h“ passt nicht zur Vorlage „Takt {Linie} von {alt} auf {neu}“.
- [RECOMMENDED] UI Requirements, Sonderbausteine: „galt nur {N} Minuten“ widerspricht dem Dauerformat (ab 1 h Stunden).
- [RECOMMENDED] Acceptance Criteria: Kein AC für den Graustufen-Test (als Abnahme bezeichnet), den Drei-Sekunden-Blick und die Trefferfläche von 44 dp.
- [RECOMMENDED] Dependencies: Status veraltet. Spielstand steht auf „In Review“ (laut Index Approved), Prognose und Investitionen auf „In Design“ (laut Index Designed).
- [RECOMMENDED] Open Questions 7: Überholt. Prognose rechnet `basis_m` schon mit `max(1, …)` und nutzt einen abgeleiteten Seed; die Folge einer zufälligen Abweichung gehört zur Test-Messung.
- [RECOMMENDED] Formulas `erklaerwert_rang` / `stufe`: Die Bereichsangabe „Betrag bis 2^61“ für Δws und Δteu passt nicht zur behaupteten Produktgrenze 1,73·10^17; die Annahme (höchstens 1000 Schiffe, Fenster höchstens 172 800 s) ausschreiben. Die Output-Range bei `stufe` (3,6·10^18) übersieht d·1000 = 9·10^18.
- [RECOMMENDED] Detailed Design Regel 13 / Edge Cases: Regel 13 zählt `linie_kaufen` zu den Eingriffen mit stehender Prognose, obwohl Investitionen keine Prognose bekommen; offen ist auch, welcher Umlauf beim kurzen Fenster einer aufgelösten Linie gilt.
Reviewed-Content-Hash: design/gdd/nachweis.md 47e86300618f9964c1fa29a6d3ad15e98e16bea3
Reviewed-Content-Hash: design/registry/entities.yaml cf85188c55de058ff0c9bdf60758e2a3f5c04053
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md 66f8e04c29a604619f899e1e24ac798214f7fa65
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 1112f46edaf959e2d56a2ae6900661ac15768a91
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 7b8e5fb74350da12461aa46ee4e50737409a2acd
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 2f3f133215c2d1cf436700a6b85da7605fb676c5
Reviewed-Content-Hash: design/gdd/prognose.md 6c60d6d7bd7fc7698abc2945256ed5c5da710b8f
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 4e3802b90d7e1acac4586f565394ae06a1969870
Reviewed-Content-Hash: design/gdd/systems-index.md 224a11aae6fa5c6ad4be221f8927662294875d75
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: keine (Lean-Modus); creative-director nicht konsultiert
Blocking items: 1 | Recommended: 14
Summary: Re-Review, das einzige erlaubte. Alle vier Blocker des ersten Reviews sind behoben: antippbare Karten einheitlich, Rest-Karte mit fester Zeile „zusammen“, Leitbeispiel `takt_setzen` mit Δbetrieb = 0, `fenster_min_s` = 21 600 in GDD, Kern und Registry. Alle 8 Abschnitte sind vorhanden, die Formelbeispiele rechnen nach. Es blockiert nur noch ein lokaler Fehler: Mehrere ACs und Beispiele nutzen Preise und eine Taktstufe, die es laut Registry nicht gibt; AC-65 ist mit echten Daten nie bestehbar. Die Blocker werden ohne neuen Review-Lauf behoben.
Prior verdict resolved: Yes (alle 4 Blocker behoben; neuer Blocker gefunden)
Findings:
- [BLOCKING] Acceptance Criteria / Edge Cases / Visual-Audio: Werte widersprechen der Registry. AC-46 `linie_kaufen` über 5 000 000 (Registry `linie_preis` 2 000 000); AC-65 `kai_kaufen` über 2 000 000 = „20 000,00 Geld“ (Registry `kai_preis` 3 000 000 je Kai, also nur Vielfache von 30 000,00 Geld); Z. 396 Beispiel „Einmalig gezahlt: 4 200,00 Geld“ ist kein gültiger Preis; Z. 242 und AC-40 nutzen Takt 16 h, `takt_stufen_s` kennt nur 24, 12, 8 und 6 h.
- [RECOMMENDED] Formulas `fenster_delta` Z. 139: „Schiffe, die vorher unzugeteilt auf Reede lagen“ ist mechanisch falsch; `takt_setzen` zieht keine unzugeteilten Schiffe (Schiffe und Reisen Regel 4, Investitionen Regel 8). Gemeint sind zugeteilte Schiffe, die auf Reede auf ihre Abfahrt warten (Liniennetz Regel 12). Zahlen bleiben gültig.
- [RECOMMENDED] Formulas `erklaerwert_rang` / Regel 3: „Δbetrieb ist im MVP 0“ gilt nicht immer. Im Kontrollverlauf kann ein `schiff_kaufen` mit ID 0 an der Kasse scheitern (Investitionen AC-33), dann weicht die Flotte ab. Edge Case ergänzen, „im MVP 0“ zu „meist 0“ abschwächen; die Probe c_teu = ergebnis gilt dann nicht.
- [RECOMMENDED] Formulas `basis` / `vergleich`: Zeitbezug offen (aus Review 1). Prognose misst ab Start des Laufs (Prognose Regel 5), der Nachweis wählt den Messpunkt nach `t_ende − t_z`; für E2 und E3 verschoben.
- [RECOMMENDED] Acceptance Criteria AC-20, AC-22 bis AC-25: weiterhin ohne `basis`/Ebene; AC-20 setzt c_teu direkt (aus Review 1).
- [RECOMMENDED] Player Fantasy Z. 25: „holten 140 TEU mehr ab“ und „Takt 24 h → 12 h“ passen nicht zu den Bausteinen (aus Review 1).
- [RECOMMENDED] UI Requirements / Edge Cases: „galt nur {N} Minuten“ widerspricht dem Dauerformat ab 1 h (aus Review 1).
- [RECOMMENDED] Acceptance Criteria: Kein AC für Graustufen-Test, Drei-Sekunden-Blick, Trefferfläche 44 dp (aus Review 1).
- [RECOMMENDED] Dependencies / Cross-References: Status veraltet. Spielstand „In Review“ (Index Approved), Prognose „In Design“ (Index In Review), Investitionen „In Design“ (Index Designed).
- [RECOMMENDED] Open Questions 6 / Cross-References Z. 537: Nachzug Brennpunkte AC-7 und AC-9 ist erledigt (dort steht `linie_kaufen`), wird aber als offen geführt.
- [RECOMMENDED] Open Questions 7: überholt. Prognose rechnet `basis_m` mit `max(1, …)` und nutzt einen eigenen Prognose-Seed (Prognose Regel 4).
- [RECOMMENDED] Formulas `fenster_delta` / `erklaerwert_rang` / `stufe`: Bereich „Betrag bis 2^61“ passt nicht zur Produktgrenze 1,73 · 10^17 (Annahme 1000 Schiffe, 172 800 s ausschreiben); Z. 176 nennt 3,6 · 10^18 als größtes Produkt, AC-15 richtig 9 · 10^18 (aus Review 1).
- [RECOMMENDED] Detailed Design Regel 13 / Edge Cases: `linie_kaufen` hat keine Prognose, die Bedingung „ohne Vorstrich“ nennt das nicht; ebenso nicht den unvollständigen Abschluss (Prognose Regel 14). Umlauf einer aufgelösten Linie beim kurzen Fenster offen (aus Review 1).
- [RECOMMENDED] Regel 11 / UI Requirements: Rest-Karte hat einen festen Satz, Regel 11 sagt „Satz wie bei einem Eingriff“; offen, ob ein Warum folgt und was an der Stelle des Vergleichs und im Vorleser steht.
- [RECOMMENDED] Registry `erklaerwert_rang`: Variablenliste nennt noch `c_bk`, das GDD nicht mehr.
Reviewed-Content-Hash: design/gdd/nachweis.md 4875b4e35e15785c21552d2bd2777f600a1783f6
Reviewed-Content-Hash: design/registry/entities.yaml 446813fdf46311ed0c3604f9169e2b520608ca70
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md 58e839c3b35aa4d792abbeb922b200cd6f7bc355
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 1112f46edaf959e2d56a2ae6900661ac15768a91
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md e789eab71473ac861e90dafdb4b18269913720de
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 72af42408b98fc71ed13a37cebd77b99eee78ba6
Reviewed-Content-Hash: design/gdd/prognose.md c93e91450c69308f648ba75a2fc98705d5c65c62
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 43cb9a21c20072bcd525d912137879c972f68a79
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md a53200d8505e41276275c8b06657ad2023fcef86
Reviewed-Content-Hash: design/gdd/systems-index.md 3404bf6215e247af19083e827ed516815cb11721
Reviewed-Content-Hash: design/gdd/weltdaten.md d79f3c32c4d987d84101309da60f385d3c3e2176
