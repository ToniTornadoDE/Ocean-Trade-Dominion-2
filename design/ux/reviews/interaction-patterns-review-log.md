## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3C (Template Interaction Pattern Library) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 3/7 (3C) · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 5 | Advisory: 9
Findings:
- [BLOCKING] B1 „Abbrechen … die Eingaben davor bleiben“ widerspricht 17 Regel 7 und Z3 (Streifen ersetzt Liste und Felder, verwirft die Wahl). → Wortlaut.
- [BLOCKING] Reiter als viertes Ansichts-Element über `daumen_oben` (Grundform und weitere Stellen) gegen R5 und 17 Regel 1. → Wortlaut.
- [BLOCKING] Keine Tabelle Animation Standards; Dauern aus 17 (Ebene 2 150 ms, Bogen 250 ms, Leiste 150 ms) und die Unterbrechungsregel fehlen. → Wortlaut.
- [BLOCKING] Je Muster keine Zustände, Accessibility und Implementation Notes (Vorlage); Prognose-Zeile ohne „wird gerechnet“ und „keine Prognose“, Druckzustand fehlt bei E1, E3, E4, E5, E9. → Wortlaut.
- [BLOCKING] Sheet ohne Knopfzeile fehlt; Infokarte als „ohne UX-Spec“ geführt, obwohl `panels.md` sie hat. → Wortlaut.
- [ADVISORY] Ausgeschlossene Standard-Muster ohne Begründung.
- [ADVISORY] Keine Tabelle Sound Standards.
- [ADVISORY] E7 „einziges Sheet mit Tastatur“.
- [ADVISORY] Erledigte Nachzüge als offen geführt (PB-OQ-1).
- [ADVISORY] Maße weichen ab (E7, E4, R3).
- [ADVISORY] B4 „Sheet bleibt offen“ ohne die Ausnahmen KZ1 und Z1.
- [ADVISORY] Katalog-Spalte „Benutzt in“ weicht von den Abschnitten ab.
- [ADVISORY] E3 „dreizeilig“ statt `zeile_h` 80 für alle Felder.
- [ADVISORY] Mockup Block 1 „Zu entscheiden: PB1“.

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: APPROVED
Grundlage: Überarbeitung nach Lauf 1 (B1 nach Z3, drei Ansichts-Elemente, Tabellen Animation und Sound Standards, Zustände/Accessibility/Umsetzung je Muster, R1 ohne Knopfzeile, ausgeschlossene Standard-Muster, UR2, UR7, UR12); frischer Subagent, nur lesend.
Prior verdict resolved: Ja — alle 5 Blocker behoben; Advisories behoben, Katalog „Benutzt in“ teilweise.
Blocking items: 0 | Advisory: 7 (vom Koordinator danach behoben, außer Folgearbeit)
- [ADVISORY, behoben] Satz „Muster nennen keine Dauern“ widersprach den Mustern: Tabelle ist maßgeblich, Muster wiederholen nur.
- [ADVISORY, behoben] Quelle „Zeitziele gelten unverändert“ als Folgerung der Bibliothek gekennzeichnet.
- [ADVISORY, behoben] Druckzustand „im nächsten Bild“ als eigene Festlegung gekennzeichnet.
- [ADVISORY, behoben] B1: „‹ Häfen“ ist ein Schritt im Sheet, kein R2.
- [ADVISORY, behoben] E4: Kredit 68 dp mit Quelle `kontor.md`.
- [ADVISORY, behoben] Specs nachgezogen: `investieren.md` IV-OQ-6, `panels.md` PN-OQ-9; Katalog E3 nennt Investieren.
- [ADVISORY, behoben] PB-OQ-5 Frist neu: vor `/gate-check` Pre-Production.
Nebenbefund für GDD 17 (Folgearbeit): `leiste_h` 72 dp in Regel 1, AC rechnet mit 56.

Status 2026-12-09: Der Nutzer hat das Dokument nach Lauf 2 auf „Approved“ gesetzt.
