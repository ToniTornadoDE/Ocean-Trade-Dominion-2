# Story 013: Kern-Gerüst, Spielzeit und Zielzeit

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] **AC-01** GIVEN Spielzeit 1794096000 und Fake-Uhr, WHEN die Uhr auf 1794128400 und danach auf 1794095000 springt, THEN ist die Abwesenheit 32400 beziehungsweise 0, und die Spielzeit bleibt bei 1794128400.
- [x] **AC-26** GIVEN Uhr −1 beziehungsweise 2^33 beziehungsweise hinter der Spielzeit, WHEN geladen wird, THEN rechnet der Kern in den ersten beiden Fällen nicht und bietet kein „Ja“; im dritten gibt es 0 Scheiben, Endzustand Live, und Kommandos tragen die Spielzeit.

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
- geändert: `Kern.new(...)`-Aufrufe in `simulationskern_modul_registrieren_test.gd`, `simulationskern_testsysteme_test.gd`, `simulationskern_kern_einstellungen_test.gd` (sechs Parameter)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_spielzeit_test.gd` — must exist and pass

**Status**: [x] `tests/unit/simulationskern/simulationskern_spielzeit_test.gd` (10 Tests, grün)

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-006-ports-kommando-lesesicht-strom-nachweis.md`, `story-007-kern-einstellungen.md`, `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-009-fakes-uhr-scheibe-sichtbarkeit.md`
- Unlocks: `story-015-besitzer-quelle-und-eingriffs-id.md`, `story-017-terminkalender-und-sekundengrenze.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-020-uhr-plausibilitaet-und-rueckfrage.md`, `story-042-welt-gruenden.md`

---

## Completion Notes

- AC-01: `test_ac01_uhr_springt_vor_und_zurueck_spielzeit_bleibt`. AC-26: `test_ac26_ungueltige_uhr_rechnet_nicht_und_bietet_kein_ja` (−1 und 2^33), `test_ac26_uhr_hinter_spielzeit_null_scheiben_live_kommando_mit_spielzeit`.
- Einstellungen: das Einfrieren aus Story 007 in `Kern._init` wurde übernommen, nicht doppelt angelegt.
- Abweichung: `hausfarben` ist als `RefCounted` typisiert, weil `HausfarbenLeser` (ADR-0004) noch nicht existiert (Epic weltdaten). Nach dessen Anlage auf `HausfarbenLeser` umstellen.
- Neue Kern-API (Gerüst): `stand_uebernehmen`, `zeit_pruefen`, `auf_zielzeit_vorruecken`, `zielzeit_s`, `abwesenheit_s`, `scheiben_geplant` (−1 bis Story 023), `ja_angeboten` (immer false bis Story 020), `kommando_zeitstempel`, `nachweis_anmelden`.
- Suite `tests/unit/simulationskern`: 201 Tests grün. Gesamtlauf `run-tests.sh` bricht mit 105 an `tests/unit/spielstand/spielstand_fake_adapter_test.gd` (fremd, Story spielstand/004 in Arbeit).

- Review (`/code-review` nach SKILL.md, 2026-12-13): APPROVED WITH SUGGESTIONS; `/story-done`: COMPLETE WITH NOTES. Reviewed by: lead-programmer.
- Notizen (ADVISORY): (1) Die Kern-API dieser Story (`stand_uebernehmen`, `zeit_pruefen`, `auf_zielzeit_vorruecken`, `zielzeit_s`, `abwesenheit_s`, `rechnet`, `uhr_ungueltig`, `ja_angeboten`, `scheiben_geplant`, `kommando_zeitstempel`) steht nicht in ADR-0001 Key Interfaces (ADR DRIFT, kein Verstoß); sie ist im Kopf von `kern.gd` als vorläufig markiert. ADR-0001 sollte beim nächsten Re-Review das Zeitgerüst oder dessen Ersatz (Laden/Nachholen) aufnehmen. (2) Die Felder `kommandos`, `prognose`, `lesesichten`, `ereignisstrom` (ADR-0001, „verbindlich“) fehlen noch; kein AC dieser Story verlangt sie, eine Story dafür ist offen. (3) AC-26 „bietet kein Ja“ und „Kommandos tragen die Spielzeit“ sind über Platzhalter (`ja_angeboten()` immer false, `kommando_zeitstempel()`) gedeckt; mit Story 018/020 gegen das echte Kommando bzw. die echte Rückfrage erneut prüfen. (4) `hausfarben: RefCounted` statt `HausfarbenLeser` (ADR-0001 Key Interfaces, ADR-0004 §4): MINOR DEVIATION, bereits oben vermerkt; umstellen, sobald `HausfarbenLeser` besteht.
- Untested criteria: none. Suite `tools/ci/run-tests.sh` 2026-12-13: Exit 0, 363 Tests, 0 Fehler.

## Calls beyond the design
- Grund-Name `&"ungueltige_geraeteuhr"` im Kern-Status (`src/kern/kern.gd`) · kept 2026-12-13
- `scheiben_geplant()` liefert −1, solange die Planung fehlt (`src/kern/kern.gd`) · kept 2026-12-13
- `zeit_pruefen()` setzt bei Uhr bis zur Spielzeit den Zustand `&"live"` (`src/kern/kern.gd`) · kept 2026-12-13
- `Spielzeit.new(start)` mit Wert außerhalb 0 bis 2^33−1 wird zu 0; `uebernehmen` lehnt kleinere Werte ab (`src/kern/spielzeit.gd`) · kept 2026-12-13
