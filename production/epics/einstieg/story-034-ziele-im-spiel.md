# Story 034: Ziele im Spiel

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Stories 025 und 026
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“ eingearbeitet)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 6, 15 und 16; AC-35, AC-36, AC-37)
**UX**: `design/ux/einstieg.md` (States, Interaction Map; EI-UX-AC-38, -39)
**Requirement**: `TR-einstieg-007`; `TR-einstieg-014`, `TR-einstieg-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach der Ankunft steht immer genau ein nächstes Ziel da, und seine Knöpfe öffnen die richtigen Blätter. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [ ] **AC-1 Sichtbar (GDD AC-36).** Karte oder Zeile steht nur in Ruhe; bei Sheet, Lauf, Rückkehr, Folge, Szene, Schritt und „Was ist neu“ fehlen beide, in der Nahsicht fehlt die Zeile. Tipps auf Karte, Leiste und Band wirken daneben wie sonst. Ein neuer Besuch beginnt mit der Zeile.
- [ ] **AC-2 Takt (GDD AC-37).** „Takt ändern“ öffnet das Linien-Panel der Startlinie ohne Vorauswahl und ohne Kommando. Setzt der Spieler dort 12 Stunden, steht nach dem Schließen einmal der Erfüllt-Text, nach „Weiter ›“ Z2.
- [ ] **AC-3 Brennpunkt und Fernlinie (GDD AC-35, EI-UX-AC-39).** Bei leerer Liste zeigt Z2 nur den Wartetext. „Ansehen“ öffnet die Brennpunktliste; nach Teil 2 steht Z3, und „Investieren“ öffnet das Blatt, „Schiff zuteilen“ das Linien-Panel der Fernlinie.
- [ ] **AC-4 Ende (GDD Regel 16).** Sind alle Ziele erfüllt, steht einmal der Schlusstext, danach weder Karte noch Zeile, auch nach einem Neustart.

---

## Implementation Notes

- Hängt nicht an der Eröffnung: Diese Story kann vor 028 und 029 ausgeliefert werden; dann gilt das erste Segment mit `teil1_fertig` als gefüllt.
- Die Rufe an 17 stehen in `design/gdd/entscheidungs-oberflaeche.md`, Regel 27 (AC-51). Ist die Linie beim Ruf schon aufgelöst, öffnet 17 nichts.

---

## Out of Scope

- Vorschau auf der Karte (035), ohne Speicher (032)

---

## Files

- `src/host/host_ziele.gd`, `src/anzeige/oberflaeche/` (Rufe, mit 17 abstimmen)
- `tests/integration/host/host_ziele_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_ziele_test.gd` — must exist and pass
- `production/qa/evidence/ei-ziel-im-spiel.png`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-025-zielauswahl-und-fortschritt.md`, `production/epics/einstieg/story-026-zielkarte-und-zielzeile.md`
- Unlocks: `production/epics/einstieg/story-032-eroeffnung-ohne-speicher.md`, `production/epics/einstieg/story-035-vorschau-im-ziel-fernlinie.md`, `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
