# Story 027: „Ansehen“ in T2-1

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 10; AC-11)
**UX**: `design/ux/einstieg.md` (Wireframe 5; EI-UX-AC-7, -8, -22)
**Requirement**: `TR-einstieg-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Knopf im ersten Schritt von Teil 2 sagt, was er tut: Er heißt „Ansehen“ statt „Weiter ›“. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Wort (GDD AC-11, EI-UX-AC-8).** T2-1 trägt rechts „Ansehen“, T2-2 weiter „Verstanden“; „Weiter ›“ kommt in Teil 2 nicht mehr vor.
- [ ] **AC-2 Wirkung (GDD AC-11).** „Ansehen“ öffnet das Brennpunkt-Sheet mit Fokus wie bisher „Weiter ›“; die Schrittanzeige bleibt „1 / 2“ und „2 / 2“.

---

## Implementation Notes

- Story 019 ist In Progress und nennt in AC-1 noch „Weiter ›“. Vor dem Bau klären, ob 019 zuerst abgeschlossen wird.

---

## Out of Scope

- Lage von T2-2 (019)

---

## Files

- `assets/data/darstellung/einstieg_texte.json`, `src/anzeige/einstieg/einstieg_teil2.gd`
- `tests/unit/einstieg/einstieg_teil2_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/einstieg_teil2_test.gd`
- `production/qa/evidence/ei-t2-1.png` (neu aufgenommen)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
