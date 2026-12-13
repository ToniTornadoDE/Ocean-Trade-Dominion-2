# Story 020: Uhr-Plausibilität und Rückfrage

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Uhr“; States and Transitions; Tuning Knob `uhr_plausibel_s`)
**Requirement**: `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liegt die Uhr mehr als `uhr_plausibel_s` (8 640 000 s, vorläufig) nach der Spielzeit, rechnet der Kern nicht, bleibt in Laden oder wechselt dorthin und fragt, ob das angezeigte Datum stimmt. „Ja“ holt vollständig und ohne Deckel nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut. Der Wechsel aus Live oder Pausiert nach Nachholen prüft dasselbe.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1 und 3)
**ADR Decision Summary**: Die Prüfung „Uhr unplausibel“ bleibt im Kern (ADR-0002 §1); `uhr_plausibel_s` ist ein Klasse-B-Wert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Schwelle liest der Test aus der Klasse-B-Datei, nie aus einer Konstante im Test.

**Control Manifest Rules (this layer)**:
- Required: Klasse-B-Werte kommen aus `vorgaben.json`; Schwellen liest ein Test aus der Datei
- Required: Der Kern schreibt nach „Nein“ nichts und fragt beim nächsten Start erneut
- Forbidden: Rechnen vor der Antwort

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-25** GIVEN die Uhr liegt genau `uhr_plausibel_s` beziehungsweise den Wert + 1 nach der Spielzeit, WHEN geladen wird, THEN rechnet der Kern im ersten Fall, im zweiten bleibt er in Laden mit 0 Ereignissen und fragt; „Ja“ holt vollständig nach, „Nein“ rechnet nicht und fragt beim nächsten Start erneut.
- [x] **AC-59** GIVEN Live beziehungsweise Pausiert und eine Uhr `uhr_plausibel_s` + 1 nach der Spielzeit, WHEN der Übergang nach Nachholen ansteht, THEN wechselt der Kern nach Laden, rechnet 0 Ereignisse und stellt die Uhr-Rückfrage.

---

## Implementation Notes

- Die Rückfrage erscheint im Kern-Status (`LesesichtPort.kern_status()`) als Zustand Laden mit Grund; die UI-Fläche gehört der Entscheidungs-Oberfläche.
- Die Antwort ist ein Aufruf am Kern (Name legt die Story fest und dokumentiert ihn); „Nein“ lässt den Spielstand unverändert.
- Ungültige Uhrwerte (−1, 2^33) behandelt Story 013.

---

## Out of Scope

- Story 013: ungültige Uhr
- UI-Epic: Darstellung der Rückfrage

---

## Files

- `src/kern/uhr_pruefung.gd`
- `tests/unit/simulationskern/simulationskern_uhr_rueckfrage_test.gd`
- geändert: `src/kern/kern.gd` (additiv), `src/kern/kern_zustand.gd` (`zur_rueckfrage`), `tests/fixtures/simulationskern/kern_regeln.json` (`uhr_plausibel_s` als Text)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_uhr_rueckfrage_test.gd` — must exist and pass

**Status**: [x] Created, passing (Suite 929 Fälle, Exit 0)

---

## Dependencies

- Depends on: `story-013-spielzeit-und-zielzeit.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`
- Unlocks: None

---

## Completion Notes

- Antwort-Aufruf: `Kern.uhr_rueckfrage_beantworten(stimmt: bool) -> bool`; Schwelle über `Kern.uhr_plausibel_setzen(s)` (vorläufig wie `rueckstand_max_setzen`; ohne Aufruf keine Prüfung). Status: Zustand Laden, Grund `uhr_unplausibel`.
- Prüfung in `Kern._uhr_lesen()`, damit `zeit_pruefen` (Laden, Live) und `sichtbarkeit_setzen(true)` (Pausiert) gleich laufen. Genau die Schwelle ist plausibel.
- „Ja“ gilt, bis der Rückstand wieder innerhalb der Schwelle liegt; „Nein“ schreibt nichts, ein neuer Kern fragt erneut.
- Offen: das Nachholen in Scheiben gehört Story 023; Test belegt „Ja“ über Zustand Nachholen und `auf_zielzeit_vorruecken`.
- Review 2026-12-13 (unabhängig), behoben: `Kern.zeit_pruefen()` führte Laden → Nachholen nur bei Rückstand 0. Folge: Uhr genau auf der Schwelle rechnete (`rechnet()`), blieb aber in Laden; nach einer Uhrkorrektur hing der Kern in Laden ohne offene Frage. Jetzt ruft `zeit_pruefen()` `geladen()` bei gültiger, plausibler Uhr. Zwei Tests ergänzt (Zustand nachholen an der Schwelle; Uhrkorrektur).
- Review, ADVISORY (offen): (1) `uhr_plausibel_setzen(-1)` schaltet die Prüfung still ab, `rueckstand_max_setzen` klemmt dagegen auf 0; ein falscher Wert in Daten fällt nicht auf. (2) Fehlt der Setter-Aufruf, gibt es keine Prüfung (fail-open); die Zusammenführung des Kerns soll ihn erzwingen. (3) Nach „Ja“ fragt der Kern bei einem weiteren Sprung nicht erneut, solange der Rückstand nie unter die Schwelle fiel. (4) ADR-0001, Nachtrag Klasse-B-Werte nennt nur `rueckstand_max_setzen`; `uhr_plausibel_setzen` folgt demselben Muster, ist aber nicht aufgeführt (ADR nicht angefasst, gemeldet).
