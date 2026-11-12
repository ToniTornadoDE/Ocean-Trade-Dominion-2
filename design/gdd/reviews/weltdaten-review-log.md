## Review — 2026-11-08 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 4 | Recommended: 16
Summary: Erstes Review, unabhängig von der Entwurfs-Session. Alle nachgerechneten Zahlen stimmen (AC-01, 11 Bänder, AC-02, AC-04, 660/6900, Schwelle 13 Promille), die Registry zeigt in 44 geprüften Zeilen keinen Konflikt, und die Verweise auf Klasse A, Regeldaten-Version und `rund_div` passen zum Simulationskern. Offen sind eine falsch zugeordnete Prüfung entfernter Kennungen, Acceptance Criteria, die der Fingerabdruck verdeckt oder deren Fixtures fehlen, und eine Lücke in der Landprüfung; 13 von 28 Kriterien sind wie geschrieben einzeln testbar. Der Simulationskern steht selbst auf NEEDS REVISION; das ist Kontext, kein Befund gegen dieses GDD.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Edge Cases (Spielstände), Regel 4, AC-25: Niemand ist für das Erkennen entfernter Kennungen zuständig. Der Fall verweist auf den Simulationskern, der keine Häfen kennt (Kern Dependencies), und Regel 13 prüft nur die Regeldaten. Für Log- und Journal-Einträge widerspricht der Fall außerdem dem Kern, der ungültige Kommandos verwirft (Kern Edge Case „andere Regeldaten“). Die Prüfung gehört an die Fachsystem-Schlüssel, Log und Journal folgen der Kern-Regel.
- [BLOCKING] Regel 13, AC-14 bis AC-18: Jeder geänderte Wert verletzt auch den Fingerabdruck (AC-21), sodass ein Lader, der nur den Abdruck prüft, alle fünf Kriterien besteht. Die Fixtures brauchen einen gültigen Abdruck des verletzten Inhalts, und jedes Kriterium muss die erwartete Art des Verstoßes nennen.
- [BLOCKING] Acceptance Criteria (Fixtures), AC-23 bis AC-26: `SZ`, `R1` und `R2` sollen vom Simulationskern stammen, dort ist `R2` aber eine geänderte Phase ohne Weltdaten. Es fehlen `R2` mit geänderter Distanz und mit ergänztem Hafen sowie Testsysteme, die Distanzen lesen oder Kennungen halten; AC-24 soll auf den Leser gekürzt werden, weil der Rest Kern AC-47 doppelt.
- [BLOCKING] Edge Cases (Bogen kreuzt Land), AC-06: Die Prüfung gegen Küstenlinien übersieht einen Bogen zwischen zwei Küstenhäfen derselben Landmasse, der den Freiraum schon im Land verlässt und die Küste nie schneidet. Nötig sind geschlossene Polygone, eine Prüfung auf Lage im Land, eine Regel für Teilstücke am Freiraum-Rand und ein Testfall.
- [RECOMMENDED] AC-01: K auf der Strecke ist mit A und B nicht ganzzahlig möglich; K = A nennen, Ergebnis 6044.
- [RECOMMENDED] AC-03: Die Werte 185 und 220 scheitern auf `M` zuerst am Band; eigene Geometrie nennen und den Prüfzähler als Ausgabe festlegen.
- [RECOMMENDED] AC-05: „keine Werkzeug-Option verhindert das“ ist nicht prüfbar, und `M` hat keine Sehne von 200 dp; eigene Geometrie, Aufruf mit jeder dokumentierten Option.
- [RECOMMENDED] AC-06: Nach dem Blocker zur Landprüfung den Fall „ganz im Land“ ergänzen.
- [RECOMMENDED] AC-10: Ohne Schlüsselformat lässt sich „Hamburg“ nicht von einem Schlüssel unterscheiden; Muster festlegen.
- [RECOMMENDED] AC-19: „Schreibversuch“ ist undefiniert; als „Rückgabe ändern, neu lesen, Wert unverändert“ fassen.
- [RECOMMENDED] AC-27: „als Gerade gemeldet“ und „fehlerhaft“ sind undefiniert; Rückgabewert und Fehlerliste festlegen.
- [RECOMMENDED] Regel 11: Zwei Bögen stoßen ohne Tangentenregel mit Knick aneinander, gegen Art Bible „weiche Bögen“ und „kein Knick“ bei fremden Linien; Build-Prüfung auf stetige Tangente ergänzen.
- [RECOMMENDED] Regel 14, AC-20: Umfang des Abdrucks klären (Weltdaten oder ganzes Bündel); Version und Abdruck fehlen in der Feldtabelle.
- [RECOMMENDED] Regel 6: Festlegen, ob 65.0 gültig ist; AC-14 prüft nur 65.5.
- [RECOMMENDED] Regel 7, Edge Cases: „nie ein roher Schlüssel“ sichert nur der Build, Texte sind nicht im Abdruck.
- [RECOMMENDED] Regel 13: „Der Kern vergleicht nur die Version“ gilt nur für Weltdaten, der Kern prüft Phasen; Prüfung vor dem Kern-Laden festlegen.
- [RECOMMENDED] Formulas (Kartenlänge): Hafenlagen teilen den Bereich der Kontrollpunkte, obwohl der Referenzraum 390 × 844 ist; eigener Bereich und Build-Prüfung für Häfen und Verbindungspunkte, `namen_seite` definieren.
- [RECOMMENDED] Formulas (Kartenlänge): `rundung` definieren, die Sprache des Werkzeugs ist offen.
- [RECOMMENDED] Edge Cases (Laden), UI Requirements: „Bitte neu laden“ hilft bei einem defekten Build nicht, es gibt dann weder Ausweg noch Export.
- [RECOMMENDED] Dependencies: Der Simulationskern nennt das Weltdaten-Bündel nirgends; einen Satz im Kern ergänzen.
Reviewed-Content-Hash: design/gdd/weltdaten.md 66356d108a91ade50751177108b001dc5ef3ab1b
Reviewed-Content-Hash: design/registry/entities.yaml 3cd6885858ef9ffdf6eac1bd185d2547fc72cb80
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md 433c343d2e7722f91bdbc2f5db7b12b7049676b1
Reviewed-Content-Hash: design/gdd/game-concept.md 4f2b4f7ff5a3e0837ac48b88af2833ef91ab4fcb
Reviewed-Content-Hash: design/gdd/systems-index.md d7ebc5a30e9d7c1778fce06d5aab240a27776c92
Reviewed-Content-Hash: design/art/art-bible.md c18c7e19cf73f87c8c000613f0a22144817c4467

## Review — 2026-11-09 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 6
Summary: Re-Review in eigener Session. Alle 4 Blocker und alle 16 Empfehlungen des ersten Reviews sind im Text behoben; die Pflichtabschnitte sind vollständig (6/6, Player Fantasy bei `standard` nur advisory). Per Skript nachgerechnet und korrekt: AC-01, Fixtures U, D und M, alle 11 Bänder, die 5 Landfälle aus AC-06 und die Winkel aus AC-30; die Registry zeigt in 44 geprüften Zeilen keinen Konflikt. Die Verweise auf den Simulationskern wurden gegen dessen aktuellen Text geprüft und passen; seine eigene Blocker-Behebung war nicht Gegenstand dieses Reviews, er steht weiter auf Needs Revision.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] AC-05: Die Werte 141 bis 169 verletzen Toleranzband und Dreiecksregel zugleich, die Prüfreihenfolge des Werkzeugs ist nirgends festgelegt, das Kriterium nennt aber fest das Toleranzband.
- [RECOMMENDED] Acceptance Criteria (Fixture K), AC-06: `K` nennt weder Distanzen noch die übrigen Paare, ein vollständiger Build kann also nicht „weiterlaufen“; festlegen, dass die Landprüfung je Paar einzeln aufgerufen wird, oder `K` vervollständigen.
- [RECOMMENDED] Acceptance Criteria (`SZ_M`), AC-29: Kein Testsystem führt ein Kommando mit Hafen-Kennung aus; `kennung_test` um ein solches Kommando ergänzen.
- [RECOMMENDED] Regel 14: Der Fingerabdruck muss über normalisierte Ganzzahlen laufen, sonst scheitert eine gültige 65.0 aus Regel 6 schon an der Art `abdruck`; als Vorgabe für die ADR festhalten.
- [RECOMMENDED] Formulas (Kartenlänge), Edge Cases: Für einen Kontrollpunkt außerhalb seines Bereichs fehlt der Build-Abbruch, die Linie würde erst zur Laufzeit als Darstellungsfehler still gerade.
- [RECOMMENDED] Edge Cases: Ohne Kriterium sind Umriss offen oder selbstschneidend, Kontrollpunkt auf dem Verbindungspunkt und fehlender Text zur Laufzeit.
Reviewed-Content-Hash: design/gdd/weltdaten.md ef83279d9054b256128c057e7619107f831e9fb0
Reviewed-Content-Hash: design/registry/entities.yaml 3cd6885858ef9ffdf6eac1bd185d2547fc72cb80
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md c6d9284fac939171629daecdf86ff8d3e2e3a1d9
Reviewed-Content-Hash: design/gdd/game-concept.md 4f2b4f7ff5a3e0837ac48b88af2833ef91ab4fcb
Reviewed-Content-Hash: design/gdd/systems-index.md c582834989c6c6a8ee26a0ced4bb3419b33ee74c
Reviewed-Content-Hash: design/art/art-bible.md c18c7e19cf73f87c8c000613f0a22144817c4467
