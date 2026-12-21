# Story 011: Menüpunkt und Sheet „Messung teilen“

> **Epic**: Test-Messung
> **Status**: Blocked — BLOCKED: TR-messung-007 nur teilweise gedeckt; Zwischenablage („Als Text kopieren“) und Teilen-API („Datei teilen“) im Web-Build entscheidet keine Accepted-ADR. Vor dem Bau `/architecture-decision` (oder Nachtrag zu ADR-0002 §13 / ADR-0003) und eine UX-Spezifikation für Menü Spielstand und Sheet.
> **Layer**: Feature
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: —

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 2, 11 und 12; UI Requirements)
**Requirement**: `TR-messung-007`, `TR-messung-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§4); ADR-0008 §4 (Scans); ADR-0002 §13 (Download-Muster, nur teilweise)
**ADR Decision Summary**: Die Darstellung liest nur über Lesesichten und sendet nie Kommandos; Scans prüfen die Texttabelle. ADR-0002 §13 liefert den Datei-Download über `download_buffer`, nicht Zwischenablage oder Teilen-API.
**ADR Version**: ADR-0007 2026-12-11; ADR-0008 2026-12-07; ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zwischenablage und `navigator.share` im Web-Export ungeprüft (Gesten-Pflicht in Safari); erst nach der ADR-Entscheidung festlegen.

**Control Manifest Rules (this layer)**:
- Forbidden: Darstellung und Test-Messung senden nie über `KommandoPort` (Presentation).
- Required: UI-Prüfung im Web-Build hochkant 390 × 844 mit Playwright (`playwright@claude-plugins-official`), Screenshots in `production/qa/evidence/`.

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-3** (Regel 2, Teil Menü) GIVEN `messung_aktiv` = false, WHEN das Menü Spielstand geöffnet wird, THEN enthält es keinen Punkt „Messung teilen“.
- [ ] **AC-23** (Regel 11) GIVEN eine Welt mit 10 Besuchen und 20 Eingriffen, WHEN Karte, Rückkehr-Ansicht, Logbuch, Menü Spielstand und das Sheet „Messung teilen“ geöffnet werden, THEN zeigt kein Bildschirm einen Tageszähler, eine Quote, ein Prozentzeichen oder eine Serie, und in der Texttabelle enthält außer `menue.messung_teilen`, `menue.messung_teilen.untertitel`, `messung.sheet.titel`, `messung.sheet.satz`, `messung.kopieren`, `messung.datei_teilen` und `messung.kopiert` kein Schlüssel das Wort `messung`.
- [ ] **AC-24** (Regel 12, Teil Bedienung) GIVEN das Menü Spielstand, WHEN „Messung teilen“ und dann „Als Text kopieren“ getippt werden, THEN liegt in der Zwischenablage der Text aus Story 010. „Datei teilen“ bietet `otd-messung-JJJJ-MM-TT.json` an.

---

## Implementation Notes

- Menü Spielstand: Punkt zwischen Importieren und Neue Welt, Untertitel „Für die Testauswertung“, nur bei `messung_aktiv`.
- Sheet: Satz aus den UI Requirements, Vorschau der ersten Zeilen in Monospace, „Als Text kopieren“ (primär), „Datei teilen“, „Schließen“; keine Zusammenfassung, keine Zahl außerhalb der Vorschau.
- Bedienelemente im unteren Drittel (Säule 2). Texte vorläufig, endgültig aus der UX-Spezifikation.
- Teile der Karte, Rückkehr-Ansicht und Logbuch stammen aus den Presentation-Epics Karte und Zeitraffer; AC-23 prüft dort nur das Fehlen von Messwerten.

---

## Out of Scope

- Story 010: Inhalt des Textes.
- Story 014: Budget 100 ms.

---

## Files

- Menü Spielstand und Sheet unter `src/anzeige/` (Ort nach UX-Spezifikation)
- Texttabelle (sieben Schlüssel aus AC-23)
- `tests/unit/messung/messung_texttabelle_scan_test.gd` (neu)
- Playwright-Lauf, Screenshots in `production/qa/evidence/`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched (Menü Spielstand mit und ohne Punkt, Sheet), in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/messung/story-010-lwme-text-bauen.md`; eine ADR für Zwischenablage und Teilen-API; UX-Spezifikation Menü Spielstand
- Unlocks: `production/epics/messung/story-014-budget-auf-dem-referenzgeraet.md`
