# Story 031: Standardszenario `SR` und Determinismus

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Acceptance Criteria: Szenario `SR`, Determinismus; AC-43, AC-44, AC-45)
**Requirement**: `TR-schiffe-005`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Szenario `SR` besteht aus `S1`, `W1`, `EG-Double` mit 1 Kai je Hafen und `FN-Double` mit 20 TEU je Anfrage. Besitzer 1 hat K an den Häfen 1, 4, 6 und H an 2, 5; Besitzer 2 hat zwei H an Hafen 5. Tag 0: `schiffszahl_setzen` L auf 4 und N auf 2. Tag 1: L auf 2. Tag 2: `takt_setzen` L auf Stufe 1. Tag 3: L auf 5. Tag 4: `linie_aufloesen` L. Ende nach Tag 6. Diese Story baut das Szenario und prüft Determinismus, Nachholen und Speichern und Laden. Der Web-Teil von AC-43 (Chromium, Safari) gehört in den Golden-Run des Hosts und ist hier ausdrücklich nicht enthalten.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidungen 1 und 2); ADR-0008: Test- und Messinfrastruktur (§4 Determinismus-Tests)
**ADR Decision Summary**: Gleiche Eingabe, gleiche Folge, bitgleicher Zustand; Live, Nachholen und Laden ergeben dieselbe Prüfsumme. Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (K1).
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Lauf ist headless; Zeiten sind Hinweise, kein Nachweis gegen Budgets. Die Prüfsumme wird in Wortfolge verglichen, nicht über `Dictionary`-Reihenfolge.

**Control Manifest Rules (this layer)**:
- Required: Determinismus-Test mit umgekehrter Einfügefolge gleichzeitiger Ereignisse; CI prüft E und jeden System-Zähler
- Forbidden: Zufall im System; Uhr, `OS`, `Time`
- Guardrail: E ist im Szenario 0

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [ ] **AC-43 (headless)** GIVEN `SR`, WHEN es zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, THEN sind der Zustandsschlüssel `schiffe`, Log und P bitgleich, und E ist 0.
- [ ] **AC-44** GIVEN `SR`, WHEN es sekundenweise live, in einem Stück nachgeholt und mit Speichern und Laden am Ende von Tag 3 läuft, THEN ist P in allen drei Läufen gleich.
- [ ] **AC-45 (Szenario)** GIVEN `SR`, WHEN der Zustand gelesen wird, THEN liegt er unter `schiffe`, Version 1, Schiffe aufsteigend nach `quelle`, und das System hat 0 Zufallsziehungen; wenn ein Fork `schiffszahl_setzen` ausführt, bleibt P des Hauptverlaufs unverändert.
- [ ] GIVEN das Kommando-Log des Laufs, WHEN es gelesen wird, THEN steht die Kommandoart als Name `schiffszahl_setzen`, nie als Nummer.

---

## Implementation Notes

- Das Szenario besteht aus einer Konstantendatei mit der Kommandofolge und einer Fabrikfunktion für den Anfangszustand; die Fixture liegt in `tests/fixtures/schiffe/`.
- Der Test nutzt das echte Liniennetz (Linien L, M, N, alle Stufe 3) und die Doubles aus Story 006. Fracht und Engpass sind Doubles; die Prüfung gegen die echten Systeme gehört zu deren Epics und zum Standardszenario `SZ` des Kerns.
- Der Web-Teil von AC-43 und der Lauf auf dem iPhone sind offene Punkte des Berichts; der Golden-Run des Hosts (ADR-0008 §5) übernimmt sie, sobald `SR` dort eingebunden ist.

---

## Out of Scope

- Golden-Run in Chromium und Safari (Epic `host`, ADR-0008 §5)
- Story 032 und 033: Last- und Gerätebudget

---

## Files

- `tests/fixtures/schiffe/sr_szenario.gd`
- `tests/integration/schiffe/schiffe_determinismus_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_determinismus_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-021-umlauf-durchlauf.md`, `story-026-linie-aufgeloest.md`, `story-028-zustandsuebergaenge-gesamt.md`, `story-029-regeldaten-wirken-spaeter.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes System), `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md` (Speichern und Laden, AC-44), `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md` (Nachholen, Fork, `SZ`)
- Unlocks: `story-032-burst-grenze-7000-ereignisse.md`, `story-033-geraetebudget-7000-ereignisse.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Nachholen, Fork und `SZ` liefern die Kern-Stories 023, 026 und 012. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: AC-44 speichert und lädt am Ende von Tag 3; das liefern Spielstand-Story 030 und 044. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
