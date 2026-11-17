## Review — 2026-11-16 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 2 | Recommended: 8
Summary: Erstes Review in eigener Session. Pflichtabschnitte vollständig (6/6, Player Fantasy und Tuning Knobs bei `standard` nur advisory); alle Beispiel- und AC-Rechnungen nachgerechnet und korrekt, die Registry zeigt in 52 Zeilen keinen Konflikt. Zwei Blocker: Die Freigabe an die KI-Reederei, auf Ankündigungen zu reagieren, bricht AC-26(c), und AC-21 scheitert an einer korrekten Umsetzung.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Dependencies, Open Questions 7: KI-Reederei „darf auf Ankündigungen reagieren“; Fork-Ankündigungen stammen aus dem Prognose-Seed, eine reagierende KI ließe den Fork abweichen und AC-26(c) scheitern. KI-Reederei koppelt nur indirekt über `offen(z)`; Frage 7 mit „KI liest keine Ankündigungen“ schließen.
- [BLOCKING] Acceptance Criteria AC-21: Zwischen S und S + 349 200 liegen auch `ereignis_planen` k 7 (spätestens S + 233 150) und Beginn/Ende der Ereignisse an Häfen 1 bis 3; das AC erlaubt dazwischen nur Beginne. Als Teilfolge prüfen.
- [RECOMMENDED] Regel 7: Dass ein verschobener Beginn den Beginn im Zustand überschreibt (AC-30), steht nur im Edge Case.
- [RECOMMENDED] Edge Cases (Höchstzahl je Sekunde): Ein verschobenes `ereignis_planen` verschiebt die ganze folgende Kette um 1 s, nicht nur einen Beginn.
- [RECOMMENDED] Regel 7, Edge Cases (Ablehnung): Ende eines abgelehnten Ereignisses undefiniert (Lesesicht, Entfernen, Logbuch ohne „Beendet“); „nur bei falschen Regeldaten“ widerspricht dem Edge Case „Hafen unbekannt“.
- [RECOMMENDED] Edge Cases (Anlass fehlt), Regel 13: Woher die Richtung ohne Anlass kommt, ist nicht festgelegt.
- [RECOMMENDED] Dependencies, Cross-References, Acceptance Criteria: Gegenstücke veraltet (Fracht Z. 260/361 und Weltdaten Z. 281 nennen Ereignisse; KI-Reederei ist Designed; AC-25 „vorläufig“); Index Z. 126 ohne Weltdaten, Spielstand Z. 291 allgemein.
- [RECOMMENDED] Regel 6: Kopplung `vorlauf_s > horizont_s` steht nicht in der Prognose bei `horizont_s`.
- [RECOMMENDED] Formulas (Prüfung 3): Bereiche `f_schritt` 1 bis 500 und `d_schritt` 3600 bis 86 400 werden beim Laden nicht geprüft.
- [RECOMMENDED] UI Requirements, Visual/Audio: Kein AC für Prozent im Hafen-Panel, Logbuch-Texte, Vorleser, keine Ankündigung im Zeitraffer, kein Ton; Anzeigeformat der Dauer in 6-h-Stufen fehlt; „wirkt bis zu 18 h nach“ gilt nur für kleine Häfen.
Reviewed-Content-Hash: design/gdd/ereignisse.md 8e0571e9631399e754de661fd6fa5967dd2380ec
Reviewed-Content-Hash: design/registry/entities.yaml 67be356603f7b58682eb429315d0e8d7ed4c038e
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/simulationskern.md da612b610fa5233e35063f14f32526fa9b3ee8aa
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 6adea206f7362acc4dfc8777c6a65b21cb28ff9b
Reviewed-Content-Hash: design/gdd/prognose.md dffc86dff3697b7a6320bcb749f8c933e54e138e
Reviewed-Content-Hash: design/gdd/nachweis.md 18e6372ad3c745fe47c45fab31487b33fc94dd79
Reviewed-Content-Hash: design/gdd/weltdaten.md 853e755dc9dbe84371b7bcf24f2a6d1cbb67718a
Reviewed-Content-Hash: design/gdd/spielstand.md ab7a8076122451c49611653ac2b4434120b41fa6
Reviewed-Content-Hash: design/gdd/ki-reederei.md 0a3ca714553287f77844844c8e883e4c78ea7ebe
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/art/art-bible.md e734cf3ce413dccc634b43ca0dfd2c76df0bce19
Reviewed-Content-Hash: design/gdd/systems-index.md 867f1f929f40d9f7ac3cbe548d97910be0bd465d

## Review — 2026-11-17 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 2
Summary: Re-Review nach den Blocker-Fixes aus 60046a1. Beide Blocker sind behoben: Die KI-Reederei liest die Lesesicht nicht (Regel 13, Open Question 7 geschlossen), und AC-21 prüft eine Teilfolge. 7 von 8 früheren Empfehlungen sind erledigt, die geänderten ACs nachgerechnet, die Registry zeigt in 44 Zeilen keinen Konflikt.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Dependencies (Gegenstück KI-Reederei): ki-reederei.md Z. 17 lässt die KI alle Lesesichten der Oberfläche lesen und nimmt die Ereignis-Lesesicht nicht aus; Z. 361 nennt Ereignisse noch „in Arbeit“.
- [RECOMMENDED] Registry: `vorlauf_s` ohne `prognose.md` unter `referenced_by`, obwohl prognose.md Z. 386 den Wert nennt.
- [NICE-TO-HAVE] Acceptance Criteria AC-35: Anzeige-Variante mit 237 600 s liegt über d_max von hafenstreik (216 000); als reine Anzeige kennzeichnen.
Reviewed-Content-Hash: design/gdd/ereignisse.md 9af52346cb67e475ed607223cae474a7a7b4cadd
Reviewed-Content-Hash: design/registry/entities.yaml 71dea262747f22171c8444e8c3b5300f85c36241
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md d1592a1b316f67804d10fc65fbec4176019b5024
Reviewed-Content-Hash: design/gdd/prognose.md d22975ad03f5b2b59ebbc6cd3a670b0fa6035331
Reviewed-Content-Hash: design/gdd/weltdaten.md a6486f1d682b6f26947fdce599bd2f645c66c54e
Reviewed-Content-Hash: design/gdd/spielstand.md 9379823b77771da5d795d4a41a75dea35721ae0d
Reviewed-Content-Hash: design/gdd/ki-reederei.md 8f608344e2a735d6a954a27e6f9a33c3654fa238
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md 6a5a1f633ff90437425c7953416f924929c3a820
Reviewed-Content-Hash: design/gdd/systems-index.md e01206c1ceda1a1448a785d37c1e75c2780ec7d8
