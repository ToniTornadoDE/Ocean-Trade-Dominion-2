# Story 007: `KernEinstellungen`: Bauschalter `testbau` und `messbau`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria AC-02: kein `OS.has_feature` im Kern)
**Requirement**: `TR-kern-001` (headless, deterministisch; Kern kennt kein Feature-Tag)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern erfährt nur über ein Objekt `KernEinstellungen`, ob ein Testbau oder Messbau läuft. Host oder Testgerüst erzeugen es, übergeben es an `Kern._init` und an die Fachsysteme; danach wird es nur gelesen. Es gibt kein GDD-Kriterium dafür; die Kriterien stammen aus ADR-0001 (Re-Review R2) und dem Manifest.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1, Key Interfaces); ADR-0008 §6 und §7 für die Bedeutung der Schalter
**ADR Decision Summary**: `testbau` und `messbau` sind Felder eines unveränderlichen Einstellungsobjekts; beide zugleich sind ein Programmfehler, und der Start scheitert. `OS.has_feature` ist im Kern verboten.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. „Start scheitert“ heißt: `Kern._init` meldet den Fehler über einen definierten Fehlerweg (Programmfehler, `push_error` im Host-Teil nicht im Kern); der Test prüft den Rückgabe- oder Fehlerzustand, nicht einen Absturz des Testläufers.

**Control Manifest Rules (this layer)**:
- Required: Nur `KernEinstellungen` sagt dem Kern, ob Testbau oder Messbau läuft
- Required: `testbau` setzt nur das Testgerüst; der Host übergibt `testbau` immer als `false`
- Forbidden: `OS.has_feature` im Kern; Änderung der Werte nach dem Start

---

## Acceptance Criteria

*Aus ADR-0001 Key Interfaces und Manifest (kein GDD-AC vorhanden, siehe Context):*

- [ ] GIVEN `testbau = true` und `messbau = true`, WHEN `Kern` gebaut wird, THEN scheitert der Start mit einem Programmfehler und es entsteht kein lauffähiger Kern.
- [ ] GIVEN jeweils nur `testbau` oder nur `messbau` oder keiner gesetzt, WHEN `Kern` gebaut wird, THEN startet er und gibt die Werte unverändert an Fachsysteme weiter.
- [ ] GIVEN ein gebautes Einstellungsobjekt, WHEN nach dem Start ein Wert geändert werden soll, THEN schlägt die Änderung fehl oder ist wirkungslos (nur lesbar nach dem Start).

---

## Implementation Notes

- Datei und Felder laut Key Interfaces: `src/kern/kern_einstellungen.gd`, `var testbau: bool = false`, `var messbau: bool = false`.
- „Nur lesbar nach dem Start“: eine `einfrieren()`-Methode, die `Kern._init` ruft, oder Setter, die nach dem Einfrieren ablehnen. Wähle eine der beiden und halte sie in einem Doc-Kommentar fest.
- Die Seams hinter `testbau` (Invariantenprüfung, Prüfsummenvergleich vor und nach `kommando_pruefen`) sind Sache der Stories, die sie brauchen.

---

## Out of Scope

- Story 013: Verdrahtung in `Kern._init`
- Host-Epic: Erzeugen aus `OS.has_feature("messbau")`

---

## Files

- `src/kern/kern_einstellungen.gd`
- `src/kern/kern.gd` (nur `_init` und `einstellungen()`)
- `tests/unit/simulationskern/simulationskern_kern_einstellungen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_kern_einstellungen_test.gd` — must exist and pass

**Status**: [x] tests/unit/simulationskern/simulationskern_kern_einstellungen_test.gd vorhanden, Suite grün

---

## Dependencies

- Depends on: None
- Unlocks: `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-013-spielzeit-und-zielzeit.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (deferred: none)
**Deviations**: ADVISORY, Abweichung von Out of Scope: `Kern._init` friert die Einstellungen ein, meldet beide Schalter als Startfehler und `Kern.einstellungen()` gibt sie heraus (`src/kern/kern.gd`). Die Story-Kriterien nennen den Kern; Story 013 übernimmt und erweitert diese Verdrahtung. `src/kern/kern.gd` stand nicht unter Files.
**Test Evidence**: tests/unit/simulationskern/simulationskern_kern_einstellungen_test.gd; `bash tools/ci/run-tests.sh` Exit 0 (295 Testfälle)
**Reviewed by**: self, no independent review (Code-Review durch den Lead-Programmierer-Lauf, 2026-12-13)

## Calls beyond the design
- Kept: Einfrieren über Setter, die nach `einfrieren()` still verwerfen (`src/kern/kern_einstellungen.gd`). · kept 2026-12-13
