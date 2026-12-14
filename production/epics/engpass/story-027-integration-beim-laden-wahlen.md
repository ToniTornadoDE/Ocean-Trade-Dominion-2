# Story 027: Integration: Wahlen Beim Laden mit echtem Fracht

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 7 und 12; AC-18)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft, dass Fracht mit der echten `EngpassApi` die Wahl Beim Laden anwendet: `aelteste` (früheste `warten_seit`, dann Kennung), `direkt` (Direktfracht vor Umsteige-Ladung) und `wertvoll` (größerer `wert_ersatz` zuerst).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Fracht → Engpass)
**ADR Decision Summary**: Fracht ruft `lade_regeln` lesend über die `EngpassApi` und wendet Ordnung, Bremse und Höchstmenge selbst an.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Testseam `ladung_anlegen`, `ZW-Stub`-Rückfall, kein Seed
- Forbidden: konkrete Klasse von Engpass in Fracht
- Guardrail: ein Aufruf von `lade_regeln` je `ladung_holen`

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-18** GIVEN ein leeres Y-Schiff (K) an Hafen 2 Richtung 3 und dort P1 Welt 2→3 (60 TEU, `warten_seit` T + 100), P2 von b 1→3 (60, T + 200), P3 Welt 2→4 (60, T), WHEN geladen wird, THEN lädt es bei `aelteste` P3, P1, bei `direkt` P1, P2, bei `wertvoll` P2, P1.

---

## Implementation Notes

- `wert_ersatz` aus Story 018 kommt über den Zugang, den der Bericht als offenen Punkt nennt; der Test nutzt ihn in der Form, die beim Bau entschieden ist.
- Fracht-Stand: `production/epics/fracht/story-018-ladung-holen-grundablauf.md` und Story 019; der Test ersetzt deren Double durch das echte Engpass.

---

## Out of Scope

- Story 017 und 018: Logik von `lade_regeln` und `wert_ersatz`

---

## Files

- `tests/integration/engpass/engpass_beim_laden_wahlen_test.gd`
- `src/systeme/fracht/laden.gd` (Ordnung `wertvoll`)
- `src/systeme/fracht/fracht.gd` (reicht `_engpass` an `FrachtLaden.holen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_beim_laden_wahlen_test.gd` OR playtest doc

**Status**: [x] Created, grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-017-lade-regeln.md`, `production/epics/engpass/story-018-wert-ersatz.md`, `production/epics/fracht/story-019-ladung-holen-regeln-und-teilen.md`
- Unlocks: `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 1/1 passing
**Deviations**: None. Zugang für `wert_ersatz`: `FrachtLaden.holen` bekam den letzten Parameter `engpass: EngpassApi = null`; `wertvoll` ordnet nach `wert_ersatz(herkunft, ziel)` absteigend, dann `aelteste`. Ohne API fällt `wertvoll` auf `aelteste` zurück.
**Test Evidence**: tests/integration/engpass/engpass_beim_laden_wahlen_test.gd (3 Tests; vorher rot bei `wertvoll`, nun grün); Gesamtsuite 2803 Tests, Exit 0
**Reviewed by**: self, no independent review (Phasen aus code-review/story-done selbst ausgeführt)

## Calls beyond the design
- Zugang `engpass: EngpassApi` als Parameter von `FrachtLaden.holen` (`src/systeme/fracht/laden.gd`) · kept 2026-12-15
- Schiff K fasst im Test 120 TEU (`frei` = 120) · kept 2026-12-15
