# Story 037: Engpass holt `WirtschaftApi` über `apis_verdrahten`, auch im Fork

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (umgesetzt, In Review; angelegt durch producer, Planung Sprint 21; Grundlage ADR-0005 Nachtrag 2026-12-16 zu §1 und §8)

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Formulas `wert_ersatz`; Regel 7 Beim Laden `wertvoll`)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund S20-A7 (`production/sprints/sprint-020-adr-entwuerfe.md`, Nachtrag 1): Engpass holt die `WirtschaftApi` nicht in `apis_verdrahten`. Der Host setzt sie nach `Kern.starten` über `Engpass.wirtschaft_setzen` (`src/host/host_start.gd`, `_wirtschaft_an_engpass`). `Engpass.kopieren()` übernimmt `_wirtschaft` nicht. In jedem `KernFork` liefert `wert_ersatz` deshalb 0, und die Wahl `wertvoll` ordnet im Fork anders als im Hauptverlauf. Prognose und Nachweis (ADR-0006) laufen damit für jeden Spieler mit `wertvoll` anders als der echte Verlauf. Der Fehler ist aus dem Code abgeleitet, nicht durch einen Test belegt.

**ADR Governing Implementation**: ADR-0005 §8 und §1 (Nachtrag 2026-12-16 „Zugang Engpass → Wirtschaft“, vom Nutzer freigegeben am 2026-12-16, `3a2956ea`)
**ADR Decision Summary**: Engpass holt die `WirtschaftApi` wie jede andere fremde API im Hook `apis_verdrahten(register)` über das `ApiRegister`, im Hauptverlauf wie in jeder Fork-Kopie. Eine Setzmethode des Hosts für fremde Fachsystem-APIs gibt es nicht; eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen. Im Spielerbau ist eine fehlende `WirtschaftApi` ein Startfehler; der Rückfall „`wert_ersatz` ist 0“ gilt nur in Tests, die Engpass ohne Wirtschaft bauen.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

---

## Acceptance Criteria

- [x] **AC-1** `Engpass.apis_verdrahten(register)` holt die `WirtschaftApi` über `register.api(&"wirtschaft", &"WirtschaftApi")` (Zeile `engpass>wirtschaft>WirtschaftApi` in `src/kern/modul/api_register.gd`).
- [x] **AC-2** Im `KernFork` liefert `wert_ersatz(herkunft, ziel)` für dieselben Paare dieselben Werte wie im Hauptverlauf. Mit der Wahl `wertvoll` ergibt ein Ladevorgang im Fork dieselbe Ladereihenfolge wie im Hauptverlauf bei gleichem Zustand. Der Test ist vorher rot.
- [x] **AC-3** Fehlt das Angebot `WirtschaftApi`, lehnt der Kern den Start ab (Startfehler mit Grund, wie bei jeder fehlenden API der Matrix).
- [x] **AC-4** `src/host/host_start.gd` ruft kein `wirtschaft_setzen` mehr; `_wirtschaft_an_engpass` und sein Aufruf nach `Kern.starten` entfallen, der Doc-Kommentar der Klasse nennt den Schritt nicht mehr. `_wirtschaft_anmelden` bleibt. Bleibt `Engpass.wirtschaft_setzen` bestehen, ist es eine Test-Naht: Doc-Kommentar wie bei `Fracht.wirtschaft_setzen`, und außer der Definition gibt es in `src/` keinen Aufruf.
- [x] **AC-5** Der Test zu host/025 AC-3 (`tests/integration/host/host_start_wirtschaft_test.gd`) prüft statt des Setzaufrufs, dass Engpass nach dem Start eine Wirtschaft hat. Jeder Test, der Engpass im echten Kern startet, meldet eine `WirtschaftApi` an (zum Beispiel `WaDouble`). Prüfsumme des Hauptverlaufs unverändert, Gesamtsuite grün.

---

## Implementation Notes

- Offene Frage 1 des Entwurfs: Test-Naht behalten oder Bestandstests auf ein Test-`ApiRegister` umstellen, entscheidet der lead-programmer. `api_wenn_angemeldet` ist keine Lösung, weil AC-3 dann nicht gilt.
- Offene Frage 2 des Entwurfs vor dem Umbau prüfen: Läuft zwischen `Kern.starten` und dem heutigen Setzaufruf schon ein Ladeschritt mit `wertvoll` (`nach_laden`, Journal-Wiedergabe)? Falls ja, im Completion-Abschnitt nennen; der Hauptverlauf rechnet dort heute mit 0.
- Keine Diagnose für den stummen Rückfall auf 0 (Empfehlung des Entwurfs, Frage 3).
- `KernFork._apis_verdrahten` verdrahtet jede Kopie schon mit dem Angebot des Forks; Engpass muss die API dort nur holen, `kopieren()` muss `_wirtschaft` nicht übernehmen.

---

## Out of Scope

- Matrix und Begründung zu `wert_ersatz` (inhaltlich unverändert)
- Determinismus durch den echten Kern über alle Systeme: simulationskern/066
- Änderungen an `design/` und `docs/`

---

## Files

- `src/systeme/engpass/engpass.gd`, `src/host/host_start.gd`
- `tests/integration/engpass/engpass_wirtschaft_verdrahtung_test.gd` (neu: Fork-Gleichheit, Startablehnung)
- `tests/integration/host/host_start_wirtschaft_test.gd`
- Bestandstests mit `wirtschaft_setzen` oder echtem Kern ohne Wirtschaft, auch in anderen Epics: `tests/unit/engpass/engpass_wert_ersatz_test.gd`, `tests/integration/engpass/engpass_beim_laden_wahlen_test.gd`, `tests/integration/engpass/engpass_bremse_test.gd`, `tests/integration/wirtschaft/wirtschaft_fracht_erloes_test.gd`, `tests/integration/fracht/fracht_wegplan_integration_test.gd`, `tests/support/fracht/fracht_schiffe_aufbau.gd` (Stand Grep 2026-12-16; `/dev-story` ersetzt die Liste)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_wirtschaft_verdrahtung_test.gd` — must exist and pass

**Status**: [x] Created, passing (5 Fälle)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/engpass/story-018-wert-ersatz.md`, `production/epics/host/story-025-wirtschaft-anmelden-und-verdrahten.md` (beide Complete)
- Unlocks: `production/epics/simulationskern/story-066-determinismus-durch-den-echten-kern.md`

---

## Completion Notes

- Geändert: `src/systeme/engpass/engpass.gd` (`apis_verdrahten` holt `WirtschaftApi`; `wirtschaft_setzen` bleibt als Test-Naht mit Doc-Kommentar), `src/host/host_start.gd` (`_wirtschaft_an_engpass` samt Aufruf entfallen, Klassenkommentar bereinigt).
- Neu: `tests/integration/engpass/engpass_wirtschaft_verdrahtung_test.gd`, `tests/support/fakes/schiffe_api_double.gd`. Nachgezogen: `host_start_wirtschaft_test.gd` (echter Engpass, prüft die geholte Api statt des Setzaufrufs), `brennpunkte_register_adapter_test.gd`, `brennpunkte_massnahme_id_test.gd`, `engpass_modulvertrag_test.gd`, `tests/support/engpass/engpass_schiffe_aufbau.gd` (melden `WaDouble` an).
- Fork-Nachweis: Ohne die Zeile `_wirtschaft = register.api(...)` scheitern die Fälle AC-1 (Register und Kern) und `test_ac2_wertvoll_laedt_im_fork_wie_im_hauptverlauf` (der Runner bricht je Datei beim ersten Fehlschlag ab; die Fälle wurden einzeln abgeschaltet geprüft).
- Entscheidung Offene Frage 1: Test-Naht behalten (wie `Fracht.wirtschaft_setzen`); Bestandstests mit `wirtschaft_setzen` unverändert. Frage 2: Zwischen `Kern.starten` und dem früheren Setzaufruf lief kein Ladeschritt; `Startweg.nach_start` setzt nur Häfen und Regionen. Nicht gesondert durch einen Lauf belegt.
- Offen: Die Tests unter `tests/*/simulationskern/**` (Bahn K) wurden nicht angefasst; sie waren im Lauf grün.

**Nachtrag nach dem Review (2026-12-16):** Das unabhängige Review fand, dass der Fork-Test mit einem `WaErloesDouble` nichts bewies, weil der Fork für ein Nicht-Fachsystem dieselbe Instanz bekommt. Der Test meldet jetzt eine echte `Wirtschaft` als Fachsystem an (Regeldaten WA0, Weltdaten W1) und prüft, dass der Fork-Engpass die `api()` der Fork-Wirtschaft hält und nicht die des Hauptverlaufs. Einen Wertunterschied nur im Fork gibt es nicht, weil der Erlös nicht vom Zustand abhängt; die Instanzprüfung ersetzt ihn. Die Fixture trennt die Reihenfolgen: ohne Wert P3, P1, mit Wert P2, P1. Mit entfernter Zeile `_wirtschaft = register.api(...)` waren alle 5 Fälle einzeln rot. Gesamtsuite 3326 Fälle, 0 Fehlschläge, Exit 0.
