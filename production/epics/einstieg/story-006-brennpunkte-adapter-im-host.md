# Story 006: Brennpunkte-Adapter im Host verdrahten

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`; Befunde B10 und B29)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 9: Teil 2 wartet auf den ersten echten Brennpunkt); `design/gdd/brennpunkte-und-massnahmen.md` (Quellen der Brennpunkte)
**Requirement**: `TR-einstieg-009` (nur der Teil „Brennpunkte“ der Startbedingung; die Wartezeit aus dem Nachweis bleibt in Story 009)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B10 (`brennpunkte/020`): Die Register-Adapter `BrennpunkteQuellenRegister` und `BrennpunktKatalogSichtenRegister` sind nirgends verdrahtet; außerhalb von `src/systeme/brennpunkte/` nutzt kein Code sie, die Fracht-Teile sind ungetestet, und `takt_teile` ist leer. Befund B29: Takt-Brennpunkt mit Schwere 0. Beide hängen am Epic Einstieg, weil der Host erst nach Story 001 Systeme startet (`production/sprints/sprint-020-td-befunde.md`, Teil 3).

**ADR Governing Implementation**: ADR-0005 §3 und §8 (Register-Adapter lesen über das `LesesichtRegister` des Verlaufs); ADR-0003 §2 (Host verdrahtet)
**ADR Decision Summary**: Ein Adapter liest bei jedem Aufruf die Lesesichten des Verlaufs, dem das Register gehört (Hauptverlauf oder `KernFork`), speichert nichts zwischen und schreibt nichts. Fehlt eine Sicht, liefern die Lesungen leere Werte, nie einen Fehler. Der Host baut die Verdrahtung beim Start.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Engine-API; headless.

---

## Acceptance Criteria

- [ ] **AC-1 Verdrahtung.** Nach dem Produktionsstart (Story 001) hält Brennpunkte einen `BrennpunkteQuellenRegister` und einen `BrennpunktKatalogSichtenRegister` über dem `LesesichtRegister` des Hauptverlaufs; ein Fork erhält Adapter über seinem eigenen Register.
- [ ] **AC-2 Fracht-Teile.** Ein Integrationstest mit echten Systemen erzeugt wartende Fracht über der Schwelle und belegt, dass die Brennpunkt-Liste einen Fracht-Brennpunkt mit Schwere größer 0 trägt.
- [ ] **AC-3 Takt-Teile (B29).** `takt_teile` ist bei einer Linie mit Taktproblem nicht leer, und der Takt-Brennpunkt hat Schwere größer 0. Braucht das eine Erweiterung von `LinienSicht` (Stufe, Bezugsklasse) im Liniennetz, hält die Story an und meldet, statt in `src/systeme/liniennetz/` zu schreiben.

---

## Implementation Notes

- Die Story schreibt nicht in fremde Systeme (`src/systeme/liniennetz`, `fracht`, `schiffe`); Befund B10 nennt die fehlende Stufe in `LinienSicht`. Ist sie nötig, wird daraus eine Liniennetz-Story.
- Der Einstieg liest die Liste später nur über `LesesichtPort` (Manifest Presentation), nie über das Register.

---

## Out of Scope

- Startbedingung von Teil 2 (Story 009)
- Darstellung der Brennpunkte (Karte, Entscheidungs-Oberfläche)

---

## Files

- `src/host/host_start.gd` bzw. `src/host/host.gd` (Verdrahtung der Adapter)
- `tests/integration/einstieg/einstieg_brennpunkte_adapter_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_brennpunkte_adapter_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`, `production/epics/brennpunkte/story-020-adapter-auf-echte-lesesichten.md` (Complete)
- Unlocks: Story 009
