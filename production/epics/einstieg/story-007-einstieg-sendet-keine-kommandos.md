# Story 007: Einstieg sendet keine Kommandos

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 6; AC-22 Querschnitt)
**Requirement**: `TR-einstieg-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Einstieg gibt keine Kommandos und liest nur Lesesichten. Ein Lauf mit Einstieg und einer ohne ergeben dieselbe Prüfsumme und dasselbe Log. Die volle Fassung von GDD AC-22 (48 Spielstunden mit Teil 1, Teil 2 und Wiederholen) braucht die Führung; diese Story legt den Scan und den Vergleich für die heutigen Bildschirme an, und die Führungs-Stories erweitern ihn.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg hält nie `KommandoPort`; Architektur-Scan); ADR-0005 §7 (Nicht-Sender); ADR-0008 (Scan-Test, Golden-Run)
**ADR Decision Summary**: Karte, Zeitraffer, Identität (UI) und Einstieg erhalten nie eine Referenz auf `KommandoPort`; ein Architektur-Scan prüft das. Die Darstellung nutzt nie Kern-Interna, den Spielstand-Adapter oder `JavaScriptBridge` direkt.
**ADR Version**: 2026-12-11 (ADR-0007, Last Verified); 2026-12-11 (ADR-0005); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Datei-Scan und headless Lauf; keine Engine-API nach dem Cutoff.

---

## Acceptance Criteria

- [ ] **AC-1 Scan.** Ein Architektur-Scan über `src/anzeige/einstieg/` findet keine Nennung von `KommandoPort`, `kommando_senden`, `LesesichtRegister`, `JavaScriptBridge` und keinen Zugriff auf Spielstand-Adapter oder Kern-Interna; ein absichtlich eingefügter Verstoß in einer Testkopie lässt den Scan scheitern.
- [ ] **AC-2 Gleicher Lauf.** Zwei headless Läufe derselben Welt mit gleichem Seed über 48 Spielstunden, einer mit Einstieg-Szene (Verteilung auf L1) und einer ohne, enden mit gleicher Prüfsumme des Simulationszustands und gleichem Kommando-Log.

---

## Implementation Notes

- Bestehende Scan-Tests unter `tests/unit/simulationskern/` gehören in Sprint 21 Bahn K; den Einstieg-Scan als eigene Datei unter `tests/unit/einstieg/` anlegen.
- AC-2 als Golden-Run-Variante nach ADR-0008, ohne neue Helfer in `tests/support/**`.

---

## Out of Scope

- AC-22 mit Teil 1, Teil 2 und Wiederholen (Führungs-Stories, später)

---

## Files

- `tests/unit/einstieg/einstieg_architektur_scan_test.gd` (neu)
- `tests/integration/einstieg/einstieg_determinismus_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_architektur_scan_test.gd` — must exist and pass
- `tests/integration/einstieg/einstieg_determinismus_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-004-verteilung-l1-bis-l10.md`
- Unlocks: keine
