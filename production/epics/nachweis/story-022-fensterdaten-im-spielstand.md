# Story 022: Fensterdaten des Nachweises im Spielstand

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 6 und 7; Tuning Knobs `nachweis_fenster_max` mit Speicherbedarf; AC-52)
**Requirement**: `TR-nachweis-010` (Einträge in `verwaltung`, außerhalb der Prüfsumme; 21 Fenster, ≤ 1 536 Byte je Fenster)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern holt die Fensterdaten beim Bauen eines Platzes mit `fensterdaten_lesen()` und legt sie im Abschnitt `fenster` unter dem Schlüssel `nachweis` ab (ADR-0002, Version 2 aus simulationskern/067); nach dem Laden gibt er sie mit `zuruecksetzen(fensterdaten)` zurück. Diese Story füllt das Format mit allen Einträgen, Werten und Zuständen und prüft den Rundlauf mit echtem Kern und echter Prognose-Ablage.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 2: Feld „gestartet“ je Fenster; Lücke 3: Zustand je Fenster in den Fensterdaten); ADR-0002: Spielstand und Speicher-Port (§7 Verwaltungsdaten, Abschnitt `fenster` mit `nachweis`, §9 Ladefolge); ADR-0006: Prognose- und Nachweis-Pipeline (§3 Wirkung der Aufrufe, Implementation Guidelines: Verwaltungsdaten außerhalb der Prüfsumme); ADR-0001: Simulationskern (Entscheidung 3 und 7)
**ADR Decision Summary**: Die Fensterdaten des Nachweises sind ein Wertbaum in den Verwaltungsdaten, außerhalb der Prüfsumme. Der Kern liest davon nur den Schlüssel `auftraege` (Paare `[t_z, eingriff_id]`); alle anderen Schlüssel gehören dem Nachweis.
**ADR Version**: 2026-12-16 (ADR-0002); 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher; im Web IndexedDB über die Brücke (nicht Teil dieses Tests). Zahlen im Wertbaum bleiben Ganzzahlen (keine JSON-Zahlen als Fließkomma).

**Control Manifest Rules (Feature / Foundation)**:
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.
- Forbidden: Verwaltungsdaten gehen nicht in die Prüfsumme ein (ADR-0002).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-52, Tuning Knobs), auf diese Story zugeschnitten:*

- [ ] **AC-1 Rundlauf (GDD AC-52).** GIVEN E1 bis E3 in einem Fenster mit echter Prognose-Ablage, WHEN der Spielstand gesichert und neu geladen wird, THEN liegen die Einträge in `verwaltung`, die Prüfsumme ist mit und ohne Nachweis-Daten gleich, und die Ergebnisse erscheinen nach dem Laden erst gemeinsam mit dem letzten Verlauf.
- [ ] **AC-2 Inhalt.** Nach Sichern und Laden sind alle gehaltenen Fenster mit Beginn, `t_ende`, Werten an `t_z`, gesichertem Hauptwert, Werten der Verläufe, Gründen, festgeschriebenen Ergebnissen und Zuständen wortgleich vorhanden; je Fenster stehen das Feld „gestartet“ (erster `kontrolle_gestartet` empfangen, ADR-0015 Lücke 2) und der Zustand des Fensters (Wartet, Wird gerechnet, Bereit, Gesehen, Im Logbuch) in den Fensterdaten; der Schlüssel `auftraege` enthält genau die offenen Paare `[t_z, eingriff_id]`.
- [ ] **AC-3 Größe.** Ein Fenster mit 3 Maßnahmen, 2 Investitionen und Rest belegt in den Fensterdaten höchstens 1 536 Byte; 21 Fenster belegen höchstens 21 · 1 536 Byte (≈ 32 KB). Ein Test misst die serialisierte Größe.

---

## Implementation Notes

- Das Format ist ein Wertbaum (Dictionary/Array/int/String); keine Objekte und keine Fließkommazahlen.
- „gestartet“ und der Zustand je Fenster gehören dem Nachweis und liegen in seinem Teil des Wertbaums, nicht in `fenster.kontrolle` (das führt der Kern, simulationskern/071). AC-3 zählt beide Felder mit.
- Für die Größe zählt die Form, in der der Kern den Abschnitt `fenster` schreibt (`Kern._fenster_abschnitt_anhaengen`).
- Eine Version des Nachweis-Teils hilft späteren Migrationen; ob der Nachweis eine eigene Versionsnummer im Wertbaum führt, entscheidet `/dev-story` (die Migration des Abschnitts `fenster` gehört dem Kern, `AbschnittMigration._fenster`).

---

## Out of Scope

- Story 023: Neuladen während „Wird gerechnet“.
- prognose/016: Sichern der Prognose-Ablage.

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_fenster.gd`
- `tests/integration/nachweis/nachweis_spielstand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_spielstand_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/simulationskern/story-055-kern-arbeit-offen.md`, `production/epics/simulationskern/story-067-laden-baut-nachweis-fenster-wieder-auf.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`
