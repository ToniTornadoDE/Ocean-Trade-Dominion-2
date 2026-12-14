# Story 008: Liste: Ordnung, Begrenzung und Gesamtzahl

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 7 und 8; States and Transitions je Brennpunkt; AC-12, AC-13)
**Requirement**: `TR-brennpunkte-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht meldet je Besitzer höchstens `brennpunkt_max` Brennpunkte. Zuerst stehen die Engpässe in der Reihenfolge der Engpassliste, dann die anderen nach Schwere absteigend. Bei Gleichstand entscheidet die Art (Frachtberg, Linie aus dem Takt, leere Linie), dann die kleinere Hafenkennung, zuletzt die kleinere `quelle`. Arten ohne Hafen ordnen nur nach `quelle`. Weitere Brennpunkte zählen nur zur Gesamtzahl. Ein Brennpunkt verschwindet von selbst, wenn seine Bedingung nicht mehr gilt; er läuft nie ab.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3)
**ADR Decision Summary**: Ordnung jeder Lesesicht endet mit Hafenkennung oder `quelle`; reine Funktion, kein gespeicherter Rang.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Sortierung mit `sort_custom` und vollständigem Vergleich bis zur `quelle`; nie auf die Stabilität der Sortierung verlassen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: Ordnung endet mit Hafenkennung oder `quelle`
- Forbidden: gespeicherter Rang oder Zeitstempel eines Brennpunkts

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-12** GIVEN die Befunde Engpass(3), FB(1, A) mit 2000, Leer(C) mit 1168, FB(5, D) mit 1067 (`wartend_hl` 192) und Takt(B) mit 1067, WHEN die Liste gelesen wird, THEN meldet sie Engpass(3), FB(1, A), Leer(C) und die Gesamtzahl 5; auf Rang 4 steht FB(5, D) vor Takt(B).
- [x] **AC-12 (Ordnungsregeln)** Bei zwei Engpässen aus `EG-Double` gilt deren Reihenfolge, auch wenn ein Frachtberg schwerer ist. Bei Gleichstand in Schwere und Art entscheidet die kleinere Hafenkennung, dann die kleinere `quelle`. Liegen an Hafen 2 B und D beide über der Schwelle, entstehen FB(2, B) und FB(2, D).
- [x] **AC-13** GIVEN die Lage aus AC-12, WHEN Engpass(3) wegfällt, THEN rückt FB(5, D) auf Rang 3, und die Gesamtzahl ist 4.

---

## Implementation Notes

- Die Oberfläche rechnet „und N weitere“ als Gesamtzahl minus gemeldete; die Lesesicht liefert beide Zahlen.
- `brennpunkt_max` aus `BrennpunkteRegeln` (Story 001), nie als Literal.

---

## Out of Scope

- Anzeige „und N weitere“ (`bm_weitere`): Presentation-Epic Entscheidungs-Oberfläche (AC-31)

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd`
- `tests/unit/brennpunkte/brennpunkte_liste_ordnung_test.gd`
- `src/systeme/brennpunkte/brennpunkt_liste.gd` (Feld `gesamt`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_liste_ordnung_test.gd` — must exist and pass

**Status**: [x] erstellt, grün

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-007-verdeckung.md`
- Unlocks: `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/brennpunkte/story-017-integration-stabilitaet-und-schwellenwechsel.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-12, AC-12 Ordnungsregeln, AC-13); keine DEFERRED
**Deviations**: None. ADVISORY: `liste_lesen` und `gesamt` sind in der Story nicht namentlich genannt (Namenswahl).
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_liste_ordnung_test.gd` (9 Tests; Suite 2839 Tests, Exit 0)
**Reviewed by**: self, no independent review (code-review-Phasen selbst ausgeführt; Engine-Helper nicht gestartet: NOT ASSESSED)

AC-Belege: AC-12 `test_ac12_meldet_drei_und_zaehlt_fuenf`, `test_ac12_rang_4_frachtberg_vor_takt_bei_gleicher_schwere`; Ordnungsregeln `test_ac12_engpaesse_behalten_ihre_reihenfolge_trotz_schwererem_frachtberg`, `test_ac12_gleichstand_art_dann_hafen_dann_quelle`, `test_ac12_zwei_frachtberge_an_hafen_2_aus_den_quellen`; AC-13 `test_ac13_ohne_engpass_rueckt_frachtberg_d_auf_rang_3_gesamt_4`.

## Calls beyond the design
- `BrennpunkteLesesicht.ordnen(roh, regeln)` (rein) und `liste_lesen(...)` (= `lesen` + `ordnen`) in `brennpunkte_lesesicht.gd`; `lesen` bleibt unbegrenzt, damit Story 006/007 unverändert laufen · kept 2026-12-15
- `BrennpunktListe.gesamt` (int) als Gesamtzahl; 0 bei Listen aus `lesen` · kept 2026-12-15
- Engpässe zählen gegen `brennpunkt_max` wie alle anderen (Cap gilt über die ganze Liste) · kept 2026-12-15
