# Story 016: Export `LWEX` aus gespeicherten Bytes

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13)
**ADR Decision Summary**: Der Exportblock beginnt mit `LWEX`, gefolgt von Formatversion, Länge, Datenprüfsumme, Länge des Platzes und Anzahl der Journal-Einträge; dann der Platz bytegleich und je Eintrag Länge und Bytes. Der Export arbeitet auf den zuletzt bestätigten oder geladenen Bytes und braucht weder Regeldaten noch Kern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Byte-Logik; Download und Teilen sind Story 017 und die UI-Stories.

**Control Manifest Rules (Foundation)**:
- Required: Export `LWEX` arbeitet auf den zuletzt bestätigten oder geladenen Bytes, ohne Regeldaten und Kern.
- Required: Lesen, Kürzen und Export des Journals überspringen die Text-Schlüssel `waechter` und `ersetzen_offen`.
- Required: Journal-Einträge bleiben im Export unverändert; die Kommandoart steht darin als Name (Befund K1, 2026-12-12).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-27, Teil 1; Dateiname und Base64 in Story 017):*

- [ ] **AC-27** GIVEN die Plätze 5 und 6, dahinter die Journal-Einträge 101 und 102 (gültig), 103 (beschädigt) und 104 (gültig) mit Generation ab der `journal_basis` von Platz 6, einen weiteren Eintrag 102 mit kleinerer Generation, einen scheiternden Weltdaten-Lader und keinen Kern, WHEN exportiert wird, THEN beginnt der Block mit `LWEX` und enthält Platz 6 bytegleich und genau die Einträge 101 und 102 mit gültiger Generation; 103, 104 und der ältere Eintrag 102 fehlen.
- [ ] **AC-27** (Rohexport) Ohne gültigen Platz entsteht ein Rohexport beider Plätze und des Journals.
- [ ] **AC-27** (Warten) Während eines Platzschreibens, auf das `FS` nicht antwortet, gelingt der Export ohne Warten und nimmt den neuesten bestätigten Platz.

---

## Implementation Notes

- Der Export löst nie selbst einen Download aus; das tut ein Tipp des Spielers (Story 017, UI-Stories).
- Die Datenprüfsumme im Kopf von `LWEX` kommt aus Story 008.

---

## Out of Scope

- Story 017: Dateiname, Base64-Text.
- Story 018: Import.

---

## Files

- `src/spielstand/export.gd`
- `tests/integration/spielstand/spielstand_export_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_export_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-008-datenpruefsumme.md`, `production/epics/spielstand/story-013-journal-kuerzen.md`, `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`
- Unlocks: Story 017, 018, 022
