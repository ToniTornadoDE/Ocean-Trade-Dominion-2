# Story 003: Spike — WebKit-Rollback-Test, Fall B (harter Abbruch) und Auswertung

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (höchstens 4 h, davon der größere Teil am Gerät)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-010` (die Datenprüfsumme fängt einen Mischblock ab)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Klausel „WebKit-Rollback-Test“)
**ADR Decision Summary**: Scheitert der Abbruchtest am iPhone, wird ADR-0002 erneut geöffnet; als Absicherung gelten Journal, zwei Plätze im Wechsel und die Datenprüfsumme je Platz.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Test läuft im Preset `testbau` aus Story 001 auf dem Referenzgerät (iPhone, Safari). Die Beobachtung des zweiten Tabs betrifft die offene Frage 484 im GDD (hängende Platztransaktion, Beanspruchen wartet).

**Control Manifest Rules (Foundation)**:
- Required: Safari am iPhone über HTTPS-Server und Ergebnis-Upload, nicht über Playwright-WebKit.
- Required: Klausel „WebKit-Rollback-Test“: scheitert der Test, wird ADR-0002 erneut geöffnet; nur der Nutzer oder `technical-director` auf dessen Bestätigung ändert den Status.

---

## Acceptance Criteria

*Quelle: ADR-0002, Testskizze, Fall B und Auswertung; das GDD hat kein eigenes Kriterium.*

- [x] Ein Platzschreiben von rund 5 MB läuft, der Nutzer wischt Safari während des Schreibens weg (Startzeitpunkt im Protokoll); nach dem Neustart wird Platz A gelesen. 20 von 20 Versuchen ergeben den alten oder den neuen Block mit gültiger Datenprüfsumme, nie eine Mischung.
- [x] Beobachtet und im Beleg festgehalten ist, ob ein zweiter Tab beim Beanspruchen hinter einer hängenden Transaktion wartet und wie lange.
- [x] Der Beleg enthält die Auswertung beider Fälle (Story 002 und 003) mit dem Satz „bestanden“ oder „Befund“. Bei „Befund“ meldet `/dev-story` dem Nutzer, dass ADR-0002 erneut geöffnet werden muss, und alle weiteren Stories des Epics bleiben liegen; die Story ändert den ADR-Status nicht selbst.

---

## Implementation Notes

- Fall B ist ein Handversuch des Nutzers; die Story bereitet Skript, Anleitung und Protokoll vor und wertet aus.
- Ein Mischblock in Fall B oder ein veränderter Block in Fall A ist ein Befund; die Datenprüfsumme fängt einen Mischblock trotzdem ab, der Befund betrifft nur, ob der Spielstand sich darauf verlassen darf.
- Diese Story ist das Gate des Epics: alle Stories ab 004 setzen „bestanden“ voraus.

---

## Out of Scope

- Story 002: Fall A.
- Die Änderung des ADR-Status (nur der Nutzer, siehe ADR-0002 Status).

---

## Files

- `tests/web/rollback_bruecke.js` (Fall B: Marke, Schreibtransaktion, Beanspruchen)
- `tests/web/testgeruest_rollback.gd` (Fall-B-Schleife, zweiter Tab)
- `tests/web/rollback_block.gd` (Parameter, Bewertung, Protokollzeilen, Auswertung, Gesamturteil)
- `tests/unit/spielstand/spielstand_rollback_fall_b_test.gd` (neu, 25 Tests)
- `tests/unit/spielstand/spielstand_rollback_fall_a_test.gd` (Parametertest: fall=b ist jetzt bekannt)
- `tools/versuchsprotokoll-server/auswerten.py` (--fall a|b|beide, --ersatz)
- `tools/versuchsprotokoll-server/README.md` (Fall B)
- `production/qa/evidence/spielstand-webkit-rollback-fall-b.md` (Anleitung, Vorlage)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Gerätelauf in `production/qa/evidence/spielstand-webkit-rollback-fall-b.md`, mit Auswertung beider Fälle.

**Status**: [x] Vorhanden (Gerätelauf 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-002-rollback-fall-a.md`
- Unlocks: alle weiteren Stories des Epics ab `production/epics/spielstand/story-004-fake-adapter-kern.md` (Gate „bestanden“)

## Review-Stand 2026-12-13 (kein Abschluss)

**Code-Review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED, Story bleibt In Progress. Gate des Epics: Stories ab 004 setzen "bestanden" voraus, das liegt nicht vor.
**Belegt (Chromium, nur Ersatz)**: Ablauf, Marke, Bewertung, Protokoll und Auswertung laufen (`ersatz=neuladen`, 3 von 3, Screenshot `production/qa/evidence/story-003-rollback-fall-b/`). Kein WebKit-Beleg.
**Offen, Gerätenachweis**: AC-1 (20 von 20 Wischversuche am iPhone), AC-2 (Beobachtung zweiter Tab, offene Frage 484), AC-3 (Satz "bestanden" oder "Befund" und Rollback-Entscheid durch den Nutzer; Beleg `spielstand-webkit-rollback-fall-b.md` steht auf "wartet auf Gerät").
**Hinweise (advisory)**: Wisch zwischen `oncomplete` und Marken-Update (`markeFertig`, `rollback_bruecke.js`) zählt als unterbrochen mit neuem Block; im Beleg als Grenze dokumentiert, erlaubt.

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing
Gerätelauf 2026-12-13 am iPhone (iOS 18.7, Safari 27.2), Lauf 1797172578: 20 von 20 unterbrochenen Versuchen bestanden (alt 20, neu 0, nie Mischung), 1 Versuch nicht unterbrochen. Zweiter Tab beanspruchte in 10 und 8 ms, ohne Warten. Grenze: ohne `&halten=60000` gemessen, ob die Transaktion in dem Moment noch offen war, belegt das Protokoll nicht. Gesamtsatz im Beleg: **bestanden**. Der Rollback-Entscheid trägt der Nutzer im Beleg ein; ADR-0002 bleibt unverändert. Beleg: `production/qa/evidence/spielstand-webkit-rollback-fall-b.md`.
**Reviewed by**: Code-Review 2026-12-13 ohne unabhängigen Prüfer; Gerätenachweis vom Nutzer ausgeführt, vom Koordinator ausgewertet.
