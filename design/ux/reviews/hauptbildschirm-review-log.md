## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 15/15 · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 2 | Advisory: 10
Findings:
- [BLOCKING] Data Requirements: Kein Null-Verhalten je Datum. Fehlt N (Lesesicht von 9), fällt die Pille auf den Umriss „Brennpunkte“ zurück und sagt fälschlich „nichts zu tun“. GDD 17 Edge Cases regeln nur Sheets. → Design-Frage, entschieden UR1.
- [BLOCKING] Component Inventory, HB-OQ-8: Spalte Muster „neu: Hinweisband, Leiste, Pille“; HB-OQ-8 „Es gibt keine Pattern-Bibliothek“. Die Bibliothek existiert (R3, R4). → Wortlaut.
- [ADVISORY] W3-Folge als „noch nicht entschieden“ geführt, Karte OQ-10 ist entschieden; widerspricht HB-OQ-6.
- [ADVISORY] Navigation: Ziel-Specs „noch nicht geschrieben“.
- [ADVISORY] W1 beschreibt alten Stand von 17 Regel 21 (drei statt fünf Bänder).
- [ADVISORY] 130 %: Spec „bis 130 % ohne Bruch“, Accessibility-Dokument Z. 61 „Leiste hält 130 % nicht“.
- [ADVISORY] `pille_b`: GDD 17 sagt „passt knapp“, Spec misst 109 dp gegen 90,7 dp (GDD-Nachzug).
- [ADVISORY] Localization ohne Längengrenzen für `eo_leiste_*`, `eo_querformat`, Band.
- [ADVISORY] Update-Auslöser nur für N angegeben.
- [ADVISORY] Pillen-Tipp während der Nachweis-Folge nicht geregelt; HB-10 grenzt den Folgefall nicht ab.
- [ADVISORY] Mockups: Block 3 Druckzustand Band „Fläche Küstenlinie“; Block 4 listet erledigte OQs.
- [ADVISORY] Registry kennt `pille_b`, `daumen_oben`, `zeile_h`, `bedien_h`, `luecke`, `rand_ui` nicht (Registry-Nachzug).
Entscheidung des Nutzers (2026-12-09): UR1 — Fehlt die Lesesicht, hält die Pille den letzten gültigen Wert von N; erst nach Neuladen ohne gültigen Wert zeigt sie den Umriss „Brennpunkte“.

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: APPROVED
Grundlage: Überarbeitung nach Lauf 1 (Null-Regeln mit UR1, Muster-IDs R3/R4, Längengrenzen, HB-13, HB-OQ-11, GDD-Nachzüge als Liste); frischer Subagent, nur lesend.
Prior verdict resolved: Ja — beide Blocker behoben; Advisories behoben oder als Folgearbeit vermerkt (`pille_b`, Registry); Mockup Block 4 nicht geprüft.
Blocking items: 0 | Advisory: 4 (vom Koordinator danach behoben)
- [ADVISORY, behoben] Datenzeile 16 „ohne Meldung kein Lauf“ ohne Quelle: jetzt Laufbeginn mit „Öffnen“ (16 Regel 1) und Pflicht-Meldung (16 AC-20).
- [ADVISORY, behoben] Richtzahl Pille 12 statt 13 Zeichen widersprach „3 Brennpunkte“.
- [ADVISORY, behoben] Band ohne Lesesicht blendet auch Warnungen aus: als Folge vermerkt, Verweis auf Menü Spielstand.
- [ADVISORY, behoben] HB-OQ-1 Frist „vor /ux-review“ überschritten: neu „vor /gate-check Pre-Production“. W3 trägt „Nachzug erledigt“.
Folgearbeit (kein Blocker): GDD 17 Formel `pille_b` („passt knapp“); Registry ohne `pille_b`, `daumen_oben`, `zeile_h`, `bedien_h`, `luecke`, `rand_ui`; HB-OQ-11 (Pillen-Tipp in der Nachweis-Folge) vor `/create-epics`.

Status 2026-12-09: Der Nutzer hat das Dokument nach Lauf 2 auf „Approved“ gesetzt.
