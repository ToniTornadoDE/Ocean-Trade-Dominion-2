# Story 013: Kandidaten für die Prognose und Neuprüfung vor dem Bestätigen

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 3 und 12; Edge Case „Zustand ändert sich zwischen Prognose und Bestätigen“; AC-22, AC-25)
**Requirement**: `TR-brennpunkte-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Für den geöffneten Brennpunkt liefert die Lesesicht die Kandidaten für die Prognose: die angebotenen, nicht gesperrten Einträge als fertige Kommandos mit absolutem Zielwert, höchstens `massnahmen_je_brennpunkt`. Beim Öffnen der Liste entsteht kein Kandidat. Brennpunkte rechnet keinen Verlauf vor. Ist der Zielwert vor dem Bestätigen schon erreicht, lehnt das besitzende System mit `soll_unveraendert`, `takt_unveraendert` oder `wahl_unveraendert` ab, und die nächste Lesung liefert den neuen Katalog.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, §4)
**ADR Decision Summary**: Brennpunkte erzeugt Kandidaten und sendet nie; die Oberfläche fordert die Prognose an und sendet den bestätigten Kandidaten über `KommandoPort`. Das besitzende System prüft beim Senden neu.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kandidaten als tiefe Kopien der `Kommando`-Objekte, damit die Oberfläche sie nicht in der Lesesicht verändert.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht. Für den Empfänger gilt dort: Steuerung über `PrognosePort.lauf_anfordern(quelle, kandidaten, anlass)`; Bestätigen läuft über `KommandoPort`, nicht über den Port (ADR-0006 §2).
- Required: absolute Zielwerte; gesperrte Einträge nie als Kandidat
- Forbidden: Fork oder Vorausrechnung in Brennpunkte; Senden

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-22** GIVEN BM-1 mit drei Brennpunkten, WHEN die Liste gelesen wird, THEN erhält das `Prognose-Double` 0 Aufrufe. WHEN die Kandidaten von FB(1, A) abgerufen und an das `Prognose-Double` übergeben werden, THEN sind es genau die angebotenen Kommandos mit absolutem Ziel, also `schiffszahl_setzen(A, 3)` und nie „+1“. Brennpunkte rechnet dabei keinen Verlauf.
- [x] **AC-17 (Teil Prognose)** GIVEN ein gesperrter Eintrag, WHEN die Kandidaten abgerufen werden, THEN fehlt er.
- [x] **AC-25** GIVEN Takt(B) mit Angebot `schiffszahl_setzen(B, 3)`, WHEN B vor dem Bestätigen schon 3 Schiffe hat, THEN liefert die Prüfung `soll_unveraendert` des besitzenden Systems, und die nächste Lesung des Katalogs enthält den Eintrag nicht mehr. Entsprechend für `takt_unveraendert` und `wahl_unveraendert`.

---

## Implementation Notes

- `BrennpunkteLesesicht.kandidaten(brennpunkt) -> Array[Kommando]`; der Aufruf von `PrognosePort.lauf_anfordern` beim Öffnen gehört der Entscheidungs-Oberfläche. Der Test spielt diesen Aufrufer mit dem `Prognose-Double` nach.
- Der Anlass `&"katalog_neu"` nach `*_unveraendert` gehört ebenfalls der Oberfläche.

---

## Out of Scope

- Prognose-Lauf selbst: Epic `prognose` (noch ohne Stories)
- Senden, „Wird gesichert“, Doppeltipp (AC-27, AC-36): Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd` (geändert: `kandidaten`, `neu_pruefen`)
- `tests/unit/brennpunkte/brennpunkte_kandidaten_test.gd` (neu)
- `production/epics/brennpunkte/EPIC.md` (Zeile 013)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_kandidaten_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-010-annehmbarkeit-ueber-kommando-pruefen.md`
- Unlocks: `production/epics/brennpunkte/story-016-integration-massnahme-und-kosten.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-22, AC-17 Teil Prognose, AC-25)
**Deviations**: None
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_kandidaten_test.gd` (8 Tests); Gesamtsuite 2877 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt: APPROVED)

## Calls beyond the design
- `BrennpunkteLesesicht.kandidaten(brennpunkt, sichten, regeln, kommandos)` und `neu_pruefen(kommando, kommandos) -> StringName` (leer = angenommen, sonst Grund unverändert) · kept 2026-12-15
- Kandidaten sind Kopien (besitzer, art, eingriff_id, tiefe nutzdaten); `zeitstempel`/`quelle` bleiben Standard · kept 2026-12-15
