## UX-Review — 2026-12-09 — Lauf 1 — Verdict: NEEDS REVISION
Skill: `/ux-review` · Checkliste: 3A (Template UX Spec) · Workflow: standard · Review mode: lean
Plattform: Web-Export iPhone Safari, Hochformat, nur Touch (Quelle: `.claude/docs/technical-preferences.md` § Input & Platform; `project.yaml` hat keinen `platform`-Block)
Accessibility-Tier: Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, committed)
Player Journey: `design/player-journey.md` fehlt; Kontext-Ankunft nur gegen Spec und GDDs geprüft.
Reviewer: frischer Subagent (nur lesend); jeder Blocker vom Koordinator an der Quelle geprüft.
Dimensionen: Completeness 14/15 (Systemgeste fehlt in OQ-Tabelle) · GDD Alignment GAPS · Accessibility GAPS · Pattern Library INCONSISTENCIES
Blocking items: 5 | Advisory: 14
Findings:
- [BLOCKING] Schiffskauf zeigt „Nachweis: ja“; `schiff_kaufen` trägt die Eingriffs-ID 0 (Investitionen Regel 8). → Wortlaut.
- [BLOCKING] Nachweis-Warnung N18 im Streifen von `linie_kaufen`/`kai_kaufen` fehlt (17 Regel 10). → Wortlaut.
- [BLOCKING] Hafenwahl: 17 Regel 19 verlangt eine Liste mit „entfernen“; das Sheet steht fest auf `sheet_min`. → Design-Frage, entschieden UR12.
- [BLOCKING] Kerbe im Eintrag nach Kauf fehlt (Investitionen Visual/Audio, IZ1). → Wortlaut (GDD gilt).
- [BLOCKING] Kein Leistungskriterium in den AC. → Wortlaut.
- [ADVISORY] „Nach dem Schiffskauf“ ohne „‹ Zurück“ gegen 17 Regel 5/AC-30 (offen gelassen).
- [ADVISORY] IV6 als offen geführt, im GDD entschieden; Nachzug-Vermerke veraltet; IV14-Notiz nennt noch die Reiter über `daumen_oben`.
- [ADVISORY] IV8 nirgends definiert.
- [ADVISORY] Dispo-Band „nur im Kontor“ (auch im Bogen).
- [ADVISORY] Übergänge 200 ms gegen 150 ms.
- [ADVISORY] Zustand „wird gerechnet“ in „Nach dem Schiffskauf“ fehlt.
- [ADVISORY] Daten ohne Null-Verhalten und Auslöser; Event `schiffszahl_setzen` ohne Daten.
- [ADVISORY] „Preis geändert“ gilt nur für Linie und Kai.
- [ADVISORY] „Abbrechen“ in der Hafenwahl mit einem Hafen offen.
- [ADVISORY] Mockup Block 4 mit `liste_min` 48/376 statt 344.
- [ADVISORY] Zeichenlimits fehlen; Beispiel 36 statt 34 Zeichen.
- [ADVISORY] AC IV-8 braucht 17 AC-23.
- [ADVISORY] Keine Aussage zur 130-%-Reserve.
- [ADVISORY] Pattern-IDs fehlen; IV-OQ-4 veraltet; E8 „auch über Listen“ gegen „nur Karte“.
Entscheidung des Nutzers (2026-12-09): UR12 — Entfernen in der Hafenwahl nur durch erneutes Antippen auf der Karte; der Kopf zeigt die gewählten Häfen mit „Nochmal tippen entfernt.“ GDD-Nachzug: 17 Regel 19 streicht „mit ‚entfernen‘“.

## UX-Review — 2026-12-09 — Lauf 2 (Re-Review) — Verdict: NEEDS REVISION → Blocker danach behoben
Grundlage: Überarbeitung nach Lauf 1 (Nachweis-Zeile nur Linie/Kai, N18 im Streifen, UR12, Kerbe, IV-13, Pattern-IDs, 130 %); frischer Subagent, nur lesend.
Prior verdict resolved: Ja — alle 5 Blocker aus Lauf 1 behoben; Advisories behoben bis auf IV-OQ-9 („‹ Zurück“ in „Nach dem Schiffskauf“) und IV-OQ-10 („Abbrechen“ bei einem Hafen), beide als offene Fragen mit späterer Frist.
Blocking items: 1 | Advisory: 5
- [BLOCKING, Wortlaut, vom Koordinator behoben] IV-OQ-11 mit Frist „vor /ux-review“: Verweis „damit IV8“ gestrichen, IV-OQ-11 geschlossen.
- [ADVISORY, behoben] IV-13: 33 ms als eigener Zielwert gekennzeichnet (übertragen von 17 AC-40; 17 Game Feel nennt 16 ms, GDD-Abgleich als Nachzug).
- [ADVISORY, behoben] Quelle der Kerbe: Investitionen Game Feel (IZ1); B4 nur für die Form, B4 schließt Käufe noch aus (IV-OQ-8).
- [ADVISORY, behoben] E8 ist nachgezogen: IV-OQ-6 und Inventory angepasst.
- [ADVISORY, behoben] Hafenwahl 200 ms als Vorschlag dieser Spec gekennzeichnet (17 nennt keine Dauer).
- [ADVISORY, offen] Entscheidungs-IDs IV13/IV14 und AC-IDs IV-13/IV-14 unterscheiden sich nur im Bindestrich.
Nach Regel „höchstens ein Re-Review“ kein weiterer Lauf; Verdikt nach Behebung des einzigen Wortlaut-Blockers: keine offenen Blocker.
Folgearbeit (kein Blocker): GDD 17 Regel 19 (UR12), IV-OQ-7 (Investitionen UI-2 gegen Regel 8), IV-OQ-8 (B4 und Kerbe bei Käufen), IV-OQ-9, IV-OQ-10.
