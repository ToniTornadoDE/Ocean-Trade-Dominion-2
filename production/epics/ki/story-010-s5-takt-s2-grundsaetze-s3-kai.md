# Story 010: S5 Takt, S2 Grundsätze, S3 Kai und Ruhezeit

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L (1 bis 2 Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 5 S2, S3, S5; Regel 7; Formeln „Last für einen dichteren Takt“ Z.208–224, „Ruhezeit der Grundsätze“ Z.244–257; AC-17 Z.498, AC-18 Z.499, AC-19 Z.500, AC-20 Z.501)
**Requirement**: `TR-ki-004`, `TR-ki-005`, `TR-ki-007` (`grundsatz_seit` wird geschrieben)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Stufen reagieren auf Last und Engpass. S5 verdichtet den Takt einer Linie in der Lage `im_takt`, wenn in einer Richtung mindestens `ki_last_teu` eigene TEU warten. S3 kauft einen Kai beim schwersten Kai-Engpass. S2 setzt Bei Stau auf `kurz_laden`, wenn S3 den Kai-Engpass nicht lösen kann, und Beim Laden auf `direkt` bei einem Umstieg-Engpass; ein Fach geht nach `ki_ruhe_s` ohne Ursache zurück. Je Zug ändert sich höchstens ein Fach; Am Kai bleibt `zuerst_da`.

**ADR Governing Implementation**: ADR-0005 (§2 Zustandsabschnitt, §4, §7); ADR-0001 (Ganzzahl)
**ADR Decision Summary**: wie story-006; der Abschnitt `ki` hält nur `grundsatz_seit`, geschrieben in der Wirkung des Zugs.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`; typisierte Rückgaben mit explizitem `return` (4.7); Packed-Array-Element schreiben ruft keinen Setter (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet höchstens ein Kommando je Zug — Z.351; `kauf_vorpruefen` ≤ 4 — Z.353.
- Forbidden: Die KI liest die Brennpunkt-Lesesicht nicht; sie liest Engpass und Grundsätze direkt (Z.338).

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-17** (Z.498; vorläufig: Seam `wartend_setzen`, Open Question 3) GIVEN `KI-Welt` und Linie [5, 6] (K, Stufe 0, `im_takt`), WHEN ein Zug mit wartenden TEU nach eigenem Wegplan in Richtung 5 → 6 läuft, THEN greift S5 bei 179 TEU nicht und gibt bei 180 `takt_setzen(20 971 520, 1)`; auf Stufe 3 oder außerhalb `im_takt` greift S5 nicht; bei 180 und 200 TEU auf zwei Linien bekommt die mit 200 das Kommando, bei Gleichstand die kleinere `quelle`. Die Formel ergibt 180 (K, 1500), 450 (H, 1500), 60 (K, 500), 600 (H, 2000); eine H-Linie greift bei 449 nicht, bei 450 schon.
- [ ] **AC-18** (Z.499) GIVEN `KI-Welt`, ab +3500 erzwungener Kai-Engpass an 5 (kais 1) und Seam `kasse` 4 599 999 bei +3500, WHEN die Züge +3600 bis +10 800 laufen, THEN: +3600 S3 nicht gedeckt, S2 gibt `grundsatz_setzen(bei_stau, kurz_laden)`, `grundsatz_seit` (Bei Stau) wird +3600; +7200 S2 greift nicht (kein `kommando_pruefen` dafür), S3 und S7 nicht gedeckt, S8 gibt für S3 `kredit_aufnehmen(1)`; +10 800 S3 gibt `kai_kaufen(5, 2)`, `kasse` danach 1 600 000.
- [ ] **AC-19** (Z.500) GIVEN `KI-Welt` mit Kai-Engpass an 5 bei kais 4 (`kais_max`) und Umstieg-Engpass ab +3500, WHEN die Züge +3600 und +7200 laufen, THEN gibt +3600 `grundsatz_setzen(bei_stau, kurz_laden)` und +7200 `grundsatz_setzen(beim_laden, direkt)`; je Zug höchstens ein Fach. Über 8 Tage `KI-Lauf` nie `grundsatz_setzen(am_kai, …)`.
- [ ] **AC-20** (Z.501) GIVEN `KI-Welt`, `kais` an 5 auf 4 und Kai-Engpass an 5 von +25 000 bis +54 000, WHEN die Züge bis +111 600 laufen, THEN gibt +25 200 `grundsatz_setzen(bei_stau, kurz_laden)` (`grundsatz_seit` 1 794 121 200); +57 600 bis +108 000 nehmen nicht zurück; +111 600 gibt `grundsatz_setzen(bei_stau, voll_laden)` (86 400 s, ≥).

---

## Implementation Notes

- `ki_last_teu(L) = rund_div(kapazitaet_bezug(L) · ki_last_pm, 1000)`; eigene wartende TEU über `FrachtLesesicht.linie_wartend(linie, richtung, hafen)`.
- S3-Bedingung `kais < kais_max` und `kasse ≥ kai_preis + ki_reserve`; schwerster Engpass, dann kleinere Hafenkennung; Nutzdaten über `kai_nutzdaten`.
- `grundsatz_seit` setzt die KI in der Wirkung ihres `grundsatz_setzen` (Zeitpunkt des Zugs); Format aus story-001.

---

## Out of Scope

- Speichern und Laden von `grundsatz_seit` mit Migration (story-017).

---

## Open Points

- **OQ3:** Der Seam `wartend_setzen(linie, richtung, teu)` existiert nicht; `tests/fixtures/engpass_und_grundsaetze/fn_double.gd` hat `wartend_setzen(besitzer, hafen, teu)`. Die Story legt den Seam als Test-Double der Fracht-Lesesicht unter `tests/support/ki/` an oder baut die Ladung über einen echten Wegplan; welcher Weg, entscheidet `qa-lead` mit `systems-designer` (GDD-Zuständigkeit OQ3).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: S2, S3, S5), `src/systeme/ki/ki_formeln.gd` (ändern: `ki_last_teu`), `src/systeme/ki/ki_reederei.gd` (ändern: `grundsatz_seit` setzen)
- `tests/support/ki/wartend_seam.gd` (neu, falls Seam-Weg)
- `tests/unit/ki/ki_s5_takt_test.gd` (neu), `tests/unit/ki/ki_s2_s3_grundsatz_kai_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s5_takt_test.gd`, `tests/unit/ki/ki_s2_s3_grundsatz_kai_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-009-s8-kreditluecke.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`
- Unlocks: `production/epics/ki/story-011-konto-dispo-stichtag-und-wiederholte-pruefung.md`
