## Review — 2026-11-08 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean)
Blocking items: 7 | Recommended: 4
Summary: Alle Abschnitte der Konzept-Vorlage sind vorhanden. Der Kernkonflikt: Der Prototyp-Spaß kam von sichtbar fahrenden Schiffen, reale Stunden machen Bewegung kaum sichtbar. Außerdem fehlten Definitionen für Runde, Rückfallregeln und Prognose, und Reste des Regler-Modells standen noch im Text.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Loop: Lebendiges Netz widerspricht realen Stunden; Tempo ungeklärt.
- [BLOCKING] Core Mechanics: „Runde“ bei realen Stunden nicht definiert.
- [BLOCKING] Pillar 4 / MVP: Rückfallregeln ohne Regler nicht festlegbar.
- [BLOCKING] Pillar 5 / MVP: Netzstile ohne freie Gestaltung nicht erklärt.
- [BLOCKING] Pillar 3 / MVP: Prognose nicht definiert, Abbruchkriterium 2 passt nicht.
- [BLOCKING] Pillars / Dynamics / MVP: Reste des Regler-Modells (Zeilen 140, 64, 100, 121, 325).
- [BLOCKING] Next Steps: Headless-Spike fälschlich als erledigt abgehakt.
- [RECOMMENDED] MVP Definition: Zeitschätzung stammt von vor den neuen MVP-Punkten.
- [RECOMMENDED] Pillars / Visual Identity Anchor: Änderungen ohne erneute Director-Prüfung.
- [RECOMMENDED] Visual Identity Anchor: Linienfarben gegen „einzige satte Fläche“.
- [RECOMMENDED] Technical Risks: Zeilen 290 und 292 sind teilweise überholt.
Reviewed-Content-Hash: design/gdd/game-concept.md 85fb2002d376be565faeea601aea845b4c0330c8
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43

## Review — 2026-11-08 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean)
Blocking items: 0 | Recommended: 7
Summary: Alle 7 Blocker des ersten Reviews sind behoben. Das Konzept ist in sich schlüssig und reif für die Zerlegung in Systeme. Die wichtigste offene Lücke ist das Verhältnis der festen Abrechnungszeitpunkte zu Säule 4 (kein ablaufendes Zeitfenster); sie muss spätestens im ersten System-GDD geklärt sein.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Pillar 4 / Core Mechanics / MVP: Abrechnungszeitpunkte gegen „kein ablaufendes Zeitfenster“; Verbleib von Gewinn und Entscheidungen bei verpasstem Zeitpunkt ungeklärt.
- [RECOMMENDED] Core Mechanics / Core Loop / Pillar 1: „Maßnahme“ nicht definiert; Säulentest ohne Beispiele nicht prüfbar.
- [RECOMMENDED] MVP Definition: Logbuch gegen Chronik nicht abgegrenzt; Hausfarbe und Heimathafen fehlen in der MVP-Liste.
- [RECOMMENDED] MVP Definition / Technical Risks: Prüfpunkt A (40 Stunden) gegen TD-Schätzung 5 bis 7 Wochen für die Spikes; Zeitschätzung nicht neu gerechnet.
- [RECOMMENDED] Technical Considerations / Technical Risks: Zeilen 256, 291, 293 überholt (Technikwahl erledigt, Geräte-Prototyp erledigt, Unity-Bezug).
- [RECOMMENDED] Visual Identity Anchor: „Drei Druckfarben“ gegen Messing und Zinnober; Unterscheidbarkeit der Linien bei einer Hausfarbe (für /art-bible).
- [RECOMMENDED] Header / Pillars: Säulen nach CD-PILLARS (CONCERNS) geändert, nicht erneut geprüft.
Reviewed-Content-Hash: design/gdd/game-concept.md 520d16baba993a4f36686ef6c13e49665ce42ed3
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43

## Review — 2026-11-08 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean)
Blocking items: 0 | Recommended: 9 (plus 5 vor dem Stempel behoben)
Summary: Das Konzept trägt die GDD-Phase. Geprüft wurde die Fassung mit Rumpffarbe Knochenweiß, MVP-Punkten 12 und 13 und dem Deckel von 300 Stunden Bau. Der Reviewer hat diese Änderungen in derselben Sitzung selbst geschrieben, das Review ist also nicht unabhängig.
Prior verdict resolved: Yes
Findings:
- [FIXED] Scope Tiers: Zeiten als gesamt ab Start widersprachen dem Deckel in Bau-Stunden.
- [FIXED] MVP Definition: Prüfpunkte nannten Wochen und Monate, die mit Design zusätzlich nicht mehr gelten.
- [FIXED] MVP Definition: „der Deckel bleibt“ war missverständlich.
- [FIXED] Header: PR-SCOPE galt für den früheren Deckel.
- [FIXED] Next Steps: Art Bible, Map Systems und Overrides nicht als erledigt markiert.
- [RECOMMENDED] MVP Definition / Pillar 4: Ereignisse dürfen kein Zeitfenster werden, das nur Anwesende nutzen können.
- [RECOMMENDED] Technical Considerations: Zustandskopie fehlt in den Bedingungen, steht nur im Index.
- [RECOMMENDED] Visual Identity Anchor: Regel und Prinzip 3 in älterer Fassung als die Art Bible.
- [RECOMMENDED] Pillar 4 / Core Mechanics: verpasster Abrechnungszeitpunkt ungeklärt.
- [RECOMMENDED] Core Mechanics / Pillar 1: „Maßnahme“ nicht definiert.
- [RECOMMENDED] MVP Definition: Logbuch gegen Chronik nicht abgegrenzt; Hausfarbe und Heimathafen fehlen.
- [RECOMMENDED] MVP Definition / Technical Risks: Prüfpunkt A gegen Spike-Schätzung, Zeitschätzung nicht neu gerechnet.
- [RECOMMENDED] Technical Considerations / Technical Risks: Zeilen zur Technikwahl, zum Geräte-Prototyp und zu Unity überholt.
- [RECOMMENDED] Header / Pillars: Säulen nach CD-PILLARS nicht erneut geprüft.
Reviewed-Content-Hash: design/gdd/game-concept.md 07d00762b5d7572c6b9dafb96e514fb6907c4601
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/systems-index.md aa2d88d55365706f9d9f4b4a82c717db3bc2f42b
Reviewed-Content-Hash: design/art/art-bible.md 2d6a334ec85d7e5cd194728b045b94b813e236a5

Nachtrag 2026-11-08 ohne neues Verdikt: Nach diesem Review wurden auf Entscheidung des Nutzers beim zweiten Gate Systems Design `game-concept.md` und `systems-index.md` geändert (Stopp am 31. Oktober 2027, höchstens 90 Design-Stunden, Spikes zählen als Bau, Prüfentscheidung bei Prüfpunkt A, Korrekturen an Textresten im Index). Die Stempel oben lauten auf den Stand davor; dieser Stand ist nicht erneut reviewt.
