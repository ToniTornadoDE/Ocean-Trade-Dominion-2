# Story 003: Zeitstriche, Zeichendichte und Ereignis-Spuren

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 6, Formulas F3 und F4, Edge Cases „mehr als zwei Ereignisse“, „Stichtag auf Höhe einer Ankunft“)
**Requirement**: `TR-zeitraffer-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet die Geometrie des Logstreifens als reine Funktionen: Abstand und Zahl der Zeitstriche (F3), Lage `y(t)`, Verschmelzen naher Ankunftspunkte, Stichtags-Marken nur bis 7 Tage (F4) und die Auswahl der höchstens zwei Ereignis-Klammern. Gezeichnet wird in Story 011.

**ADR Governing Implementation**: N/A — reine Anzeige-Rechnung; TR-zeitraffer-004 ist untraced (EPIC.md, keine Accepted-ADR regelt Ganzzahl-Pflicht und `rund_div`/`ab_div` in der Darstellung). Für die Belegung der Strom-Einträge, aus denen die Zeichen stammen, gilt ADR-0007 §3.
**ADR Decision Summary**: ADR-0007 §3: Der Zeitraffer zeichnet nur Einträge mit Wert 3 = 1 als Stichtags-Marke bzw. Ankunftspunkt; `ereignis_beginn`/`ereignis_ende` mit gleichem (W, k) bilden die Klammer.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API; reine Ganzzahlrechnung.

**Control Manifest Rules (this layer)**:
- Required: Belegung der 6 Werte nach ADR-0007 §3; nur Einträge mit Wert 3 = 1 werden gezeichnet.
- Forbidden: Fließkomma in den Formeln (GDD Formulas, ganzzahlig mit `rund_div`/`ab_div`).

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-8** (F3) GIVEN `t0` = 0 (00:00 Weltzeit), WHEN `abw_s` 3 599, 86 400, 86 401, 604 800, 604 801, 2 419 200, 2 419 201, 3 456 000 und 8 640 000 ist, THEN ist die Zahl der Striche 0, 24, 4, 28, 7, 28, 14, 20 und 25. GIVEN `t0` = 21 599 (05:59:59), WHEN `abw_s` 86 401 ist, THEN sind es 5 Striche; GIVEN `t0` = 3 599, WHEN `abw_s` 3 599 ist, THEN sind es 0. Für eine feste Liste von 1 000 Paaren (`t0`, `abw_s`) mit `abw_s` bis 10^8 ist die Zahl nie größer als 28.
- [ ] **AC-9** (F4) GIVEN zwei Ankünfte, die im Streifen 2,6 dp beziehungsweise 4 dp auseinander liegen, THEN zeichnet der Streifen 1 beziehungsweise 2 Punkte. GIVEN `abw_s` 604 800 beziehungsweise 604 801, THEN erscheinen Stichtags-Marken beziehungsweise keine.
- [ ] **AC-29** GIVEN 3 gleichzeitig aktive Ereignisse, THEN zeigt der Streifen die 2 Klammern mit dem frühesten Beginn, und das dritte steht nur in der Liste.

---

## Implementation Notes

- F3: `schritt_s` = 3600 bei `abw_s` ≤ 86 400; 21 600 bei ≤ 604 800; sonst `86400 · ceil(abw_s / 2419200)` (ganzzahlig). `striche = ab_div(t0 + abw_s, schritt_s) − ab_div(t0, schritt_s)`, halboffen (links offen, rechts geschlossen); bei `abw_s` < 3 600 fest 0. Langer Strich um 00:00 Weltzeit, wenn `schritt_s` < 1 Tag.
- `y(t) = y_oben + ab_div((y_unten − y_oben) · (t − t0), abw_s)`; `y_oben` 70, `y_unten` Bildhöhe − 44. Bei Änderung des Bildmaßes neu rechnen (Edge Case Drehung).
- F4: `punkt_zeigen = (y(t_ankunft) − y_letzter_punkt ≥ punkt_abstand_dp)`; näher liegende verschmelzen mit dem zuletzt gezeichneten. `marke_zeigen = (abw_s ≤ 604800)`. AC-9 rechnet in dp mit Bruchteilen (2,6): die Abstände in der Testfixture über passendes `abw_s` und Bildhöhe wählen, nicht über Fließkomma.
- Stichtag und Ankunft auf gleicher Höhe: beide zeichnen (Marke links, Punkt Mitte).
- Gesamtzeit kurz („14 h“, „3 Tage“, „40 T“): Formatfunktion gehört hierher, Text über Textschlüssel.
- Die feste Liste der 1 000 Paare liegt als Fixture-Datei unter `tests/`, nicht zufällig erzeugt (Determinismus).

---

## Out of Scope

- Story 011: Zeichnen des Streifens und Entnahme aus dem Puffer.

---

## Files

- `src/anzeige/zeitraffer/streifen_geometrie.gd`
- `tests/unit/zeitraffer/streifen_geometrie_test.gd`
- `tests/fixtures/zeitraffer/streifen_striche_paare.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/streifen_geometrie_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-001-regeldaten-laufdauer-und-zeitraffer-us.md`
- Unlocks: `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (AC-8, AC-9, AC-29)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/unit/zeitraffer/streifen_geometrie_test.gd (17 Fälle, grün)
**Run result**: N/A — Geometrie als reine Funktionen; gezeichnet wird mit Story 011
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Y_OBEN 70 und Y_UNTEN_RAND 44 als Konstanten in streifen_geometrie.gd (GDD nennt sie konstant) · kept 2026-12-21
- y_von kappt nicht; abw_s 0 ergibt y_oben und einen Fehlerzähler-Schritt · kept 2026-12-21
- punkt_lagen: erste Ankunft immer gezeichnet, jede weitere gegen den zuletzt gezeichneten Punkt · kept 2026-12-21
- Marken verschmelzen nie, weder untereinander noch mit Punkten · kept 2026-12-21
- klammer_spuren: zwei Spuren nach frühestem Beginn, Spur frei bei Ende ≤ Beginn, Gleichstand nach Eingabefolge, ohne Spur NUR_LISTE -1 · kept 2026-12-21
- gesamtzeit_kurz rundet ab: unter 1 h Minuten, bis 48 h Stunden, unter 7 Tagen nur Tage, ab 7 Tagen T; liefert [Textschlüssel, Zahl] mit vorläufigen Schlüsseln zr.gesamt_kurz_* · kept 2026-12-21
- striche ist nicht auf STRICHE_MAX gekappt, damit der Test mit 1 000 festen Paaren die Grenze beweist · kept 2026-12-21
- Feste Paare als .gd-Fixture unter tests/fixtures/zeitraffer/ statt Datendatei · kept 2026-12-21
