# Story 032: Eröffnung und Ziel ohne Speicher

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Stories 029 und 034
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 17; AC-38)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-18, -29)
**Requirement**: `TR-einstieg-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ohne Speicher läuft die Fahrt, danach sagt das Spiel ehrlich, dass hier nur Zuschauen geht. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0002: Spielstand und Speicher-Port. Eigene Abschnitte `einstieg` und `logbuch` liegen außerhalb der Simulationsprüfsumme (§15); bei L10 wird nichts geschrieben (§17). (Version 2026-12-23)
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Eröffnung (EI-UX-AC-29).** Mit L10 läuft die Eröffnung ohne E5, auch ohne Platzbestätigung.
- [ ] **AC-2 Ersatzkarte (GDD AC-38, EI-UX-AC-18).** Danach steht „Hier nur zum Zuschauen“ ohne Segmente, Balken und Kaufknopf; sie klappt zur Zielzeile ein, und Teil 2 beginnt nie.

---

## Implementation Notes

- Ersetzt inhaltlich die Schrittzahl aus der abgeschlossenen Story 016.

---

## Out of Scope

- Sheet „Speichern nicht möglich“ (005)

---

## Files

- `src/host/host_teil1.gd`, `src/anzeige/einstieg/ziele.gd`
- `tests/integration/host/host_eroeffnung_ohne_speicher_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_eroeffnung_ohne_speicher_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`, `production/epics/einstieg/story-034-ziele-im-spiel.md`
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
