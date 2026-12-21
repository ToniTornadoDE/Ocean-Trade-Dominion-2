# Story 010: `LWME`-Text bauen

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 691ef677)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 12, UI Requirements „Format `LWME` Version 1“, Formel `lwme_groesse`)
**Requirement**: `TR-messung-007` (nur der Text; Zwischenablage und Teilen in Story 011)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§2); ADR-0002 §13
**ADR Decision Summary**: Zahlen laufen nie über die JSON-Zahlen der Engine (Float-Verlust großer Ganzzahlen, Spike 1 L32); das Projekt nutzt eigene Ganzzahl-Kodierung. ADR-0002 §13 liefert das Muster für Datei-Downloads.
**ADR Version**: ADR-0004 2026-11-23; ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: Nicht `JSON.stringify` auf einem Dictionary nutzen: Schlüssel würden umsortiert, Zahlen als Float geschrieben. Den Text selbst zusammensetzen (`str(int)`), Felder in der Reihenfolge der UI Requirements, ohne Leerzeichen.

**Control Manifest Rules (this layer)**:
- Required: Eigener Zahlenparser bzw. eigene Ganzzahl-Kodierung statt JSON-Zahlen (Foundation, ADR-0004 §2).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-13b** (Formel `lwme_groesse`, Grenze und typischer Fall) GIVEN eine Messung mit 16 Build-Kennungen aus je 32 Byte „x“, 16 Weltwechseln (9 999 999 999, 512, 512), 512 Besuchssätzen (9 999 999 999, −720, 15, 1000, 12), 512 Eingriffssätzen mit Status 2 (ID 4 294 967 295, `art` 5, `vollstaendig` 1, `build` 15), `person` „a1b2c3d4“, `erzeugt` und `start` (9 999 999 999, −720), `test_tage` 60 und allen vier Zählern 2 147 483 647, WHEN „Messung teilen“ den Text baut, THEN ist er genau 37 612 Byte lang. GIVEN genau die Werte aus dem Beispiel der Formel `lwme_groesse`, THEN ist er genau 5 381 Byte lang.
- [ ] **AC-24** (Regel 12, Teil Inhalt) Der Text ist gültiges JSON mit `fmt` 1 und den Feldern aus den UI Requirements in deren Reihenfolge, ohne die Schlüssel `log` und `verwaltung` und ohne einen Zustandsabschnitt; bei Status 1 und 2 stehen `sp`, `se`, `vergleich` und `abstand` als `null`.

---

## Implementation Notes

*Derived from ADR-0004 §2 and GDD UI Requirements:*

- Reiner Baustein `LwmeText.bauen(stand: MessungStand, erzeugt_utc_s, erzeugt_offset_min, test_tage) -> String`; keine Abhängigkeit von Anzeige oder Plattform.
- Feste Liste `arten` (6 Einträge) aus einer Stelle, die auch Story 005 nutzt.
- Gültigkeit im Test mit dem eigenen Leser prüfen (Werkzeug aus Story 012 oder `JSON.parse` nur für die Struktur, nie für Zahlenwerte).

---

## Out of Scope

- Story 011: Menü, Sheet, Zwischenablage, Datei teilen, Dateiname.
- Story 014: Budget 100 ms auf dem Referenzgerät.

---

## Files

- `src/systeme/messung/lwme_text.gd` (neu)
- `tests/unit/messung/messung_lwme_text_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_lwme_text_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-001-abschnitt-messung-v1-und-quelle.md`, `production/epics/messung/story-004-build-liste-und-listengrenzen.md`
- Unlocks: `production/epics/messung/story-011-menue-und-sheet-messung-teilen.md`, `production/epics/messung/story-012-auswertung-rueckkehr-tage.md`, `production/epics/messung/story-014-budget-auf-dem-referenzgeraet.md`

## Completion Notes (2026-12-22)

- `LwmeText.bauen` schreibt die Zahlen selbst als Ganzzahl-Text; JSON-Zahlen der Engine bleiben außen vor.
- Grenzfall genau 37 612 B, Beispiel der Formel genau 5 381 B; Dateiname nach dem lokalen Tag (`LwmeText.dateiname`).
- Tests: `tests/unit/messung/messung_lwme_text_test.gd` 8 Fälle grün.
