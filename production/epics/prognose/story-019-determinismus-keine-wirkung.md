# Story 019: Determinismus und keine Wirkung nach außen

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 4 und 15; Edge Cases „Wiederöffnen“, „Fehlerzähler im Fork“; AC-11, AC-12, AC-39); `design/gdd/simulationskern.md` (AC-34)
**Requirement**: `TR-prognose-012`, `TR-prognose-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Gleicher Stand ergibt dieselbe Prognose; ein neuer Lauf nach dem Wiederöffnen hat eine neue Startsekunde und damit einen neuen Seed. Die Prognose wirkt nie nach außen: Log, Journal, Ereignisstrom, ID-Zähler, Fehlerzähler E und Prüfsumme P des Hauptverlaufs bleiben unverändert, auch wenn E im Fork steigt.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Golden-Run, Vorher-nachher-Vergleich, Fehlerzähler-Prüfung); ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Zeitpunkt“)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4 gegen den echten Kern; Determinismus wird über bitgleiche Ergebnisse und unveränderte Prüfsummen belegt. Forks entstehen nur zu Beginn von `Kern.bild()` aus dem Stand an einem Ereignisrand.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless; Fließkomma-Scan über `src/systeme/prognose/` (ADR-0008).

**Control Manifest Rules (Feature)**:
- Forbidden: Die Prognose schreibt nie in Log, Journal oder Ereignisstrom; Steuerereignisse der Oberfläche sind keine Kommandos. Der `PrognosePort` forkt oder rechnet nie im Aufruf.

---

## Acceptance Criteria

- [ ] **AC-1 Gleicher Stand (GDD AC-11).** Zwei Läufe vom identischen Stand mit gleicher Startsekunde und gleicher Log-Länge ergeben an allen 5 Messpunkten bitgleiche `delta`, `stufe_idx` und `lohnt_ab` (echter Kern, Fixture mit 3 Kandidaten).
- [ ] **AC-2 Wiederöffnen (GDD AC-12).** Schließt der Spieler eine Oberfläche und öffnet sie 1 s später wieder, hat der neue Lauf eine um 1 höhere Startsekunde und einen anderen Seed; das Ergebnis darf vom ersten Lauf abweichen.
- [ ] **AC-3 Keine Wirkung (GDD AC-39).** Bei einem Lauf mit 3 Kandidaten und 2 Abschlüssen bis zum Horizont, darunter ein Fork mit steigendem Fehlerzähler, sind Log, Journal, Ereignisstrom, ID-Zähler, Fehlerzähler E und Prüfsumme P des Hauptverlaufs vorher und nachher gleich.

---

## Implementation Notes

- Für AC-3 einen Kandidaten wählen, der im Fork einen Fehler zählt (oder einen Test-Seam nach ADR-0008), damit E im Fork sicher steigt.
- Die Golden-Runs des Kerns müssen mit angemeldeter Prognose grün bleiben.

---

## Out of Scope

- Story 021: Rechenzeit auf dem Referenzgerät

---

## Files

- `tests/integration/prognose/prognose_determinismus_test.gd` (neu)
- `tests/integration/prognose/prognose_keine_wirkung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_determinismus_test.gd` und `tests/integration/prognose/prognose_keine_wirkung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-012-budget-im-planer.md`, `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`
- Unlocks: `production/epics/prognose/story-021-messung-pruefpunkt-a.md`
