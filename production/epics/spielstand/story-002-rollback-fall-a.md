# Story 002: Spike — WebKit-Rollback-Test, Fall A (ausdrücklicher Abbruch)

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (höchstens 4 h, davon der größere Teil am Gerät)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001` (Absicherung der Entscheidung IndexedDB), `TR-spielstand-007` (Abbruch ohne Schreiben im Wächter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Klausel „WebKit-Rollback-Test“)
**ADR Decision Summary**: Ob WebKit eine abgebrochene Transaktion vollständig zurückrollt (W3C IndexedDB 3.0 §2.7.1), ist NOT SOURCEABLE. Der Nutzer nimmt das Risiko an; scheitert der Abbruchtest am iPhone, wird die ADR erneut geöffnet.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Safari-Verhalten ist nicht aus Quellen belegt; nur der Lauf am Gerät entscheidet. Der Test läuft im Preset `testbau` aus Story 001.

**Control Manifest Rules (Foundation)**:
- Required: Ein Schreiben gilt erst bei `oncomplete` als bestätigt; `onerror` und `onabort` gelten als gescheitert.
- Required: Safari am iPhone läuft über den HTTPS-Server mit Ergebnis-Upload, nicht über Playwright-WebKit.
- Guardrail: Klausel „WebKit-Rollback-Test“ im Control Manifest, Abschnitt Cross-Cutting.

---

## Acceptance Criteria

*Quelle: ADR-0002, Testskizze, Fall A; das GDD hat kein eigenes Kriterium (es nennt den Test unter „Nicht automatisch prüfbar“).*

- [x] Eine Transaktion auf `plaetze` schreibt den Wächter und einen neuen Block von rund 1 MB in mehreren `put`-Aufrufen und ruft vor dem Ende `tx.abort()`; danach liest eine neue Transaktion Platz A.
- [x] 50 von 50 Versuchen am iPhone (Safari) ergeben den alten Block bytegleich und den Wächter unverändert.
- [x] Das Ergebnis steht mit Gerät, iOS- und Safari-Version, Datum und dem Versuchsprotokoll aus dem Server im Beleg; ein veränderter Block ist ein Befund und wird sofort an den Nutzer gemeldet.

---

## Implementation Notes

- Das Brücken-Skript aus Story 001 bekommt eine Funktion für Fall A; keine Logik außer dem Versuch selbst.
- Der Versuch läuft in einer Schleife mit Zähler; der Zähler geht im Protokoll an den Server, bevor der nächste Versuch beginnt.
- Ein Mischblock oder ein veränderter Block bedeutet: ADR-0002 bleibt nicht Accepted, die Klausel greift, und der Rollback-Plan wird geprüft (Testskizze, Auswertung).

---

## Out of Scope

- Story 003: Fall B (harter Abbruch), die Beobachtung des zweiten Tabs und die Entscheidung zur ADR.
- Story 023 und 024: Prüftests der Brücke (Puffer, Schlüssel, `res://`).

---

## Files

- `tests/web/rollback_bruecke.js` (Fall A: `setzeNeuenBlock`, `fallAVersuch`)
- `tests/web/testgeruest_rollback.gd` (Versuchsschleife, Wächter als Ganzzahl)
- `tests/web/rollback_block.gd` (Bewertung, Protokollzeile, Auswertung)
- `tests/unit/spielstand/spielstand_rollback_fall_a_test.gd`
- `tools/versuchsprotokoll-server/auswerten.py`
- `production/qa/evidence/spielstand-webkit-rollback-fall-a.md` (Gerätelauf offen: wartet auf Gerät)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Gerätelauf (Playtest-Dokument) in `production/qa/evidence/spielstand-webkit-rollback-fall-a.md`.

**Status**: [x] Vorhanden (Gerätelauf 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-001-testbau-aufbau.md`
- Unlocks: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md`

## Review-Stand 2026-12-13 (kein Abschluss)

**Code-Review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED, Story bleibt In Progress.
**Belegt (Chromium)**: AC-1 (Transaktion mit mehreren `put`, `abort()`, neue Lesetransaktion; 5 von 5 Versuchen, Screenshot `production/qa/evidence/story-002-rollback-fall-a/`). Beweist nichts über WebKit.
**Offen, Gerätenachweis**: AC-2 (50 von 50 Versuchen in Safari am iPhone) und AC-3 (Gerät, iOS, Safari-Version, Datum, Protokoll im Beleg `spielstand-webkit-rollback-fall-a.md`, Tabelle "Gerätelauf" steht auf "wartet auf Gerät").

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing
Gerätelauf 2026-12-13 am iPhone (iOS 18.7, Safari 27.2), Lauf 1797172853: 50 von 50 bestanden, alter Block bytegleich, Wächter 1, kein Befund. Beleg: `production/qa/evidence/spielstand-webkit-rollback-fall-a.md`, Rohprotokolle unter `production/qa/evidence/spielstand-geraetelauf-2026-12-13/`.
**Reviewed by**: Code-Review 2026-12-13 ohne unabhängigen Prüfer; Gerätenachweis vom Nutzer ausgeführt, vom Koordinator ausgewertet.
