# Review-Log: Liniennetz und Takt

## Review — 2026-11-09 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 5 | Recommended: 11
Summary: Das GDD ist vollständig, rechnerisch stimmig und passt zu den Regelnummern des Simulationskerns; die Registry enthält keine Wertkonflikte. Es fehlen eine Regel für Schiffe, die eine Linie mit offener Reservierung verlassen, und eine Aussage dazu, dass ein einzelnes Schiff auf der langsamsten Stufe ab 157 sm (Küstenfrachter) beziehungsweise 235 sm (Hochseefrachter) dauerhaft als „hinkt“ gilt. Drei weitere Widersprüche betreffen Abhängigkeiten, die Lesesicht und die Doppeltipp-Sperre. Die Machbarkeit wurde nur headless auf dem Linux-Desktop mit Godot 4.7.2 geprüft, nicht im Web und nicht auf dem iPhone; die 78 Acceptance Criteria sind nicht ausgeführt, weil es noch keinen Code gibt.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules 8 und 9, Edge Cases: Verlässt ein Schiff auf Reede die Linie, ohne dass sie aufgelöst wird, gibt es keinen Storno; `letzte_abfahrt` bleibt auf dem Geistertermin, das nächste Schiff wartet zu lange und das Fenster zeigt 6 h statt echter 12 h.
- [BLOCKING] Formulas `lage`, `takt_stufen_s`: Auf der langsamsten Stufe 24 h hinkt ein Schiff dauerhaft ab 157 sm (Küstenfrachter) beziehungsweise 235 sm (Hochseefrachter), ohne Abhilfe über den Takt; das GDD nennt den Fall nicht, das Konzept beginnt mit einem Frachter auf einer Linie.
- [BLOCKING] Formulas `lage`, Dependencies: `lage` liest `schiffe_zugeteilt`, die Abhängigkeiten führen Schiffe und Reisen aber nur als Abnehmer, und Zeile 269 sagt „Liniennetz kennt keine Schiffe“.
- [BLOCKING] Vertrag Lesesicht, UI Requirements, AC-64, AC-69: Die UI verlangt `schiffe_bedarf` für vier Stufen und für noch nicht angelegte Linien, die Lesesicht liefert einen Wert je bestehender Linie.
- [BLOCKING] Game Feel, AC-75: Die Sperre setzt erst nach 150 ms ein; ein Doppeltipp davor löst das `wartet_auf_sicherung` aus, das sie verhindern soll.
- [RECOMMENDED] Core Rule 10, Edge Cases: `takt_setzen` leert das Fenster, ein wirkungsloser Wechsel meldet rund 55 h `im_takt`, obwohl der Ist-Abstand gleich bleibt.
- [RECOMMENDED] Formulas `schiffe_bedarf`, Registry: Die Spanne 1 bis 23 gilt nur für das Beispiel; ein Zickzack über 4 Häfen ergibt 58.
- [RECOMMENDED] Vertrag Lesesicht: `rund_div(-1, 3600)` ist 0; `KEINE` muss in `_h`-Feldern unverändert durchgereicht werden.
- [RECOMMENDED] Visual/Audio, UI Requirements: `hinkt` nennt keinen Grund und steht bei Stillstand neben „Soll 6 h, Ist 6 h“ sowie nach einem Taktwechsel neben „wird gemessen“.
- [RECOMMENDED] Formulas: `schiffe_bedarf` rundet auf, `lage` toleriert 25 %; das Panel kann „Bedarf 2, 1 Schiff, im_takt“ zeigen.
- [RECOMMENDED] Kommandos: KI-Kommandos werden beim Eintrag geprüft und wirken in Phase 255; zwei `linie_anlegen` in derselben Sekunde können `linien_max` und `linie_doppelt` umgehen.
- [RECOMMENDED] Acceptance Criteria (AC-61), Core Rule 1: Die Kappung verwirft die aktuelle Maßnahme, `eingriff_anlegen` belegt dauerhaft einen Platz.
- [RECOMMENDED] Cross-References (Zeile 378): `fenster_max_s` ist 48 h, der Umlauf langer Linien 78 bis 116 h; die Wirkung im Nachweis-Fenster ist im Text nicht behandelt.
- [RECOMMENDED] Kommandos, Interactions: Die Prüfung „erschlossen“ liegt außerhalb des Kommandos; ein Kontrollverlauf ohne Erschließung nimmt das geloggte `linie_anlegen` trotzdem an.
- [RECOMMENDED] UI Requirements: Die Ablehnung `nicht_live` fehlt in der Tabelle, obwohl der Kern den Text an das auslösende System gibt.
- [RECOMMENDED] Acceptance Criteria: Kein AC für Taktring, Ringstapel, Stundenmarken, Ring plus Ziffer und Zwischenhäfen; `LT` undefiniert; AC-59 ohne Scan-Regeln; AC-70, AC-73 und AC-76 nicht eindeutig prüfbar.
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 6a49174717ceedb0c3f31eafd20077c0051de8f8
Reviewed-Content-Hash: design/registry/entities.yaml fe96a8fe1356235f6bfe485a2643881509b99181
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/weltdaten.md ef83279d9054b256128c057e7619107f831e9fb0
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md 06d51c306eb07036b505a830349a8a9c850e3072
Reviewed-Content-Hash: design/art/art-bible.md c18c7e19cf73f87c8c000613f0a22144817c4467

## Review — 2026-11-09 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 1 | Recommended: 9
Summary: Die 5 Blocker des ersten Reviews sind behoben. Die neue Lage `wird_gemessen` erzeugt aber einen neuen Blocker: Bei wenigen Schiffen und Umlauf über 2 · takt_s kippt `lage` wiederholt, nachgerechnet 21 Wechsel in 18,3 Tagen bei 670 sm, Hochseefrachter, 24 h. Codefrei geprüft; ACs nicht ausgeführt, Zahlen aus einem eigenen Modell der GDD-Formeln. Der Nutzer hat die Überarbeitung nach diesem Review freigegeben; das GDD steht wieder auf In Review, ein Re-Review steht aus.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Formulas `lage`, Edge Cases: Stillstand meldet früh, die Lage fällt nach jeder Abfahrt auf `wird_gemessen` zurück; undokumentiert, kein AC.
- [RECOMMENDED] Regel 8, 10: Der erste Abstand nach `takt_setzen` spannt über den Wechsel und meldet falsches `hinkt`.
- [RECOMMENDED] Systemindex: Rückweg Liniennetz zu Schiffe (`schiffe_zugeteilt`) fehlt.
- [RECOMMENDED] Edge Cases: `abfahrten_neu` und `abfahrt_storniert` ohne Fehlerfall für unbekannte oder aufgelöste Linien.
- [RECOMMENDED] UI Requirements: `hinkt` neben „wird gemessen“ oder Soll gleich Ist ohne Grund.
- [RECOMMENDED] Kommandos: Zwei KI-`linie_anlegen` in derselben Sekunde umgehen `linien_max` und `linie_doppelt`.
- [RECOMMENDED] AC-61: Die Kappung verwirft die aktuelle Maßnahme.
- [RECOMMENDED] Cross-References: `fenster_max_s` 48 h ist kürzer als der Umlauf langer Linien.
- [RECOMMENDED] Formulas: „Bedarf 2, 1 Schiff, im_takt“ unerklärt.
- [RECOMMENDED] Kommandos: Kontrollverlauf ohne Erschließung nimmt `linie_anlegen` an.
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2348662231d4ace7a8f0b03c3e74a0ad5b183b3f
Reviewed-Content-Hash: design/registry/entities.yaml fd5534e4a0070cb7c22a73cd6e473621a05b409a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/weltdaten.md ef83279d9054b256128c057e7619107f831e9fb0
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md 49f91fd22224b70660916dcd5330988e9794d467
Reviewed-Content-Hash: design/art/art-bible.md c18c7e19cf73f87c8c000613f0a22144817c4467

## Nachtrag — 2026-11-10 — kein Review
Werte aus `design/gdd/schiffe-und-reisen.md` übernommen (Entscheidung des Nutzers, Status bleibt Approved): `reise_s` mit `zeit_faktor_pm` 500, `halt_s` je Klasse (Küstenfrachter 1920, Hochseefrachter 3000), Bezugsklasse, `e_etappe` 3. Bedarfstabelle, Output Range (1 bis 29), Beispiele, Edge Case zum Nachweis-Fenster (39 bis 65 h, Zickzack 171 h), `ohne_schiffe` (ausscheidende als Umriss), Abhängigkeiten sowie AC-4, AC-31, AC-32, AC-33, AC-82 und AC-84 angepasst. AC-82 war zusätzlich falsch: Eine noch nicht angelegte Linie rechnet mit dem Küstenfrachter. Vier beantwortete Open Questions entfernt. Regeln unverändert. Die Stempel oben weichen deshalb ab; kein weiteres Re-Review (Regel „höchstens ein Re-Review“), Prüfung später über `/review-all-gdds`.

## Nachtrag — 2026-11-12 — kein Review
Nachzug nach `design/gdd/fracht-und-nachfrage.md` (Entscheidung des Nutzers, Status bleibt Approved): `linie_anlegen` meldet `linie_angelegt` an Fracht und Nachfrage, `linie_aufloesen` meldet zusätzlich an Fracht und Nachfrage. Interactions, Dependencies (hart, vorhanden) und Cross-References nachgezogen; die Open Question „Routing beim Umladen“ ist beantwortet und entfernt: Der Wegplan gehört Fracht und Nachfrage. Takt-Änderungen brauchen kein Signal, weil der Wegplan nur an Linien und Distanzen hängt.
