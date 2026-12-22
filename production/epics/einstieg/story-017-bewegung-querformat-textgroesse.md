# Story 017: Bewegung, Querformat und Textgröße der Führung

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Visual/Audio; Barrierefreiheit; AC-21, AC-25)
**UX**: `design/ux/einstieg.md` (Motion; EI-UX-AC-13, -15, -16)
**Requirement**: `TR-einstieg-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Führung blendet ein und wechselt mit kurzer Bewegung, hält das Querformat aus und folgt der Textgröße.

**ADR Governing Implementation**: ADR-0009 §11 (Text bis 200 %); ADR-0007 §8 (Geräte-Einstellungen)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Bewegung (EI-UX-AC-13, -15).** Karte und Ring folgen den Zeiten der UX-Spec, die Antwort beginnt im nächsten Bild. Mit „Bewegung reduzieren“ zeigt schon das erste Bild den Endzustand.
- [x] **AC-2 Querformat (GDD AC-21).** Quer deckt der Hinweis der Oberfläche alles, auch die Textkarte. Hoch steht wieder derselbe Schritt.
- [x] **AC-3 Textgröße (GDD AC-25, EI-UX-AC-16).** In den geprüften Stufen aus GDD AC-25 ist kein Bedientext abgeschnitten, die Knöpfe bleiben an ihrem Ort, langer Text scrollt.

---

## Implementation Notes

- Der Querformat-Hinweis liegt in der Oberfläche unter der Textkarte; die Karte blendet sich quer selbst aus.

---

## Out of Scope

- Bewegung der Abdeckung in der Karte (gehört der Karte)

---

## Files

- `src/anzeige/einstieg/textkarte.gd`, `src/host/host_teil1.gd`

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/textkarte_bewegung_test.gd`
- `production/qa/evidence/ei-klein-130.png` und die Bilder aus GDD AC-25

**Status**: belegt. `tests/unit/einstieg/textkarte_bewegung_test.gd` und `tests/integration/host/host_teil1_test.gd` (Fälle `test_017_*`), grün; Bilder `ei-klein-130.png`, `ei-gross-200.png`, `ei-klein-200.png`; Befunde 3 und 4 in `production/qa/evidence/einstieg-014-evidence.md`.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-014-teil-1-im-host.md`; AC-3 zusätzlich `production/epics/einstieg/story-020-einstieg-wiederholen.md`
