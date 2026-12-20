# Story 022: Die Forks eines Laufs werden nach `lauf_verwerfen` und nach dem Abschluss frei

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt aus dem Befund zu simulationskern/068 AC-2)

## Context

**GDD**: `design/gdd/prognose.md` (Lauf und Abschluss geben ihre Forks frei), `design/gdd/simulationskern.md` (Forks)
**Requirement**: `TR-prognose-*` zu Lauf und Abschluss (bei `/story-readiness` aus `docs/architecture/tr-registry.yaml` nachtragen)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund aus simulationskern/068 AC-2 (2026-12-20): Nach dem Fix in `kern_fork.gd` werden Forks aus `kern.fork()` frei. Die Forks eines Prognose-Laufs leben dagegen weiter, auch nach `lauf_verwerfen`: Nach `bild()` ohne Messung wird der `Lauf` frei, seine 4 Forks nicht; nach einer Messung (`erreicht >= 1`) bleibt auch der `Lauf` selbst am Leben. Nach der Annahme eines Kandidaten leben alle 4 Forks statt 2. Der Halter liegt also in der Prognose. Verdächtig sind `Prognose.Lauf` mit den Adaptern `brennpunkte` und `kandidaten_brennpunkte` (aus `_fork_fabrik`), die Wert-Quellen `PrognoseWertQuelle` und `PrognoseWirtschaftQuelle` (aus `quelle_fabrik`) und der vorbestehende Zyklus Prognose → `_rechner` → `_prognose` in `src/systeme/prognose/prognose_lauf_rechner.gd:16`. Folge: Jeder Lauf und jeder Abschluss hinterlässt Forks im Speicher (Leck je Lauf), und prognose/013 AC-1 „Forks freigegeben“ ist nur über die Prognose-Sicht belegt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (Forks der Prognose); ADR-0005: Fachsystem-Modulvertrag (Systeme im Fork, §3 Lesesichten werden nicht gehalten)
**ADR Decision Summary**: Die Prognose rechnet in Forks des Kerns; ein verworfener Lauf und ein beendeter Abschluss halten ihre Forks nicht weiter. Lesesichten gelten nur für den laufenden Aufruf.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `RefCounted`-Zyklen werden in Godot nicht eingesammelt; `WeakRef.get_ref()` ist der Nachweis der Freigabe.

**Control Manifest Rules (Feature)**:
- Required: Lesesichten werden nicht über den Aufruf hinaus gehalten (ADR-0005 §3).

---

## Acceptance Criteria

- [ ] **AC-1 `lauf_verwerfen` gibt frei.** GIVEN ein Lauf mit 4 Forks, einmal ohne Messung und einmal nach einer Messung (`erreicht >= 1`), WHEN `lauf_verwerfen` gerufen wird und der Test alle eigenen Verweise löst, THEN liefern `WeakRef`s auf alle 4 Forks und auf den `Lauf` `null`.
- [ ] **AC-2 Annahme und Abschluss (aus simulationskern/068 AC-2).** GIVEN zwei Kandidaten mit je 2 Forks, WHEN ein Kandidat angenommen wird, THEN sind die Forks des anderen Kandidaten frei; nach dem Ende des Abschlusses sind auch die Forks des angenommenen Kandidaten frei.
- [ ] **AC-3 Umstellung des Abschluss-Tests.** `tests/integration/prognose/prognose_abschluss_test.gd` belegt AC-1 von prognose/013 („Forks freigegeben“) mit `WeakRef` statt über die Prognose-Sicht.
- [ ] **AC-4 Halter benannt.** Die Completion Notes nennen den Halter (oder die Halter) mit Datei und Zeile, und der Zyklus in `prognose_lauf_rechner.gd:16` ist aufgelöst oder als nicht ursächlich belegt.
- [ ] **AC-5 Verhalten gleich.** Ergebnisse und Determinismus der Prognose bleiben gleich: Die Suiten `tests/unit/prognose` und `tests/integration/prognose` sind grün, mit Ausnahme der vor dieser Story schon roten Fälle, die die Completion Notes einzeln nennen.

---

## Implementation Notes

- Vorzug wie in simulationskern/068: Den Zyklus über schwache Rückverweise oder über das Halten von Teilen statt des Ganzen auflösen, damit kein ausdrückliches Freigeben vergessen werden kann.
- Fallstrick aus simulationskern/068: Ein `assert_object(fork)` vor dem `WeakRef`-Check hält selbst eine Referenz und täuscht ein Leck vor.
- Bekannt rot vor dieser Story: `tests/integration/prognose/prognose_lauf_reihum_test.gd` (3 Fälle, laut simulationskern/068 auch mit altem `kern_fork.gd` rot).

---

## Out of Scope

- `src/kern/kern_fork.gd`: in simulationskern/068 erledigt.

---

## Files

- `src/systeme/prognose/prognose.gd` (`Lauf`, `_fork_fabrik`, `quelle_fabrik`)
- `src/systeme/prognose/prognose_lauf_rechner.gd`
- Wert-Quellen `PrognoseWertQuelle`, `PrognoseWirtschaftQuelle` in `src/systeme/prognose/`
- `tests/integration/prognose/prognose_fork_freigabe_test.gd` (neu)
- `tests/integration/prognose/prognose_abschluss_test.gd` (AC-1 auf `WeakRef` umgestellt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_fork_freigabe_test.gd` und der umgestellte `prognose_abschluss_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-020-messwert-im-echten-fork.md`, `production/epics/simulationskern/story-068-kernfork-ohne-referenzzyklus.md`
- Unlocks: None
