# Review-Log: Brennpunkte und Maßnahmen

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 3 | Recommended: 7
Summary: Regeln, Formeln und AC-Rechenwerte sind schlüssig und halten Konzept und Säulen ein. Die Blocker liegen in den Schnittstellen zu freigegebenen GDDs: Der Kern definiert `kommando_pruefen`, das Lesen des Besuch-Logs und die Markierung „Maßnahme“ noch nicht, und die fünf weiteren Nachzüge sind nach eigener Open Question Bedingung der Freigabe. Regel 6 kann eine hinkende Linie ohne Ersatz-Brennpunkt verdecken. Kein `creative-director` lief; das Verdikt stammt aus dem Hauptreview.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design, Regeln 3, 9, 11; AC-6, -8, -17, -19, -22: `kommando_pruefen` ohne Wirkung, Lesen des Besuch-Logs und Markierung „Maßnahme“ fehlen im freigegebenen Kern (Open Question setzt den Nachzug vor dieses Review). Vorschlag: Markierung streichen und aus Art, Besitzer Spieler und ID ≠ 0 ableiten; Kern Regel 15 von „Maßnahme“ auf „Eingriff“ umformulieren, weil `linie_anlegen` eine ID trägt, aber keine Maßnahme ist.
- [BLOCKING] Open Questions, Zeile 2: Nachzüge in Engpass und Grundsätze, Liniennetz und Takt, Schiffe und Reisen, Fracht und Nachfrage sowie Weltdaten stehen aus; das GDD setzt sie selbst vor die Freigabe (darunter `kommando_pruefen` in drei besitzenden Systemen).
- [BLOCKING] Detailed Design, Regel 6: Verdeckung von „Linie aus dem Takt“ greift bei jedem Kai-Wartenden (Engpass Regel 15), auch bei Stau unter `stau_dauer_s`, der kein Engpass ist; dann erscheint gar kein Brennpunkt. Nur verdecken, wenn der Hafen Kai-Engpass ist.
- [RECOMMENDED] Regel 4, Edge Cases, AC-9: „Ein neuer Besuch schließt das alte Fenster“ widerspricht Kern Regel 17 (erst der erste neue Eingriff schließt es); Zählung für den Hinweis klar festlegen, auch für `fenster_max_s` mitten im Besuch.
- [RECOMMENDED] Edge Cases, AC-26: Zeitraffer ist kein Kernzustand (nur Nachholen, Live, Pausiert); `nicht_live` bei Zeitraffer ist nicht erreichbar. Text „Netz holt auf“ passt nicht zu Pausiert.
- [RECOMMENDED] Regeln 5 bis 7: Ungeklärt, ob ein Engpass jenseits von `engpass_max` als Brennpunkt zählt und Regel 6 auslöst.
- [RECOMMENDED] Formulas, `wartend_hl` und `schwere_frachtberg`: Bereich „etwa 1800“ und „etwa 15 000“ zu niedrig; bei 12 Häfen bis 11 Ziele × `deckel_teu` plus Umsteiger. Kein Überlauf.
- [RECOMMENDED] Formulas, `wartend_hl`: Fracht Regel 14 sagt nicht eindeutig, ob wartende TEU je Hafen und Ziel zugleich nach Welt-Ladung und Besitzer aufgeteilt geliefert werden; beim Nachzug klären.
- [RECOMMENDED] Acceptance Criteria, AC-4, AC-23, AC-32, AC-36: „Safari“ ist über Playwright WebKit; Zeitgrenzen brauchen Referenzgerät oder Drosselung.
- [RECOMMENDED] Acceptance Criteria, AC-19: Belegung der Kai-Warteschlange an Hafen 3 fehlt; mit Schiffen von B verdeckt Regel 6 Takt(B).
- [NICE-TO-HAVE] AC-15: Platzhalter `takt_setzen(B, …)` durch `takt_setzen(B, 3)` ersetzen.
- [NICE-TO-HAVE] Kopf: Status „In Design“ gegen „Designed“ im Index (jetzt „Needs Revision“).
- [NICE-TO-HAVE] Dependencies und Cross-References (Zeilen 302, 475): Fracht und Weltdaten stehen schon in Index-Zeile 9.
- [NICE-TO-HAVE] Interactions, Dependencies: wartende Schiffe je Linie stehen in Engpass Regel 15, nicht 13 und 14.
- [NICE-TO-HAVE] Acceptance Criteria: kein AC für Lage `ohne_schiffe`.
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md b90f34ddf61b635da4390714afe630360c09bdc7
Reviewed-Content-Hash: design/registry/entities.yaml cd36a2a8d140ad1fd86b2adac776f946b092b237
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md fa3c319192316a7692eda89af64f5a4e8b10f691
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 147ef4179997dca04be2453ca1d74d744b72c19e
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md e9fd0a8fbe6761dafb95b2bc4b54e8c3baff357b
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 90a47a71bb222757ff65ae3306e4746ca1950205
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md d97c883cca136ca718b3a1bd897a9f40668eb619
Reviewed-Content-Hash: design/gdd/weltdaten.md 701795a486bd8814b83d4d20f8528d047e537b38
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md 72404ef70c5c62aecc5c53eafa4a6687de73f584
