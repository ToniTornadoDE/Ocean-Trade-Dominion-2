# Story 021: Bauwerkzeug, Abdrücke je Version und Kennungsliste

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] Zu gespeicherter Version V: Ändert sich ein Regeldaten-Wert bei gleicher Version, bricht der Build ab; mit neuer Version besteht er und ergänzt `abdruecke.json` um den neuen Eintrag.
- [x] Bei gleicher Version bestehen geänderte Darstellungsdaten, geänderte Texte, geänderte Werkzeug-Konstanten und eine andere Reihenfolge in der Datei.
- [x] Enthält `kennungen.json` eine entfernte Kennung und wird sie neu vergeben, bricht der Build ab; neue, noch nie vergebene Kennungen bestehen und werden ergänzt.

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

**Status**: [x] Created, 17 Tests grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-003-abdruck-kodierung.md`
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`

---

## Completion Notes

**Completed**: 2026-12-13. Suite `bash tools/ci/run-tests.sh` Exit 0; `weltdaten_bau_version_test.gd` 17 Tests grün.

**Dateien**: `tools/weltdaten/versionspeicher.gd` (Klasse `VersionSpeicher`), `tests/unit/weltdaten_bau/weltdaten_bau_version_test.gd`. `src/welt/` unverändert.

**Entscheidungen** (ADR-Lücken, Empfehlung genommen):
- `abdruecke.json`: `{"versionen": [{"regeldaten_version": "1", "abdruecke": {"welt": "<hex>"}}]}`. Versionen vergleichen als Ganzzahl (`"1.0"` = `"1"`). Bei bekannter Version müssen Abschnittsmenge und Abdrücke gleich sein; fehlender oder neuer Abschnitt zählt als Änderung. Alte Einträge bleiben Byte für Byte erhalten.
- `kennungen.json`: `{"kennungen": {"region|hafen|klasse": {"<id>": "aktiv"|"entfernt"}}}`. Verschwindet eine Kennung, wird sie `entfernt`; kehrt sie zurück, bricht der Build ab. Doppelte oder nicht ganzzahlige Kennung bricht ebenfalls ab. Distanzen haben keine Kennung und fehlen.
- `mantel_bauen(version, abschnitte)` schreibt den Mantel aus ADR-0004 §1 (Version einmal oben, `abdruck` auf oberster Ebene je Abschnitt); ein Test lädt ihn mit `RegeldatenLader`.
- Keine Prüfung, dass eine neue Version größer als die bisherigen ist (nicht in der Story).

**Offen**: Datei-E/A und Aufruf in Story 022. Werkzeug-Konstanten und Darstellung liegen außerhalb des Abschnitts `welt`; der Test belegt das nur strukturell (Abdruck hängt allein am Mantel-Inhalt).

**Review 2026-12-13 (unabhängig)**: Code-Review APPROVED WITH SUGGESTIONS, story-done COMPLETE. AC2 war nur durch einen Test belegt, der zwei identische Aufrufe verglich; ersetzt durch Tests, die tatsächlich etwas prüfen (veralteter `abdruck` und `regeldaten_version` im Abschnitt ohne Wirkung; neue Version mit gleichem Inhalt besteht mit gleichem Abdruck; Darstellung im Abschnitt änderte den Abdruck als Gegenprobe; Werkzeug-Konstanten nicht im Abschnitt). Weiter offen: Dass Darstellung (`weltkarte.json`) und Texte nie in den Mantel gelangen, kann erst Story 022 (Zusammenbau der Dateien) belegen; diese Dateien gibt es noch nicht. Doc-Kommentar zu `Ergebnis.ist_ok` ergänzt. Offen: ADR-0004 braucht einen Nachtrag mit den Formaten von `abdruecke.json` und `kennungen.json` (Tabelle §2 nennt nur den Zweck); Versionen vergleichen als Ganzzahl; Status `aktiv`/`entfernt`.
