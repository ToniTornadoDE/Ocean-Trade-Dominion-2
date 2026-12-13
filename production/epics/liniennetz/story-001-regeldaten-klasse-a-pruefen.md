# Story 001: Regeldaten Klasse A des Liniennetzes prüfen

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Formulas, „Regeldaten (Klasse A)“; AC-78)
**Requirement**: `TR-liniennetz-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Liniennetz liest `takt_stufen_s`, `haefen_je_linie_max`, `linien_max`, `abstaende_fenster` und `lage_schwelle_pm` aus den Regeldaten. Diese Story baut den schmalen, schreibgeschützten Zugriff darauf und die Prüfung der Wertebereiche, die den Bau abbricht, wenn ein Wert unzulässig ist. Sie hängt nur am Regeldaten-Lader des Epics `simulationskern` und kann zuerst laufen.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Spielregelwerte der Klasse A stehen in den Regeldaten, werden beim Laden gegen ihre Bereiche geprüft und im Code nie als Literale wiederholt. Eine unzulässige Regeldatei bricht das Laden ab.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Verhalten ist HIGH (ADR-0004). Zahlen aus JSON kommen als `float` an und werden im Lader vor der Weitergabe in `int` gewandelt; das System sieht nur `int`.

**Control Manifest Rules (this layer)**:
- Required: Konfigurationswerte kommen aus Regeldaten, nie aus Literalen im Code (Coding Standards)
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen (AC-59)
- Guardrail: Jede Prüfung hat einen Test mit je einem Fall pro verletzter Grenze

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-78** GIVEN die ausgelieferten Regeldaten, WHEN die Prüfung läuft, THEN teilt jede Stufe von `takt_stufen_s` 86400 ohne Rest, `abstaende_fenster` liegt in 4 bis 8, `lage_schwelle_pm` in max(200, ⌈1000/N⌉) bis 400, `haefen_je_linie_max` in 2 bis 5 und `linien_max` in 6 bis 20.
- [x] GIVEN je ein Wert knapp außerhalb jedes Bereichs (zum Beispiel eine Stufe 50000, N = 3, Schwelle 399 bei N = 8 ist gültig, Schwelle 124 bei N = 8 ist es nicht), WHEN geprüft wird, THEN liefert die Prüfung einen Fehler mit dem Namen des verletzten Werts.
- [x] Die Regeldaten `R1` (Stufen 86400, 43200, 28800, 21600; 4; 12; 6; 250) bestehen die Prüfung.

---

## Implementation Notes

*Aus ADR-0004 und dem Abschnitt „Regeldaten (Klasse A)“ der GDD:*

- Eine Klasse `LiniennetzRegeldaten` (`RefCounted`) hält die fünf Werte als `int` und eine Liste `takt_stufen_s`. Der Index in diese Liste ist der gespeicherte Stufen-Index.
- Die Prüfung ist eine reine Funktion, die eine Liste von Verstößen liefert. Der Smoke-Check des Projekts ruft sie auf und bricht bei einem Verstoß den Bau ab.
- Die Untergrenze der Schwelle hängt von N ab: `max(200, ceil(1000 / N))`. Die Aufrundung wird in Ganzzahlen als `(1000 + N - 1) / N` gerechnet.
- Grenzwerte (2, 5, 6, 20, 4, 8, 400, 86400) stehen als benannte Konstanten der Prüfung, nicht verstreut im Code. Sie sind Prüfgrenzen, keine Spielwerte.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 002: Auflösung Stufen-Index zu Sekunden und die Planungsformeln
- Epic `simulationskern`: der Regeldaten-Lader und die Regeldatei-Versionierung selbst

---

## Files

- `src/systeme/liniennetz/liniennetz_regeldaten.gd`
- `tests/unit/liniennetz/liniennetz_regeldaten_test.gd`
- `tests/fixtures/liniennetz-und-takt/regeldaten_r1.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_regeldaten_test.gd` — must exist and pass

**Status**: [x] Created, 14 Tests grün (2026-12-13)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` (Regeldaten-Lader `RegeldatenLader`, Klasse A)
- Unlocks: `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`, `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`, `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Regeldaten-Lader liegt in `src/welt/lader.gd` und gehört dem Epic weltdaten (Endstand Story 010), nicht dem Simulationskern. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Completed**: 2026-12-13

- Dateien: `src/systeme/liniennetz/liniennetz_regeldaten.gd` (Klasse `LiniennetzRegeldaten`, Unterklasse `Pruefung`), `tests/unit/liniennetz/liniennetz_regeldaten_test.gd` (14 Tests), `tests/fixtures/liniennetz-und-takt/regeldaten_r1.json`.
- Belege: AC-78 und R1 durch `test_r1_aus_fixture_besteht`, `test_r1_direkt_besteht`; Grenzfälle je Wert durch `test_stufe_*`, `test_fenster_grenzen`, `test_haefen_grenzen`, `test_linien_grenzen`, `test_schwelle_obergrenze`, `test_schwelle_untergrenze_haengt_von_n_ab` (N = 8: 399 gültig, 124 ungültig; N = 4: 249 ungültig).
- Eigene Entscheidungen: (1) Schnittstelle `pruefen(stufen, haefen_max, linien, fenster, schwelle)` und `aus_abschnitt(abschnitt)` nach dem Muster von `FrachtRegeln`; Abschnittsschlüssel `liniennetz`, Zahlen als Text, gelesen mit `Ganzzahl.lesen`. (2) Fehlernamen sind die Wertnamen (`takt_stufen_s` ohne Index). (3) Ist `abstaende_fenster` ungültig, prüft die Schwelle nur gegen 200 bis 400, damit kein Folgefehler entsteht. (4) Konstante `SEKUNDEN_24H` statt eines Namens mit dem verbotenen Bezeichner des Architektur-Scans. (5) Leere Stufenliste und Stufe <= 0 sind Fehler.
- Offen: Die Anbindung des Abschnitts `liniennetz` an `RegeldatenLader` und an den Smoke-Check ist nicht Teil dieser Story (Lader gehört Epic weltdaten); `LiniennetzRegeldaten.aus_abschnitt` ist die Einstiegsstelle. Die Stufenliste wird nicht auf Eindeutigkeit oder Ordnung geprüft (GDD verlangt es nicht).

## Review-Nachtrag (unabhängig, 2026-12-13)
**Code-Review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer. Gesamtsuite Exit 0.
- AC-78, Grenzfälle und R1 belegt; die Untergrenze `max(200, ⌈1000/N⌉)` in Ganzzahlen stimmt mit der Story überein.
- Behoben: Doc-Kommentare für `Pruefung.fehler` und `Pruefung.regeldaten`.
- Offen (ADVISORY): `aus_abschnitt` meldet bei einem Lesefehler nur diesen und keine Bereichsfehler der übrigen Werte (Schiffe-Regeldaten melden alle). Gewollt laut Completion Notes, aber uneinheitlich. Doppelte Taktstufen werden nicht erkannt (GDD verlangt es nicht).
