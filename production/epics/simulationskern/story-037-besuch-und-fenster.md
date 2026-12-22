# Story 037: Besuch und Fenster

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 17; Tuning Knobs `besuch_pause_s`, `fenster_min_s`, `zuletzt_aktiv_takt_s`)
**Requirement**: `TR-kern-006`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Besuch ist die Zeit zwischen zwei Öffnen. Als Öffnen gilt jede Rückkehr nach mindestens `besuch_pause_s` ohne Rechnen; maßgeblich ist der Abstand der Uhr zu `zuletzt_aktiv`. Das Fenster eines Eingriffs endet beim ersten Öffnen mindestens `fenster_min_s` nach dem letzten Eingriff des Besuchs, spätestens `fenster_max_s` nach dem Zwischenstand, oder sofort bei einem neuen Eingriff eines späteren Besuchs.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3, `NachweisPort.zielzeit_bestaetigt`, `naechste_grenze_s`); ADR-0006: Prognose- und Nachweis-Pipeline (§3)
**ADR Decision Summary**: `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort.klein_schreiben`; der Kern fragt `naechste_grenze_s()` nur nach `zuruecksetzen`, `zielzeit_bestaetigt`, jedem `kommando_angenommen` und `fensterende_erreicht`.
**ADR Version**: 2026-12-11 (ADR-0001, ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Die Fenstergrenzen sind Klasse-B-Werte; Tests lesen sie aus der Datei.

**Control Manifest Rules (this layer)**:
- Required: `zuletzt_aktiv` wird nach jedem festgestellten Öffnen, alle `zuletzt_aktiv_takt_s`, nach jedem angenommenen Spielerkommando und beim Verstecken geschrieben
- Required: Grenze ohne Abfrage je Ereignis; der Kern vergleicht nur mit der gespeicherten Zahl
- Forbidden: Der Host schreibt `zuletzt_aktiv`

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-40** GIVEN eine Pause im Zustand Pausiert von `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden, WHEN der Tab wieder sichtbar wird, THEN setzt im ersten Fall derselbe Besuch fort und das Fenster läuft weiter; im zweiten beginnt ein neuer Besuch, und das Fenster läuft nach Regel 17 weiter, solange `fenster_min_s` nicht erreicht ist.
- [x] **AC-62** GIVEN eine Unterbrechung, nach der die Uhr `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden nach dem letzten `zuletzt_aktiv` steht, einmal als Neuladen und einmal als Rückstand ohne Sichtbarkeitssignal, WHEN der Kern weiterläuft, THEN setzt im ersten Fall derselbe Besuch fort, im zweiten gilt in beiden Varianten ein Öffnen.
- [x] **AC-63** GIVEN ein offenes Fenster, WHEN ein Öffnen vor `fenster_min_s`, ein Öffnen ab `fenster_min_s` beziehungsweise ein neuer Eingriff vor `fenster_min_s` eintritt, THEN läuft das Fenster im ersten Fall weiter, endet im zweiten an der Zielzeit und im dritten zum Zeitpunkt des Eingriffs.
- [x] **AC-67** GIVEN ein Öffnen nach langer Pause, ein Eingriff und ein Neuladen vor dem ersten Takt von `zuletzt_aktiv_takt_s`, WHEN ein zweiter Eingriff folgt, THEN gehören beide zum selben Besuch, und das Fenster bleibt offen.

---

## Implementation Notes

- Grenzfälle: `besuch_pause_s` − 1 und `besuch_pause_s` je als eigener Testfall.
- Die Bestätigung der Zielzeit im kleinen Eintrag (Rechnen erst danach) prüft Story 028 (AC-77); hier genügt der bestätigte Weg.
- Der Hauptwert wird in Story 038 gesichert; diese Story prüft nur, wann ein Fenster endet.

---

## Out of Scope

- Story 038: Hauptwert sichern, Marke `zwischenstand_hier`
- Story 040: Fenster bei 9 Tagen Abwesenheit
- Nachweis-Epic: Wert und Zählung der Maßnahmen

---

## Files

- `src/kern/besuch.gd`
- `src/kern/fenster.gd`
- `tests/integration/simulationskern/simulationskern_besuch_fenster_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_besuch_fenster_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün (`bash tools/ci/run-tests.sh`, Exit 0, 1338 Tests)

---

## Dependencies

- Depends on: `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-030-laden-und-journal-wiedergabe.md`, `story-033-kontrollverlauf-regel-17.md`
- Unlocks: `story-038-hauptwert-sichern-und-marke.md`

## Completion Notes (2026-12-13)

**Dateien**: `src/kern/besuch.gd`, `src/kern/fenster.gd`, `tests/integration/simulationskern/simulationskern_besuch_fenster_test.gd`, `tests/support/fenster_aufbau.gd` (Aufbau und `Aufzeichnung`-Nachweis, auch für 038), Fixture `kern_regeln.json` um `besuch_pause_s`, `fenster_min_s`, `fenster_max_s`, `zuletzt_aktiv_takt_s` (Klasse B, Text) ergänzt.
**AC**: AC-40 (2 Tests, pause-1 und pause), AC-62 (Neuladen und Rückstand), AC-63 (3 Fälle plus verspätete Bestätigung), AC-67 (Neuladen über Wiedergabe, ein Zwischenstand).
**Review**: nur Selbstprüfung der Kernphasen, kein eigener /code-review-Lauf. story-done: COMPLETE WITH NOTES.
**Eigene Entscheidungen**: (1) Der fortgesetzte Besuch nach Neuladen wird aus Log und `zuletzt_aktiv` abgeleitet: Ein Eingriff gehört dazu, wenn `zuletzt_aktiv` − Eingriffszeit < `besuch_pause_s`. Kein neuer Speicher. (2) Der Kern entscheidet, ob ein Öffnen das Fenster beendet (`Fenster.oeffnen`); den Nachweis erreicht nur `zielzeit_bestaetigt` nach Bestätigung. (3) Ist die Zielzeit hinter `grenze_s`, endet das Fenster an der Grenze.
**Offen**: Besuch und Fenster hängen noch nicht in `kern.gd` (Zusammenführung, simulationskern/051; kein Edit in `kern.gd` in dieser Story). Die Fensterdaten nach Neuladen mit neuerem Platz kommen aus `NachweisPort.zuruecksetzen` (Story 040/041).

## Unabhängiges Review 2026-12-13 (lead-programmer, Sprint 5)

**code-review**: Engine-Prüfung NOT ASSESSED (kein Agent-Werkzeug); eigene Phasen: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Suite Exit 0.
- ADVISORY AC-40/AC-62: Auslöser (Zustand Pausiert, Tab sichtbar, Neuladen gegen Rückstand) laufen nur über direkte Aufrufe von `Besuch.oeffnen_feststellen`; das Verdrahten steht in 051.
- ADVISORY AC-67 (Test): `neu.besuch.laden(klein)` ohne `letzter_eingriff_s`; die Ableitung in `Besuch.laden` ist im Test nur in AC-62 berührt.
- ADVISORY ungetestet: `Besuch.takt`, `Besuch.verstecken`, Wiederholung nach gescheitertem Schreiben, `Fenster.oeffnen` mit Zielzeit hinter `grenze_s`, Scheitern des kleinen Eintrags ohne Frist.
- ADVISORY `besuch.gd`/`fenster.gd`: Das Muster `_sofort_id` steht doppelt.
- 2026-12-22: `Kern.bild` ruft `Besuch.takt` in Nachholen und Live (Regel 17). Vorher rief es niemand: Nach einem Besuch über `besuch_pause_s` ohne Kommando galt ein Neuladen als neues Öffnen, und die Rückkehr-Ansicht kam erneut. Test `host_rueckkehr_zeiten_test.gd`.
- 2026-12-22 (Nachtrag): Der Übergang Live → Nachholen nach mindestens `besuch_pause_s` ohne Rechnen ist jetzt ein Öffnen (Regel 17), auch ohne Sichtbarkeitssignal; `Kern.zeit_pruefen` prüft es vor dem Takt. Ohne diese Prüfung hätte der Takt die Rückkehr verdeckt. Drei Tests `test_regel17_…`; zwei Tests mit Uhrsprung in Live (`messung_rueckwirkung_test.gd`, `host_journal_laden_test.gd`) angepasst.
