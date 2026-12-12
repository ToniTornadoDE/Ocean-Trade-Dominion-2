# Story 013: Kern-Gerüst, Spielzeit und Zielzeit

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 1 bis 3; Edge Cases „Uhr“)
**Requirement**: `TR-kern-001`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story legt `Kern` mit `_init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)` an und baut die Zeitregeln: Spielzeit in Sekunden, nie rückwärts, Zielzeit als Maximum aus Spielzeit und Uhr. Bei ungültiger Uhr oder einer Uhr hinter der Spielzeit rechnet der Kern nicht beziehungsweise geht ohne Scheibe nach Live.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1, Key Interfaces)
**ADR Decision Summary**: Der Kern besteht aus knotenfreien `RefCounted`-Klassen hinter injizierten Ports. Die Signatur von `Kern._init` und die Felder `kommandos`, `prognose`, `lesesichten`, `ereignisstrom` sind verbindlich.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Spielzeit und Uhr sind `int` (64 Bit im Web-Build); der gültige Bereich ist 0 bis 2^33−1. Kein `Time.get_unix_time_from_system()` im Kern, die Uhr kommt nur über `UhrPort`.

**Control Manifest Rules (this layer)**:
- Required: Signatur von `Kern._init` mit sechs Parametern wie in ADR-0001 Key Interfaces
- Required: Die Spielzeit läuft nie rückwärts
- Forbidden: `Time`, `OS`, `Engine`, `JavaScriptBridge` im Kern

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-01** GIVEN Spielzeit 1794096000 und Fake-Uhr, WHEN die Uhr auf 1794128400 und danach auf 1794095000 springt, THEN ist die Abwesenheit 32400 beziehungsweise 0, und die Spielzeit bleibt bei 1794128400.
- [ ] **AC-26** GIVEN Uhr −1 beziehungsweise 2^33 beziehungsweise hinter der Spielzeit, WHEN geladen wird, THEN rechnet der Kern in den ersten beiden Fällen nicht und bietet kein „Ja“; im dritten gibt es 0 Scheiben, Endzustand Live, und Kommandos tragen die Spielzeit.

---

## Implementation Notes

- `Zielzeit = max(Spielzeit, Uhr)`; Abwesenheit = `max(0, Uhr − Spielzeit)`.
- Eine ungültige Uhr (negativ oder größer als 2^33−1) meldet „ungültige Geräteuhr“ im Kern-Status und rechnet nicht.
- Eine zweite Anmeldung über `nachweis_anmelden` ist ein Programmfehler (Manifest, Nachweis-Port); die Methode legt der Kern hier mit an, die Logik dahinter kommt in den Kontroll-Stories.
- Das Gerüst enthält Platzhalter für die vier Zustände (Story 019); hier genügt, dass `zustand()` einen definierten Anfangswert (`&"laden"`) liefert.

---

## Out of Scope

- Story 019: Zustandsmaschine und Übergänge
- Story 020: Rückfrage bei Uhr über `uhr_plausibel_s`
- Story 023: Nachholen in Scheiben

---

## Files

- `src/kern/kern.gd`
- `src/kern/spielzeit.gd`
- `tests/unit/simulationskern/simulationskern_spielzeit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_spielzeit_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-006-ports-kommando-lesesicht-strom-nachweis.md`, `story-007-kern-einstellungen.md`, `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-009-fakes-uhr-scheibe-sichtbarkeit.md`
- Unlocks: `story-015-besitzer-quelle-und-eingriffs-id.md`, `story-017-terminkalender-und-sekundengrenze.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-020-uhr-plausibilitaet-und-rueckfrage.md`, `story-042-welt-gruenden.md`
