# Story 034: Stabile Kennungen im Kontrollverlauf

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 9, 16 und 17)
**Requirement**: `TR-kern-005`, `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Eingriff soll im Kontrollverlauf nur die Kennungen verschieben, die er berührt. Stammobjekte aus Spielerkommandos bekommen ihre IDs aus Bereich 0 und tragen sie in den Nutzdaten; der Kontrollverlauf übernimmt sie. Stammobjekte der KI und der Ereignisse zählen im Kontrollverlauf selbst. Bewegungsobjekte erben die Quelle ihres Stammobjekts, also bleiben ihre Ziehungen gleich.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 5); IDs: ADR-0005 §6
**ADR Decision Summary**: Besitzer und `quelle` sind stabile IDs; Ziehungen für Bewegungsobjekte laufen über die Quelle ihres Stammobjekts.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Ganzzahl-Bereiche prüfen (`quelle` bis 2^31−1).

**Control Manifest Rules (this layer)**:
- Required: Bit 22 der Laufnummer trennt Bereich 0 (Spieler) und Bereich 1 (KI, Ereignisse, Startzustand)
- Required: Der Kontrollverlauf übernimmt die IDs der Spielerkommandos, die IDs weggelassener bleiben frei
- Forbidden: Wiederverwendung einer ID

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-55** GIVEN ein Hauptverlauf, in dem der Spieler bei t1 und die KI bei t2 je eine Entität anlegen, WHEN der Kontrollverlauf ohne das Spielerkommando rechnet, THEN hat die KI-Entität dieselbe `quelle` und dieselbe Ziehung wie im Hauptverlauf, und ein von einem Ereignis angelegtes Stammobjekt des Spielers kollidiert nicht mit einer ID aus einem späteren Spielerkommando.
- [x] **AC-65** GIVEN ein Eingriff, der auf Stammobjekt A ein Bewegungsobjekt mehr erzeugt, WHEN der Kontrollverlauf ohne ihn rechnet, THEN sind Kennungen und Ziehungen aller Bewegungsobjekte von Stammobjekt B in beiden Verläufen gleich.

---

## Implementation Notes

- Nutze die Testsysteme aus Story 011 (ein System, das Bewegungsobjekte erzeugt). Die echten Fachsysteme prüfen das später in ihren Epics.
- Gegenprobe: ohne Eingriff sind alle Kennungen beider Verläufe gleich.

---

## Out of Scope

- Story 015: die Vergabefunktionen selbst
- Story 033: Ablauf des Kontrollverlaufs

---

## Files

- `tests/integration/simulationskern/simulationskern_kennungen_kontrollverlauf_test.gd`
- `src/kern/kennungen.gd` (Anpassungen, wenn der Test eine Lücke zeigt) -- unverändert, keine Lücke
- `src/kern/kontrollverlauf.gd` (Lücke lag hier: `_kennungen_uebernehmen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kennungen_kontrollverlauf_test.gd` — must exist and pass

**Status**: [x] Erstellt, 3 Tests grün (Suite 1284/1284, Exit 0)

---

## Dependencies

- Depends on: `story-015-besitzer-quelle-und-eingriffs-id.md`, `story-033-kontrollverlauf-regel-17.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-13
**Test**: `tests/integration/simulationskern/simulationskern_kennungen_kontrollverlauf_test.gd`
- AC-55: `test_ac55_ki_und_ereignis_stamm_bleiben_gleich_spielerstamm_kollidiert_nicht`
- AC-65: `test_ac65_eingriff_auf_a_aendert_nur_kennungen_und_ziehungen_von_a`
- Gegenprobe: `test_gegenprobe_ohne_eingriff_sind_alle_kennungen_gleich`

**Befund**: Der Test war zuerst rot. `KommandoDienst.kommando_senden` vergibt im Fork aus dessen eigenem
Zähler und überschrieb die ID aus den Nutzdaten; ein späteres Spielerkommando rutschte so auf die ID des
weggelassenen. Fix in `Kontrollverlauf`: vor dem Senden springt der Bereich-0-Zähler des Forks auf die erste
`neue_quellen`-ID des Kommandos vor (nie zurück). `KommandoDienst` und `kern.gd` unverändert.

**Entscheidung**: Der Zähler springt auch bei einem im Fork abgelehnten Kommando vor (die ID bleibt verbraucht,
keine Wiederverwendung).

## Unabhängiges Review 2026-12-13 (lead-programmer, Sprint 5)

**code-review**: Engine-Prüfung NOT ASSESSED (kein Agent-Werkzeug); eigene Phasen: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Suite Exit 0.
- ADVISORY `src/kern/kontrollverlauf.gd` `_kennungen_uebernehmen`: nutzt nur die erste `neue_quellen`-ID; ein Kommando mit Stammobjekten mehrerer Besitzer oder Bereiche würde die Zähler der übrigen nicht vorziehen. Heute legt ein Spielerkommando nur Bereich 0 des Spielers an. Steht der Zähler schon hinter der ID, geschieht nichts, ohne Fehlermeldung.
- ADVISORY Test AC-65: belegt Anzahl und Gleichheit der Bewegungen von B, nicht Wert für Wert die Ziehungen von A vor dem Eingriff.
