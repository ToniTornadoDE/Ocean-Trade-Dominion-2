# Story 024: Statische Prüfung: ohne Zufall, Ereignisse und Fließkomma

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 16; AC-29 Teil statisch)
**Requirement**: `TR-engpass-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System zieht keinen Zufall, plant keine Ereignisse, rechnet ohne Fließkomma und mit `rund_div`; jede Ordnung endet mit `quelle` oder Kennung. Diese Story baut die statischen Prüfungen und den Aufrufprotokoll-Test dafür. Der allgemeine Architektur-Scan liegt im Epic `simulationskern`; hier steht die Sicht auf Engpass.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Constraints); ADR-0005 (§8 Erzwingung)
**ADR Decision Summary**: Ganzzahl-Pflicht und feste Ordnung im Kern; ein Scan-Test prüft, dass kein Fachsystem eine konkrete Klasse eines anderen nennt, ein Aufrufprotokoll-Test prüft die Matrix.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Scan unter `tests/unit/kern/` für konkrete Klassen anderer Systeme; hier der Scan für Engpass
- Forbidden: `randi`, `randf`, `RandomNumberGenerator`, `float`, `OS`, `Time`, `Engine`, `Node`, Signale in `src/systeme/engpass/`
- Guardrail: `ab_div` nur in `kais_noetig`

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-29 (Teil statisch)** GIVEN den Quelltext unter `src/systeme/engpass/`, WHEN der Scan läuft, THEN findet er keine Fließkomma-Typen oder -Literale, keinen Zufall, kein `OS`, `Time`, `Engine`, keinen `Node`, kein Signal und kein `call_deferred`; `ab_div` steht nur in `kais_noetig`.
- [ ] GIVEN `ereignisarten()` und die Zufallsindizes, WHEN `EG-Netz` mit `EG` läuft, THEN plant das System 0 Ereignisse und zieht 0 Zufallswerte.
- [ ] GIVEN das Aufrufprotokoll in `SZ`, WHEN Engpass Aufrufe macht oder erhält, THEN stehen nur Paare der Matrix darin (Schiffe → Engpass, Engpass → Schiffe, Fracht → Engpass, Investitionen → Engpass, Engpass → Wirtschaft, Engpass → Liniennetz).

---

## Implementation Notes

- Die Scans suchen im Quelltext nach verbotenen Token, nicht nach Wörtern, die in Kommentaren vorkommen können: Kommentarzeilen werden vorher entfernt. Ein Probelauf mit einem absichtlich eingebauten `randi()` muss den Scan rot machen (Gate sichtbar scheitern lassen).
- Ergänzt, aber ersetzt nicht: `production/epics/simulationskern/story-021-architektur-scan.md`.

---

## Out of Scope

- Story 032: bitgleiche Doppelläufe

---

## Files

- `tests/unit/engpass/engpass_statische_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_statische_pruefung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md`, `production/epics/simulationskern/story-021-architektur-scan.md`
- Unlocks: `production/epics/engpass/story-032-integration-determinismus.md`
