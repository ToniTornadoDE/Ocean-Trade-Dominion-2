# Story 031: Standardszenario `SR` und Determinismus

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] **AC-43 (headless)** GIVEN `SR`, WHEN es zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, THEN sind der Zustandsschlüssel `schiffe`, Log und P bitgleich, und E ist 0.
- [x] **AC-44** GIVEN `SR`, WHEN es sekundenweise live, in einem Stück nachgeholt und mit Speichern und Laden am Ende von Tag 3 läuft, THEN ist P in allen drei Läufen gleich.
- [x] **AC-45 (Szenario)** GIVEN `SR`, WHEN der Zustand gelesen wird, THEN liegt er unter `schiffe`, Version 1, Schiffe aufsteigend nach `quelle`, und das System hat 0 Zufallsziehungen; wenn ein Fork `schiffszahl_setzen` ausführt, bleibt P des Hauptverlaufs unverändert.
- [x] GIVEN das Kommando-Log des Laufs, WHEN es gelesen wird, THEN steht die Kommandoart als Name `schiffszahl_setzen`, nie als Nummer.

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
- `tests/support/schiffe/sr_lauf.gd` (Lauf-Helfer mit Szenario `SR`, Kommandofolge und Fabrikfunktionen; ersetzt die geplante `tests/fixtures/schiffe/sr_szenario.gd`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_determinismus_test.gd` — must exist and pass

**Status**: [x] Created and passing (6 Tests, Gesamtsuite 3081 Tests, Exit 0)

---

## Dependencies

- Depends on: `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-021-umlauf-durchlauf.md`, `story-026-linie-aufgeloest.md`, `story-028-zustandsuebergaenge-gesamt.md`, `story-029-regeldaten-wirken-spaeter.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes System), `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md` (Speichern und Laden, AC-44), `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-012-sz-standardszenario-fixture.md` (Nachholen, Fork, `SZ`)
- Unlocks: `story-032-burst-grenze-7000-ereignisse.md`, `story-033-geraetebudget-7000-ereignisse.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Nachholen, Fork und `SZ` liefern die Kern-Stories 023, 026 und 012. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: AC-44 speichert und lädt am Ende von Tag 3; das liefern Spielstand-Story 030 und 044. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (Web-Teil von AC-43 und iPhone-Lauf gehören dem Golden-Run des Hosts, nicht dieser Story)
**Deviations**: ADVISORY: kein echter Kern. Der Lauf nutzt das echte Liniennetz, das echte `SchiffeSystem` und die echte `EreignisWarteschlange` mit Phasen aus den Regeldaten, aber einen eigenen Scheduler (`SrLauf`). Live, Nachholen, Speichern/Laden und Fork laufen über diesen Scheduler und die `kopieren()`-Kopien, nicht über `Kern.fork`, `Kern.laden_starten` oder das Kern-Journal. Die Prüfung am echten Kern bleibt offen (Standardszenario `SZ`, Spielstand-Stories). Die Fixture liegt unter `tests/support/schiffe/sr_lauf.gd` statt `tests/fixtures/schiffe/sr_szenario.gd`.
**Test Evidence**: `tests/integration/schiffe/schiffe_determinismus_test.gd` (6 Tests grün; Gegenprobe mit falscher Erwartung scheiterte und ist entfernt)
**Reviewed by**: self, no independent review (Engine-Helfer-Agent in dieser Umgebung nicht startbar)

AC-Belege: AC-43 `test_ac43_umgekehrte_einfuegefolge_gibt_bitgleichen_abschnitt_log_und_p`; AC-44 `test_ac44_live_nachholen_und_laden_geben_dasselbe_p` (+ Gegenprobe); AC-45 `test_ac45_zustand_liegt_unter_schiffe_version_1_aufsteigend_ohne_zufall` und `test_ac45_fork_mit_schiffszahl_setzen_laesst_p_des_hauptverlaufs_unveraendert`; Log-AC `test_log_traegt_kommandoart_als_name_nie_als_nummer`.

## Calls beyond the design
- Die Doubles Fracht und Engpass bleiben beim Laden dieselben Objekte (sie gehören anderen Epics); im Fork bekommen sie frische Doubles. · kept 2026-12-15
- Stufe 3 der Linien gilt als Index 3 der Taktstufen (`takt_s` 21600); `takt_setzen` auf Index 1. · kept 2026-12-15
- Dedupe-Schlüssel der Ereignisse enthält die Zeit (`planungsnummer` bleibt über Reisen gleich). · kept 2026-12-15
- Speicherpunkt "Ende von Tag 3" ist Sekunde `T + 4*86400 - 1`; Ende nach Tag 6 ist `T + 7*86400 - 1`. · kept 2026-12-15
