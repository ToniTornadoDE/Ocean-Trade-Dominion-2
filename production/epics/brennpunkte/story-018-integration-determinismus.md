# Story 018: Integration: Determinismus über alle Befundarten, headless und Web

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 13; AC-23; AC-4 letzte Zeile, Teil Web)
**Requirement**: `TR-brennpunkte-003`, `TR-brennpunkte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Über 10 Spieltage mit allen Befundarten werden Listen, Kataloge, Log und P bitgleich verglichen: zwei Headless-Läufe, einer mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, mit 1000 Lesungen nach jedem Ereignis. Brennpunkte zieht 0 Zufallswerte, plant 0 Ereignisse und schreibt keinen Zustandsschlüssel; E ist 0. Dasselbe gilt im Web-Build in Chromium und Safari.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Golden-Run, Fließkomma-Scan); ADR-0005 (§3); ADR-0001 (Determinismus)
**ADR Decision Summary**: Determinismus wird über Golden-Run und Prüfsumme belegt; ein Scan findet Fließkomma in Fachlogik; Lesesichten sind wirkungsfrei.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export (Templates in `.godot-sdk/`); Browserprüfung über das Plugin `playwright@claude-plugins-official`, nicht über den eingebauten Browser. Es gibt keine `@playwright/test`-Suite.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln und ADR-0008.
- Required: bitgleicher Vergleich von Listen, Katalogen, Log und P
- Forbidden: Zufall, Zeitabfragen, Fließkomma in `src/systeme/brennpunkte/`

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-23 (headless)** GIVEN BM-1 mit allen Befundarten über echte Systeme, 10 Tage, WHEN der Lauf zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, und nach jedem Ereignis 1000 Lesungen stattfinden, THEN sind Listen, Kataloge, Log und P bitgleich. Brennpunkte zieht 0 Zufallswerte, plant 0 Ereignisse und schreibt keinen Zustandsschlüssel. E ist 0.
- [ ] **AC-23 (Web)** GIVEN derselbe Lauf im Web-Build, WHEN er in Chromium und Safari läuft, THEN sind die Ergebnisse gleich dem Headless-Lauf; dazu der Grenzfall `teil_still` mit `t_jetzt` 2^33 − 1 aus AC-4.
- [ ] GIVEN der Fließkomma- und Architektur-Scan, WHEN er über `src/systeme/brennpunkte/` läuft, THEN findet er kein Fließkomma, keinen Zufall, keine Zeitabfrage und keine Nennung konkreter Klassen anderer Systeme.

---

## Implementation Notes

- Szenario und Vergleich nach dem Golden-Run-Muster (`simulationskern/story-043`); der Web-Teil legt die Vergleichswerte als JSON in `production/qa/evidence/`.
- Safari kann im Plugin als WebKit laufen; reicht das nicht, im Bericht als offen nennen.

---

## Out of Scope

- Antwortzeit des Sheets (TR-brennpunkte-009): Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `tests/integration/brennpunkte/brennpunkte_determinismus_test.gd`
- `production/qa/evidence/brennpunkte-determinismus-web.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_determinismus_test.gd` — must exist and pass; Web-Vergleich als JSON in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-012-natuerlicher-stopp.md`, `production/epics/brennpunkte/story-016-integration-massnahme-und-kosten.md`, `production/epics/brennpunkte/story-017-integration-stabilitaet-und-schwellenwechsel.md`, `production/epics/simulationskern/story-043-golden-run.md`
- Unlocks: —
