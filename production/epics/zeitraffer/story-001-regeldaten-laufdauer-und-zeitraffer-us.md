# Story 001: Regeldaten, Laufdauer und `zeitraffer_us`

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Formulas F1, F6, F7, F8; Regel 2)
**Requirement**: `TR-zeitraffer-003`, `TR-zeitraffer-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Erste Story des Epics. Sie legt die Regeldatei des Zeitraffers mit Ladeprüfung an und rechnet die Laufdauer `lauf_ms` (F1) sowie den Wert `zeitraffer_us` an den Kern (F6). Alle späteren Stories lesen ihre Werte aus dieser Datei. Die Rechnung ist ganzzahlig mit `rund_div` aus `src/kern/festkomma.gd`.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0001: Simulationskern (Entscheidung 1)
**ADR Decision Summary**: Der Zeitraffer übergibt mit `abonnieren(zeitraffer_us)` die Abspieldauer `zeitraffer_us` = `lauf_ms` · 1000 (2 000 000 bis 5 000 000); 0 bedeutet Überspringen. Der Kern bemisst daraus den Puffer. TR-zeitraffer-004 (Ganzzahl-Pflicht und `rund_div`/`ab_div` in der Darstellung) hat keine ADR: N/A — untraced laut EPIC.md, keine Accepted-ADR regelt die Ganzzahl-Pflicht außerhalb des Kerns.
**ADR Version**: ADR-0007 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine GDScript-Rechnung ohne post-cutoff API. `int` hat 64 Bit. Regeldatei als JSON über das vorhandene Lademuster.

**Control Manifest Rules (this layer)**:
- Required: `abonnieren(zeitraffer_us)` mit `zeitraffer_us` = `lauf_ms` · 1000, 0 = Überspringen (Presentation, Zeitraffer über `EreignisstromPort`).
- Forbidden: Die Darstellung liest `stellschrauben.json` oder `vorgaben.json` nie selbst; Werte kommen aus der eigenen Regeldatei.
- Guardrail: Gameplay-Werte sind datengetrieben, keine Konstanten im Code (Coding Standards).

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-3** (F1, Grenzen) WHEN `abw_s` 1 799, 1 800, 21 600, 43 200 und 8 640 000 ist, THEN gibt es keinen Lauf beziehungsweise ist `lauf_ms` 2 125, 3 500, 5 000 und 5 000.
- [ ] **AC-4** (F1, Regeldaten) GIVEN eine Regeldatei mit `lauf_min_ms` 4 000 und `lauf_max_ms` 3 000 oder mit `lauf_voll_s` 0, WHEN sie geladen wird, THEN wird sie abgelehnt.
- [ ] **AC-10** (F6) GIVEN 6 h Abwesenheit, THEN meldet das System `zeitraffer_us` 3 500 000; WHEN getippt wird, THEN meldet es 0.

---

## Implementation Notes

*Derived from ADR-0007 §3 and GDD Formulas:*

- F1: `lauf_ms = lauf_min_ms + rund_div((lauf_max_ms − lauf_min_ms) · min(abw_s, lauf_voll_s), lauf_voll_s)`, nur wenn `abw_s ≥ lauf_min_s`; sonst kein Lauf.
- F6: `zeitraffer_us = lauf_ms · 1000`; beim Tipp (Abmelden) gilt 0. Diese Story liefert den Wert als reine Funktion; den Aufruf an `EreignisstromPort` baut Story 005.
- Regeldatei (Klasse B) mit den Werten aus F1, F4, F7 und F8: `lauf_min_s` 1800 (900 bis 7200), `lauf_min_ms` 2000 (1000 bis 3000), `lauf_max_ms` 5000 (3000 bis 5000), `lauf_voll_s` 43200 (3600 bis 172800), `punkt_abstand_dp` 4 (3 bis 8), `logbuch_alter_s` 604800 (86 400 bis 2 592 000), `logbuch_zeilen_max` 128 (32 bis 512), `blatt_hoehe_max` 45 (35 bis 60), `warte_hinweis_ms` 600 (0 bis 2000). Ladeprüfung: jeder Wert im Bereich, `lauf_min_ms` ≤ `lauf_max_ms`, `lauf_voll_s` > 0, `lauf_min_s` > `besuch_pause_s`. Konstanten laut F3/F8 (`streifen_b` 56, `streifen_aus_ms` 150, `striche_max` 28) bleiben Konstanten.
- `rund_div` und `ab_div` liegen in `src/kern/festkomma.gd` (statisch, mit `Fehlerzaehler`). Die Darstellung ruft sie direkt, ohne eigene Kopie. Fließkomma ist in diesen Formeln nicht erlaubt (GDD Formulas, TR-zeitraffer-004).
- `max_n` für `entnehmen(max_n)` ist offen (EPIC.md, Offene Punkte). Nicht hier festlegen.

---

## Out of Scope

- Story 002: `t_lauf` und Halt (F2).
- Story 003: Zeitstriche und Zeichendichte (F3, F4).
- Story 005: Anmeldung am `EreignisstromPort`.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer_regeln.gd`
- `assets/data/darstellung/zeitraffer_regeln.json`
- `tests/unit/zeitraffer/zeitraffer_regeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/zeitraffer_regeln_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/zeitraffer/story-002-gezeigte-zeit-halt-und-warte-hinweis.md`, `production/epics/zeitraffer/story-003-zeitstriche-und-zeichendichte.md`, `production/epics/zeitraffer/story-004-besuchsbeginn-und-zustaende.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (AC-3, AC-4, AC-10)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/unit/zeitraffer/zeitraffer_regeln_test.gd (9 Fälle, grün)
**Run result**: N/A — reine Rechnung und Ladeprüfung ohne Bildschirmanteil; sichtbar erst mit Story 011
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Regeldatei heißt assets/data/darstellung/zeitraffer_regeln.json (Story ließ den Namen offen) · kept 2026-12-21
- Bereichsgrenzen der GDD-Tuning-Knobs stehen als Konstante BEREICHE im Code, die Werte selbst in der Regeldatei · kept 2026-12-21
- besuch_pause_s kommt als Parameter von aus_text (Kern-Wert, nicht selbst gelesen) · kept 2026-12-21
- lauf_ms liefert 0 für kein Lauf; hat_lauf() als eigene Abfrage · kept 2026-12-21
