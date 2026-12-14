# Story 014: Integration: Unabhängigkeit vom Spieler und Determinismus

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 10 und 11; AC-17, AC-18)
**Requirement**: `TR-ereignisse-004`, `TR-ereignisse-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ob, wo, wann und wie stark ein Ereignis wirkt, hängt nur von Seed, k, Zeit, Regeldaten und dem eigenen Zustand ab. Zwei Läufe mit gleichem Seed und verschiedenen Kommandos haben denselben Abschnitt `ereignisse`. Derselbe Lauf ist im selben und in einem frischen Prozess gleich.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 1); ADR-0008 (Golden-Run, Determinismus)
**ADR Decision Summary**: Der Kern ist deterministisch und ganzzahlig; Spieler- und KI-Kommandos ändern keine Ziehung dieses Systems.
**ADR Version**: 2026-12-13 (ADR-0001), 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Frischer Prozess = eigener Headless-Lauf von Godot; Ergebnis über Datei vergleichen.

**Control Manifest Rules (this layer)**:
- Required: Listen nach Kennung geordnet
- Forbidden: Ziehungen abhängig von Netz, Fracht oder Kasse
- Guardrail: Höchstzahl je Sekunde wird in diesen Läufen nicht erreicht (sonst Testfehler)

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-17** GIVEN zwei Läufe mit demselben Seed, `FN-Welt12`, `EV-R0` und echter Fracht und Nachfrage über 14 Tage (1 209 600 s); Lauf A ohne Kommandos, Lauf B mit drei eröffneten Linien, Schiffskäufen und aktiver KI-Reederei; in keinem Lauf wird die Höchstzahl je Sekunde erreicht, WHEN beide Läufe enden, THEN ist der Abschnitt `ereignisse` in beiden bytegleich, die Folge (Sekunde, Art, Kennung) der drei Ereignisarten im Ereignisstrom ist gleich, und P unterscheidet sich zwischen A und B.
- [x] **AC-18** GIVEN denselben Seed und dieselben Kommandos, WHEN ein Lauf über 14 Tage zweimal im selben Prozess und einmal in einem frischen Prozess läuft, THEN sind P und der Abschnitt `ereignisse` in allen drei Läufen gleich.

---

## Implementation Notes

- „Aktive KI-Reederei“: Bis das Epic KI-Reederei Stories hat, steht der KI-Stub des Kerns dafür ein. Mit der echten KI wird AC-17 erneut ausgeführt (offene Frage im Story-Bericht).
- Linien und Schiffskäufe über die echten Kommandos von Liniennetz und Schiffe, soweit gebaut; sonst über die Testsysteme des Kerns.

---

## Out of Scope

- Story 015: Nachholen und Laden (AC-27, AC-28)
- Story 016: Kontrollverlauf mit Eingriff (AC-25)

---

## Files

- `tests/integration/ereignisse/ereignisse_unabhaengigkeit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ereignisse/ereignisse_unabhaengigkeit_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/ereignisse/story-013-integration-fracht-und-datenwechsel.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: keine

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (AC-17 mit Ersatz für Liniennetz/Schiffe, siehe Deviations)
**Deviations**: ADVISORY: Lauf B nutzt statt echter Liniennetz- und Schiffe-Kommandos drei Linien über die echte FrachtApi (`linie_angelegt`, `linie_bedient`) und den KI-Stub (14 Züge). Schiffskäufe sind nicht nachgebildet. Offen: AC-17 mit echter KI-Reederei und echten Kommandos erneut ausführen.
**Test Evidence**: `tests/integration/ereignisse/ereignisse_unabhaengigkeit_test.gd` (2 Tests, grün; Datei einzeln ca. 14 s)
**Reviewed by**: self, no independent review (Phasen aus code-review und story-done nach SKILL.md selbst ausgeführt)
**Gesamtsuite**: 2753 Fälle, 1 Fehler, Exit 100, fremd: `tests/unit/fracht/fracht_ganzzahl_scan_test.gd` (Fracht-Bahn)

## Calls beyond the design
- Zufall: echte `Zufall.zufall_wert` mit Seed 20261214, Welt-Quelle W = 4711 (Test-Konstanten) · kept 2026-12-15
- Regeldaten: `assets/data/regeldaten/regeldaten.json` statt Fixture `ev_r0.json`, weil nur die Datei die Ereignisart-IDs trägt · kept 2026-12-15
- Frischer Prozess: Test schreibt ein Läuferskript nach `user://` und startet `OS.get_executable_path()` headless; Vergleich über eine Ergebniszeile (P, MD5 von Abschnitt und Folge) · kept 2026-12-15
