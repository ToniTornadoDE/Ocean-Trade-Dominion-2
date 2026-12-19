# Story 010: Wartet außerhalb von Live und Rückfall nach Nachholen

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 10; Zustand Wartet; Edge Case „Kern nicht in Live“; AC-30, AC-28 Teil Rückfall)
**Requirement**: `TR-prognose-009`, `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liefert eine Oberfläche Kandidaten außerhalb von Live, startet kein Fork; der Lauf wartet und startet beim Wechsel auf Live mit dessen Startsekunde. Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, werden alle Forks verworfen, die Kandidaten bleiben aber erhalten, und der Lauf geht nach Wartet. Heute setzt `RechenPlaner.durchlauf` den Prognose-Platz außerhalb von Live auf `null` (`prognose_verwerfen`); danach gäbe es keinen Rechner mehr, der beim nächsten Live neu startet.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Rückfall bei offener Oberfläche (W-A)“, „Zeitpunkt“); ADR-0001: Simulationskern (Entscheidung 3, `kern_status()`)
**ADR Decision Summary**: Bei Rückfall nach Nachholen und offener Oberfläche bleiben die Kandidaten erhalten; Lauf und Abschlüsse werden verworfen, der Lauf geht nach „Wartet“ und startet beim nächsten Wechsel auf Live vom dann aktuellen Stand neu. Ist der Kern beim Verarbeiten der Warteschlange nicht in Live, geht der Lauf nach Wartet.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustände aus `KernZustand`; keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Bei Pausiert oder Rückfall nach Nachholen werden Lauf und Abschlüsse verworfen; bei offener Oberfläche bleiben die Kandidaten, der Lauf geht nach „Wartet“.

---

## Acceptance Criteria

- [ ] **AC-1 Nicht-Live (GDD AC-30).** Ist der Kern in Laden oder Nachholen und liefert eine Oberfläche Kandidaten, startet kein Lauf, der `Kern-Double` zählt 0 Forks, der Zustand ist Wartet, und die Lesesicht meldet den Zustand, zu dem die Oberfläche „wird gerechnet“ zeigt. Beim Wechsel auf Live startet der Lauf mit der Startsekunde dieses Wechsels. Liefert in Wartet eine andere Oberfläche Kandidaten, ersetzen sie die wartenden; Pausiert ändert in Wartet nichts.
- [ ] **AC-2 Rückfall bei offener Oberfläche (GDD AC-28, Teil Rückfall).** Fällt der Kern bei einem Lauf mit 2 offenen Kandidaten wegen Rückstand von Live nach Nachholen zurück, sind alle Forks des Laufs verworfen, der Lauf steht auf Wartet, und beim Wechsel auf Live startet er mit den 2 Kandidaten vom neuen Stand (neue Startsekunde, gleiche Anforderungsnummer).
- [ ] **AC-3 Planer behält die Prognose.** `RechenPlaner.durchlauf` verwirft außerhalb von Live die Forks der Prognose, gibt ihr aber kein Budget und entfernt den Rechner nicht so, dass der Neustart beim nächsten Live verloren geht. Bestehende Planer-Tests bleiben grün.

---

## Implementation Notes

- Der Rechner der Prognose muss in Nachholen ohne Arbeit sein (`hat_arbeit()` falsch), damit der Planer ihn nicht aufruft; das Verwerfen der Forks übernimmt `verwerfen()`.
- Neustarts ohne Anforderung behalten die Nummer des Laufs (ADR-0006 §2, „Anforderungsnummer“).

---

## Out of Scope

- Story 014: Abschlüsse enden bei Rückfall und Pausiert als „Abgelegt unvollständig“
- Story 011: Pausiert und Schließen im sichtbaren Lauf

---

## Files

- `src/systeme/prognose/prognose.gd`, `src/systeme/prognose/prognose_lauf.gd`
- `src/kern/rechen_planer.gd` (Verwerfen außerhalb von Live)
- `tests/unit/prognose/prognose_wartet_rueckfall_test.gd` (neu)
- `tests/unit/simulationskern/` Planer-Tests (nur falls anzupassen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_wartet_rueckfall_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
- Unlocks: `production/epics/prognose/story-011-neustart-verwerfen-nummer.md`
