# Story 008: Liste: Ordnung, Begrenzung und Gesamtzahl

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-12** GIVEN die Befunde Engpass(3), FB(1, A) mit 2000, Leer(C) mit 1168, FB(5, D) mit 1067 (`wartend_hl` 192) und Takt(B) mit 1067, WHEN die Liste gelesen wird, THEN meldet sie Engpass(3), FB(1, A), Leer(C) und die Gesamtzahl 5; auf Rang 4 steht FB(5, D) vor Takt(B).
- [ ] **AC-12 (Ordnungsregeln)** Bei zwei Engpässen aus `EG-Double` gilt deren Reihenfolge, auch wenn ein Frachtberg schwerer ist. Bei Gleichstand in Schwere und Art entscheidet die kleinere Hafenkennung, dann die kleinere `quelle`. Liegen an Hafen 2 B und D beide über der Schwelle, entstehen FB(2, B) und FB(2, D).
- [ ] **AC-13** GIVEN die Lage aus AC-12, WHEN Engpass(3) wegfällt, THEN rückt FB(5, D) auf Rang 3, und die Gesamtzahl ist 4.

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

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_liste_ordnung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-007-verdeckung.md`
- Unlocks: `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/brennpunkte/story-017-integration-stabilitaet-und-schwellenwechsel.md`
