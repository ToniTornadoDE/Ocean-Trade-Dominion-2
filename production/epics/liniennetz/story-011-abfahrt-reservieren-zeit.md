# Story 011: `abfahrt_reservieren`: Abfahrtszeit je Richtung

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rules 7 bis 9; Formulas `t_abfahrt`; Edge Cases „Reservieren“)
**Requirement**: `TR-liniennetz-003`, `TR-liniennetz-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wird ein Schiff an einem Wendehafen bereit, ruft Schiffe und Reisen im selben Ereignis `abfahrt_reservieren(linie, richtung)` auf. Diese Story baut die Zeitrechnung `t_abfahrt = t_bereit` bei `letzte_abfahrt = KEINE`, sonst `max(t_bereit, letzte_abfahrt + takt_s)`, und das Fortschreiben von `letzte_abfahrt` je Richtung. Die Kennung der Abfahrt und die Fehlaufrufe folgen in Story 012.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8, synchrone Fachaufrufe)
**ADR Decision Summary**: Schiffe ruft Liniennetz innerhalb eines Ereignisses direkt und synchron auf; es gibt keine Ereignisart für den Takt. Die Rechnung ist ganzzahlig und hängt nicht von der Anwesenheit des Spielers ab.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `int` ist im Web-Build 64 Bit. Zeiten bis 2^33−1 Sekunden und `letzte_abfahrt + takt_s` bleiben weit unter 2^63.

**Control Manifest Rules (this layer)**:
- Required: Direkte synchrone Aufrufe nur in den Richtungen der Matrix (Schiffe → Liniennetz)
- Forbidden: Keine eigenen Ereignisarten, keine Zufallsziehungen, kein `Time`
- Guardrail: Der Aufruf berührt konstant viele Felder (AC-65, Story 023)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-8** GIVEN Stufe 3 und Spielzeit 1794090000, WHEN `hin` und in derselben Sekunde `zurueck` je einmal reserviert werden, THEN erhalten beide 1794090000, und `letzte_abfahrt` wie `abstaende` der einen Richtung bleiben von der anderen unberührt.
- [x] **AC-9** GIVEN `letzte_abfahrt` −1 und Spielzeit 1794090000, WHEN reserviert wird, THEN ist das Ergebnis 1794090000, `letzte_abfahrt` wird 1794090000, `letzte_gefahren` bleibt −1 und `abstaende` bleibt leer.
- [x] **AC-10** GIVEN `takt_s` 21600 und `letzte_abfahrt` 1794100000, WHEN bei 1794090000 reserviert wird, THEN ist das Ergebnis 1794121600 (Wartezeit 31600 s) und `abstaende` unverändert; bei 1794130000 ist das Ergebnis 1794130000.
- [x] **AC-13** GIVEN `takt_s` 21600, WHEN in derselben Sekunde 5 Schiffe reservieren, THEN liegen die Ergebnisse je genau 21600 auseinander, kein Aufruf wird abgelehnt und E bleibt unverändert.

---

## Implementation Notes

*Aus den Formeln der GDD:*

- `t_bereit` ist die Spielzeit beim Aufruf, die der Kern liefert; das System liest sie über `laufzeit_s()` des Registers, nie über `Time` oder `OS`.
- `letzte_abfahrt` darf in der Zukunft liegen; es gibt keinen Deckel für die Wartezeit.
- Ist das Ergebnis gleich der laufenden Zeit, muss Schiffe und Reisen das Abfahrtsereignis mit größerem Schlüssel planen (Kern Regel 5); das ist Pflicht von Schiffe, nicht dieses Systems, und steht in dessen Story.
- Rückgabe ist ein kleines Wertobjekt mit Zeit und (ab Story 012) Kennung, ohne Tag-Liste.
- Rechnung nur mit `int`; kein `float`, keine Division.

---

## Out of Scope

- Story 012: Kennung der Abfahrt, Zähler, Fehlaufrufe
- Story 013: `abfahrt_erfolgt`, `letzte_gefahren`, `abstaende`
- Story 023: Zugriffszähler-Test (konstante Kosten)

---

## Files

- `src/systeme/liniennetz/abfahrt/abfahrt_reservierung.gd`
- `src/systeme/liniennetz/liniennetz.gd` (Anbindung der API)
- `tests/unit/liniennetz/liniennetz_abfahrt_reservieren_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_abfahrt_reservieren_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün (Gesamtsuite 1590, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`, `production/epics/liniennetz/story-003-linie-zustandsklasse-und-kopie.md`, `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md`, `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Dateien**: `src/systeme/liniennetz/abfahrt/abfahrt_reservierung.gd` (neu), `src/systeme/liniennetz/liniennetz.gd` (Rumpf `abfahrt_reservieren`, `Taktstufen`-Feld), `tests/unit/liniennetz/liniennetz_abfahrt_reservieren_test.gd` (neu).
**AC-Belege**: AC-8 `test_ac8_richtungen_sind_unabhaengig`, AC-9 `test_ac9_erste_reservierung_gilt_sofort`, AC-10 `test_ac10_wartezeit_und_freie_zeit`, AC-13 `test_ac13_fuenf_schiffe_in_einer_sekunde`; Formel/Grenze `test_formel_ohne_zustand`.
**Entscheidungen**: `t_bereit` bleibt Parameter der API (Signatur aus Story 005, vom Schiffe-Fake genutzt) statt `laufzeit_s()`-Lesung; Abweichung vom Implementation-Note-Wortlaut. Bei unbekannter/aufgelöster Linie oder ungültiger Stufe: Rückgabe `t_bereit`, Zustand unverändert (Fehlmeldung wie bisher über `_aktiv_pruefen`; Stufenfehler-Meldung gehört zu Story 012).
**Review**: nur Selbstprüfung, kein voller /code-review-Lauf.
