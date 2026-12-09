## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 15/15 · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 6 | Advisory: 8
Findings:
- [BLOCKING] States „Leer“: natürlicher Stopp nur bei „keine gemeldeten“; GDD 9 Regel 11 auch bei „alle bearbeitet oder ohne gültige Maßnahme“. → Wortlaut.
- [BLOCKING] Events Fired: „Wahl → Kandidaten an die Prognose“ widerspricht 17 Regeln 14/15 (Kandidaten und Lauf beim Öffnen, Neustart nach „‹ Zurück“); Signale aus 17 Visual/Audio und Meldung der Oberkante (Regel 20) fehlen. → Wortlaut.
- [BLOCKING] Abweichungen von den GDDs: Hinweis „Ohne eigenen Nachweis“ Knochenweiß statt Knochen-Zwei (9); „wird gerechnet“ ohne punktierte Linie (17); Raute fehlt im Sheet-Kopf (17); Nachrücken 200 ms statt 150 ms Überblendung (17). → Wortlaut (GDD gilt).
- [BLOCKING] `liste_min`: „Hafen ansehen“ als `zeile_h` hoch, gerechnet wird mit 60. 17 definiert `liste_min` = `zeile_h`, rechnet aber überall mit 60. → Spec-Wortlaut; GDD-Nachzug der Definition.
- [BLOCKING] Grundsatz-Maßnahme: GDD 9 verlangt den Satz zur Folge, das zweizeilige Feld hat keinen Platz; Feldnamen uneinheitlich. → Design-Frage, entschieden UR9.
- [BLOCKING] BP-OQ-5 und BP-OQ-8 mit Frist „vor /ux-review“ offen. → Design-Frage, entschieden UR7, UR8.
- [ADVISORY] Veraltete Nachzug-Texte (Bereich 150–320, Rotterdam 448/554, BP-OQ-2 erledigt).
- [ADVISORY] Maße: Listeneinträge 60 gegen 17 (48 ohne Felder); `sheet_oben` 328 statt 329,3; Wireframe `daumen_oben`.
- [ADVISORY] Mockups Block 2/3 mit alten Werten, Block 4 Feldhöhe 60 statt 80.
- [ADVISORY] Kern nicht Live: 17 „Wahl und Prognose-Zeile bleiben“ gegen Prognose „wird gerechnet“ (GDD-Nachzug).
- [ADVISORY] Keine Zeichenlimits.
- [ADVISORY] AC-Lücken: BP-14 ohne Belege für Abgelehnt usw.; kein AC zur 130-%-Reserve.
- [ADVISORY] Keine Pattern-IDs; BP-OQ-9 veraltet; Kerbe Knochen-Zwei gegen B4 Knochenweiß.
- [ADVISORY] „Bearbeitet“-Auslöser ohne `kai_kaufen`/`linie_kaufen` (9 Regel 11).
Entscheidungen des Nutzers (2026-12-09): UR7 — Druckzustand Listeneintrag Knochen-Zwei 25 % gilt, Nachrücken 150 ms Überblendung (17). UR8 — N18-Warnung oben, „Ohne eigenen Nachweis“ darunter direkt über `daumen_oben`. UR9 — Satz zur Folge der Grundsatz-Maßnahme als unterste Lesezeile im Kopf bei Wahl (wie F), über der N18-Warnung; Feldname „Kurz laden“.

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: APPROVED
Grundlage: Überarbeitung nach Lauf 1 (Natürlicher Stopp, Events nach 17 Regeln 14/15/20, Angleichung an 9 und 17, `liste_min` 60, UR7–UR9, Pattern-IDs, Zeichenlimits, AC BP-15/BP-16); frischer Subagent, nur lesend.
Prior verdict resolved: Ja — alle 6 Blocker behoben; Rechnung `sheet_oben` 328 (gekappt durch `sheet_min`) gegen 17 bestätigt; Reihenfolge der Kopf-Lesezeilen überall gleich.
Blocking items: 0 | Advisory: 5 (4 vom Koordinator danach behoben)
- [ADVISORY, behoben] Listeneintrag Brennpunkt mit `zeile_h` statt 60 dp.
- [ADVISORY, behoben] 320 × 568: Titelzeile endet bei 384, Liste beginnt bei `daumen_oben` 385,3 (17 Regel 1).
- [ADVISORY, behoben] Wireframe: `daumen_oben` 555,7 liegt in der Titelzeile (als schematisch markiert).
- [ADVISORY, behoben] GDD-Nachzüge aus UR8/UR9 (GDD 9 Visual/Audio und UI Requirements; 17 Regel 10, `kopf_h`) in BP-OQ-11 (d) aufgenommen.
- [ADVISORY, offen] BP-14: eigene Screenshots für „Abgelehnt“ und „Hinweise“ fehlen.
Folgearbeit (kein Blocker): BP-OQ-10 Farbe der Kerbe; BP-OQ-11 a–d GDD-Nachzüge in 17 und 9; Mockups Block 2–4 mit alten Werten.

Status 2026-12-09: Der Nutzer hat das Dokument nach Lauf 2 auf „Approved“ gesetzt.
