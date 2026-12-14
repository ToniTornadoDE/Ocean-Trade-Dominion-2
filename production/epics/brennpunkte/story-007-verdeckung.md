# Story 007: Verdeckung: der stärkere Befund verdeckt den schwächeren

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 6; Formulas `leere_linie`, Wartebedingung; AC-11)
**Requirement**: `TR-brennpunkte-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Ort trägt höchstens einen Brennpunkt je Art. Ist ein Hafen Engpass, entfällt der Frachtberg am selben Hafen. Ist eine Linie aus dem Takt, entfällt „leere Linie“ für dieselbe Linie. Warten Schiffe einer Linie an einem Hafen auf einen Kai, der in der gemeldeten Engpassliste mit Grund Kai steht, entfällt „Linie aus dem Takt“ für sie. Ein Stau unter `stau_dauer_s` ist noch kein Engpass und verdeckt nichts. Ein verdeckter Frachtberg sperrt die leere Linie trotzdem, weil die Wartebedingung die rohe Schwelle nutzt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7)
**ADR Decision Summary**: Reine Funktion des Snapshots; die wartenden Schiffe je Linie kommen aus der Engpass-Lesesicht (Engpass Regel 15).
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: deterministische Auswahl; Lesen nur über Lesesichten
- Forbidden: gespeicherter Befund

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-11 (Hafen und Linie)** GIVEN jeder Fall einzeln, THEN gilt: Engpass an Hafen 2 und `wartend_hl`(2, A) = 200 ergeben nur Engpass(2); B mit `hinkt` und `fuellung_pm` 100 ergibt nur Takt(B).
- [x] **AC-11 (Kai-Stau)** GIVEN B mit `unterbesetzt` und 1 Schiff von B in der Kai-Warteschlange an Hafen 3, WHEN Hafen 3 Kai-Engpass ist, THEN gibt es Engpass(3) und keinen Takt(B). WHEN der Stau erst `stau_dauer_s` − 1 Sekunden dauert, THEN gibt es Takt(B) und keinen Engpass(3).
- [x] **AC-11 (verdeckter Frachtberg)** GIVEN Engpass an Hafen 3, `wartend_hl`(3, C) = 180 und `fuellung_pm`(C) 208, THEN gibt es Engpass(3), aber weder FB(3, C) noch Leer(C).

---

## Implementation Notes

- Verdeckung als eigener Schritt nach der Befunderkennung aus Story 006, vor der Ordnung aus Story 008.
- Ein Engpass mit Grund Umstieg verdeckt „Linie aus dem Takt“ nicht; nur der gemeldete Kai-Grund mit wartenden Schiffen der Linie.

---

## Out of Scope

- Story 008: Ordnung und Begrenzung

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd`
- `tests/unit/brennpunkte/brennpunkte_verdeckung_test.gd`

- `src/systeme/brennpunkte/brennpunkte_quellen.gd` (zusätzlich: `kai_wartende`)
- `tests/unit/brennpunkte/doubles/bm_quellen_double.gd`, `tests/unit/brennpunkte/doubles/eg_double.gd` (zusätzlich)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_verdeckung_test.gd` — must exist and pass

**Status**: [x] Created, passing (8 Tests)

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-006-lesesicht-befunde-je-besitzer.md`
- Unlocks: `production/epics/brennpunkte/story-008-liste-ordnung-und-gesamtzahl.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (Doubles auf BM-1; kein Gerätenachweis nötig)
**Deviations**: Keine zu GDD/ADR.
**Test Evidence**: tests/unit/brennpunkte/brennpunkte_verdeckung_test.gd; Gesamtsuite 2817 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt, kein Engine-Helfer)

## Calls beyond the design
- Neue Lesenaht `BrennpunkteQuellen.kai_wartende(linie, hafen)`: Engpass Regel 15 nennt nur „Schiffe je Linie in Warteschlangen“; Regel 6 verlangt den Hafen. Echte Bindung offen. · kept 2026-12-15
- „Linie aus dem Takt“ verdeckt „leere Linie“ auch dann, wenn der Takt selbst durch einen Kai-Engpass verdeckt ist (roher Befund zählt, wie beim Frachtberg). · kept 2026-12-15
- Verdeckung als `_verdecken` am Ende von `lesen`, ohne Änderung der Rückgabe-Signatur. · kept 2026-12-15
