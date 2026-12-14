# Story 015: Maßnahme erkennen und Hinweis „Ohne eigenen Nachweis“

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 1, 2 und 4; Edge Cases Nachweis-Grenze, KI-Reederei; AC-7, AC-9)
**Requirement**: `TR-brennpunkte-005`, `TR-brennpunkte-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Kommando ist genau dann eine Maßnahme, wenn es eine der Arten `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen` hat, dem Spieler gehört und eine Eingriffs-ID ≠ 0 trägt. KI-Kommandos (ID 0) und Investitionen sind keine Maßnahmen; `linie_kaufen` und `kai_kaufen` tragen eine ID und zählen getrennt. Hat das laufende Fenster schon `eingriffe_nachweis_max` Maßnahmen, meldet die Lesesicht vor dem Bestätigen den Hinweis „Ohne eigenen Nachweis“. Gesperrt wird nie.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, Log-Lesesicht); ADR-0001 (Entscheidung 2, Kontrollverläufe)
**ADR Decision Summary**: Die Zählung der Maßnahmen im Fenster liest Brennpunkte über die Log-Lesesicht; der Kern begrenzt die Kontrollverläufe je Fenster auf `eingriffe_nachweis_max` und zählt Investitionen getrennt.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesewegen.
- Required: Fenstergrenze vom Kern; `eingriffe_nachweis_max` aus den Regeldaten des Kerns
- Forbidden: Sperre des Planens oder Bestätigens wegen der Grenze; eigene Markierung „Maßnahme“ im Kern

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-7** GIVEN die KI (Besitzer 2) gibt `schiffszahl_setzen(N, 3)` und der Spieler `linie_kaufen`, WHEN das Log gelesen wird, THEN trägt das KI-Kommando ID 0, ist keine Maßnahme und erscheint nicht in der Liste des Spielers. `linie_kaufen` trägt eine ID, ist aber keine Maßnahme.
- [ ] **AC-9** GIVEN im laufenden Fenster sind 2 Maßnahmen und 1 `linie_kaufen` angenommen, WHEN eine weitere Maßnahme gewählt wird, THEN fehlt der Hinweis. Ist auch diese dritte angenommen und wird eine vierte gewählt, liefert die Lesesicht den Hinweis; die Maßnahme wird angenommen, wirkt und hat eine ID. Der Kern meldet für sie keinen Kontrollverlauf. Nach Beginn eines neuen Besuchs fehlt der Hinweis wieder. Es wird nie etwas gesperrt.
- [ ] GIVEN viele kleine Maßnahmen im Fenster, WHEN gelesen wird, THEN bleibt jeder Katalog-Eintrag angeboten; es gibt keine Kosten und keine Sperrfrist (Regel 14, Edge Case „viele kleine Maßnahmen“).

---

## Implementation Notes

- Ein Prädikat `ist_massnahme(log_eintrag) -> bool` als einzige Quelle; Story 011 nutzt es ebenfalls.
- AC-9 läuft mit echtem Kern (Besuch, Fenster, Kontrollaufträge) und den Doubles der Fachsysteme; `linie_kaufen` als Log-Eintrag über das Testgerüst des Kerns, solange `investitionen` keine Stories hat.
- Textschlüssel `bm_ohne_nachweis` (UX-Spec K5); die Lesesicht liefert nur das Flag.

---

## Out of Scope

- Anzeige des Hinweises im Sheet: Presentation-Epic Entscheidungs-Oberfläche (AC-32)
- Kontrollverläufe selbst: Epic `simulationskern`, Epic `nachweis`

---

## Files

- `src/systeme/brennpunkte/brennpunkte_bearbeitet.gd`
- `tests/integration/brennpunkte/brennpunkte_nachweis_hinweis_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_nachweis_hinweis_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-011-bearbeitet-aus-dem-besuchslog.md`, `production/epics/simulationskern/story-037-besuch-und-fenster.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: `production/epics/brennpunkte/story-016-integration-massnahme-und-kosten.md`
