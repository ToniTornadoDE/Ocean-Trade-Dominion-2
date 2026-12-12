# Story 021: Architektur-Scan des Kern-Quelltexts

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 2, 7, 15; AC-02, AC-58)
**Requirement**: `TR-kern-001`, `TR-kern-004`, `TR-kern-015` (der Kern nutzt keinen freien Zufall)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Test scannt den Quelltext unter `src/kern/` und `src/gemeinsam/wertbaum/` und beweist die Architekturregeln: keine Wanduhr, kein Fließkomma, keine UI-Bezüge, keine Tag-Listen. Der Scan muss jetzt beginnen, damit ein Verstoß beim Entstehen auffällt, nicht erst am Prüfpunkt.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§4 Determinismus-Tests, Architektur-Scans); ADR-0001 Entscheidung 1 und 5
**ADR Decision Summary**: Architektur-Scans prüfen im Kern 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale und transzendente Funktionen, 0 UI-Bezüge; im Nachweis 0 Fließkomma.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Scan liest Quelltext als Text. Zu suchen: `Time.`, `OS.`, `Engine.`, `JavaScriptBridge`, `randi`, `randf`, `RandomNumberGenerator`, `float`, Dezimalliterale, `sin`, `cos`, `sqrt`, `pow`, `log`, `Node`; und `tags_gekappt`, `tags_je_objekt_max`. Wähle die Suchmuster so, dass „Community“ oder ein Pfad kein Treffer ist (ein eindeutiges Token je Muster), und prüfe, dass der Scan an einer absichtlich eingefügten Verletzung scheitert.

**Control Manifest Rules (this layer)**:
- Required: Architektur-Scans als Determinismus-Test
- Forbidden: `Time`, `OS`, `Engine`, `JavaScriptBridge`, `OS.has_feature` im Kern
- Forbidden: Tag-Listen im MVP

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-02** GIVEN der Quelltext des Kerns, WHEN der Architektur-Scan läuft, THEN findet er 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale oder transzendente Funktionen und 0 Bezüge auf UI-Klassen.
- [ ] **AC-58** (Regel 15, Tag-Listen entfallen) GIVEN der Quelltext von Kern und Fachsystemen und der Zustand nach `SZ`, WHEN der Architektur-Scan läuft, THEN findet er 0 Tag-Listen an Ereignissen, Abfahrten, Ladungen und Buchungen und 0 Vorkommen von `tags_gekappt` und `tags_je_objekt_max`; die Eingriffs-ID steht nur in Kommando, Log und Nachweis-Eintrag.

---

## Implementation Notes

- „Der Quelltext von Kern und Fachsystemen“ in AC-58 gilt für `src/kern/` heute; die Fachsystem-Pfade kommen mit ihren Epics dazu. Der Scan leitet die Pfade aus `src/` ab (alle Verzeichnisse außer `host/` und `spielstand/adapter/`), statt sie aufzuzählen, damit neue Systeme nicht außerhalb der Abdeckung bleiben.
- Der Teil „Zustand nach `SZ`“ von AC-58 braucht die Fixture (Story 012) und läuft in der Integrationsstory 023 mit; hier läuft der Quelltext-Teil. Der offene Punkt steht im Abschlussbericht.
- Eine Allowlist ist nicht nötig; zeigt der Scan Treffer in Kommentaren, entscheidet der Test über Zeilen ohne Kommentarzeichen.
- Der Scan hat einen Gegentest: eine Fixture-Datei mit absichtlicher Verletzung muss ihn scheitern lassen.

---

## Out of Scope

- Story 023: Zustandsprüfung nach `SZ` für AC-58
- Scan von `tests/` oder `tools/`

---

## Files

- `tests/unit/simulationskern/simulationskern_architektur_scan_test.gd`
- `tests/fixtures/simulationskern/scan_verletzung.gd.txt`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_architektur_scan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-019-zustandsmaschine-und-annahmeregeln.md` (der Scan soll auf dem entstandenen Kern laufen)
- Unlocks: None
