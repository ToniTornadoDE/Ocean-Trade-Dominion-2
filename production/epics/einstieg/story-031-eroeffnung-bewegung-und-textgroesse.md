# Story 031: Eröffnung: reduzierte Bewegung und Textgröße

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Story 029
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (AC-25, AC-32)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-15, -16, -34)
**Requirement**: `TR-einstieg-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wer Bewegung reduziert, bekommt Standbilder und geht selbst weiter; große Schrift bleibt lesbar. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0009: Web-Plattform-Bündel. Textgröße bis 200 % und „Bewegung reduzieren“ kommen über die Plattform-Schicht (§11). (Version 2026-12-14)
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Standbilder (GDD AC-32, EI-UX-AC-34).** Mit „Bewegung reduzieren“ An sind zwei Bilder von E2 und von E3 im Abstand von 1 s gleich; jede Szene wechselt nur auf Tipp, ohne Kamerafahrt; E4 zeigt den Erlös im ersten Bild.
- [ ] **AC-2 Textgröße (GDD AC-25).** Bei 200 % liegen alle Knöpfe unter `daumen_oben`, überlanger Text scrollt in der Karte, und die Kopfzeile bleibt einzeilig.

---

## Implementation Notes

- Einstellung wie in Story 017 lesen; ein Wechsel mitten in der Szene gilt ab der nächsten Szene.

---

## Out of Scope

- Zeichnung der Standbilder (karte/034)

---

## Files

- `src/anzeige/einstieg/eroeffnung.gd`
- `tests/unit/einstieg/einstieg_eroeffnung_bewegung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/einstieg_eroeffnung_bewegung_test.gd`
- `production/qa/evidence/ei-eroeffnung-reduziert.png`, `ei-eroeffnung-200.png`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
