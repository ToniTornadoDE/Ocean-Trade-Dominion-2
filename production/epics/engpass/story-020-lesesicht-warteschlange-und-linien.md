# Story 020: Lesesicht: Warteschlange in Reihenfolge und wartende Schiffe je Linie

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 15; Edge Case „Alterssicherung erfasst alle“; AC-25 Teil Warteschlange und Linien)
**Requirement**: `TR-engpass-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht je Paar zeigt die Warteschlange in der aktuellen Reihenfolge mit Markierung der Schiffe, die über die Alterssicherung vorgehen. Je Linie meldet sie die Zahl ihrer Schiffe in Warteschlangen. Damit unterscheiden Leser `unterbesetzt` ohne wartende Schiffe (Schiffsmangel) von `unterbesetzt` mit wartenden Schiffen (Stau).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7 Leserechte)
**ADR Decision Summary**: Lesesichten tragen nur Werte; die Zahl wartender Schiffe je Linie ist ein lesender Weg Engpass → Liniennetz-Leser (Matrix).
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen; tiefe Kopien.

**Control Manifest Rules (this layer)**:
- Required: Reihenfolge der Sicht ist die Reihenfolge der nächsten Zuweisung (Story 013 und 014)
- Forbidden: Lesen ändert Zustand, Zähler oder Protokolle
- Guardrail: tausend Lesungen lassen P, E und die Protokolle unverändert

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-25 (Teil Warteschlange und Linien)** GIVEN Hafen 3, `jetzt` T + 32400, 1 Kai belegt, wartend S1 (Z, seit T) und S2 (Y, seit T + 20000), WHEN die Lesesicht gelesen wird, THEN steht die Folge S1, S2 mit Markierung an S1, und je Linie Z und Y ist 1 wartendes Schiff gemeldet. Tausend Lesungen lassen P, E und die Protokolle unverändert.
- [ ] GIVEN eine Linie ohne Schiffe in Warteschlangen, WHEN gelesen wird, THEN ist ihre Zahl 0, und ein Leser kann `unterbesetzt` ohne Wartende von `unterbesetzt` mit Wartenden unterscheiden.
- [ ] GIVEN `wenig_arbeit` und keine Alten, WHEN die Folge gelesen wird, THEN steht sie in der Reihenfolge der nächsten Zuweisungen, und keine Markierung ist gesetzt.

---

## Implementation Notes

- Die Sicht ruft dieselbe Ordnung wie die Zuweisung (Story 013 und 014) auf; es gibt keinen zweiten Ordnungscode.
- Die Zahl je Linie gehört in die Lesesicht je Besitzer; Liniennetz liest sie.

---

## Out of Scope

- Story 021: Engpassliste

---

## Files

- `src/systeme/engpass/engpass_lesesicht.gd`
- `tests/unit/engpass/engpass_lesesicht_schlange_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_lesesicht_schlange_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/engpass/story-014-alterssicherung.md`
- Unlocks: `production/epics/engpass/story-021-lesesicht-engpassliste.md`
