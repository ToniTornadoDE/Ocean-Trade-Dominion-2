# Story 011: Testsysteme und KI-Stub

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Einleitung: „Testsysteme, KI-Stub“ im Standardszenario `SZ`)
**Requirement**: `TR-kern-002`, `TR-kern-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Kern-Tests laufen nicht gegen die echten Fachsysteme (die kommen in eigenen Epics), sondern gegen kleine Testsysteme, die den Vertrag `Fachsystem` erfüllen: ein System, das Ereignisse bei vorgegebenen Zeiten plant, eines, das Kommandos annimmt oder ablehnt, und ein KI-Stub, der Kommandos aus Ereignissen sendet und auf einen Eingriff reagieren kann. Es gibt kein GDD-AC für die Testsysteme.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, Key Interfaces); Testgerüst: ADR-0008 §3
**ADR Decision Summary**: Fachsysteme erben von `Fachsystem` und liefern Schlüssel, Version, Abschnitt, Kopie, Ereignisarten, Kommandoarten, Prüfung, Anwendung und Ereignisbehandlung. Fakes und Testsysteme liegen unter `tests/support/`.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Konkrete Unterklassen von `@abstract Fachsystem`; typisierte Rückgaben mit explizitem `return` (4.7). Kein `Dictionary`-Durchlauf im Zustand der Testsysteme.

**Control Manifest Rules (this layer)**:
- Required: Testsysteme belegen die Stellen der Systemordnung (Story 008) und liefern Zustand je Schlüssel mit Version
- Required: Test-Fixtures nutzen Konstantendateien oder Fabrikfunktionen, keine eingestreuten Magic Numbers
- Forbidden: Seams außerhalb einer eigenen `<System>Seams`-Klasse

---

## Acceptance Criteria

*Aus ADR-0005 und ADR-0008 (kein GDD-AC für die Testsysteme):*

- [ ] Ein `TestSystemTermine` plant Ereignisse bei Zeiten, die der Test vorgibt, und schreibt/liest einen Abschnitt mit Schlüssel und Version über den Wertbaum.
- [ ] Ein `TestSystemKommandos` lehnt Kommando A mit einem Grund ab, nimmt B an und liefert eine `Wirkung`.
- [ ] Ein `KiStub` sendet höchstens ein Kommando je Zug mit Eingriffs-ID 0 und kann so eingestellt werden, dass er auf einen Eingriff reagiert.
- [ ] Alle Testsysteme lassen sich über `Kern.modul_registrieren` in Systemordnung anmelden; fehlende Stellen füllen Leerstubs.

---

## Implementation Notes

- Leerstubs für die Ordnungsstellen, die der jeweilige Test nicht braucht, liefert eine Fabrikfunktion `testsysteme_alle()`.
- Die Testsysteme sind eigene konkrete Klassen, kein `mock()` auf `Fachsystem`.
- Der Fehlerzähler der Testsysteme (`fehlerzaehler()`) ist einstellbar, damit Tests „erwartet_fehler“ prüfen können (ADR-0008 §4).

---

## Out of Scope

- Story 012: das Standardszenario `SZ` selbst
- Fachsystem-Epics: die echten Systeme

---

## Files

- `tests/support/testsysteme/test_system_basis.gd`
- `tests/support/testsysteme/test_system_termine.gd`
- `tests/support/testsysteme/test_system_kommandos.gd`
- `tests/support/testsysteme/ki_stub.gd`
- `tests/support/testsysteme/testsysteme_fabrik.gd`
- `tests/unit/simulationskern/simulationskern_testsysteme_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_testsysteme_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-009-fakes-uhr-scheibe-sichtbarkeit.md`
- Unlocks: `story-012-sz-standardszenario-fixture.md`, `story-017-terminkalender-und-sekundengrenze.md`, `story-018-kommando-log-und-annahme.md`, `story-033-kontrollverlauf-regel-17.md`, `story-042-welt-gruenden.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing (`simulationskern_testsysteme_test.gd`, Suite grün)
**Deviations**: Advisory: Überschreibungen ohne Doc-Kommentar (erben von `Fachsystem`). Die Fabrik prüft Vorgaben nur per `assert`. Der Review-Helfer der Engine-Spezialisten lief nicht.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_testsysteme_test.gd`
**Reviewed by**: lead-programmer (manuelles /code-review: APPROVED WITH SUGGESTIONS, ohne Engine-Helfer)

## Calls beyond the design
- KI-Stub-Besitzer 2 (`ki_stub.gd`, `BESITZER`; GDD: KI-Reedereien 2 bis 4) und die Kommandoarten `test_ki_standard`/`test_ki_reaktion` · kept 2026-12-13
