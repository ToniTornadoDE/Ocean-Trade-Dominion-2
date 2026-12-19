# Story 008: Forks eines Laufs anlegen

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 3 und 4; Edge Case „Fork lehnt Kandidaten ab“; AC-6, AC-7, AC-10)
**Requirement**: `TR-prognose-001`, `TR-prognose-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Lauf legt vom selben Stand einen Basis-Fork ohne Kandidaten und je Kandidat einen Kandidaten-Fork an. Im Kandidaten-Fork wirkt das Kommando in der Startsekunde als Prognose-Kommando über die Kommando-Schnittstelle des eigenen Forks. Alle Forks eines Laufs teilen `prognose_seed`.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2); ADR-0005: Fachsystem-Modulvertrag (§7, Prognose sendet nur in die Kommando-Schnittstelle des eigenen Forks); ADR-0001: Simulationskern (Entscheidung 4)
**ADR Decision Summary**: Ein Lauf legt n + 1 Forks an; das Kandidatenkommando wirkt nur im eigenen Fork, nie im Hauptverlauf. Prognose-Forks ziehen mit dem Ersatz-Seed.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Fachsystem.kopieren()` (ADR-0005) für die tiefe Kopie; keine Threads.

**Control Manifest Rules (Feature)**:
- Required: Prognose-Lauf mit n + 1 Forks (ADR-0006 §2).
- Forbidden: Die Prognose schreibt nie in Log, Journal oder Ereignisstrom des Hauptverlaufs.
- Guardrail: höchstens 4 Lauf-Forks (ADR-0006 §4).

---

## Acceptance Criteria

- [ ] **AC-1 n + 1 Forks (GDD AC-6).** Bei 3 Kandidaten legt der `Kern-Double` 4 Forks vom selben Stand an (1 Basis, 3 Kandidaten). Jedes Kandidatenkommando wirkt in der Startsekunde als Prognose-Kommando, die Basis erhält kein Kommando.
- [ ] **AC-2 Ablehnung im Fork (GDD AC-7).** Lehnt der Fork Kandidat 2 ab, meldet Kandidat 2 „keine Prognose“ ohne Stufe und ohne `delta`. Die Kandidaten 1 und 3 rechnen normal, und Bestätigen bleibt möglich; für Kandidat 2 entsteht weder Abschluss noch Ablage-Eintrag.
- [ ] **AC-3 Gemeinsamer Seed (GDD AC-10).** Bei 3 Kandidaten erhalten alle 4 Forks denselben `prognose_seed` (Startsekunde und Log-Länge des Stands bei der Verarbeitung der Warteschlange). Keiner erhält `welt_seed`, und der Zufallszähler des Hauptverlaufs bleibt unverändert.

---

## Implementation Notes

- Zeitpunkt: Die Forks entstehen beim Verarbeiten der Warteschlange zu Beginn von `Kern.bild()`, also aus dem Live-Stand am Ende der Hauptverlaufs-Scheibe des vorigen Bildes, an einem Ereignisrand (ADR-0006 §2, „Zeitpunkt“).
- Jeder neue Fork erhält die Brennpunkte-Adapter über die Fabrik aus Story 001.

---

## Out of Scope

- Story 009: reihum rechnen über die Messpunkte
- Story 010: Start nur in Live, sonst Wartet

---

## Files

- `src/systeme/prognose/prognose_lauf.gd` (neu)
- `tests/unit/prognose/prognose_forks_anlegen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_forks_anlegen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-003-prognose-seed.md`, `production/epics/prognose/story-007-kandidaten-filtern.md`
- Unlocks: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
