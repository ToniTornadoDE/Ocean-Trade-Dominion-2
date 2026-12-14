# Story 016: Integration: jede Maßnahme ein Kommando mit eigener ID, ohne Kosten

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 1 und 14; Edge Cases „gegenläufige Maßnahmen“, „Maßnahme zurücknehmen“; AC-6, AC-24)
**Requirement**: `TR-brennpunkte-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Mit echtem Kern, Liniennetz, Schiffe sowie Engpass und Grundsätze wird geprüft, dass jede angenommene Maßnahme genau ein Kommando mit genau einer eigenen Eingriffs-ID ist, gleich wo sie gegeben wird. Es gibt kein Bündel. Maßnahmen kosten kein Geld und haben keine Sperrfrist; eine Rücknahme ist eine neue Maßnahme mit neuer ID. Den Sender spielt das Testgerüst über `KommandoPort.kommando_senden` nach.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §7); ADR-0001 (Kommando-Log mit Eingriffs-IDs)
**ADR Decision Summary**: Der Kern vergibt die Eingriffs-ID bei der Annahme in `kommando_senden` aus einem Zähler; ein Logeintrag enthält genau ein Kommando. Brennpunkte sendet nie.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Kommandos und Sendern.
- Required: Spielerkommandos nur in Live, über `KommandoPort`
- Forbidden: Senden aus Brennpunkte; Buchung für Maßnahmen

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-6** GIVEN BM-1 mit echtem Kern, Liniennetz, Schiffe sowie Engpass und Grundsätze, WHEN `takt_setzen(B, 2)` als Kandidat eines Brennpunkts, `grundsatz_setzen(bei_stau, kurz_laden)` und `schiffszahl_setzen(A, 3)` ohne Brennpunkt angenommen werden, THEN gilt jedes als Maßnahme (Art, Besitzer 1, ID ≠ 0) mit genau einer eigenen Eingriffs-ID; die IDs sind drei aufeinanderfolgende Werte aus dem Kern-Zähler, und kein Logeintrag enthält mehr als ein Kommando.
- [ ] **AC-24** GIVEN Live, WHEN in derselben Spielsekunde `takt_setzen(A, 2)` und `schiffszahl_setzen(C, 1)` gesendet werden, THEN werden beide angenommen, und `WA-Double` meldet keine Buchung. Unmittelbar danach wird `takt_setzen(A, 3)` angenommen (Rücknahme). Alle drei haben verschiedene IDs.
- [ ] GIVEN gegenläufige Maßnahmen auf derselben Linie an zwei Brennpunkten, WHEN beide angenommen werden, THEN hat jede eine eigene ID, und die spätere setzt den Wert (Edge Case).

---

## Implementation Notes

- „Am Brennpunkt“, „im Grundsätze-Blatt“, „im Linien-Panel“ unterscheiden sich nur darin, ob der Kandidat aus der Lesesicht stammt; das Testgerüst sendet beide Wege.
- Das Epic `wirtschaft` liefert die Buchungs-Lesesicht; ist sie nicht greifbar, bleibt das `WA-Double`.

---

## Out of Scope

- Sendeablauf der Oberfläche (AC-27, AC-36): Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `tests/integration/brennpunkte/brennpunkte_massnahme_id_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_massnahme_id_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-013-kandidaten-und-neupruefung.md`, `production/epics/brennpunkte/story-014-sperre-ausserhalb-live.md`, `production/epics/brennpunkte/story-015-hinweis-ohne-eigenen-nachweis.md`, `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`, `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`, `production/epics/schiffe/story-011-schiffszahl-setzen-pruefkette.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`
- Unlocks: `production/epics/brennpunkte/story-018-integration-determinismus.md`
