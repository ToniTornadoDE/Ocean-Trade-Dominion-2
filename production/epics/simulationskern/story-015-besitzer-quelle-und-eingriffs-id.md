# Story 015: Besitzer, `quelle` und Eingriffs-ID

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 15 und 16; Edge Cases „Wert verlässt Bereich“, „Entität ohne gültigen Besitzer“)
**Requirement**: `TR-kern-004`, `TR-kern-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jedes Objekt hat einen Besitzer; Stammobjekte tragen eine `quelle = besitzer · 2^23 + laufnummer`. Bit 22 der Laufnummer trennt zwei Zähler je Besitzer: Bereich 0 für Spielerkommandos, Bereich 1 für KI, Ereignisse und Startzustand. Eingriffe erhalten eine ID von 1 bis 2^32−1, nur im Kommando, im Log und im Nachweis-Eintrag.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 5); IDs: ADR-0005 §6
**ADR Decision Summary**: Besitzer und `quelle` sind stabile, nie wiederverwendete IDs im Zustand; Kausal-Tag-Listen entfallen im MVP, die Eingriffs-ID steht nur in Kommando, Log und Nachweis-Eintrag.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Alle IDs sind `int` im Bereich 0 bis 2^31−1 (`quelle`) beziehungsweise 1 bis 2^32−1 (Eingriff). Zähler je Besitzer liegen in sortierten Arrays, nicht in einer `Dictionary`-Iteration.

**Control Manifest Rules (this layer)**:
- Required: Besitzer 0 bis 255, 0 ist die Welt; Laufnummer 0 bis 2^23−1; eine ID wird nie wiederverwendet
- Required: Die letzte Laufnummer 2^23−1 jedes Besitzers ab 1 ist dem Konto vorbehalten
- Forbidden: Tag-Listen an Ereignissen, Abfahrten, Ladungen und Buchungen

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-22** GIVEN Eingriff X löst Abfahrt, Ladung und Buchung aus, WHEN die Kette läuft, THEN steht die Eingriffs-ID von X nur im Kommando und im Log, Abfahrt, Ladung und Buchung tragen keine Eingriffs-ID, jedes Objekt hat einen Besitzer, und der Zustand führt geteilte Welt und Besitz getrennt.
- [ ] **AC-23** GIVEN eine Entität ohne gültigen Besitzer, WHEN sie angelegt werden soll, THEN existiert sie danach nicht, und E steigt um 1.
- [ ] **AC-56** GIVEN Besitzer 255 und Laufnummer 2^23−1, WHEN die `quelle` gebildet wird, THEN ist sie 2^31−1; ein weiteres Stammobjekt dieses Besitzers aus einem Ereignis wird nicht angelegt, und E steigt um 1; ein Stammobjekt aus einem Spielerkommando bleibt möglich, solange Bereich 0 frei ist.

---

## Implementation Notes

- Die Prüfung beim Vormerken (Story 018) legt die IDs neuer Stammobjekte in die Nutzdaten des Kommandos; hier entstehen die Vergabefunktionen und Zähler.
- Bewegungsobjekte (Ladung, Reise, Abfahrt, Buchung) haben als Kennung das Paar aus `quelle` des Stammobjekts und einem Zähler je Stammobjekt und Art (0 bis 2^32−1).
- Bei erschöpftem Zähler entsteht weder Objekt noch Ereignis, und E steigt.
- Das AC-22 ist als Test mit den Testsystemen zu prüfen; die echten Fachsysteme kommen später.

---

## Out of Scope

- Story 018: Vormerken und Log-Eintrag
- Story 034: Verhalten der Kennungen im Kontrollverlauf (AC-55, AC-65)
- Story 021: Scan auf Tag-Listen (AC-58)

---

## Files

- `src/kern/kennungen.gd`
- `src/kern/besitz.gd`
- `tests/unit/simulationskern/simulationskern_kennungen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_kennungen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-013-spielzeit-und-zielzeit.md`
- Unlocks: `story-018-kommando-log-und-annahme.md`, `story-034-kennungen-im-kontrollverlauf.md`
