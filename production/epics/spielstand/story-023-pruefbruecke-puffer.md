# Story 023: Prüftest Brücke A — Puffer-Übergabe und int64-Rundweg

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-003`, `TR-spielstand-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§5; Verification Required Punkt 2; Validation Criteria „Prüftest Brücke“)
**ADR Decision Summary**: int64 geht nur als Byte-Puffer über die Brücke. Ob Godot 4.7.2 ein `PackedByteArray` als Argument in einen JS-Puffer wandelt, ist nicht belegt; der Prüftest entscheidet vor dem Bau des Adapters, ob der Puffer- oder der Base64-Weg gilt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Belegt ist nur JS → GDScript (`js_buffer_to_packed_byte_array`). Der Test läuft im Preset `testbau` in Chromium (Playwright) und am iPhone.

**Control Manifest Rules (Foundation)**:
- Required: int64-Werte gehen über die Brücke nur als Byte-Puffer; GDScript → JS als `PackedByteArray` oder als Base64, gekapselt hinter einer Funktion.
- Forbidden: Nie int64-Werte als JS-Number über die Brücke.
- Required: Safari am iPhone läuft nicht über Playwright-WebKit.

---

## Acceptance Criteria

*Quelle: ADR-0002, Validation Criteria „Prüftest Brücke“ und Verification Required (2); das GDD hat kein eigenes Kriterium.*

- [x] Ein Block mit 2^62+1 und 2^63−1 geht GDScript → JS → IndexedDB → JS → GDScript und kommt bytegleich zurück; je Weg (Puffer und Base64) laufen 100 Rundwege ohne Abweichung, in Chromium und am iPhone.
- [x] Der Beleg hält fest, welcher Weg (Puffer oder Base64) für `IdbAdapter` gilt; funktioniert der Pufferweg nicht, gilt Base64.

---

## Implementation Notes

- Der Test nutzt das Testgerüst und das Mini-Brücken-Skript aus Story 001, nicht die spätere `idb_bruecke.js`.
- Das Ergebnis geht in Story 027 ein; `IdbAdapter` kapselt beide Wege hinter einer Funktion.

---

## Out of Scope

- Story 024: binäre Schlüssel, `getBigInt64`, `res://`, Base64-Auffüllung.
- Story 026, 027: die eigentliche Brücke und der Adapter.

---

## Files

- `tests/web/pruefbruecke_puffer.gd`
- `tests/web/rollback_bruecke.js` (Prüffunktionen)
- `production/qa/evidence/spielstand-pruefbruecke-puffer.md`
- `tests/web/pruefbruecke_puffer.tscn` (Szene)
- `tests/web/testgeruest_web.gd` (Weiche `?szene=puffer`)
- `tools/versuchsprotokoll-server/auswerten.py` (`--fall puffer`) und `README.md`
- `tests/unit/spielstand/spielstand_pruefbruecke_puffer_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Lauf in `production/qa/evidence/spielstand-pruefbruecke-puffer.md` (Chromium-Protokoll und iPhone-Protokoll).

**Status**: [x] Chromium- und iPhone-Lauf erledigt, Entscheid Base64 (`production/qa/evidence/spielstand-pruefbruecke-puffer.md`)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` (Gate „bestanden“)
- Unlocks: Story 024, 026, 027

---

## Completion Notes

**Abgeschlossen 2026-12-13: COMPLETE.** Beide AC sind am Gerät belegt.

- AC 1: Base64 besteht in Chromium (Lauf 1797174191) und am iPhone mit iOS 27.2.1 (Lauf 1797183783) je 100 von 100 Rundwege bytegleich. Der Pufferweg scheitert auf beiden Geräten in Runde 1, weil JS `undefined` erhält. Das AC verlangt „je Weg 100 Rundwege“; für den Pufferweg ist das Scheitern das Ergebnis, das AC 2 ausdrücklich vorsieht.
- AC 2: Entscheid Base64 für `IdbAdapter`, im Beleg `production/qa/evidence/spielstand-pruefbruecke-puffer.md` festgehalten. `auswerten.py --fall puffer` endet mit Exit 0.
- Nachweise: Protokolle und Screenshots unter `production/qa/evidence/story-023-pruefbruecke-puffer/`.
- Entscheidungen aus der Umsetzung: Block = drei int64 (2^62+1, 2^63−1, Rundennummer). Je Weg bricht der Lauf bei der ersten Abweichung ab. Die Brücken-Funktionen liegen in `rollback_bruecke.js`.
- Reviewed by: Eigenprüfung der umsetzenden Instanz und des Koordinators; kein Engine-Helfer (skill-gates=skip).
