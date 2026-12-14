# Story 017: Integration: liegen bleiben, Schwellenwechsel, aufgelöste Linie

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 8; Edge Cases „Bezugsklasse wechselt“, „Linie aufgelöst“; AC-14, AC-28, AC-29)
**Requirement**: `TR-brennpunkte-003`, `TR-brennpunkte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Über echte Systeme wird geprüft: Ein Brennpunkt bleibt liegen, solange seine Bedingung gilt, kostet nichts und läuft nie ab; Lesungen ändern nichts am Verlauf. Er verschwindet von selbst, wenn die Bedingung nicht mehr gilt, auch ohne abgebaute Ladung beim Wechsel der Bezugsklasse. Eine aufgelöste Linie trägt keinen Brennpunkt; ihre Ladung zählt nach dem neuen Wegplan.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3); ADR-0008 (Golden-Run, Test-Seams)
**ADR Decision Summary**: Berechnete Lesesichten wirken nicht auf Zähler, Zufallsindex, Fehlerzähler oder Prüfsumme; ein Lauf mit Lesungen ist gleich einem ohne.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless-Lauf mit gdUnit4.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: Vergleich von P-Verlauf und Log mit und ohne Lesungen
- Forbidden: Rückwirkung beim Lesen

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-14** GIVEN FB(1, A) liegt 30 Spieltage unverändert, WHEN die Liste täglich gelesen wird, THEN bleibt der Brennpunkt gemeldet, und Kontostand, P-Verlauf und Log sind gleich wie in einem Lauf ohne Lesungen. WHEN die Ladung ohne Maßnahme unter 180 TEU fällt, THEN ist er bei der nächsten Lesung weg.
- [ ] **AC-28** GIVEN FB(1, A) mit Bezugsklasse K und 300 TEU wartend, WHEN die Mehrheit der Schiffe von A auf H wechselt, THEN steigt die Schwelle von 180 auf 450, und der Frachtberg verschwindet ohne abgebaute Ladung. Beim Rückwechsel erscheint er wieder.
- [ ] **AC-29** GIVEN FB(2, B), WHEN B aufgelöst wird, THEN trägt B keinen Brennpunkt mehr, und die Ladung zählt nach dem neuen Wegplan, gegebenenfalls als „kein Weg“ zu keiner Linie.

---

## Implementation Notes

- Szenario auf BM-1 mit echten Systemen Liniennetz, Schiffe, Fracht, Engpass; Kontostand aus Wirtschaft oder `WA-Double`.
- Bezugsklasse nach Liniennetz Formulas (Mehrheit, bei Gleichstand die langsamere) aus `schiffe/story-003`.

---

## Out of Scope

- Story 018: Determinismus bei umgekehrter Einfügefolge und im Web-Build

---

## Files

- `tests/integration/brennpunkte/brennpunkte_stabilitaet_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_stabilitaet_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-008-liste-ordnung-und-gesamtzahl.md`, `production/epics/schiffe/story-003-bezugsklasse-fuer-planung.md`, `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md`, `production/epics/fracht/story-029-integration-wegplan-mit-liniennetz-und-schiffe.md`
- Unlocks: `production/epics/brennpunkte/story-018-integration-determinismus.md`
