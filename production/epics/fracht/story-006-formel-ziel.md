# Story 006: Formel `ziel`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 4; Formulas `ziel`; AC-1, AC-2)
**Requirement**: `TR-fracht-003`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet das Ziel einer neuen Ladung als reine Funktion: Gewichte aus `anz_eff` mit `region_faktor` für Ziele derselben Region, Ausschluss von Häfen am Deckel, Ziehung mit `zufall_bereich(w0, W)` und Auswahl über die kumulierte Summe in Hafenkennung-Reihenfolge.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Ganzzahl-Pflicht, Entscheidung 1); ADR-0005: Fachsystem-Modulvertrag (§5 Zufall nur über `zufall_wert`)
**ADR Decision Summary**: Der Kern ist ganzzahlig und ohne Fließkomma; Zufall kommt nur über `zufall_wert` mit festem Index, die Rechenarbeit eines Fachsystems ist eine Funktion des Zustands.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 64-Bit-`int`; das Produkt `w0 · W` bleibt unter 2^46 und läuft ohne Überlauf. Keine Fließkomma-Division.

**Control Manifest Rules (this layer)**:
- Required: `zufall_bereich(w, n) = (w · n) >> 32`, Iteration in Kennungsreihenfolge
- Forbidden: `float`, `/` auf Ganzzahlen außerhalb von `rund_div` und `ab_div`
- Guardrail: die Rechnung ist wirkungsfrei und ändert weder Index noch Zähler

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-1** GIVEN `FN-Welt12`, `R0`, alle Wellen bei 0, Ursprung Hamburg, WHEN `ziel` mit dem gegebenen `w0` und den Ausschlüssen rechnet, THEN gelten W, r und Ziel der Tabelle in AC-1 (fünf Zeilen: 2555591991 → Buenos Aires; 0 → Rotterdam; 2^32 − 1 → Perth; `region_faktor` 1 → Singapur; Rotterdam am Deckel → Singapur).
- [x] **AC-2** GIVEN `FN-Welt12`, `R0`, Ursprung Hamburg, WHEN `ziel` für `w0` aus {0, 2^31, 2^32 − 1} und 1000 Rückfallwerte des `ZW-Stub` rechnet, THEN ist das Ergebnis nie Hamburg selbst.
- [x] Ist W = 0 (alle Ziele am Deckel), wird `zufall_bereich` nicht aufgerufen und `ziel` meldet „kein Ziel“ (Grundlage von AC-3, Story 012).

---

## Implementation Notes

- Die Funktion bekommt Ursprung, `w0`, die Gewichte nach Welle und Faktor (Story 009 und 010) und die wartenden Mengen je Ziel; sie liest keinen Zustand selbst.
- `wartend_ij` zählt Ladung jedes Besitzers am Ursprung mit diesem Ziel (Regel 5).
- Beim Rechnen der Gewichte gilt `anz_eff` bereits nach `nachfrage_faktor`; bis Story 010 gibt der Test es als Parameter.

---

## Out of Scope

- Story 007: Formel `menge` und Deckelzählung
- Story 012: Ereignis, das `ziel` aufruft

---

## Files

- `src/systeme/fracht/formeln/ziel_wahl.gd`
- `tests/unit/fracht/fracht_ziel_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ziel_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_ziel_test.gd` (5 Fälle, grün); Suite 1530 Fälle, Exit 0

---

## Dependencies

- Depends on: `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`; `production/epics/simulationskern/story-002-festkomma-arithmetik.md`, `production/epics/simulationskern/story-003-zufall-wert-und-bereich.md` (Festkomma, `zufall_bereich`)
- Unlocks: `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Klammer nannte schon die Kern-Stories 002 und 003. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: AC-1 (`test_ac1_tabelle`), AC-2 (`test_ac2_nie_ursprung`), W = 0 ohne `zufall_bereich` (`test_alle_am_deckel_kein_ziel`); zusätzlich `test_deckelgrenze`, `test_wirkungsfrei`.
**Files**: `src/systeme/fracht/formeln/ziel_wahl.gd` (neu), `tests/unit/fracht/fracht_ziel_test.gd` (neu). `fracht.gd` und `fracht_zustand.gd` unverändert.
**Entscheidungen**: `ZielWahl.waehlen(ursprung, w0, anz_eff, regionen, wartend, region_faktor, deckel_teu, fehler)` liefert `Ergebnis` (`gesamt`, `r`, `ziel`); "kein Ziel" ist `KEIN_ZIEL` = 0, `r` dann -1. Kandidaten sind die Schlüssel von `anz_eff`. Deckel greift bei `wartend >= deckel_teu` (GDD: Ziel gilt bei `< deckel_teu`).
**Offen**: Aufrufer (Story 012) liefert `wartend` je Ziel über alle Besitzer; `anz_eff` nach `nachfrage_faktor` kommt aus Story 010.
