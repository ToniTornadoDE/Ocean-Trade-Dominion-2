# Story 019: Teil 2: Prognose-Schritt und Ende

> **Epic**: Einstieg
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 10 und 11; AC-6, AC-11)
**UX**: `design/ux/einstieg.md` (Lage von T2-2; EI-UX-AC-8, -9, -11, -22)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

„Weiter ›“ in T2-1 öffnet das Brennpunkt-Sheet, T2-2 erklärt die Prognose-Zeile. Danach entscheidet der Spieler selbst.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Öffnen (GDD AC-11).** „Weiter ›“ öffnet das Sheet des Brennpunkts als Ebene 1 mit Fokus, und der Umriss umgibt die Prognose-Zeile der ersten nicht gesperrten Maßnahme.
  *(Hinweis 2026-12-24: Story 027 löst den Knopftext ab. In T2-1 steht jetzt „Ansehen“ statt „Weiter ›“, die Wirkung bleibt.)*
- [ ] **AC-2 Lage (GDD AC-6, EI-UX-AC-11).** Die Textkarte deckt die Knopfzeile des Sheets und verdeckt die Prognose-Zeile auf keiner der drei Bildgrößen. Tipps auf die gedeckten Knöpfe erreichen das Sheet nicht.
- [x] **AC-3 Ende (GDD AC-11).** „Verstanden“ setzt `teil2_fertig`, das Sheet bleibt offen und bedienbar. „Überspringen“ in T2-1 setzt den Wert ebenso. Der Kern hat in Teil 2 kein Kommando erhalten.

---

## Implementation Notes

- Den Umriss um die Prognose-Zeile mit der Entscheidungs-Oberfläche abstimmen: Das Rechteck der Zeile kennt nur sie.

---

## Out of Scope

- Wahl oder Bestätigen einer Maßnahme durch den Einstieg (nie)

---

## Files

- `src/anzeige/einstieg/einstieg_teil2.gd`, `src/host/host_teil2.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_teil2_prognose_test.gd` — must exist and pass
- `production/qa/evidence/ei-t2-2.png`, `ei-t2-2-se.png`, `ei-t2-2-klein.png`

**Status**: `tests/integration/host/host_teil2_test.gd` (Fälle `test_019_*`) und `tests/unit/einstieg/einstieg_teil2_test.gd`, grün; Bilder `ei-t2-2.png`, `ei-t2-2-se.png`, `ei-t2-2-klein.png`. AC-2 ist nur teilweise erfüllt, siehe unten.

**Offen für AC-2**: Bietet das Sheet nur eine Maßnahme (Frachtberg in der jungen Welt, der übliche Fall), steht die Prognose-Zeile zu tief
für eine Textkarte darunter. Die Karte steht dann über der Zeile und verdeckt den Namen der Maßnahme; die Knopfzeile bleibt sichtbar, ist aber
gesperrt. Die Prognose-Zeile selbst ist auf allen drei Größen frei, und Tipps erreichen das Sheet nicht. Für die volle Erfüllung fehlt eines von beiden:

- Die Entscheidungs-Oberfläche hält im Sheet während T2-2 unter der Prognose-Zeile Platz für die Textkarte frei (rund 170 dp bei 390 × 844).
- Oder GDD Regel 5, GDD AC-6 und EI-UX-AC-11 erlauben die Karte über der Zeile, wenn darunter kein Platz ist (Entscheidung des Nutzers).

Außerdem ragt das Sheet bei 320 × 568 links und rechts aus dem Bild; das behebt die Entscheidungs-Oberfläche.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-018-teil-2-beginn.md`
