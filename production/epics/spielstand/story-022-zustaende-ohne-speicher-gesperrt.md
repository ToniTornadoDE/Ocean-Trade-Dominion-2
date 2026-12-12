# Story 022: Zustände „Ohne Speicher“, „Gesperrt“ und „Speicher voll“

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-007`, `TR-spielstand-008`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§4, §17)
**ADR Decision Summary**: Lässt sich die Datenbank nicht öffnen oder scheitert das Beanspruchen auch nach einem Wiederholversuch, endet das Laden mit L10 `nicht_verfuegbar`; die Welt lebt nur im Arbeitsspeicher, und der Spielstand schreibt bis zum Neuladen nie. Ist die Generation höher, geht der Spielstand nach Gesperrt; der Export bleibt möglich.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`.

**Control Manifest Rules (Foundation)**:
- Required: Nach einem gescheiterten Beanspruchen schreibt der Spielstand bis zum Neuladen nie.
- Required: In Laden gescheitert und Gesperrt schreibt der Spielstand weder Plätze noch Journal-Einträge; der Export bleibt möglich.
- Forbidden: Nie schreiben nach gescheitertem Beanspruchen.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (nur der Teil ohne Kern und ohne Anzeige):*

- [ ] **AC-34** (Teil) GIVEN ein leerer `FS` beziehungsweise ein `FS` ohne Datenbank, WHEN gestartet wird, THEN meldet Spielstand im ersten Fall „leer“ ohne Fehlermeldung; im zweiten meldet das Laden L10 `nicht_verfuegbar`, das Protokoll enthält 0 Schreibvorgänge (Ablehnung der Kommandos mit `nicht_gesichert` und die Menü-Sperren prüfen Story 030 und 038).
- [ ] **AC-35** (Teil) GIVEN `FS` scheitert beim Platzschreiben mit einem Quota-Fehler, WHEN ein Platz geschrieben wird, THEN meldet der Spielstand den Status „Speicher voll“ mit Vorrang vor „Nicht gesichert“ (die Anzeige im Band prüft Story 038).
- [ ] **AC-36** GIVEN die Zustände Gesperrt und Laden gescheitert, WHEN der Kern Plätze oder Journal-Einträge verlangt, THEN zeigt das Protokoll 0 Schreibvorgänge, und der Export gelingt.

---

## Implementation Notes

- Der Status wird als Werte einer kleinen Aufzählung bereitgestellt (gesichert, nicht gesichert, Speicher voll, gesperrt, ohne Speicher); die Lesesicht für die Darstellung zieht daraus (ADR-0007, Presentation).
- Der Wiederholversuch beim Beanspruchen öffnet die Datenbank neu; ein zweiter Fehlschlag setzt L10 mit Ursache `beanspruchen_gescheitert`.

---

## Out of Scope

- Story 030: Ablehnung der Kommandos durch den Kern.
- Story 038, 039: Anzeige.

---

## Files

- `src/spielstand/spielstand.gd`
- `src/spielstand/speicher_status.gd`
- `tests/integration/spielstand/spielstand_zustaende_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_zustaende_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-016-export-lwex.md`
- Unlocks: Story 030, 035, 038
