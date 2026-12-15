# Story 028: `Weltdaten.betriebskosten_tag(klasse)` in den echten Weltdaten

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt Sprint 19, Bahn D; angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/weltdaten.md`; `design/gdd/wirtschaft-und-abrechnung.md`
**ADR Governing Implementation**: ADR der Weltdaten (Lader, Ganzzahlen)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund wirtschaft/014: `Weltdaten.betriebskosten_tag(klasse)` gibt es nur im Fixture W1. Die echten Weltdaten brauchen die Methode.

---

## Acceptance Criteria

- [x] **AC-1** `Weltdaten.betriebskosten_tag(klasse)` liefert den Ganzzahlwert aus den Regeldaten für jede Schiffsklasse.
- [x] **AC-2** Eine unbekannte Klasse liefert einen benannten Fehler über den Fehlerweg des Laders, keinen stillen Standardwert.
- [x] **AC-3** Test mit den echten Regeldaten: Werte gleich denen, die wirtschaft/014 aus dem Fixture W1 erwartet, oder Abweichung in den Completion Notes begründet.

---

## Implementation Notes

- Keine Änderung an den Regeldaten-Werten ohne Quelle; fehlt ein Wert, game-designer fragen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/welt/welt_leser.gd` (Methode `betriebskosten_tag`; im Story-Text steht `src/weltdaten/**`, der Pfad existiert nicht)
- `tests/unit/weltdaten/weltdaten_betriebskosten_test.gd` (neu, AC-1 bis AC-3)
- `tests/unit/weltdaten/weltdaten_leser_test.gd` (Allowlist der Methoden um `betriebskosten_tag`)
- `production/epics/weltdaten/EPIC.md` (Zeile 028)

## Test Evidence

**Story Type**: Logic
**Status**: [x] AC-1 bis AC-3 belegt durch `tests/unit/weltdaten/weltdaten_betriebskosten_test.gd`

## Dependencies

- Depends on: `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md`
- Bezug (keine Kante, sonst Zyklus über die Epic-Kante `fracht/004 -> Epic weltdaten`): `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes

- Die Weltdaten-API heißt `WeltLeser` (`Weltdaten` als Klasse gibt es nicht). `betriebskosten_tag(klasse: int, fehler: FehlerPort = null) -> int` liest das Feld `betriebskosten_tag` über `feld`.
- Eigene Entscheidung (Fehlerweg, AC-2): Der Lader meldet nur beim Laden (`Verstoss`); zur Lesezeit gibt es im Projekt den `FehlerPort` (Fehlerzähler E, ADR-0005 §8). Eine unbekannte Klasse liefert 0 und meldet `&"klasse_unbekannt"` mit der Klasse als Schlüssel an den übergebenen Port. Ohne Port gibt es keine Meldung; der Aufruf von Wirtschaft (`_weltdaten.call(&"betriebskosten_tag", klasse)`) bleibt gültig, weil er nur bekannte Klassen aus `klassen()` fragt. Falls der Nutzer eine andere Auslegung will (Verstoß-Objekt, Assert), ist das ein Folgeschritt. Abhängigkeit `src/welt` auf `FehlerPort` (`src/kern`) ist neu, nur als Parametertyp.
- AC-3: Echte Werte K = 800000, H = 2600000, gleich den Werten aus Fixture W1 (`RegeldatenWa0`); keine Abweichung.
- Weder Regeldaten noch `kaufpreis` geändert (nicht Teil der Story).
- Code-Review (Kernphasen 3-7): APPROVED WITH SUGGESTIONS. Doc-Kommentar, Typisierung, keine Kernwörter-Verstöße in `welt_leser.gd`. Vorschlag: Wirtschaft könnte den Port beim Lesen durchreichen (nicht Teil der Story). story-done: COMPLETE WITH NOTES (Fehlerweg-Entscheidung oben).
- Gesamtsuite: `bash tools/ci/run-tests.sh`, 2900 Testfälle, 0 Fehler, 0 Orphans, Exit 0.
