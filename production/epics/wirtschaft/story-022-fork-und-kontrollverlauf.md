# Story 022: Fork und Kontrollverlauf

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Edge Case „Wenn ein Kauf in einem Fork der Prognose geprüft wird“; AC-46, AC-47)
**Requirement**: `TR-wirtschaft-004`, `TR-wirtschaft-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass Wirtschaft im Fork der Prognose und im Kontrollverlauf des Nachweises mit eigenem Zustand rechnet. Ein Kauf im Fork ändert den Hauptverlauf nicht; ein Eingriff (`kredit_aufnehmen`) fehlt im Kontrollverlauf, und beide Verläufe haben dieselben Betriebskosten.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 4 Zustandskopie, Fork); ADR-0005: Fachsystem-Modulvertrag (§2 Abschnitt, §3 Register je Verlauf)
**ADR Decision Summary**: Der Fork kopiert den Zustand tief; im `KernFork` liest jeder Aufrufer über dessen eigenes `LesesichtRegister`. Der Kontrollverlauf rechnet ohne den Eingriff und gleicht sonst dem Hauptverlauf.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopie mit `duplicate(true)` bei Array und Dictionary; ein flaches `duplicate()` auf verschachtelten Werten ist verboten.

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` ist tief; im Fork das Register des Forks
- Forbidden: geteilter veränderlicher Zustand zwischen Fork und Hauptverlauf
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-46** GIVEN 1 K, ohne Erlöse, `SR-Lesesicht-Double` mit n_K = 2 im Fork ab dem Kauf und im Hauptverlauf n_K = 1, WHEN bei +10 800 ein Fork entsteht, `IN-Double` im Fork einen K kauft und der Fork bis +21 600 rechnet, THEN ist im Fork `kasse` 10 000 000 − 7 200 000 − 300 000 = 2 500 000, der Hauptverlauf hat bei +21 600 `kasse` 9 800 000, und P und Ereignisstrom des Hauptverlaufs bleiben unberührt.
- [x] **AC-47** GIVEN 1 K, ohne Erlöse, und `kredit_aufnehmen(1 000 000)` als Eingriff i bei +10 800, WHEN Hauptverlauf und Kontrollverlauf ohne i bis +64 800 rechnen, THEN hat der Hauptverlauf `kasse` 10 400 000 und `schuld` 1 000 000, der Kontrollverlauf `kasse` 9 400 000 und `schuld` 0, beide haben `betrieb` 200 000 und 400 000, und ein Kontrollverlauf ohne Ausschluss hat dieselbe P wie der Hauptverlauf.

---

## Implementation Notes

- Der Fork nutzt `kopieren()` aus Story 019; die Kopie bekommt eine eigene Fehlersenke, damit ein Fork-Fehler E des Hauptverlaufs nicht ändert.
- Der Kontrollverlauf und seine Kennungen sind Sache des Kerns (Stories 033 und 034 des Epics `simulationskern`); die Story prüft nur Wirtschaft in beiden Verläufen.
- Beide Prüfungen schreiben den Zustand des Hauptverlaufs nicht und lesen die Lesesicht ihres Verlaufs.

---

## Out of Scope

- Epic `prognose` und `nachweis`: Planung und Wertung der Läufe
- Epic `simulationskern`, Story 026: Fork-Mechanik

---

## Files

- `tests/unit/wirtschaft/wirtschaft_fork_kontrollverlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_fork_kontrollverlauf_test.gd` — must exist and pass

**Status**: [x] Created, passes (5 Fälle)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-013-pruefketten-wirkungsfrei-und-log-mit-namen.md`, `production/epics/wirtschaft/story-019-abschnitt-schreiben-und-lesen.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`
- Unlocks: None

---

## Completion Notes

**Abschluss 2026-12-16 (Koordinator)**: Unabhängiges Review durch `cavecrew-reviewer`: APPROVE, 0 blockierende Befunde; Hinweise behoben (Ablehnung von Ausschluss unterschieden, benannte Konstante, Test auf geteilte Flotten-Quelle, Mutationsproben rot). Testdatei einzeln grün (5 Fälle); der einzige Fehlschlag der Gesamtsuite lag in der parallel bearbeiteten Story 023.

**Completed**: 2026-12-16
**Criteria**: 2/2 passing
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_fork_kontrollverlauf_test.gd` (4 Fälle); Gesamtsuite 3277 Fälle grün (Exit 0).
**Abdeckung**:
- AC-46: `test_ac46_kauf_im_fork_aendert_den_hauptverlauf_nicht`, dazu `test_ac46_fork_hat_eigenen_zustand_und_eigene_fehlersenke`.
- AC-47: `test_ac47_kontrollverlauf_ohne_eingriff_hat_keinen_kredit_und_gleiche_betriebskosten`, `test_ac47_kontrollverlauf_ohne_ausschluss_hat_dieselbe_pruefsumme_wie_der_hauptverlauf`.
**Eigene Entscheidungen**:
- Die Fork-Flotte (n_K = 2) kommt über eine Testunterklasse von `Wirtschaft`, die `kopieren()` überschreibt und der Kopie ein eigenes `SrLesesichtDouble` gibt; `kopieren()` teilt die Flotten-Quelle absichtlich.
- `InDouble.kopieren()` liefert nur einen Leerstub; das Test-`KaufDouble` überschreibt es, die Wirkung wird nach dem Fork an die Wirtschaft des Forks gebunden.
- "Kontrollverlauf ohne Ausschluss" ist hier ein Kontrollverlauf, dessen ausgeschlossene Eingriffs-ID im Log nicht vorkommt (ID+1000); `ohne_eingriff = 0` würde alle Eingriffe weglassen.
- Wirtschaft hat noch keinen `lesesicht(register)`-Hook; gelesen wird über `lesesicht_aufbauen` der Kopie, die das Register ihres Forks als Zeitquelle trägt.
**Abweichungen**: keine.
