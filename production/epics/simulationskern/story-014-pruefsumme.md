# Story 014: Prüfsumme des Simulationszustands

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 10, Regel 26; Formel `pruefsumme`)
**Requirement**: `TR-kern-001`, `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Prüfsumme des Zustands beweist den Determinismus (Regel 10). Sie läuft über die kanonische Kodierung des Wertbaums (Story 001) aller Abschnitte, die zum Simulationszustand gehören. Verwaltungsdaten (Generation, Zwischenstände, Fensterwerte und weitere) und die Abschnitte `messung`, `einstieg`, `logbuch` gehen nicht ein.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1); Kodierung: ADR-0002 §7
**ADR Decision Summary**: Der Zustand besteht aus Abschnitten je System mit Schlüssel und Version; die Prüfsumme nutzt dieselbe kanonische Kodierung wie der Spielstand. Der Zustand folgt nur aus Startzustand, Seed, Log und Regeldaten.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Formel `pruefsumme` ist ganzzahlig und läuft in 64-Bit-`int`; das Ergebnis wird als Text oder binär weitergegeben, nie als JSON-Zahl. Abschnitte laufen in Systemordnung.

**Control Manifest Rules (this layer)**:
- Required: Container im Zustand geordnet durchlaufen; kanonische Kodierung aus `src/gemeinsam/wertbaum/`
- Required: Verwaltungsdaten gehören nicht zur Prüfsumme; `identitaet` gehört dazu
- Forbidden: Darstellungsdaten (zum Beispiel ein Hausfarben-Hex-Wert) in der Prüfsumme

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-16** GIVEN die Wortfolgen [5, 7] und [] sowie eine Folge aus 64 Wörtern, WHEN die Prüfsumme rechnet, THEN ist h1 von [5, 7] gleich 1431104176, [] ergibt 2^31 + 1, und die Änderung eines beliebigen einzelnen Worts ändert die Prüfsumme.
- [ ] **AC-17** GIVEN zwei Spielstände, die sich nur in Generation, Sicherungsnummer, `zuletzt_aktiv`, Datenprüfsumme, Versuchszähler, Fensterwerten, Nachweis-Ergebnissen, Kontrollaufträgen und Zwischenständen unterscheiden, WHEN die Prüfsumme rechnet, THEN ist sie gleich; dasselbe gilt für einen Unterschied nur in `journal_basis`.

---

## Implementation Notes

- Lies die Formel `pruefsumme` im GDD (Klasse A) vor dem Bauen; die Beispielwerte aus AC-16 sind die Prüfwerte.
- Die Trennung Simulationszustand gegen Verwaltungsdaten ist eine Liste im Kern (welche Abschnitte zählen), kein Merkmal im Fachsystem.
- Der Fehlerzähler E gehört zur Prüfsumme (Edge Cases); die Prüfsumme ist von Zeitscheiben unabhängig (Klasse B).

---

## Out of Scope

- Story 001: Kodierer
- Spielstand-Epic: Datenprüfsumme eines Platzes (`daten_pruefsumme`), eine andere Formel

---

## Files

- `src/kern/pruefsumme.gd`
- `tests/unit/simulationskern/simulationskern_pruefsumme_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_pruefsumme_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-wertbaum-kodierer.md`, `story-002-festkomma-arithmetik.md`, `story-008-fachsystem-basis-und-modul-registrieren.md`
- Unlocks: `story-023-nachholen-in-scheiben.md`, `story-026-fork-tiefe-kopie.md`
