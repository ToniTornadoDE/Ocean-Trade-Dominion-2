# Story 035: Mit dem Kern — Wächter bei zwei Instanzen

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-44** GIVEN zwei Kern-Instanzen auf `FS`, Tab 1 mit Generation 5 und Tab 2, der Generation 6 beansprucht, Journal-Einträge nach Regel 9 löscht und einen Platz schreibt, WHEN Tab 1 danach einen Platz, einen Journal-Eintrag beziehungsweise `zuletzt_aktiv` schreiben will, THEN bricht seine Transaktion ohne Schreiben ab, Tab 1 ist Gesperrt mit „woanders geöffnet“, Plätze und Journal sind bytegleich zum Stand vor dem Versuch, und `klein` enthält nur die Einträge von Tab 2.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus spielstand/047 AC-B4) Test auf Kern-Ebene für Spielstand AC-5 mit echter Journal- und `zuletzt_aktiv`-Antwort nach einem gescheiterten Platz (Story 046 deckte nur `Laden` direkt und `t_platz_ok_s`).
- [x] **AC-B2** (aus spielstand/047 AC-B5) AC-4 belegt über das Signal `SpielstandErsetzen.ersetzt` mit Ergebnis `ok`; klären und festhalten, ob das Ersetzen hinter einem schweigenden Journal-Eintrag im FakeAdapter wartet.
- [x] **AC-B3** (aus spielstand/047) `log_beginn` nach der Formel (Regel 14) auch mit einem offenen Kontrollauftrag ohne Zwischenstand: GIVEN ein offener Auftrag mit `log_start` 4 und `log_ende` 10, WHEN ein Platz geschrieben und geladen wird, THEN ist `log_beginn` 4 und der Abschnitt `log` trägt die Kommandos 4 bis 9.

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

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-031-zweite-instanz-und-generation.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Story 036

## Completion Notes (2026-12-14)

- `tests/integration/spielstand/spielstand_kern_waechter_test.gd` (6 Tests): AC-44 in drei Tests (Platz, Journal-Eintrag, zuletzt_aktiv über `sichtbarkeit_setzen(false)`), je mit zwei Kernen auf einem `FakeAdapter` (Tab 1 Generation 5, Tab 2 Generation 6), Stores bytegleich vor/nach dem Versuch, `klein` nur mit Werten von Tab 2.
- AC-B1: echte Journal- und zuletzt_aktiv-Antwort `ok` nach gescheitertem Platz ändern `nicht_gesichert`, `gekuerzt_bis`, `t_platz_ok_s` nicht. Der Journal-Eintrag geht über den Port, weil der Kern nach dem Scheitern Kommandos ablehnt und ein offener Eintrag das Platzschreiben sperrt.
- AC-B2 geklärt: Das Ersetzen wartet hinter dem schweigenden Journal-Eintrag (`wartende()` 1, `ersetzt` bleibt aus); nach der Antwort kommt `ersetzt` mit `ok`.
- AC-B3: ein offener Auftrag liegt immer an einem Zwischenstand (ohne Zwischenstand endet er sofort, `GRUND_ZWISCHENSTAND_FEHLT`); getestet mit Zwischenstand und offenem Auftrag bei Index 4: `log_beginn` 4, `log_ende` 10, Abschnitt `log` 4 bis 9, Laden ok.
- Test-Port-Hilfen (`TabPort`, ID-Versatz für Tab 2) liegen in der Testdatei. Kein Produktivcode geändert.
