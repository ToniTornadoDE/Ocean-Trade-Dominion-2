# Story 014: Teil 1 nach der Gründung im Spiel

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 4 bis 8; AC-4, AC-5, AC-7, AC-8)
**UX**: `design/ux/einstieg.md` (Hervorhebung, Ring; EI-UX-AC-7, -9, -10, -12, -19)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`; für die Schrittfolge selbst gibt es keine TR-ID (Lücke, siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Host verbindet Ablauf und Textkarte mit Karte und Entscheidungs-Oberfläche. Danach läuft Teil 1 im ausgelieferten Spiel nach der Gründung.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`); ADR-0003 (Host ist die Wurzel der Hauptszene)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1 Beginn (GDD AC-4, AC-7).** Nach der Gründung mit bestätigten Plätzen und abgeglittenem Blatt steht Schritt 1 in der echten Hauptszene: in der App „1 / 5“, im Tab „1 / 6“. Vorher steht kein Schritt.
- [x] **AC-2 Element (GDD AC-5, EI-UX-AC-9, -10).** In den Schritten 1 bis 4 liegt die Abdeckung auf der Karte, der Ring umgibt das Element. In Schritt 5 und 6 steht die Karte ohne Ring, und ein geschlossener Umriss (2 dp, 4 dp Abstand) umgibt Pillenreihe beziehungsweise Band.
- [x] **AC-3 Sperre (GDD AC-5, EI-UX-AC-12, -19).** Echte Tipps auf Karte, Leiste und Band bewirken während eines Schritts nichts. Nach dem Ende wirken sie wieder. Eine Meldung, die währenddessen kommt und geht, hebt die Sperre nicht auf.
- [x] **AC-4 Ende (GDD AC-8).** Nach „Überspringen“ oder „Los geht’s“ sind Karte, Abdeckung und Umriss weg, und `teil1_fertig` ist true. Nach einem Neustart mit dem nächsten gesicherten Platz bleibt es true, und kein Schritt erscheint.

---

## Implementation Notes

- Anschluss in einer eigenen Datei in `src/host/`; `host.gd` bekommt nur den Aufruf.
- Die Rechtecke gelten erst, wenn die Karte die neue Welt in der Übersicht gezeichnet hat. Vorher darf die Zahl der Schritte nicht feststehen.
- Den Umriss zeichnet der Einstieg über Leiste und Band, weil `Oberflaeche.hervorheben` heute nur ein Signal meldet. Mit der Entscheidungs-Oberfläche absprechen, damit er nicht doppelt entsteht.
- Die Sperre `EINSTIEG` nutzt schon `HostMeldung`; beide Nutzer brauchen eine gemeinsame Regel.

---

## Out of Scope

- Beginn nach dem Laden und Unterbrechungen (Story 015), ohne Speicher (Story 016)

---

## Files

- `src/host/host_teil1.gd` (neu)
- `src/anzeige/einstieg/umriss.gd` (neu)
- `src/host/host.gd` (klein)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_teil1_test.gd` — must exist and pass
- Browserlauf mit Bildern in App und Tab, `production/qa/evidence/einstieg-014-evidence.md`

**Status**: belegt. `tests/integration/host/host_teil1_test.gd`, grün; Browserlauf in App und Tab: `production/qa/evidence/einstieg-014-evidence.md`.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-012-teil-1-ablauf.md`, `production/epics/einstieg/story-013-textkarte.md`
- Unlocks: Story 015 bis 018, 020
