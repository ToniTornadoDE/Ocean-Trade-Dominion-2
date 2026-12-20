# Story 009: S8 Kreditlücke und Kauf ohne Rückfall

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 5 S8, Regel 6 „kein Rückfall“; Formel „Kreditlücke“ Z.225–243; Edge Case „Bedingung nach S8 gilt nicht mehr“; AC-10 Z.482, AC-12 Z.484, AC-22 Z.503, AC-23 Z.504)
**Requirement**: `TR-ki-004`, `TR-ki-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

S8 greift, wenn ein Kauf aus S3, S4, S6 oder S7 nur an Kasse plus Reserve scheiterte, das Konto gedeckt ist und der freie Rahmen die ganze Lücke deckt; dann folgt `kredit_aufnehmen(lücke)` für den ersten solchen Kauf, der Kauf kommt im nächsten Zug. Teilkredite und `kredit_tilgen` gibt es nicht.

**ADR Governing Implementation**: ADR-0005 (§4, §7); ADR-0001 (Ganzzahl)
**ADR Decision Summary**: wie story-006; `kredit_aufnehmen` ist ein Kommando der Wirtschaft über denselben Port.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`; typisierte Rückgaben mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet höchstens ein Kommando je Zug — Z.351.
- Guardrail: Fehlerzähler E nur über `Kern.fehler_melden`.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-10** (Z.482) GIVEN `KI-Welt` nach AC-8, WHEN der Zug +7200 läuft, THEN ist er Ruhe: S7 braucht 10 800 000 + 1 600 000 > 4 000 000, die Lücke 8 400 000 übersteigt den freien Rahmen 3 600 000.
- [x] **AC-12** (Z.484) GIVEN `KI-Welt` mit Regionen 4 und 5 erschlossen (Züge +3600 und +7200, Seam bei +3700 auf 30 000 000, danach `kasse` 19 200 000) und Welt-Ladung ab +7300, WHEN der Zug +10 800 läuft, THEN: a) `offen(7)` 150, `offen(8)` 200 → `linie_kaufen([5, 8], 0)`; b) `offen(7)` 150, `offen(9)` 150 → `linie_kaufen([5, 7], 0)`; c) `offen(7)` 150, `offen(8)` 150 → `linie_kaufen([5, 7], 0)`; d) `offen(10)` 200, `offen(7)` 150 → Ziel 10 braucht H, 27 600 000 nicht gedeckt, S7 greift nicht, S8-Lücke 8 400 000 > 3 600 000: Ruhe, kein Rückfall auf 7; e) wie d mit `kasse` 27 600 000 → `linie_kaufen([5, 10], 0)`, `kasse` danach 25 600 000; mit 27 599 999 → `kredit_aufnehmen(1)`.
- [x] **AC-22** (Z.503) GIVEN `KI-Welt` nach AC-8 (1 K, Rahmen 3 600 000, `schuld` 0) und bei +3700 `offen(7)` 120, WHEN der Zug +7200 mit gesetzter `kasse` läuft, THEN: 7 300 000 → `kredit_aufnehmen(3 500 000)`; 7 200 000 → `kredit_aufnehmen(3 600 000)`; 7 199 999 → Ruhe; 4 000 000 → Ruhe. Im Fall 7 200 000 gibt +10 800 `linie_kaufen([5, 7], 0)`, `kasse` danach 8 800 000. `rahmen_ueberschritten` kommt nie vor.
- [x] **AC-23** (Z.504) GIVEN den Fall 7 300 000 aus AC-22 und einen Seam, der bei +7300 die Ladung an 5 und 7 entfernt, WHEN die Züge +10 800 bis +18 000 laufen, THEN ist jeder Ruhe (S6 ohne Ziel, S7 braucht 12 400 000 > 10 800 000, S8-Lücke 1 600 000 > freier Rahmen 100 000); kein `kredit_tilgen`; getilgt wird nur am Stichtag +21 600.

---

## Implementation Notes

- `kredit_luecke = preis_k + ki_reserve − kasse`; `frei_rahmen = max(0, kreditrahmen − schuld)`; S8 greift bei `kasse ≥ 0` und `0 < kredit_luecke ≤ frei_rahmen`.
- `preis_k`: S3 `kai_preis`, S4 `kaufpreis`, S6 `linie_preis + kaufpreis(ki_klasse)`, S7 `region_preis(n)`.
- Den S3-Fall aus AC-18 prüft story-010.

---

## Out of Scope

- Dispo und Stichtagssekunde (story-011).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: S8), `src/systeme/ki/ki_formeln.gd` (ändern: `kredit_luecke`)
- `tests/unit/ki/ki_s8_kredit_test.gd` (neu)
- `src/systeme/ki/ki_lage.gd` (ändern: `kreditrahmen`, `schuld`, `zustand_dispo`), `tests/integration/ki/ki_s8_kredit_kern_test.gd` (neu), `tests/fixtures/ki-reederei/ki_szenarien.gd` (Seam `ladung_entfernen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s8_kredit_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ki/ki_s8_kredit_test.gd` (24 Fälle) und `tests/integration/ki/ki_s8_kredit_kern_test.gd` (6 Fälle) grün

---

## Dependencies

- Depends on: `production/epics/ki/story-008-s6-linienwahl-hub-und-kaufschwelle.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`
- Unlocks: `production/epics/ki/story-010-s5-takt-s2-grundsaetze-s3-kai.md`

---

## Completion Notes

- S8 in `KiPruefleiter._s8_kredit`: nimmt `erster_kassenmangel` samt neuem `kassenmangel_bedarf` (preis_k + Reserve) aus S4, S6, S7; `kredit_aufnehmen` als Wörterbuch `{betrag}` (eigene Konstanten, Test gleicht gegen `Wirtschaft`). Nur `kommando_pruefen`, keine Vorprüfung. Formeln in `KiFormeln` (`kredit_luecke`, `frei_rahmen`, `kredit_greift`).
- `KiLage` liest `rahmen_von`, `schuld_von`, `zustand_von` von Besitzer 2; der Zustand wird als Ganzzahl (`ZUSTAND_DISPO` = 1, im Test gegen `Konto.Zustand` gesichert) verglichen, damit die KI keine Klasse der Wirtschaft nennt. `im_dispo` ist auch bei Zustand Dispo wahr.
- AC-23: Seam `ladung_entfernen` im Fixture. Ein zweiter Eingriff setzt die Erlöse der laufenden Periode (`konto.periode.erloese`), damit der Saldo am Stichtag +21 600 positiv ist; der Test zeigt, dass die Schuld danach unter 3 500 000 liegt und die KI nie `kredit_tilgen` gibt.
- S3 (AC-18) folgt in story-010; `kassenmangel_bedarf` ist dafür vorbereitet.
- Abschluss (Koordinator, 2026-12-20): Review (cavecrew-reviewer): 0 blocker, 0 major, 2 minor (Tests AC-12 d und AC-23), beide behoben. Eigene Läufe grün: unit/integration ki, integration host, einstieg, spielstand, prognose, nachweis, investitionen, ereignisse, wirtschaft, simulationskern, unit simulationskern.
