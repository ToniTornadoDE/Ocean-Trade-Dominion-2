# Story 036: Gleichheit und Belege des neuen Einstiegs

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf Stories 027 und 029 bis 035
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (AC-22, AC-23, AC-24)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-20, -21)
**Requirement**: `TR-einstieg-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der neue Einstieg ändert nichts an der Simulation, und jeder Bildschirm ist belegt. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0008: Test- und Messinfrastruktur. gdUnit4 headless mit Fakes; Golden-Run für Determinismus. (Version 2026-12-07)
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Gleichheit (GDD AC-22).** Zwei Läufe derselben Welt über 48 Spielstunden, einer mit Eröffnung, Zielen, Teil 2 und Rückblick, einer ohne Einstieg, haben gleiche Prüfsummen und gleiches Kommando-Log.
- [ ] **AC-2 Bilder (GDD AC-23, EI-UX-AC-20, -21).** Alle Bilder der Liste liegen vor, im Tab und in der App, am iPhone von Hand bestätigt; Kopfzeile, Textkarte und Zielkarte enthalten kein Zinnober und kein Messing.
- [ ] **AC-3 Playtest (GDD AC-24).** Fünf Personen, Fragen und Schwelle nach GDD AC-24; das Ergebnis liegt als Bericht vor.

---

## Implementation Notes

- Überschneidet sich mit Story 021 (In Progress): Deren offene Punkte iPhone und Playtest gelten dem alten Teil 1. Der Nutzer entscheidet, ob 021 geschlossen oder hierher verlegt wird.

---

## Out of Scope

- Akku und Bildrate der belebten Karte (karte/036)

---

## Files

- `tests/integration/host/host_einstieg_gleichheit_test.gd`, `production/qa/evidence/`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_einstieg_gleichheit_test.gd` — must exist and pass
- Bilder nach EI-UX-AC-21, Playtest-Bericht

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/einstieg/story-027-ansehen-in-t2-1.md`, `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`, `production/epics/einstieg/story-030-eroeffnung-laden-und-unterbrechung.md`, `production/epics/einstieg/story-031-eroeffnung-bewegung-und-textgroesse.md`, `production/epics/einstieg/story-032-eroeffnung-ohne-speicher.md`, `production/epics/einstieg/story-033-rueckblick.md`, `production/epics/einstieg/story-034-ziele-im-spiel.md`, `production/epics/einstieg/story-035-vorschau-im-ziel-fernlinie.md`
- Unlocks: None
