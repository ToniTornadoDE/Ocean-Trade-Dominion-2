# Story 030: Fracht meldet Fehlaufrufe über `Kern.fehler_melden`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Edge Cases „If ein Posten eine unbekannte Kennung trägt“; Testvoraussetzungen, Fehlerzähler F) — **im Widerspruch zu ADR-0005, siehe Implementation Notes**
**Requirement**: kein eigener TR-Eintrag; ADR-0005 §8 und §13
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`FrachtZustand` (Story 001) führt einen eigenen Fehlerzähler (`_fehler`, `fehler_zaehlen()`, `fehlerzaehler()`). ADR-0005 erlaubt das nur dem System Ereignisse; alle anderen melden über die einzige Meldestelle `Kern.fehler_melden(art, schluessel)`, die seit Commit ef27fbd4 über `FehlerPort` und `Fachsystem.fehler_melden` besteht (Story simulationskern/046, headless umgesetzt). Der Architektur-Scan von simulationskern/046 nimmt `fracht/fracht_zustand.gd` heute über die Liste `BEKANNT` aus. Diese Story stellt Fracht um. Sie ist die Fracht-Hälfte der Lücke L3 aus `production/sprints/sprint-009.md`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 letzter Absatz „Fehlaufrufe“, §13)
**ADR Decision Summary**: Fehlaufrufe lassen den Zustand unverändert und erhöhen E über `Kern.fehler_melden(art, schluessel)`. Kein System führt einen eigenen Zähler außer Ereignisse (F). Ein Fork meldet in den Zähler seines eigenen Verlaufs.
**ADR Version**: 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine Signale, kein Autoload, keine Post-Cutoff-API.

**Control Manifest Rules (this layer)**:
- Required: Fehler über `Kern.fehler_melden`, F nie in E
- Forbidden: eigener Fehlerzähler in einem Fachsystem außer Ereignisse

---

## Acceptance Criteria

*Aus ADR-0005 §8 und §13 und simulationskern/046 AC-7:*

- [x] **AC-1** GIVEN der Quelltext unter `src/systeme/fracht/`, WHEN gesucht wird, THEN gibt es kein Feld `_fehler`, keine Methode `fehler_zaehlen` und keine Erhöhung eines eigenen Fehlerzählers; `FrachtZustand.kopieren()` kopiert keinen Zähler.
- [x] **AC-2** GIVEN ein `FrachtZustand` mit angehängtem `FehlerPort` eines Verlaufs (E = 0), WHEN Fracht einen Fehlaufruf meldet (Testaufruf an der Stelle, die bisher `fehler_zaehlen()` war), THEN ist E = 1, Art und Schlüssel der Meldung sind als erster Fehler abfragbar, und alle Fracht-Daten (Ladungen, Index n, Kennungszähler, Gewichte) sind wertgleich zum Stand davor.
- [x] **AC-3** GIVEN ein Original und seine Kopie mit je eigenem `FehlerPort`, WHEN nur die Kopie meldet, THEN steigt nur deren E; das E des Originals bleibt 0.
- [x] **AC-4** GIVEN ein `FrachtZustand` ohne `FehlerPort`, WHEN gemeldet wird, THEN gibt es keinen Laufzeitfehler, und der Zustand bleibt unverändert (No-op wie `Fachsystem.fehler_melden` ohne Port).
- [x] **AC-5** GIVEN die Liste `BEKANNT` in `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd`, WHEN der Eintrag `fracht/fracht_zustand.gd` gestrichen ist, THEN besteht der Architektur-Scan, und die Fracht-Tests aus Story 001 (`tests/unit/fracht/fracht_ladung_test.gd`) sind auf E über den Port umgestellt und grün.

---

## Implementation Notes

- **Widerspruch GDD gegen ADR (Entscheidung game-designer und technical-director):** Das Fracht-GDD nennt einen eigenen Fehlerzähler F von Fracht (Edge Cases Z. 228, Testvoraussetzungen Z. 375 und 378); ebenso `fracht/story-002` (AC „F über `fehlerzaehler()` lesbar“) und `fracht/story-020` („Unbekannte Posten zählen im Fehlerzähler F“). ADR-0005 §8 und §13 erlauben F nur dem System Ereignisse. Diese Story folgt der ADR. Bestätigt der technical-director, sind GDD und die Stories 002 und 020 nachzuziehen; entscheidet er anders, muss ADR-0005 geändert und die Story verworfen werden.
- Weg zum Port: wie bei `Fachsystem` ein Setter für den `FehlerPort` des Verlaufs; `Fracht` (Story 002) reicht später den eigenen Port durch, `KernFork` setzt für die Kopie den Port des Forks. Die genaue Signatur entscheidet die Umsetzung.
- Die `art`-Namen für Fracht (zum Beispiel unbekannte Kennung) sind nirgends festgelegt; die Umsetzung schlägt sie vor und trägt sie in die Completion Notes ein.
- Formale Abhängigkeit nur auf Complete-Stories. Simulationskern/046 kann erst nach dieser Story Complete werden; deshalb steht 046 nicht unter Depends on.

---

## Out of Scope

- `fracht/story-002`: Modulhülle `Fracht` und Registrierung
- `wirtschaft/story-028`: Wirtschaft-Hälfte von L3
- Meldestellen späterer Fracht-Stories (020 und folgende) — sie nutzen den hier gebauten Weg

---

## Files

- `src/systeme/fracht/fracht_zustand.gd`
- `tests/unit/fracht/fracht_ladung_test.gd` (umgestellt)
- `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` (nur `BEKANNT`)
- `tests/unit/fracht/fracht_fehler_melden_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_fehler_melden_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_fehler_melden_test.gd` besteht (Suite 1262/1262, Exit 0)

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-021-architektur-scan.md`
- Unlocks: `production/epics/simulationskern/story-046-kern-fehler-melden.md` (AC-7, zusammen mit `production/epics/wirtschaft/story-028-geldrechnung-meldet-ueber-kern.md`)

---

## Completion Notes

**Completed**: 2026-12-13 | Suite 1262/1262, Exit 0

- `FrachtZustand`: `_fehler`, `fehlerzaehler()`, `fehler_zaehlen()` entfernt; neu `fehler_port_setzen(port: FehlerPort)` und `fehler_melden(art, schluessel)` (No-op ohne Port). `kopieren()` kopiert keinen Port; der Fork setzt den eigenen.
- AC-1 bis AC-4: `fracht_fehler_melden_test.gd`; AC-5: `BEKANNT` ohne Fracht-Eintrag (Wirtschaft bleibt), `fracht_ladung_test.gd` auf E über den Port umgestellt.
- Vorschlag `art`: `&"unbekannte_kennung"` (Story 020 nutzt ihn). Nur im Test verwendet, noch nicht festgelegt.
- Offen: GDD (Z. 228, 375, 378) sowie fracht/story-002 und -020 nachziehen (Entscheidung Koordinator: ADR-0005 gilt). Port-Weitergabe durch `Fracht` (Story 002) und `KernFork`.
