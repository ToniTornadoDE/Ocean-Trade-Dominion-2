## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 14/15 (Localization ohne Zeichenlimits) · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 4 | Advisory: 12
Findings:
- [BLOCKING] „Text einfügen“ als einziges Sheet mit Tastatur (auch AC SP-6); 17 Regel 13 nennt zwei (auch das Gründungsblatt). → Wortlaut.
- [BLOCKING] Fehlerzustände: gescheitertes Ersetzen (S Edge Cases), Menü ohne IndexedDB, Schreibfehler bei Neue Welt (Mockup zeigt die alte Karte). → teils Wortlaut, Menü ohne Speicher entschieden UR11.
- [BLOCKING] „Sicherungsdatum“ ohne Quelle im Platzkopf, „älter“ undefiniert, Mockups widersprechen sich. → Design-Frage, entschieden UR10.
- [BLOCKING] Localization ohne Zeichenlimits und ohne Hinweis auf 40 % Textzuwachs. → Wortlaut.
- [ADVISORY] Kein Leistungskriterium.
- [ADVISORY] Veraltete OQs und Nachzug-Vermerke (SP-OQ-1, -4, -7).
- [ADVISORY] Keine Pattern-IDs.
- [ADVISORY] Satz zur Unumkehrbarkeit behauptet, im Wireframe nicht belegt.
- [ADVISORY] Maße widersprüchlich (Textfeld 96 gegen 90–96, Mono 13 gegen 12–13).
- [ADVISORY] Mockups: Menü-Reihenfolge, fehlende Icons, Neue-Welt-Streifen nur Entwurf, Scrollen im Vergleich.
- [ADVISORY] Band „Exportiert, weiter in der App“ fehlt.
- [ADVISORY] Quelle der Stand-Zeile.
- [ADVISORY] Events ohne Signal oder Null-Begründung.
- [ADVISORY] Ladezustand beim Prüfen und Abbruch der Dateiauswahl fehlen.
- [ADVISORY] Ersetzen beansprucht eine neue Generation (nicht genannt).
- [ADVISORY] Rohexport-Dateiname nicht in S; SP-3 ohne Fixture-Datum; 130-%-Reserve und Kontrast der Umriss-Knöpfe nicht genannt.
Entscheidungen des Nutzers (2026-12-09): UR10 — Der Platzkopf bekommt „Sicherungszeit“ (Unix-Sekunden, Geräteuhr); „älter“ ist der Stand mit der früheren Sicherungszeit (GDD-Nachzug S Regel 4, 16 und Format). UR11 — Ohne Speicher bleibt Export möglich; Import und Neue Welt sind gesperrt mit dem Grund „In diesem Fenster wird nichts gesichert.“

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: APPROVED
Grundlage: Überarbeitung nach Lauf 1 (UR10, UR11, Tastatur, Fehlerzustände, Localization, neue AC SP-13 bis SP-17); frischer Subagent, nur lesend.
Prior verdict resolved: Ja — alle 4 Blocker behoben; Advisories behoben bis auf Pattern E7 (90–96 dp, bekannte Folgearbeit) und Kontrast der Umriss-Knöpfe (indirekt über `brennpunkt.md`).
Blocking items: 0 | Advisory: 6 (vom Koordinator danach eingearbeitet)
- [ADVISORY, ändert GDD] UR11 Export ohne Speicher hat in S keine Grundlage (Regel 15 exportiert gespeicherte Bytes; ohne IndexedDB gibt es keine; der Kern lehnt jedes Kommando ab). SP-13 als vorläufig markiert, Problem in SP-OQ-9 ausgeführt. **Dem Nutzer zur Kenntnis gebracht.**
- [ADVISORY] Link „Spielstand importieren“ auf dem Gründungsblatt ohne Speicher: gesperrt, in SP-OQ-9.
- [ADVISORY, ändert GDD] „Das Spiel lädt trotzdem neu“ ohne Quelle in S: als Vorschlag gekennzeichnet, in SP-OQ-11.
- [ADVISORY] SP-15: 33 ms als eigener Zielwert gekennzeichnet, reduzierte Bewegung „sofort“.
- [ADVISORY] „Sicherungsdatum“ → „Sicherungszeit“ im Vergleich.
- [ADVISORY] Grammatik in SP-6 und SP-8.
Folgearbeit (kein Blocker): GDD-Nachzüge in S (SP-OQ-8 Sicherungszeit, SP-OQ-9 Export ohne Speicher, SP-OQ-11, SP-OQ-12 Rohexport-Name); Einstieg „Dialog“; Pattern E7.

Nachtrag 2026-12-09 (nach Lauf 2, kein neuer Lauf): Der Nutzer hat UR11 ersetzt. **UR15:** Ohne Speicher sind Export, Import und Neue Welt gesperrt, jeweils mit dem Grund „In diesem Fenster wird nichts gesichert.“; der Kopf nennt den Grund. Damit braucht S Regel 15 keine Exportquelle ohne Speicher. Spec nachgezogen (Zustand Ohne Speicher, SP-13 nicht mehr vorläufig, SP-OQ-2, SP-OQ-9, Entscheidungsliste). Folgearbeit SP-OQ-9 bleibt: S Edge Case und UI Requirements um die Sperre ergänzen.

Status 2026-12-09: Der Nutzer hat das Dokument nach Lauf 2 auf „Approved“ gesetzt.
