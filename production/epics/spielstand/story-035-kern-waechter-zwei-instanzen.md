# Story 035: Mit dem Kern — Wächter bei zwei Instanzen

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§4)
**ADR Decision Summary**: Jede Transaktion liest zuerst den Wächter ihres Stores; ist er höher als die eigene Generation, bricht sie ohne Schreiben ab und der Spielstand geht nach Gesperrt „woanders geöffnet“. Das Beanspruchen ist die einzige Transaktion über mehrere Stores.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt zwei echte Kern-Instanzen auf demselben `FS`.

**Control Manifest Rules (Foundation)**:
- Required: Jeder Tab beansprucht beim Laden eine eigene Generation.
- Required: `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort.klein_schreiben`; der Spielstand und der Host haben dafür keinen eigenen Weg.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-44** GIVEN zwei Kern-Instanzen auf `FS`, Tab 1 mit Generation 5 und Tab 2, der Generation 6 beansprucht, Journal-Einträge nach Regel 9 löscht und einen Platz schreibt, WHEN Tab 1 danach einen Platz, einen Journal-Eintrag beziehungsweise `zuletzt_aktiv` schreiben will, THEN bricht seine Transaktion ohne Schreiben ab, Tab 1 ist Gesperrt mit „woanders geöffnet“, Plätze und Journal sind bytegleich zum Stand vor dem Versuch, und `klein` enthält nur die Einträge von Tab 2.
- [ ] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus spielstand/047 AC-B4) Test auf Kern-Ebene für Spielstand AC-5 mit echter Journal- und `zuletzt_aktiv`-Antwort nach einem gescheiterten Platz (Story 046 deckte nur `Laden` direkt und `t_platz_ok_s`).
- [ ] **AC-B2** (aus spielstand/047 AC-B5) AC-4 belegt über das Signal `SpielstandErsetzen.ersetzt` mit Ergebnis `ok`; klären und festhalten, ob das Ersetzen hinter einem schweigenden Journal-Eintrag im FakeAdapter wartet.
- [ ] **AC-B3** (aus spielstand/047) `log_beginn` nach der Formel (Regel 14) auch mit einem offenen Kontrollauftrag ohne Zwischenstand: GIVEN ein offener Auftrag mit `log_start` 4 und `log_ende` 10, WHEN ein Platz geschrieben und geladen wird, THEN ist `log_beginn` 4 und der Abschnitt `log` trägt die Kommandos 4 bis 9.

---

## Implementation Notes

- Ergänzt Kern AC-45 und AC-66. Die Anzeige „Woanders geöffnet“ liefert Story 039.

---

## Out of Scope

- Story 036: dieselbe Prüfung gegen `IdbAdapter`.

---

## Files

- `tests/integration/spielstand/spielstand_kern_waechter_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_waechter_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-031-zweite-instanz-und-generation.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Story 036
