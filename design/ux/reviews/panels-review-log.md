## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 15/15 · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 3 | Advisory: 9
Findings:
- [BLOCKING] Nachweis-Warnung N18 (17 Regel 10) fehlt ganz: kein Zustand, keine Datenzeile, kein AC (Linien-Panel, Streifen `linie_aufloesen`). → Wortlaut.
- [BLOCKING] Leere Angabe „–“ gegen Schiffe und Reisen „Wert 0: Zeile entfällt“ (AC-57). → Design-Frage, entschieden UR5.
- [BLOCKING] PN-OQ-4, PN-OQ-6 und die gestützte BP-OQ-8 mit Frist „vor /ux-review“ offen. → Design-Frage, entschieden UR6, UR7.
- [ADVISORY] „Bereits entschieden“ und PN-OQ-1 veraltet; Nachzüge in den GDDs erledigt.
- [ADVISORY] Keine Pattern-IDs; PN-OQ-8 überholt.
- [ADVISORY] Pattern B1 „Eingaben davor bleiben“ widerspricht Z3; 17 Regel 5 widerspricht Regel 7 (Nachzug Bibliothek/GDD).
- [ADVISORY] Mockups: Sammeleintrag „Schiffe dieser Linie“ gegen Einzeleinträge; „Kai kaufen“ gegen „Kai bauen“; `daumen_oben` 534.
- [ADVISORY] Linien-Panel ohne „wartende Schiffe“ (17 Regel 8).
- [ADVISORY] Schiffs-Panel ohne Zustand `ausscheidend`.
- [ADVISORY] Chips Schrift 12, keine Aussage zur 130-%-Reserve.
- [ADVISORY] Eingang „Ruf von Einstieg“ ohne Quelle in Einstieg.
- [ADVISORY] AC PN-6 ohne Bedarf-Wert und `flotte_max`.
Entscheidungen des Nutzers (2026-12-09): UR5 — Zeilen der Hafenaufteilung mit Wert 0 entfallen (GDD gilt), übrige Lesezeilen bleiben mit „–“. UR6 — Auf 320 × 568 bleibt der zweizeilige Titel stehen, Lesezeilen scrollen im Kopf mit Hinweis „scrollt“. UR7 — Reihenfolge der Lesezeilen und Druckzustand wie vorgeschlagen; Nachrücken 150 ms Überblendung.

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: NEEDS REVISION → Blocker danach behoben
Grundlage: Überarbeitung nach Lauf 1 (N18-Warnung, UR5, UR6, UR7, Chips, Fixtures); frischer Subagent, nur lesend. Nach Lauf 2 kein weiterer Lauf (höchstens ein Re-Review); der Koordinator hat den Blocker nach Entscheidung des Nutzers behoben.
Prior verdict resolved: Teilweise — Blocker aus Lauf 1 behoben; neuer Blocker aus N18 und UR6.
Blocking items: 1 (behoben) | Advisory: 5
- [BLOCKING, behoben] PN-OQ-12: Auf 320 × 568 kann die N18-Warnung als unterste Lesezeile im Kopf weggescrollt sein. **Entscheidung des Nutzers UR14 (2026-12-09):** Erscheint die Warnung, springt der Kopf ohne Animation an sein Ende; sie steht direkt über `daumen_oben` (Layout, States, PN-15 mit `EO_KLEIN`, Beleg `pn-n18-klein.png`).
- [ADVISORY, behoben] Zustand 7 nennt die Kopfhöhe auf 320: 80 dp (`sheet_oben` 112 bis `daumen_oben` 192).
- [ADVISORY, behoben] Text unzugeteiltes Schiff „Frei auf Reede in Hafen X“; Grund an + bei `flotte_max` „Mehr Schiffe gehen nicht.“.
- [ADVISORY, behoben] Beleg `pn-n18.png` nennt Fixture (`EO_REF`, `FAKE_LS` wahr).
- [ADVISORY, behoben] PN-OQ-9 als erledigt markiert (B1 an Z3 angeglichen).
- [ADVISORY, offen] Die Nachweis-Warnung ist kein Muster der Bibliothek (Lücke in `interaction-patterns.md`).
Folgearbeit (kein Blocker): Muster für die Nachweis-Warnung; GDD-Nachzug 17 Regel 10 zum Sprung des Kopfs (UR14).
