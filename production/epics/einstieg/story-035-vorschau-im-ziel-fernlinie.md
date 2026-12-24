# Story 035: Vorschau im Ziel Fernlinie

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Story 034 und karte/037
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 15 (Z3, Stufe a))
**UX**: `design/ux/hauptbildschirm.md`, `design/ux/einstieg.md`
**Requirement**: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim Ziel „Erste Fernlinie“ zeigt die Karte gestrichelt, wohin es gehen soll. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Ruf (GDD Regel 15).** In Z3 Stufe (a) erhält die Karte einmal den Ruf „Vorschau“ mit Heimathafen und `ziel_fernhafen`; in jeder anderen Stufe und jedem anderen Ziel ist die Vorschau beendet.
- [ ] **AC-2 Kein Dauerruf.** Bleibt das Ziel gleich, löst ein neuer Snapshot keinen weiteren Ruf aus.

---

## Implementation Notes

- Die Karte zeichnet nur in Ruhe (Karte Regel 22); Einstieg muss das nicht nachbilden.

---

## Out of Scope

- Zeichnung (karte/037)

---

## Files

- `src/host/host_ziele.gd`
- `tests/integration/host/host_ziele_vorschau_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_ziele_vorschau_test.gd` — must exist and pass
- `production/qa/evidence/ei-ziel-3-vorschau.png`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-034-ziele-im-spiel.md`, `production/epics/karte/story-037-vorschau-der-ersten-fernlinie.md`
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
