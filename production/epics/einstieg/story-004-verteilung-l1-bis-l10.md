# Story 004: Verteilung L1 bis L10 nach Tab oder App

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 2, Tabelle L1 bis L10; States and Transitions; AC-2)
**Requirement**: `TR-einstieg-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach dem Ladeergebnis zeigt der Einstieg genau einen Bildschirm. Die Liste ist abschließend. Die echten Bildschirme (Karte, Gründungsblatt, Meldung, Uhr-Rückfrage, Anleitung) entstehen in anderen Epics oder späteren Stories; diese Story verteilt auf Platzhalter mit festen Kennungen.

**ADR Governing Implementation**: ADR-0002 Key Interfaces (`signal geladen(ergebnis: LadeErgebnis)`, `code` L1 bis L10); ADR-0007 §1 und §2
**ADR Decision Summary**: Der Spielstand meldet genau ein `LadeErgebnis` mit `code` `&"L1"` bis `&"L10"`. Die Darstellung hält den gewählten Bildschirm als Darstellungszustand und liest Meldungen des Spielstands über dessen Lesesicht, nie Kern-Interna oder den Adapter.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reine Zuordnung in GDScript; headless prüfbar.

---

## Acceptance Criteria

- [ ] **AC-1 Tabelle (GDD AC-2).** Meldet ein Fake-Spielstand nacheinander L1 bis L10, jedes einmal im Tab und einmal in der App, wählt der Einstieg je Fall genau den Bildschirm und Zustand der Zeile aus Regel 2 (L2 App: Gründungsblatt mit Import-Link; L3 Tab: Anleitung; L1: Karte, Zustand Bereit; L4 bis L9: Meldung; L10: Sheet „Speichern nicht möglich“, danach Gründungsblatt).
- [ ] **AC-2 Knöpfe der Meldung.** „Neue Welt“ steht genau bei L4, L5 und L6; L6 bietet Rohexport statt Export; L7 hat kein „Neue Welt“; L9 hat kein „Ja“.
- [ ] **AC-3 Genau einmal.** Je Start wechselt der Einstieg genau einmal vom Ladebildschirm auf einen Bildschirm. Ein Code außerhalb von L1 bis L10 ist ein Programmfehler (Assertion im Testbau), kein Bildschirm.

---

## Implementation Notes

- Tab oder App liest der Einstieg aus dem Ladeergebnis bzw. der Lesesicht des Spielstands (`SpeicherUmgebung.ist_app` ist Spielstand-intern); der Einstieg ruft `JavaScriptBridge` nie selbst (Manifest Presentation, Forbidden).
- Die Erkennung iOS gegen andere (Text der Anleitung) gehört zu Story 008 und ist gesperrt.
- Zuordnung als Daten (Tabelle), nicht als verschachtelte Bedingungen.

---

## Out of Scope

- Echte Bildschirme: Karte, Gründungsblatt (Reederei-Identität), Meldung und Uhr-Rückfrage (Spielstand, Simulationskern UI), Anleitung (Story 008)
- L10 bis zur Gründung im Arbeitsspeicher (Story 005)

---

## Files

- `src/anzeige/einstieg/verteilung.gd` (neu), `src/anzeige/einstieg/einstieg.gd` (Ablaufsteuerung, neu)
- `tests/unit/einstieg/einstieg_verteilung_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_verteilung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-003-ladebildschirm.md`
- Unlocks: Stories 005, 007, 008
