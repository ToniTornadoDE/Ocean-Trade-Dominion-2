# Story 006: Ports `KommandoPort`, `PrognosePort`, `LesesichtPort`, `EreignisstromPort`, `NachweisPort` und Datentypen

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h; die Datentypen sind der Streitpunkt, bei Überschreitung teilen)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 bis 14, 23 bis 25; Interactions with Other Systems)
**Requirement**: `TR-kern-003` (Kommando-Port), `TR-kern-009` (Snapshot und Ereignisstrom), `TR-kern-006` (Nachweis über Kontrollverläufe); mitgedeckt `TR-kern-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story legt die fünf Ports an, über die andere Systeme mit dem Kern sprechen, und die kleinen Datentypen, die sie tragen (`Kommando`, `PruefErgebnis`, `Wirkung`, `Ereignis`, `Gruendung`, `KontrollAuftrag`, `LadeErgebnis`). Es gibt kein GDD-Kriterium für die Form; die Kriterien stammen aus ADR-0001 Key Interfaces und ADR-0005.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 3, Key Interfaces); Typen `Kommando`, `PruefErgebnis`, `Wirkung`, `Ereignis`: ADR-0005
**ADR Decision Summary**: `KommandoPort` ist der einzige Weg, der den Zustand ändert (`kommando_pruefen` wirkungsfrei, `kommando_senden`). `NachweisPort` ist der einzige Weg des Kerns zum Nachweis; nur der Hauptverlauf und der Planer rufen ihn, nie ein Fork.
**ADR Version**: 2026-12-11 (ADR-0001, ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5); typisierte Rückgaben mit explizitem `return` bei Überschreibungen (4.7). `mock()` nie auf eine `@abstract`-Basisklasse; das gilt auch für `NachweisPort`.

**Control Manifest Rules (this layer)**:
- Required: Ports sind `@abstract`; `NachweisPort` liegt in `src/kern/ports/nachweis_port.gd`
- Required: `NachweisPort`-Aufrufe ändern weder Simulationszustand noch Prüfsumme
- Forbidden: ein zweiter angemeldeter `NachweisPort` (Programmfehler, Start scheitert; Story 013)

---

## Acceptance Criteria

*Aus ADR-0001 Key Interfaces (kein GDD-AC vorhanden, siehe Context):*

- [ ] `KommandoPort` hat `kommando_pruefen(kommando) -> PruefErgebnis` und `kommando_senden(kommando)`; `PrognosePort` hat `lauf_anfordern(quelle, kandidaten, anlass) -> int` und `lauf_verwerfen(anlass)`.
- [ ] `LesesichtPort` hat `snapshot()`, `kern_status()` und `log_lesen(ab_index, max_n)`; `EreignisstromPort` hat `abonnieren(zeitraffer_us)`, `t_lauf_melden(t_lauf)`, `entnehmen(max_n)` und `abmelden()`.
- [ ] `NachweisPort` trägt alle neun Methoden aus ADR-0001 Entscheidung 3 mit den dort stehenden Signaturen; `KontrollAuftrag` hat die dort genannten Felder.
- [ ] Jeder Port ist `@abstract`; ein Test-Scan findet in `src/kern/ports/` keinen Bezug auf `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge`.

---

## Implementation Notes

- Die Signaturen von `PrognosePort` kommen aus ADR-0006 §2, die von `LesesichtPort` und `EreignisstromPort` aus ADR-0007 §3; ADR-0001 verweist darauf. Lies sie dort.
- `Snapshot`, `HaltMarke` und `LesesichtRegister` gehören zu ADR-0007 beziehungsweise ADR-0006 und ADR-0005; hier nur, was die Signaturen brauchen. Platzhalter-Klassen sind erlaubt, wenn die Story, die sie füllt, in einem späteren Epic liegt (zum Beispiel `HaltMarke` für Story 033).
- `Kommando` trägt Zeitstempel, Besitzer, Art, Nutzdaten und Eingriffs-ID (Regel 11); Phase 255 und Quelle 0 setzt der Kern.
- **Kommandoart (Befund K1, 2026-12-12):** `Kommando.art` ist ein `StringName` (Name). Journal und Kommando-Log kodieren die Art als Namen (Text), nie als Nummer; die Nummer (65 536 + Nummer aus ADR-0005 Abschnitt 4) gilt nur im Ereignisstrom, der nie gespeichert wird. Der Typ hält deshalb keinen Zahlencode als Speicherform.
- Doc-Kommentare auf jede öffentliche Methode.

---

## Out of Scope

- Story 018, 019: das Verhalten hinter `KommandoPort`
- Story 024, 025: Verhalten von Ereignisstrom und Snapshot
- Prognose-Epic und Nachweis-Epic: konkrete Nutzer der Ports

---

## Files

- `src/kern/ports/kommando_port.gd`, `prognose_port.gd`, `lesesicht_port.gd`, `ereignisstrom_port.gd`, `nachweis_port.gd`
- `src/kern/kommando.gd`, `pruef_ergebnis.gd`, `wirkung.gd`, `ereignis.gd`, `gruendung.gd`, `kontroll_auftrag.gd`
- Platzhalter für Signaturtypen: `src/kern/snapshot.gd`, `kern_status.gd`, `log_eintrag.gd`, `src/kern/nachweis/halt_marke.gd`, `src/kern/modul/lesesicht.gd`, `lesesicht_register.gd`
- `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` — must exist and pass

**Status**: [x] tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd vorhanden, Suite grün

---

## Dependencies

- Depends on: `story-005-ports-uhr-scheibe-speicher.md`
- Unlocks: `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-013-spielzeit-und-zielzeit.md`, `story-016-ereignisschluessel-und-warteschlange.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing (deferred: none)
**Deviations**: Keine. Signaturen von `Snapshot`, `KernStatus`, `LogEintrag`, `Lesesicht`, `LesesichtRegister`, `HaltMarke`, `Invariante` sind Platzhalter, die spätere Stories füllen.
**Test Evidence**: tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd; `bash tools/ci/run-tests.sh` Exit 0 (295 Testfälle)
**Reviewed by**: self, no independent review (Code-Review durch den Lead-Programmierer-Lauf, 2026-12-13)

## Calls beyond the design
- Kept: Platzhalterfelder von `KernStatus` und `LogEintrag` (`src/kern/kern_status.gd`, `src/kern/log_eintrag.gd`) nach ADR-0007-Kurzfassung. · kept 2026-12-13
