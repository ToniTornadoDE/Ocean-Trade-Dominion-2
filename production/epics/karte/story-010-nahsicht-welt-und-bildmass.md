# Story 010: Nahsicht und Welt auf Ruf, Neuberechnung bei geändertem Bildmaß

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 4 und 5; States „Ausschnitt“; Edge Case „Bildmaß ändert sich“; AC-17, AC-21)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Nah und Welt, Ausgang Ausschnitt-Zustand), `TR-karte-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

System 17 ruft „Nah“ oder „Welt“; die Karte besitzt Zustand, Mitte und Verschieben. Mitte beim Einschalten ist der zuletzt angetippte Hafen oder Linienpunkt dieses Besuchs, sonst die Mitte der Welt. Wechsel in 250 ms. Ändert sich das Bildmaß (`PlattformLage.lage_geaendert`), rechnet die Karte Maßstab und Platzwahl ohne Übergang neu und behält die Mitte.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Darstellungszustand, Ruf-Schnittstellen); ADR-0009: Web-Plattform-Bündel (§4 Safe Area, `lage_geaendert`)
**ADR Decision Summary**: Ausschnitt und Mitte sind Darstellungszustand der Karte. Jede Änderung der `PlattformLage` löst `lage_geaendert` aus; die Karte rechnet `massstab_ue` und Platzwahl ohne Übergang neu.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Übergänge als `Tween` mit injizierter Zeit im Test; Viewport-Größe über die `PlattformLage`, nicht über `JavaScriptBridge`.

**Control Manifest Rules (this layer)**:
- Required: Darstellungszustand (Kamera, Auswahl) ja, Spielzustand nie.
- Forbidden: `JavaScriptBridge` direkt.

---

## Acceptance Criteria

- [ ] **AC-17** (Regel 5) **GIVEN** `KN_REF`, **WHEN** Hamburg angetippt und dann „Nah“ gerufen wird, **THEN** liegt Hamburg nach der Klemmung in der Mitte der Kartenfläche. Ohne Tipp in diesem Besuch liegt die Mitte der Welt dort. Jeder neue Besuch beginnt in der Übersicht.
- [ ] **AC-21** **GIVEN** die Nahsicht mit Mitte Hamburg, **WHEN** sich die Bildhöhe von 844 auf 700 dp ändert, **THEN** ist `massstab_ue` neu gerechnet, die Platzwahl ist einmal gelaufen, Hamburg bleibt in der Mitte (nach Klemmung), und es gibt keinen Übergang.

---

## Implementation Notes

- Ausgang „Ausschnitt-Zustand“ (Übersicht/Nahsicht) bei jedem Wechsel, damit 17 den Knopf „Nah“/„Welt“ zeigt.
- Wechsel 250 ms; reduzierte Bewegung: Schlussbild. Während des Laufs wird „Nah“ ignoriert (Story 014).
- Bestehender Auto-Versatz wird bei Bildmaß-Änderung neu gerechnet (Edge Case), ohne Übergang.
- Querformat: dieselbe Formel, die Höhe begrenzt; den Hinweis zeigt 17.
- Ein „Besuch“ beginnt mit dem Öffnen (Rückkehr-Ansicht); die Karte setzt dabei Ausschnitt und letzten Tipp zurück.

---

## Out of Scope

- Story 003: Formeln
- Story 006: Platzwahl-Lauf selbst
- Story 013: Ruf „Welt“ von System 19

---

## Files

- `src/anzeige/karte/karte_ausschnitt.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/integration/karte/karte_ausschnitt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_ausschnitt_test.gd` mit `FAKE_17` und `FestePlattform`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-006-platzwahl-in-schritten.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-013-einstieg-rechtecke-und-fuehrungsring.md`
