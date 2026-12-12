# Story 020: Ersetzen scheitert — Marke `ersetzen_offen` und „Einträge fehlen“

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§18)
**ADR Decision Summary**: Scheitert das Ersetzen nach dem ersten Platz oder in der Journal-Transaktion, lädt das Spiel neu und meldet danach, dass Einträge fehlen. Die Information überlebt das Neuladen als Marke `ersetzen_offen` im Store `journal`; jedes Beanspruchen liest und löscht sie, und `LadeErgebnis.eintraege_fehlen` trägt sie.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`.

**Control Manifest Rules (Foundation)**:
- Required: Die Marke wird im Beanspruchen geschrieben und in der Journal-Transaktion des Ersetzens gelöscht; Lesen, Kürzen und Export überspringen sie.
- Required: `LadeErgebnis.eintraege_fehlen` ist nur bei L1 gesetzt, wenn die Marke bestand und der gewählte Platz ihre Generation trägt.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-32** GIVEN `FS` bricht die Ersetzung nach dem ersten Platz ab beziehungsweise lässt die Journal-Transaktion scheitern, WHEN ersetzt wird, THEN lädt das Spiel ohne Zutun des Spielers neu; danach gilt der importierte Stand, auch wenn er älter ist, ohne die Einträge des Blocks, und `eintraege_fehlen` ist gesetzt (die sichtbare Meldung prüft Story 039, nicht ihr Wortlaut).
- [ ] **AC-32** (Folge) Im ersten Fall überschreibt die nächste Sicherung den alten Platz; ein erneuter Import desselben Blocks bringt die Einträge zurück.

---

## Implementation Notes

- „Lädt ohne Zutun neu“ ist hier ein Signal an den Host; das tatsächliche Neuladen der Seite prüfen die Web-Tests (Story 036, 039).

---

## Out of Scope

- Story 019: erfolgreicher Ablauf.
- Story 039: Anzeige der Meldung „Einträge fehlen“ als Sheet.

---

## Files

- `src/spielstand/ersetzen.gd`
- `src/spielstand/lade_pipeline.gd` (Marke lesen)
- `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-019-ersetzen-ablauf.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`
- Unlocks: Story 034, 039
