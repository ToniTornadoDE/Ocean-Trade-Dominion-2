# Story 024: Kopfzeile der Eröffnung

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 7)
**UX**: `design/ux/einstieg.md` (Layout Zones; EI-UX-AC-20, -31, -32)
**Requirement**: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Eine Zeile oben mit Uhrzeit, „Zeitraffer“ und Kasse, die nie umbricht. Im Entwurf brach sie in Szene b6 um. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)
ADR-0009: Web-Plattform-Bündel. Textgröße bis 200 % und „Bewegung reduzieren“ kommen über die Plattform-Schicht (§11). (Version 2026-12-14)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Einzeilig (EI-UX-AC-31).** Auf 390 × 844, 375 × 667 und 320 × 568, mit und ohne Hinweisband, bei 100, 130 und 200 % Textgröße, mit Kasse 100 000 und 9 999 999 ist die Kopfzeile eine Textzeile hoch und ohne abgeschnittenes Zeichen; zwischen links und rechts liegen mindestens 12 dp.
- [ ] **AC-2 Kürzen (EI-UX-AC-31).** Reicht die Breite nicht, entfallen Teile nur in der Reihenfolge der UX-Spec, und innerhalb einer Szene ändert sich die Auswahl nicht.
- [ ] **AC-3 Werte (EI-UX-AC-32).** E4 zeigt „Kasse 100 000 + 6 300“, nie die Summe. Ohne Erlös fehlt das „+“, im Rückblick steht nur „Rückblick“.

---

## Implementation Notes

- Farben, Schrift und Höhe wie die Zeitzeile von 17; Tausendertrenner aus denselben Daten wie im übrigen Spiel.
- Der Baustein bekommt fertige Werte und liest keine Lesesicht.

---

## Out of Scope

- Ausblenden der Zeitzeile von 17 (029)

---

## Files

- `src/anzeige/einstieg/eroeffnung_kopfzeile.gd`
- `tests/unit/einstieg/eroeffnung_kopfzeile_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/einstieg/eroeffnung_kopfzeile_test.gd`
- `production/qa/evidence/ei-kopfzeile.png`, `ei-kopfzeile-klein.png`, `ei-kopfzeile-200.png`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
