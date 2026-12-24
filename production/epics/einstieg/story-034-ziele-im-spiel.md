# Story 034: Ziele im Spiel

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Stories 025 und 026 und auf den Nachzug im GDD Entscheidungs-Oberfläche (Zielkarte in Ruhe, Rufe für Investieren-Blatt, Linien-Panel, Brennpunktliste; Wortlaut in `an-koordinator-c.md`)
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 6, 15 und 16; AC-35, AC-36, AC-37)
**UX**: `design/ux/einstieg.md` (States, Interaction Map; EI-UX-AC-38, -39)
**Requirement**: `TR-einstieg-007`; Ziele: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach der Ankunft steht immer genau ein nächstes Ziel da, und seine Knöpfe öffnen die richtigen Blätter. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [ ] **AC-1 Sichtbar (GDD AC-36).** Karte oder Zeile steht nur in Ruhe; bei Sheet, Lauf, Rückkehr, Folge, Szene, Schritt und „Was ist neu“ fehlen beide. Tipps auf Karte, Leiste und Band wirken daneben wie sonst. Ein neuer Besuch beginnt mit der Zeile.
- [ ] **AC-2 Kauf (GDD AC-37).** „Schiff kaufen“ öffnet das Investieren-Blatt ohne Kommando. Nach dem Kauf steht Z1 Stufe (b), mit einer neuen Linie ohne Schiff Stufe (c), nach der Zuteilung einmal der Erfüllt-Text, nach „Weiter ›“ Z2.
- [ ] **AC-3 Brennpunkt (GDD AC-35, EI-UX-AC-39).** Bei leerer Liste zeigt Z2 nur den Wartetext. „Ansehen“ öffnet die Brennpunktliste; nach Teil 2 steht Z3.
- [ ] **AC-4 Ende (GDD Regel 16).** Sind alle Ziele erfüllt, steht einmal der Schlusstext, danach weder Karte noch Zeile, auch nach einem Neustart.

---

## Implementation Notes

- Hängt nicht an der Eröffnung: Diese Story kann vor 028 und 029 ausgeliefert werden; dann gilt das erste Segment mit `teil1_fertig` als gefüllt.
- OQ-10 ist vor 025 und 026 zu klären: Mit dem Starttakt kostet das zweite Schiff nur Geld (Messung im GDD).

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
