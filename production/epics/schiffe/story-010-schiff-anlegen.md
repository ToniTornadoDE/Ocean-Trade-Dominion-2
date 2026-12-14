# Story 010: Teilprüfung und Teilwirkung `schiff_anlegen`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 2, 3; Kommandos; Edge Cases „`flotte_max` sinkt“)
**Requirement**: `TR-schiffe-004`, `TR-schiffe-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Neue Schiffe entstehen nur über `schiff_anlegen` an einem Hafen und sind zunächst unzugeteilt. Es ist kein eigenes Kommando, sondern Teilprüfung und Teilwirkung von `schiff_kaufen` (Investitionen und Netzstile, eigenes Epic später). Die Prüfung liefert in dieser Reihenfolge `hafen_unbekannt`, `klasse_unbekannt`, `flotte_max`. Der Startzustand ruft dieselbe Teilwirkung ohne Kommando-Log.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §6, §8)
**ADR Decision Summary**: `schiff_anlegen` ist Teilprüfung und -wirkung der Kaufkommandos und läuft als synchroner, wirkungsfreier Fachaufruf; `quelle = besitzer · 2^23 + laufnummer`, und die Prüfung merkt die `quelle` vor.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs außer `@abstract` in `SchiffeApi`. `hat_kennung` aus Weltdaten ist der einzige Weg, Hafen und Klasse zu prüfen.

**Control Manifest Rules (this layer)**:
- Required: Prüfung wirkungsfrei (Zähler, Zufallsindex, Fehlerzähler, Ereignisse unverändert); Ablehnungsgründe in Tabellenreihenfolge; je Grund ein Fall und ein Fall mit zwei Verstößen
- Required: `quelle` aus dem Konto des Besitzers (Besitzer 1 Spieler, 2 bis 4 KI)
- Forbidden: Kein `kai_anfragen` beim Anlegen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-7** GIVEN ein Zustand ohne Stammobjekte der Besitzer 1 und 2, WHEN die Teilwirkung mit Hafen 4 und Klasse K für Besitzer 1 und für die KI (Besitzer 2) läuft, je mit der vorgemerkten `quelle`, THEN haben die Schiffe `quelle` 8388608 beziehungsweise 20971520; das Schiff von Besitzer 1 hat `linie` 0, `hafen` 4, Zustand Unzugeteilt, `ausscheidend` falsch, keine Posten und alle Felder aus Regel 1, und `kai_anfragen` wird nicht gerufen.
- [x] **AC-8** GIVEN Besitzer 1 und die Fälle der Tabelle (Hafen 99 → `hafen_unbekannt`; Klasse 99 → `klasse_unbekannt`; Bestand 150 → `flotte_max`; Bestand 149 → angenommen, Bestand 150; Hafen 99 und Klasse 99 bei Bestand 150 → `hafen_unbekannt`; Hafen 1 und Klasse 99 bei Bestand 150 → `klasse_unbekannt`), WHEN geprüft wird, THEN gilt die Ergebnisspalte; jede Ablehnung lässt Log, P und E unverändert, und 150 Schiffe von Besitzer 2 sperren Besitzer 1 nicht.
- [x] **AC-41** GIVEN Bestand 5 und `flotte_max` 3, WHEN Regeldaten geladen werden und `schiff_anlegen` läuft, THEN bleibt der Bestand 5, die Prüfung liefert `flotte_max` bei Bestand 5 und 3 und nimmt bei Bestand 2 an (Bestand aus der Fixture gesetzt).
- [x] GIVEN der Startzustand, WHEN er die Teilwirkung ohne Kommando ruft, THEN entsteht das Schiff ohne Eintrag im Kommando-Log.

---

## Implementation Notes

- Der Bestand zählt je Besitzer alle Schiffe, auch unzugeteilte und ausscheidende.
- Die Prüfung steht in `SchiffeApi` als wirkungsfreie Abfrage; die Wirkung ist eine zweite Methode. Beide laufen als Fachaufruf aus Investitionen, nicht über den Kommando-Eingang des Kerns.
- Ein Testbau-Test bildet die Prüfsumme samt Zählern vor und nach jedem Aufruf der Prüfung und vergleicht sie.

---

## Out of Scope

- Investitionen und Netzstile: Preis, Erlaubnis und Ort des Kaufs, `schiff_kaufen`
- Story 011: `schiffszahl_setzen`

---

## Files

- `src/systeme/schiffe/schiff_anlegen.gd`
- `src/systeme/schiffe/api/schiffe_api.gd` (Erweiterung aus Story 007)
- `src/systeme/schiffe/schiffe_system.gd` (Rümpfe der API an `SchiffAnlegen` angeschlossen, Fehlerart)
- `tests/unit/schiffe/schiffe_schiff_anlegen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_schiff_anlegen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_schiff_anlegen_test.gd`, 11 Fälle grün

---

## Dependencies

- Depends on: `story-001-regeldaten-schiffe-pruefen.md`, `story-005-datenmodell-schiff-posten-reise.md`, `story-007-modulhuelle-api-und-anmeldung.md`; `production/epics/weltdaten/story-007-welt-leser.md` (`hat_kennung`); `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md` (Besitzer und `quelle`)
- Unlocks: `story-011-schiffszahl-setzen-pruefkette.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Besitzer und `quelle` liefert Kern-Story 015. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `hat_kennung` liefert der Welt-Leser aus Weltdaten-Story 007. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 4/4 passing (AC-7, AC-8, AC-41, Startzustand ohne Kommando-Log)
**Deviations**: None. Ein Teil von AC-7 ("`kai_anfragen` wird nicht gerufen") ist nur durch Quelltext-Scan belegt, weil `SchiffeSystem` noch keine EngpassApi hält (Story 016).
**Test Evidence**: `tests/unit/schiffe/schiffe_schiff_anlegen_test.gd` (11 Fälle); Suite `bash tools/ci/run-tests.sh`: 2103 Fälle, Exit 0
**Reviewed by**: /code-review (Kernphasen, eigenständig; Engine-Helferagent nicht gestartet)

### Calls beyond the design
- Klasse ist die Weltdaten-Kennung als `int`; `Schiff.klasse` hält sie als Text der Kennung (`&"1"`) · kept 2026-12-14
- `SchiffAnlegen` (statische Funktionen) trägt Prüfung und Wirkung; `SchiffeApi.Aufrufe` delegiert · kept 2026-12-14
- Wirkung prüft nicht `flotte_max` (Edge Case "sinkt"), wohl Hafen, Klasse, `quelle` zu Besitzer, `quelle` frei; sonst nichts angelegt und Fehlerart `schiffe_anlegen_fehlaufruf` an E · kept 2026-12-14
