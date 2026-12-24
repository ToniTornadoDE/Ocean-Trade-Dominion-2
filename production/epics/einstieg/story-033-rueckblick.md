# Story 033: Rückblick über „Einstieg wiederholen“

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Story 029
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 13; AC-13, AC-39)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-35)
**Requirement**: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

„Einstieg wiederholen“ zeigt die erste Fahrt noch einmal, klar als Rückblick und ohne Geldbetrag. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Ablauf (GDD AC-13).** Der Stapel schließt, E2 bis E4 laufen (im Tab danach E5) mit „Rückblick“ in der Kopfzeile, ohne Kasse und „+“; danach folgt Teil 2 nur bei einem passenden Brennpunkt.
- [ ] **AC-2 Nichts ändert sich (GDD AC-13).** `teil1_fertig`, `teil2_fertig` und das aktuelle Ziel sind danach unverändert, und der Kern hat kein Kommando erhalten.
- [ ] **AC-3 Ohne Startlinie (GDD AC-39).** Ist die Startlinie aufgelöst, läuft der Rückblick Hamburg–Rotterdam vollständig; der Ruf an die Karte nennt kein Schiff.

---

## Implementation Notes

- Menge für „Umschlag“ aus `startladung_teu`, nicht aus den abgelieferten TEU.
- Häfen nach GDD Regel 13 bestimmen, nicht aus der Linienliste.

---

## Out of Scope

- Zeichnung ohne Linie (karte/034)

---

## Files

- `src/host/host_teil1.gd`, `src/anzeige/einstieg/eroeffnung.gd`
- `tests/integration/host/host_rueckblick_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_rueckblick_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
- Unlocks: `production/epics/einstieg/story-036-gleichheit-und-belege-neuer-einstieg.md`
