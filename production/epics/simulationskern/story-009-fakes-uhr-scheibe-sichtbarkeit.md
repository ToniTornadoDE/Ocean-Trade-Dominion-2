# Story 009: Fakes `FakeUhr`, `FakeScheibe`, `FakeSichtbarkeit`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Einleitung: Fake-Uhr, Fake-Sichtbarkeit; AC-01, AC-24, AC-25, AC-26, AC-30)
**Requirement**: `TR-kern-001` (Zeit nur von der injizierten Uhr); mitgedeckt `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Fast jede Story dieses Epics testet gegen diese Fakes. Kein anderes Epic baut sie (geprüft: `production/epics/spielstand`, `host`, `weltdaten` nennen sie nicht als Bauziel). Der Fake-Speicher folgt in Story 010. Es gibt kein GDD-AC für die Fakes selbst; ADR-0008 §3 verlangt einen Unit-Test je Modus.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§3 Fake-Host)
**ADR Decision Summary**: Die Fakes leben in `tests/support/fakes/` und erben von den Port-Basisklassen. `FakeScheibe` arbeitet ereigniszählend, nicht zeitmessend; die Fakes sind selbst getestet.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fakes sind konkrete Unterklassen von `@abstract`-Ports; `mock()` oder `spy()` sind auf den konkreten Fake erlaubt, nie auf die Basisklasse (Parse Error). Keine echte Uhr in `FakeScheibe`.

**Control Manifest Rules (this layer)**:
- Required: `FakeUhr`, `FakeScheibe`, `FakeSichtbarkeit` liegen in `tests/support/fakes/`; jeder Fake ist selbst getestet
- Forbidden: zeitmessende Fake-Scheibe mit echter Uhr
- Forbidden: Unit-Tests berühren `Time` oder `OS`

---

## Acceptance Criteria

*Aus ADR-0008 §3 (kein GDD-AC für die Fakes selbst):*

- [ ] `FakeUhr` liefert eine vom Test gesetzte ganzzahlige Sekunde und springt vorwärts, rückwärts und auf ungültige Werte (−1 und 2^33).
- [ ] `FakeScheibe.messen_us()` liefert eine virtuelle Zeit, die je Aufruf oder je Ereignis um einen gesetzten Betrag wächst; `budget_us()` liefert einen festen Wert; `gedrosselt()` ist einstellbar. Zwei Läufe mit gleicher Einstellung enden an denselben Ereignissen.
- [ ] `FakeSichtbarkeit` speist „sichtbar“ und „versteckt“ in den Kern ein, ohne Host.
- [ ] Jeder der drei Fakes hat mindestens einen Unit-Test je Modus.

---

## Implementation Notes

- Die Form des Einspeisens der Sichtbarkeit legt ADR-0003 §6 fest (`Kern.sichtbarkeit_setzen(bool)`); der Fake ruft diese Methode.
- Die Schwellen (`c_max_us`, Budgets) liest ein Test aus der Klasse-B-Datei, nie aus einer Konstante im Fake.
- Tests dieser Story selbst bleiben deterministisch: kein `Time`, keine Dateizugriffe.

---

## Out of Scope

- Story 010: `FakeSpeicher`
- Host-Epic: echte `HostUhr` und `HostScheiben`

---

## Files

- `tests/support/fakes/fake_uhr.gd`
- `tests/support/fakes/fake_scheibe.gd`
- `tests/support/fakes/fake_sichtbarkeit.gd`
- `tests/unit/simulationskern/simulationskern_fakes_uhr_scheibe_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_fakes_uhr_scheibe_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-005-ports-uhr-scheibe-speicher.md`
- Unlocks: `story-011-testsysteme-und-ki-stub.md`, `story-013-spielzeit-und-zielzeit.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-028-journal-frist-und-sichern-haengt.md`, `story-039-rangfolge-der-rechenarbeit.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing (Unit-Tests in `simulationskern_fakes_uhr_scheibe_test.gd`, Suite grün)
**Deviations**: Advisory: Die Fakes tragen keine Doc-Kommentare an den Port-Überschreibungen (erbt von der Basis). Der Review-Helfer der Engine-Spezialisten lief nicht; das Review machte der Lead Programmer selbst.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_fakes_uhr_scheibe_test.gd`
**Reviewed by**: lead-programmer (manuelles /code-review: APPROVED WITH SUGGESTIONS, ohne Engine-Helfer)

## Calls beyond the design
- Standardwerte `FakeScheibe`: Budget 8667 µs, 100 µs je Aufruf (`tests/support/fakes/fake_scheibe.gd`; das ADR-Beispiel nennt dieselben Zahlen) · kept 2026-12-13
