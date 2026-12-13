# Story 022: Bauwerkzeug, Hauptlauf und Aufrufoptionen

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`, `TR-weltdaten-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: `tools/weltdaten/bauen.gd` läuft headless mit `--headless --script`, führt alle Prüfungen aus, schreibt `regeldaten.json` mit Abdrücken sowie `abdruecke.json` und `kennungen.json` und bricht bei jedem Verstoß mit Nennung von Paar, Häfen, Winkel oder Punkt ab. Die CI ruft es vor dem Export; scheitert es, scheitert der Build.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Aufruf mit dem Binärprogramm aus `.godot-sdk/`; der Exit-Code ist ungleich 0 bei jedem Abbruch. Stufen 1 bis 5 für Klasse-B-Dateien und andere Abschnitte gehören den Epics der besitzenden Systeme; der Lauf bietet dafür einen Erweiterungspunkt und gibt in der Ausgabe aus, dass sie nicht liefen.

**Control Manifest Rules (this layer)**:
- Required: Das Werkzeug bricht bei jedem Verstoß ab; `tools/` ist vom Export ausgeschlossen; Werkzeug-Konstanten in `werkzeug.json`.
- Forbidden: Ausnahme von Toleranzband oder Dreiecksregel; Schreiben einer Datei bei einem Verstoß (kein Teilergebnis).
- Guardrail: Die Ausgabe nennt jede nicht gelaufene Prüfstufe namentlich (kein stilles Überspringen).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-05, Regel 12) und ADR-0004 Abschnitt 7:*

- [x] `U` (Band 170 bis 229, Umwegsumme 140): Jeder ganzzahlige Wert von 140 bis 229, mit jeder dokumentierten Option des Werkzeugs gebaut, bricht den Build ab, 140 bis 169 am Toleranzband, 170 bis 229 an der Dreiecksregel.
- [x] Bei einem Verstoß schreibt der Lauf keine der drei Dateien und endet mit Exit-Code ungleich 0; ein gültiger Katalog schreibt `regeldaten.json` mit Abdrücken, ergänzt `abdruecke.json` und `kennungen.json` und endet mit 0.
- [x] Die Ausgabe nennt `dreiecke_geprueft`, die Warnungen aus Story 018 und die Prüfstufen, die nicht gelaufen sind.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 7 und Architecture Diagram:*

Der Lauf verbindet die Prüfungen aus Story 015, 017 bis 021 und schreibt Dateien nur nach erfolgreicher Prüfung (atomar: erst alles prüfen, dann schreiben). Die Fixture `U` (Häfen 1 (100,100), 2 (100,240), 3 (100,170), Bogen 1–2 mit Kontrollpunkt (230,170), `distanz` 70 auf den Paaren 1–3 und 2–3) liegt in `tests/fixtures/weltdaten/geometrie_u.gd`. Das Aufrufformat der Quelldaten ist hier festzulegen und in der Datei `tools/weltdaten/README.md` zu beschreiben; die CI-Anbindung an `.github/workflows/` gehört zum devops-engineer.

---

## Out of Scope

- CI-Workflow-Änderung (devops-engineer).
- Klasse-B-Prüfungen (Stufen 4 und 5) der Stellschrauben-Epics.

---

## Files

- `tools/weltdaten/bauen.gd`
- `tools/weltdaten/werkzeug_lauf.gd` (Logik des Laufs, testbar ohne Prozessstart)
- `tools/weltdaten/README.md`
- `tests/fixtures/weltdaten/geometrie_u.gd`
- `tests/integration/weltdaten/weltdaten_bau_lauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_bau_lauf_test.gd` OR playtest doc

**Status**: [x] `tests/integration/weltdaten/weltdaten_bau_lauf_test.gd` (9 Tests grün)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-015-bau-toleranzband-dreiecksregel.md`, `production/epics/weltdaten/story-017-bau-land-kollision.md`, `production/epics/weltdaten/story-018-bau-bogenzahl-knick-ueberlauf.md`, `production/epics/weltdaten/story-019-bau-hafenabstand-referenzraum.md`, `production/epics/weltdaten/story-020-bau-name-key.md`, `production/epics/weltdaten/story-021-bau-abdruecke-kennungen.md`
- Unlocks: `production/epics/weltdaten/story-026-integration-mvp-datenbestand.md`

---

## Completion Notes

**Completed**: 2026-12-13. Eigener Test 9/9 grün; Gesamtsuite Exit 100 wegen zweier fremder Spielstand-Tests (siehe unten). Review: APPROVED WITH SUGGESTIONS (Selbstprüfung nach SKILL.md, kein unabhängiger Lauf).

- AC 1: `test_u_140_bis_229_bricht_mit_jeder_option_ab` (90 Werte × 3 Optionssätze: keine, `--nur-pruefen`, `--konstanten=`). Das Band (170 bis 229, gemessen im echten Aufruf) verletzen nur 140 bis 169; die Dreiecksregel (Umwegsumme 140) verletzt jeder Wert über 140. 170 bis 229 brechen allein an der Dreiecksregel, 141 bis 169 an beiden, 140 nur am Band. Das GDD-Wort „140 bis 169 am Toleranzband“ ist damit erfüllt, aber nicht ausschließend.
- AC 2: `test_gueltiger_katalog_schreibt_drei_dateien_und_endet_mit_0`, `test_nur_pruefen_schreibt_nichts`, `test_zweiter_lauf_...` (Versionssprung nötig, Datei bleibt); keine Datei bei Verstoß im AC-1-Test.
- AC 3: `test_ausgabe_nennt_dreiecke_warnungen_und_stufen`.
- Review-Punkte: Umrisse vorher mit `Umriss.umriss_pruefen` (`test_offener_umriss_...`), Wertebereich Distanz 30 bis 1000 (`test_distanz_ausserhalb_...`), Bogenzahl, Knick und Überlauf mit getrennten Warnungen und Verstößen, Land (`test_bogenverstoss_knick_und_land_...`).
- Echter Prozessaufruf von `bauen.gd` geprüft: Exit 1, Ausgabe wie erwartet, keine Datei.

**Entscheidungen** (ADR-Lücken, Empfehlung genommen): Quellformat (`regeldaten_quelle.json`, `weltkarte.json`, `kuesten.json`) und Optionen (`--quelle`, `--ziel`, `--konstanten`, `--nur-pruefen`) in `tools/weltdaten/README.md`; Standardordner `assets/data/regeldaten/quelle` und `assets/data/regeldaten`; eine neue Version unter der höchsten gebauten ist ein Verstoß; Namensschlüssel nur nach Muster (Texttabelle nicht angebunden); Land-Prüfung entfällt bei ungültigem Umriss oder mehr als zwei Bögen.
**Offen**: Stufen 1 bis 5 (Lader, Klasse B) laufen nicht und stehen in der Ausgabe; kein Quelldatenbestand unter `assets/data/regeldaten/quelle` (Story 026); CI-Anbindung (devops-engineer); `WerkzeugLauf.bauen` ist lang (Zerlegung als Vorschlag); kein Test für Ladefehler der Konstantendatei.

## Review-Nachtrag (unabhängig, 2026-12-13)
**Code-Review**: APPROVED WITH SUGGESTIONS (Befunde unten, die Behebbaren sind behoben). **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer. Gesamtsuite `tools/ci/run-tests.sh`: Exit 0 (1169 Tests, 0 Fehler), die frühere Exit-100-Angabe ist überholt.
- Behoben: `WerkzeugLauf._schreiben` schrieb die drei Dateien nacheinander; ein Fehler bei der zweiten ließ die erste liegen und die Ausgabe behauptete „keine Datei geschrieben“ (Control Manifest: kein Teilergebnis). Jetzt erst alle als `.neu`, dann Umbenennen; bei Fehler werden die `.neu`-Dateien entfernt.
- Behoben: `WerkzeugLauf.bauen` war rund 70 Zeilen lang (Standard: höchstens 40); Namens- und Bogenprüfung in `_namen_pruefen` und `_boegen_pruefen` ausgelagert (jetzt 40 Zeilen), Verhalten gleich, alle 9 Lauf-Tests grün.
- Offen (ADVISORY): `_boegen_lesen` und `_distanzen_lesen` überschreiben ein doppeltes Paar still (letzter Eintrag gewinnt) statt abzubrechen. Kein Test für Ladefehler der Konstantendatei und für den Schreibfehlerpfad. `tools/weltdaten/README.md` nennt als „Erweiterungspunkt“ nur den Abschnitt-Mix; ein benannter Haken fehlt.
- ADR: `kuesten.json` und `regeldaten_quelle.json` standen nicht in ADR-0004; Nachtrag „Freigabe offen“ in der Dateitabelle geschrieben. Abweichung: Küstenlinien stehen laut Tabelle in `weltkarte.json`, das Werkzeug liest `kuesten.json`.
