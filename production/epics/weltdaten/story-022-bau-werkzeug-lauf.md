# Story 022: Bauwerkzeug, Hauptlauf und Aufrufoptionen

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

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

- [ ] `U` (Band 170 bis 229, Umwegsumme 140): Jeder ganzzahlige Wert von 140 bis 229, mit jeder dokumentierten Option des Werkzeugs gebaut, bricht den Build ab, 140 bis 169 am Toleranzband, 170 bis 229 an der Dreiecksregel.
- [ ] Bei einem Verstoß schreibt der Lauf keine der drei Dateien und endet mit Exit-Code ungleich 0; ein gültiger Katalog schreibt `regeldaten.json` mit Abdrücken, ergänzt `abdruecke.json` und `kennungen.json` und endet mit 0.
- [ ] Die Ausgabe nennt `dreiecke_geprueft`, die Warnungen aus Story 018 und die Prüfstufen, die nicht gelaufen sind.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-015-bau-toleranzband-dreiecksregel.md`, `production/epics/weltdaten/story-017-bau-land-kollision.md`, `production/epics/weltdaten/story-018-bau-bogenzahl-knick-ueberlauf.md`, `production/epics/weltdaten/story-019-bau-hafenabstand-referenzraum.md`, `production/epics/weltdaten/story-020-bau-name-key.md`, `production/epics/weltdaten/story-021-bau-abdruecke-kennungen.md`
- Unlocks: `production/epics/weltdaten/story-026-integration-mvp-datenbestand.md`
