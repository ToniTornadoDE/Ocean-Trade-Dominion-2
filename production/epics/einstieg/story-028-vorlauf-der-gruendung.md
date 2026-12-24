# Story 028: Vorlauf der Gründung

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf den Vorlauf-Nachtrag in `adr-vorschlag-c.md` (Notizordner des Koordinators, 2026-12-24) und auf die Regeln von Paket A (beladenes Startschiff, Startladung, KI-Uhr ab Live)
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 4; Nachzug N10; AC-4, AC-30)
**UX**: `design/ux/einstieg.md` (Flow)
**Requirement**: `TR-einstieg-007`; Vorlauf: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Gründung liegt `vorlauf_s` vor der Uhr, damit die erste Fahrt beim Eintritt ins Spiel wirklich gerechnet ist. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0001: Simulationskern. Der Host orchestriert die Gründung; der Kern baut den Startzustand, der Spielstand schreibt ihn (Entscheidung 7). (Version 2026-12-13)
ADR-0002: Spielstand und Speicher-Port. Eigene Abschnitte `einstieg` und `logbuch` liegen außerhalb der Simulationsprüfsumme (§15); bei L10 wird nichts geschrieben (§17). (Version 2026-12-23)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [ ] **AC-1 Erste Fahrt (GDD AC-30).** Nach Live ist die Spielzeit der Gründungszeitpunkt, das Startschiff liegt in Rotterdam am Kai, 120 TEU sind abgeliefert, und der Kern hat kein Spielerkommando erhalten.
- [ ] **AC-2 Reihenfolge (GDD AC-4).** Vor der zweiten Platzbestätigung erscheint keine Szene. Beide ersten Plätze tragen `t_g`; danach rechnet der Kern den Vorlauf, ohne „Öffnen“ zu melden, und geht nach Live (`design/gdd/simulationskern.md`, AC-86).
- [ ] **AC-3 Nicht „neu“ (`design/gdd/zeitraffer-rueckkehr-logbuch.md`, AC-2 und AC-40).** Der Vorlauf löst weder Lauf noch Rückkehr-Ansicht aus, und nach 14 h Abwesenheit enthält „Neu“ weder die erste Ankunft noch einen Stichtag aus dem Vorlauf.
- [ ] **AC-4 KI.** Im Vorlauf steht kein Kommando einer KI-Reederei im Log; ihr erster Zug folgt nach Live.

---

## Implementation Notes

- Schließt der Spieler vor der ersten Sicherung in Live, holt der nächste Start ab `t_g` nach (`design/gdd/spielstand.md`, AC-46). Das zählt dann als Abwesenheit, und ein Lauf von System 16 kann erscheinen. Ob nach Live sofort gesichert werden soll, ist offen (`adr-vorschlag-c.md`).
- `vorlauf_s` ist `reise_s` der Startlinie, keine feste Zahl; ohne zweiten Hafen 0.
- Legt Paket A dafür eine eigene Story im Simulationskern an, bleibt hier nur der Anteil von Host und `logbuch`.

---

## Out of Scope

- Bild und Texte (029)

---

## Files

- `src/host/host_gruendung.gd`, `src/kern/kern.gd` (mit Paket A abstimmen)
- `tests/integration/host/host_gruendung_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_gruendung_vorlauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
