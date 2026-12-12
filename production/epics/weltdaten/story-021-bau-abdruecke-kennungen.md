# Story 021: Bauwerkzeug, Abdrücke je Version und Kennungsliste

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-007`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Der Build speichert je `regeldaten_version` die Abdrücke aller Abschnitte in `abdruecke.json` und bricht bei geändertem Inhalt ohne Versionssprung ab. `kennungen.json` führt alle je vergebenen Kennungen je Art; eine entfernte Kennung darf nie neu vergeben werden.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Gleicher Abdruck-Code wie der Lader (Story 003).

**Control Manifest Rules (this layer)**:
- Required: Lader und Bauwerkzeug nutzen denselben Parser, Kodierer und Abdruck-Code; das Werkzeug prüft `kennungen.json`.
- Forbidden: Wiederverwendung einer Kennung; Darstellungsdaten und Werkzeug-Konstanten im Abdruck.
- Guardrail: Reihenfolge der Einträge in der Datei ändert den Abdruck nicht.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 4 und 14, AC-11, AC-12):*

- [ ] Zu gespeicherter Version V: Ändert sich ein Regeldaten-Wert bei gleicher Version, bricht der Build ab; mit neuer Version besteht er und ergänzt `abdruecke.json` um den neuen Eintrag.
- [ ] Bei gleicher Version bestehen geänderte Darstellungsdaten, geänderte Texte, geänderte Werkzeug-Konstanten und eine andere Reihenfolge in der Datei.
- [ ] Enthält `kennungen.json` eine entfernte Kennung und wird sie neu vergeben, bricht der Build ab; neue, noch nie vergebene Kennungen bestehen und werden ergänzt.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 3 und 7:*

`tools/weltdaten/versionspeicher.gd` liest und schreibt `abdruecke.json` und `kennungen.json` als Text (Zahlen als Strings); die Dateioperationen macht der Aufrufer, die Logik arbeitet auf Texten, damit sie ohne Dateisystem testbar bleibt. Eine bestehende Version darf nie überschrieben werden.

---

## Out of Scope

- Story 022: Dateizugriff und Aufruf.

---

## Files

- `tools/weltdaten/versionspeicher.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_version_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_version_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-003-abdruck-kodierung.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`
