# Story 009: Rückwirkungsfreiheit und Architektur-Scan

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 05181b36)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 1)
**Requirement**: `TR-messung-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7); ADR-0008: Test- und Messinfrastruktur (§4 Scans); ADR-0007 §4
**ADR Decision Summary**: Die Test-Messung ist Leser ohne Schreibrecht: 0 Aufrufe von `KommandoPort` und von Kern-Schreibern; `LesesichtPort.log_lesen` zählt als Lesen. Architektur-Scans und Determinismus-Tests belegen das.
**ADR Version**: ADR-0005 2026-12-11; ADR-0008 2026-12-07; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless; der Exit-Code ist auch bei Fehlern 0, Ausgabe nach `FAILED|Parse Error|SCRIPT ERROR` prüfen.

**Control Manifest Rules (this layer)**:
- Required: Determinismus-Tests und Architektur-Scans (Foundation, ADR-0008).
- Forbidden: Darstellung und Test-Messung senden nie über `KommandoPort` (Presentation).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-1** (Regel 1, Rückwirkung) GIVEN das Standardszenario des Kerns, einmal mit `messung_aktiv` true und einmal false, WHEN beide 3 Besuche mit je 2 Eingriffen bis zum dritten Fensterende laufen, THEN sind die Prüfsumme des Simulationszustands an jedem Fensterende, das Log und das Journal in beiden Läufen bytegleich.
- [ ] **AC-2** (Regel 1, Scan) GIVEN die GDScript-Dateien der Test-Messung, WHEN der Architektur-Scan läuft, THEN findet er 0 Aufrufe von `KommandoPort` und 0 Aufrufe von Log-, Journal- oder Zustandsschreibern des Kerns. Aufrufe von `LesesichtPort.log_lesen` sind erlaubt und werden als Lesen gezählt.

---

## Implementation Notes

*Derived from ADR-0008 §4 and ADR-0005 §7:*

- Scan als Eintrag im bestehenden Architektur-Scan (vgl. `simulationskern_architektur_scan_systeme_test.gd`) für `src/systeme/messung/`; `log_lesen` als erlaubter Leseaufruf.
- AC-1 über den headless Aufbau mit Fake-Uhr; die Messung ist in beiden Läufen angemeldet, nur `messung_aktiv` unterscheidet sich.
- Die Messung nutzt keine Zufallsquelle des Kerns (`person` kommt aus einer Host-Quelle, Story 003).

---

## Out of Scope

- Story 011: Anzeige-Scan der Texttabelle (AC-23).

---

## Files

- `tests/integration/messung/messung_rueckwirkung_test.gd` (neu)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (Eintrag für `messung`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/messung/messung_rueckwirkung_test.gd`

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-005-eingriffssaetze-bei-bereit.md`, `production/epics/messung/story-007-besuchsausloeser-und-sicherung.md`
- Unlocks: None

## Completion Notes (2026-12-22)

- AC-1: `tests/integration/messung/messung_rueckwirkung_test.gd`, echter Kern mit echtem Nachweis (Fertig-Quelle und `fenster_max_s` 28 800 wie `nachweis_messung_echt_test`). Zwei Läufe, 3 Besuche mit je 2 Eingriffen bis zu jedem Fensterende; Lauf „an“ übernimmt alle 6 Eingriffe. Prüfsumme je Fensterende, Log und Journal gleich. Gegenprobe: eine zusätzliche Uhrsekunde im Lauf „an“ macht den Test rot.
- Die Messung ist im Test von Hand verdrahtet (Kern-Status, Nachweis-Lesesicht, `log_lesen`); die Host-Verdrahtung folgt mit Story 007.
- AC-2: `tests/unit/messung/messung_architektur_scan_test.gd` (3 Fälle mit Gegenprobe); `log_lesen` zählt als Lesen.
- System-Scan `simulationskern_architektur_scan_systeme_test.gd`: Eintrag `messung` mit `NachweisZustand` (Zustandswerte der Nachweis-Lesesicht). Der Scan war von 99628e82 (Story 005) bis 05181b36 rot.
