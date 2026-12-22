# Story 012: Ablauf von Teil 1

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 5 bis 8; Edge Case „Element fehlt“; AC-5, AC-7, AC-8, AC-17)
**UX**: `design/ux/einstieg.md` (Schrittanzeige, Titel und Texte der Schritte; EI-UX-AC-6 bis -8)
**Requirement**: `TR-einstieg-007`, `TR-einstieg-008`; für die Schrittfolge selbst gibt es keine TR-ID (Lücke, siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Heute meldet der Einstieg nur, dass Teil 1 beginnt. Diese Story baut die Schrittfolge ohne Knoten: welche Schritte es gibt, welchen Text sie tragen, welches Element sie rufen und wie der Teil endet.

**ADR Governing Implementation**: ADR-0007 §2 (Einstieg liest nur Lesesichten und hält nie `KommandoPort`), §7 (zentrale `EingabeSperre`)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1 Schrittfolge (GDD AC-7).** In der App laufen genau die Elemente Heimathafen, eigene Linie mit kleinster `quelle`, Rumpf des Startschiffs, Frachtpunkte des Heimathafens und Leiste. Bei `punkte` = 0 am Heimathafen nennt Schritt 4 stattdessen den Heimathafen, mit dem Ersatztext aus Regel 7 (GDD AC-17, Entscheidung des Nutzers 2026-12-22). Im Tab mit Speicher folgt das Hinweisband. Nur der letzte Schritt trägt „Los geht’s“, die anderen „Weiter ›“.
- [x] **AC-2 Texte (EI-UX-AC-6).** Mit „Nordlicht“, Hamburg–Rotterdam, 120 TEU je Punkt und 10 000 000 Roh-Kasse stehen Titel und Texte wörtlich wie in der UX-Spec. Warten 0 oder 100 TEU, trägt Schritt 4 den Ersatztext, ab 120 TEU den normalen.
- [x] **AC-3 Fehlendes Element (GDD AC-17, EI-UX-AC-7).** Fehlt beim Beginn das Rechteck der Linie, folgt auf Schritt 1 das Schiff, und die Anzeige zählt „1 / 4“ bis „4 / 4“. Fehlt es erst im Teil, wird der Schritt übersprungen; war es der letzte, endet der Teil wie mit dem Schlusswort.
- [x] **AC-4 Ende (GDD AC-8).** „Überspringen“ in jedem Schritt und „Los geht’s“ setzen `teil1_fertig` einmal auf true, beenden den Ruf an Karte und Oberfläche und bringen den Einstieg in den Zustand Bereit. Es folgt kein weiterer Schritt.

---

## Implementation Notes

- Reine Klasse mit einer Basisklasse als Naht zu Karte und Oberfläche, wie `Teil2Quellen`.
- Texte stehen in einer eigenen Datei; `EinstiegTexte` bekommt keine neuen Pflichtfelder, damit bestehende Fixtures gültig bleiben.
- Kasse über `StufenChips.betrag_text`, ohne Währungszeichen (offen in Wirtschaft).

---

## Out of Scope

- Zeichnen der Textkarte (Story 013), echter Anschluss (Story 014)

---

## Files

- `src/anzeige/einstieg/einstieg_teil1.gd` (neu)
- `src/anzeige/einstieg/teil1_anschluss.gd` (neu)
- `src/anzeige/einstieg/textkarte_werte.gd` und `assets/data/darstellung/textkarte.json` (neu)
- `src/anzeige/einstieg/einstieg.gd` (Ende von Teil 1)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_teil1_test.gd` — must exist and pass

**Status**: belegt. `tests/unit/einstieg/einstieg_teil1_test.gd`, grün.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-010-uebernahme-nach-gruendung.md`
- Unlocks: Story 013 bis 021
