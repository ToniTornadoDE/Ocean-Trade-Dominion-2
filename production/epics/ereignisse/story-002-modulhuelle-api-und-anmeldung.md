# Story 002: Modulhülle, Ereignisarten und Anmeldung beim Kern

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 2; Interactions with Other Systems; AC-9)
**Requirement**: `TR-ereignisse-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern als Unterklasse von `Fachsystem` mit dem Schlüssel `ereignisse` auf, an letzter Stelle der Systemordnung. Es meldet die drei Ereignisarten `ereignis_planen`, `ereignis_beginn` und `ereignis_ende` nur mit Namen an; IDs und Phasen stehen in der Regeldatei der Ereignisarten. Über `apis_verdrahten` holt es die `FrachtApi` für `nachfrage_faktor`. Diese Story baut die Hülle mit Rümpfen; die Wirkung folgt in Story 007 und 008.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §5, §8)
**ADR Decision Summary**: `@abstract`-Basisklasse `Fachsystem`, Registrierung über `Kern.modul_registrieren`, zweiphasige Verdrahtung über `ApiRegister`, Ereignisarten nur mit Namen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (seit 4.5) in eigener Zeile vor `class_name`; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

**Control Manifest Rules (this layer)**:
- Required: Erbt von `Fachsystem`; Verdrahtung nur in `apis_verdrahten(register)`; nur `*Api`-Typen anderer Systeme nennen
- Forbidden: Ereignisart-IDs und Phasen im Code; Signale, `call_deferred`, Autoloads; `OS`, `Time`, `Engine`, `Node`
- Guardrail: keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-9** GIVEN die Registrierung der Ereignisarten im Kern, WHEN sie gelesen wird, THEN hat `ereignis_planen` Phase 3, `ereignis_beginn` und `ereignis_ende` haben Phase 4.

---

## Implementation Notes

- `kommandoarten()` ist leer: Ereignisse besitzt keine Kommandoart.
- `fehlerzaehler()` liefert den eigenen Zähler F (ADR-0005 §13); F geht nie über `Kern.fehler_melden` in E.
- Die Regeldatei der Ereignisarten erhält die drei Einträge mit IDs und Phasen (Manifest: ID-Block `ereignis_*`).
- Ein Test registriert das Modul im Testgerüst und prüft, dass der Start mit belegter Stelle `ereignisse` gelingt.

---

## Out of Scope

- Story 006: Zustandsabschnitt
- Story 007: Weltplan und Planen
- Story 008: Beginn und Ende mit `nachfrage_faktor`

---

## Files

- `src/systeme/ereignisse/ereignisse.gd`
- `src/systeme/ereignisse/ereignisse_api.gd`
- `assets/data/` (Regeldatei der Ereignisarten, drei Einträge)
- `tests/unit/ereignisse/ereignisse_anmeldung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_anmeldung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/ereignisse/story-001-regeldaten-laden-und-pruefen.md`
- Unlocks: `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`
