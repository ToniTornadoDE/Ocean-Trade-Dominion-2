# Story 016: Ereignisschlüssel und Warteschlange

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 4 bis 6; Formel `reihenfolge_schluessel`)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Warteschlange ordnet Ereignisse nach dem Schlüssel (Zeit, Phase, Quelle, Nummer) in lexikografischer Reihenfolge. Die Einfügefolge darf keine Rolle spielen. Ein neu geplantes Ereignis mit einem Schlüssel kleiner oder gleich dem des laufenden Ereignisses wird nicht geplant.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1); Ereignisarten und Phasen: ADR-0005 §5
**ADR Decision Summary**: Die Ereigniswarteschlange ordnet nach (Zeit, Phase, Quelle, Nummer); Kommandos haben Phase 255 und Quelle 0.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Schlüssel besteht aus zwei `int`: `(t · 2^8 + phase, quelle · 2^32 + nummer)`; ein einzelner gepackter `int` reicht nicht (104 Bit nötig). Kein `Dictionary`-Durchlauf; die Warteschlange ist ein geordnetes Array oder eine Halde mit stabilem Gleichstandsbruch.

**Control Manifest Rules (this layer)**:
- Required: Ereignisse laufen in fester Reihenfolge nach dem Schlüssel
- Required: Kommandos haben Phase 255, Quelle 0 und als Nummer ihren Log-Index
- Forbidden: `Dictionary`-Iteration im Kern

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-04** GIVEN t = 1794096000, Phase 40, Quelle 17, Nummer 3 und Ereignisse in verwürfelter Einfügefolge, WHEN Schlüssel gebildet und abgearbeitet werden, THEN ist der Schlüssel (459288576040, 73014444035), die Abarbeitung lexikografisch, und ein Kommando derselben Sekunde läuft nach Phase 254.
- [x] **AC-05** GIVEN ein laufendes Ereignis mit Schlüssel s, WHEN ein System ein Ereignis mit Schlüssel kleiner oder gleich s plant, THEN wird es nicht geplant, und E steigt um 1.

---

## Implementation Notes

- Ein Ereignis mit `t` über 2^33−1 wird nicht geplant (Edge Cases, Wert verlässt Bereich).
- Der Terminkalender, den die Systeme nutzen, ist diese Warteschlange (Regel 6); Inhalt und Zeitpunkte legen die Systeme fest.
- Eine leere Warteschlange hat keinen Schlüssel; die Spielzeit springt dann zur Zielzeit (Story 017, Story 023).

---

## Out of Scope

- Story 017: Abarbeiten, Terminkalender-Lauf und Sekundengrenze
- Story 018: Kommandos in der Warteschlange der Sekunde

---

## Files

- `src/kern/ereignis_warteschlange.gd`  (+ `.uid`)
- `src/kern/ereignis_schluessel.gd`  (+ `.uid`)
- `tests/unit/simulationskern/simulationskern_warteschlange_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_warteschlange_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün

---

## Dependencies

- Depends on: `story-006-ports-kommando-lesesicht-strom-nachweis.md`
- Unlocks: `story-017-terminkalender-und-sekundengrenze.md`

---

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 2/2 passing (AC-04: `test_schluessel_aus_ac04_ist_459288576040_73014444035`, `test_abarbeitung_ist_lexikografisch_bei_verwuerfelter_einfuegefolge`, `test_kommando_laeuft_nach_phase_254_derselben_sekunde`; AC-05: `test_ereignis_mit_kleinerem_oder_gleichem_schluessel_wird_nicht_geplant`)
**Deviations**: None. Advisory: (1) `planen` nimmt Phase 255 an (nötig für Kommandos, Story 018); die Regeldaten-Prüfung (GDD Edge Cases: Phase 0 bis 254) liegt in einer anderen Story. (2) Die Prüfung von Quelle (0 bis 2^31−1) und Nummer (0 bis 2^32−1) geht über die AC hinaus, folgt aber der GDD-Tabelle `reihenfolge_schluessel`. (3) Die Zeitgrenze `ZEIT_MAX` ist jetzt `Spielzeit.MAX_S` (eine Quelle statt zwei Literale; Review-Befund).
**Test Evidence**: tests/unit/simulationskern/simulationskern_warteschlange_test.gd (8 Tests; Suite 2026-12-13: Exit 0, 363 Tests, 0 Fehler)
**Reviewed by**: lead-programmer (`/code-review` nach SKILL.md: APPROVED WITH SUGGESTIONS; `/story-done`: COMPLETE WITH NOTES)
Offen: Anbindung an `kern.gd` (Story 017); `entnehmen()` setzt den laufenden Schlüssel, `laufendes_beenden()` hebt ihn auf.

## Calls beyond the design
- Phase wird beim Planen als Parameter übergeben; `Ereignis` hat kein Phasenfeld (`src/kern/ereignis_warteschlange.gd`) · kept 2026-12-13
- Werte außerhalb des Bereichs werden nicht geplant und erhöhen E (`src/kern/ereignis_schluessel.gd`) · kept 2026-12-13
- Gleicher Schlüssel: Einfügefolge bleibt (stabil) (`src/kern/ereignis_warteschlange.gd`) · kept 2026-12-13
