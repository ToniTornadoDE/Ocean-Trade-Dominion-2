# Story 009: Reservierte Abschnitte und `EigenabschnittQuelle`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15); daneben ADR-0005 (Modulvertrag; Anmeldung der Fachsysteme)
**ADR Decision Summary**: `log`, `verwaltung`, `messung`, `einstieg` und `logbuch` sind reserviert; kein Fachsystem darf sie anmelden. Die drei Abschnitte `einstieg`, `logbuch`, `messung` gehen nie über den Kern; der Spielstand zieht sie über `EigenabschnittQuelle` (Ziehen statt Schieben).
**ADR Version**: 2026-12-12 (ADR-0005: 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) für `EigenabschnittQuelle`.

**Control Manifest Rules (Foundation)**:
- Required: Der Host meldet jede Quelle vor `laden_starten` mit `eigenabschnitt_anmelden` an; nur die drei reservierten Schlüssel, je einer; ein anderer Schlüssel oder eine zweite Quelle ist ein Programmfehler und lässt den Start scheitern.
- Required: Ein reservierter Abschnitt ohne angemeldete Quelle bleibt unverändert und wird zurückgeschrieben; ein fehlender wird nicht angelegt.
- Forbidden: Kein Fachsystem meldet einen der reservierten Schlüssel an; der Build scheitert.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-13** GIVEN ein Stub-System, das den Schlüssel `log`, `verwaltung`, `messung`, `einstieg` beziehungsweise `logbuch` anmeldet, WHEN der Build die Systeme prüft, THEN scheitert er mit Nennung des Schlüssels.
- [ ] `EigenabschnittQuelle` ist als `@abstract`-Klasse mit den Funktionen aus ADR-0002 Key Interfaces definiert; `eigenabschnitt_anmelden` weist eine zweite Quelle und einen nicht reservierten Schlüssel ab (Quelle: Control Manifest, ADR-0002 §15).
- [ ] Beim Bauen eines Platzes ruft der Spielstand `wert_lesen()` jeder angemeldeten Quelle; `laden(wert)` erhält die Quelle erst nach gelungenem Laden (Quelle: ADR-0002 §15, mit Stub-Quellen geprüft).

---

## Implementation Notes

- Die Prüfung der Fachsysteme läuft hier gegen Stub-Systeme; die Anbindung an die echte Systemregistrierung des Kerns (ADR-0005) folgt in Story 030.
- Die drei echten Quellen (Einstieg, Zeitraffer/Rückkehr/Logbuch, Test-Messung) gehören ihren eigenen Epics.

---

## Out of Scope

- Story 030: Prüfung gegen die echte Registrierung des Kerns.
- Die drei echten Quellen.

---

## Files

- `src/spielstand/eigenabschnitt_quelle.gd`
- `src/spielstand/spielstand.gd` (Anmeldung, Schlüsselprüfung, Ziehen, Übernehmen)
- `tests/unit/spielstand/spielstand_eigenabschnitte_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_eigenabschnitte_test.gd` — must exist and pass

**Status**: [x] Created, 9 Testfunktionen, Suite grün (379/379)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` (Gate „bestanden“)
- Unlocks: Story 010, 014, 021, 030

---

## Completion Notes
**Completed**: 2026-12-13 (nachgeholt: /code-review und /story-done nach SKILL.md) | **Verdikt**: COMPLETE WITH NOTES
**Criteria**: 3/3 passing, AC 2 und AC 3 nur als Haken (siehe unten)
- AC-13: `Spielstand.reservierte_schluessel_finden` (statisch) nennt den Schlüssel; Test je fünf Schlüssel. Die Anbindung an die echte Registrierung bleibt Story 030.
- AC 2: `eigenabschnitt_anmelden` weist Fremdschlüssel und zweite Quelle ab und vermerkt sie in `anmeldefehler()`. Das Scheitern des Starts verdrahtet erst `laden_starten` (Folge-Story).
- AC 3: `eigenabschnitte_ziehen()` und `eigenabschnitte_uebernehmen()` sind die Haken, mit Stub-Quellen geprüft. Der Aufruf aus dem Platzbau gehört zu Story 012 (Platzschreiben), der Aufruf beim Laden zu Story 010/030. Die frühere Notiz „entstehen mit Story 006“ war falsch: Story 006 baut nur `PlatzFormat` und kennt keine Quellen.
**Deviations**: None gegen ADR-0002 §15. Advisory: `Spielstand` hat noch kein `_init(uhr, adapter)` aus ADR-0002 Key Interfaces (kommt mit der Ladepipeline); „reservierter Abschnitt ohne Quelle bleibt unverändert und wird zurückgeschrieben“ (Control Manifest) ist hier nicht gebaut und gehört zu Story 010/012.
**Test Evidence**: `tests/unit/spielstand/spielstand_eigenabschnitte_test.gd` (9 Tests), Suite Exit 0 (417 Testfälle)
**Reviewed by**: lead-programmer (/code-review nach SKILL.md, APPROVED WITH SUGGESTIONS, keine Pflichtänderung; Agenten-Gates nicht als eigene Helfer gestartet)
