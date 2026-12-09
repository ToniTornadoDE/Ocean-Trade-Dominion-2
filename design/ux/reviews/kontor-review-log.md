## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 14/15 (States: Darstellung fehlt) · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 3 | Advisory: 8
Findings:
- [BLOCKING] Darstellung-Sheet ohne Zustände, Wireframe und Mockup; Überblick zählt sechs statt sieben Oberflächen; Fall „Eintrag fehlt → System“ (17 Regel 24) und Schreibfehler des Geräte-Speichers fehlen. → Wortlaut; Schreibfehler entschieden UR4.
- [BLOCKING] Schalter „Bewegung: System / An / Aus“ — „An“ bedeutet reduzierte Bewegung und wird umgekehrt gelesen. → Design-Frage, entschieden UR2.
- [BLOCKING] KO-OQ-2 (Frist „vor /ux-review“): Beträge ab sieben Stellen im Chip auf 320 × 568 offen; Kredite bis 1 800 000 sind erreichbar. → Design-Frage, entschieden UR3.
- [ADVISORY] Veraltete Aussagen zu 17 (360 statt 385,3; AC-8; 7 statt 9 Einträge; R, KZ1–4, KO12 als offen geführt). GDD-Rest: 17 Regel 1 „Beispiel Kontor: 8 Einträge“.
- [ADVISORY] Übergang Ebene 2 200 ms gegen 17 150 ms Überblendung.
- [ADVISORY] KZ4 Systemgeste uneinheitlich; Quellen 17 Regel 18 und Wirtschaft widersprechen sich.
- [ADVISORY] Ein- und Ausgänge ohne Tilgen aus dem Bogen.
- [ADVISORY] Events ohne die Signale aus 17 Visual/Audio.
- [ADVISORY] Mockups veraltet (8/7 Einträge, „4 weitere“, Kredit bleibt); Bildverweise ohne Block.
- [ADVISORY] Keine Pattern-IDs; KO-OQ-6 überholt.
- [ADVISORY] AC: kein Leistungskriterium, KO-12 ohne Fixture, Reihenfolge, ID-Kollision KO-n/KOn, KO-3/5 brauchen Wirtschaft AC-48.
Entscheidungen des Nutzers (2026-12-09): UR2 — Feld heißt „Bewegung reduzieren“, Segmente System / An / Aus (GDD-Nachzug 17 Regel 8). UR3 — Ab sieben Stellen steht der Betrag im Chip auf 320 × 568 zweizeilig und bleibt ganz. UR4 — Schreibfehler des Geräte-Speichers: Wahl gilt bis zum Neuladen, Lesezeile „Gilt nur bis zum Neuladen.“

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: NEEDS REVISION → Blocker danach behoben
Grundlage: Überarbeitung nach Lauf 1 (UR2, UR3, UR4, Pattern-IDs, Leistungs-AC, Fixtures); frischer Subagent, nur lesend. Nach Lauf 2 kein weiterer Lauf (höchstens ein Re-Review); der Koordinator hat den Blocker nach Entscheidung des Nutzers behoben.
Prior verdict resolved: Teilweise — Blocker aus Lauf 1 behoben; neuer Blocker aus UR3.
Blocking items: 1 (behoben) | Advisory: 7
- [BLOCKING, behoben] KO-OQ-10: Ohne Prozentzeile im zweizeiligen Chip (UR3) ist die Stufe nur über die Lage des Chips lesbar. **Entscheidung des Nutzers UR13 (2026-12-09):** Der Kopf zeigt dann als letzte Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (Layout Zones, States, KO-13). Gebietsschemata und REF/SE bleiben offen, Frist vor dem ersten UI-Spike.
- [ADVISORY, behoben] KO-OQ-8 Frist „vor `/ux-review`“ → „vor dem ersten UI-Spike“.
- [ADVISORY, behoben] Checkliste nannte Feldhöhen 56/76 statt 60/80.
- [ADVISORY, offen] Reserve 130 %: zweizeiliger Betrag passt mit Schrift × 1,3 nicht sicher in den Chip; KO-14 braucht eine Ausnahme oder Nachweis.
- [ADVISORY, offen] Darstellung-Feld: 18 + 44 = 62 dp gegen 60/80; K10 gilt dort nicht, Herleitung fehlt.
- [ADVISORY, offen] KO-12 ohne Fixture-Angabe.
- [ADVISORY, offen] ID-Kollision KO13 (Entscheidung) und KO-13 (AC).
- [ADVISORY, offen] Mockup-Errata Block 2 bis 4.
Folgearbeit (kein Blocker): offene Advisories oben; GDD-Nachzüge KO-OQ-7 (17 Regel 8, 24, AC-46: „Bewegung reduzieren“, Lesezeile „Gilt nur bis zum Neuladen.“) und KO-OQ-11 (17 Regel 1: 9 Einträge); Mockup Darstellung (KO-OQ-8).
