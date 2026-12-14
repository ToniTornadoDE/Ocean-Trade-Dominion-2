# Story 020: `ladung_abgeben` und Ablieferung

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 7 und 10; AC-31, AC-32, AC-34, AC-35, AC-38)
**Requirement**: `TR-fracht-007`, `TR-fracht-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut `ladung_abgeben(hafen, posten)`: Am Zielhafen meldet Fracht die Ablieferung synchron als `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` an Wirtschaft und Abrechnung, zählt die TEU und entfernt die Ladung. Sonst wartet sie am Hafen mit `warten_seit` = jetzt; hat der Besitzer von dort keinen Weg, wird sie Welt-Ladung. Unbekannte Posten zählen im Fehlerzähler F.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Schiffe → Fracht, Fracht → Wirtschaft `fracht_abgeliefert`)
**ADR Decision Summary**: Synchroner Fachaufruf mit Wirkung; die Meldung an Wirtschaft trägt keine Tags und läuft über die API von Wirtschaft. Fehlaufrufe lassen den Zustand unverändert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Meldung an Wirtschaft nur über `WirtschaftApi`; F über den Fehlerzähler von Fracht
- Forbidden: Tags in der Meldung; konkrete Klasse von Wirtschaft
- Guardrail: Keine Ereignisse durch den Aufruf

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-31** GIVEN ein Posten von Besitzer 1 (`herkunft` 1, `ziel` 3, 30 TEU), WHEN `ladung_abgeben(3, posten)` kommt, THEN protokolliert `WA-Double` genau einmal `fracht_abgeliefert(1, 1, 3, 30)`, die Ladung existiert nicht mehr, und der Zähler abgelieferter TEU von Besitzer 1 steigt um 30.
- [x] **AC-32 und AC-34** Ein Posten von Besitzer 1 mit Ziel 5 und Ausstieg 3 wartet nach `ladung_abgeben(3, posten)` in Sekunde t an Hafen 3 mit `besitzer` 1 und `warten_seit` t, ohne Meldung; `ladung_holen(3, M, hin, 100)` liefert ihn. Ein Posten von Besitzer 2 mit Ziel 1 wartet nach `ladung_abgeben(5, posten)` mit `besitzer` 0 und `herkunft` 5, und die spätere Ablieferung in 1 meldet `fracht_abgeliefert(1, 5, 1, menge)`.
- [x] **AC-35 (abgeben)** GIVEN ein Posten mit unbekannter Kennung, F = 0 und P vor dem Aufruf, WHEN `ladung_abgeben` ihn liefert, THEN ist F danach 1, der Posten verworfen, sonst der Zustand unverändert.
- [x] **AC-38** GIVEN ein Posten unterwegs mit Ausstieg 3 und Ziel 5, WHEN während der Fahrt M aufgelöst und R = [3, 5] von Besitzer 1 angelegt wird, THEN bleibt der Ausstieg des Postens 3, die Ladung wartet nach `ladung_abgeben(3, posten)` mit `besitzer` 1, und ihr Wegplan nennt R `hin` mit Ausstieg 5 (150 sm statt Q mit 360 sm).

---

## Implementation Notes

- Maßgeblich ist der tatsächliche Hafen, nicht der Ausstieg des Postens.
- Der Zähler „heute je Besitzer und Zielhafen“ wird bei Ablieferung erhöht; Zurücksetzen macht Story 011.
- `fracht_abgeliefert` wird nur bei Ablieferung gerufen, nie beim Umladen.

---

## Out of Scope

- Story 021: `ladung_zurueck` und `warten_seit` bei Rückgabe
- Story 028: Umladen mit echten Systemen

---

## Files

- `src/systeme/fracht/laden.gd` (unverändert)
- `src/systeme/fracht/fracht.gd` (Rumpf `ladung_abgeben`, `wirtschaft_setzen`)
- `src/systeme/fracht/ablieferung.gd`
- `tests/unit/fracht/fracht_ladung_abgeben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ladung_abgeben_test.gd` — must exist and pass

**Status**: [x] erstellt, grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-016-besitz-rueckfall.md`, `production/epics/fracht/story-018-ladung-holen-grundablauf.md`; `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md` (`fracht_abgeliefert`)
- Unlocks: `production/epics/fracht/story-021-ladung-zurueck.md`, `production/epics/fracht/story-028-integration-umladen-und-konkurrenz.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `wirtschaft` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 4/4 passing (AC-31, AC-32 und AC-34, AC-35, AC-38), Test `tests/unit/fracht/fracht_ladung_abgeben_test.gd` (6 Tests); Gesamtsuite 2697 Tests, 0 Fehler, Exit 0
**Deviations**: ADVISORY: `fracht.gd` stand nicht in `## Files` (jetzt ergänzt). `apis_verdrahten` holt `WirtschaftApi` noch nicht: der Host meldet Wirtschaft nicht an, ein Fehlgriff im ApiRegister wäre ein Startfehler (brach 5 Tests). Verdrahtung offen, bis der Host Wirtschaft anmeldet; bis dahin gilt `Fracht.wirtschaft_setzen`.
**Test Evidence**: tests/unit/fracht/fracht_ladung_abgeben_test.gd
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt, kein Engine-Helper)

## Calls beyond the design
- Fehlerart `fracht_posten_unbekannt` (Schlüssel = Kennung), `fracht.gd` · kept 2026-12-14
- Bei Ablieferung zählt die Menge der Ladung, nicht `menge_teu` des Postens, `ablieferung.gd` · kept 2026-12-14
- Wartende Ladung setzt `lade_hafen` auf 0, `ablieferung.gd` · kept 2026-12-14
- Ein wartender Posten (nicht auf dem Schiff) zählt als unbekannt, `ablieferung.gd` · kept 2026-12-14
