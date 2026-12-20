# Story 007: S1 Zuteilen, S4 Schiff und Schiffsklasse

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 5 S1, S4; Formeln „Fehlbestand und Soll“ Z.121–138, „Reserve“ Z.139–155, „Schiffsklasse“ Z.156–191; AC-14 Z.486, AC-16 Z.497, AC-21 Z.502, AC-40 Z.527)
**Requirement**: `TR-ki-004`, `TR-ki-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

S1 teilt freie Schiffe der Linie mit dem größten Fehlbestand zu; S4 kauft ein Schiff, wenn eine Linie Fehlbestand hat und kein Schiff frei ist. Die Klasse folgt aus der Linienlänge gegen `ki_hochsee_sm`. Das erste gekaufte Stammobjekt der KI bekommt die `quelle` 20 971 522; die Kaufprüfung verlangt `stammobjekte_neu` = 1 (`InvestitionenKauf._stamm_neu_genau_eines`).

**ADR Governing Implementation**: ADR-0005 (§4, §6 `quelle`, §7); ADR-0001 (Ganzzahl)
**ADR Decision Summary**: Kaufkommandos der KI laufen über dieselben Kommandos wie die des Spielers; die `quelle` neuer Stammobjekte vergibt der Laufnummernzähler des Besitzers.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`; typisierte Rückgaben mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet höchstens ein Kommando je Zug, Eingriffs-ID 0, ohne Journal — Z.351.
- Required: `quelle = besitzer · 2^23 + laufnummer` — Z.362.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-14** (Z.486) GIVEN `KI0`, WHEN `ki_klasse` rechnet, THEN ergeben 399 sm K und 400 sm H; mit `ki_hochsee_sm` 1001 ergeben 1000 sm K, mit 100 ergeben 100 sm H. Im Spiel kauft S4 für [5, 8] `schiff_kaufen(5, K)` und für [5, 10] `schiff_kaufen(5, H)`.
- [ ] **AC-16** (Z.497) GIVEN Linien und Schiffe von Besitzer 2 über das `KI-Double`, WHEN S1 rechnet, THEN gilt: Bedarf 2, zugeteilt 1, frei 3 → Fehlbestand 1, Soll 2; Bedarf 5, zugeteilt 1, frei 2 → Fehlbestand 4, Soll 3; Bedarf 1, zugeteilt 3, frei 2 → Fehlbestand 0, S1 greift nicht, das Soll sinkt nicht; zwei Linien mit Fehlbestand 2 (`quelle` 20 971 520 und 20 971 523) und frei 1 → `schiffszahl_setzen(20 971 520, zugeteilt + 1)`. `soll_unveraendert` und `zu_wenig_schiffe` kommen nie vor.
- [ ] **AC-21** (Z.502) GIVEN `KI0`, WHEN `ki_reserve` rechnet, THEN ergibt 1 K 1 600 000; 2 K und 1 H 8 400 000; `ki_reserve_tage` 0 ergibt 0; 150 H bei 10 Tagen 3 900 000 000 ohne Überlauf. Im Spiel greift S4 mit Flotte 1 K bei `kasse` 8 800 000, bei 8 799 999 nicht; das gerade gekaufte Schiff zählt nicht mit.
- [ ] **AC-40** (Z.527) GIVEN `KI-Kette`, WHEN die KI bei +3600 ihr erstes Stammobjekt kauft, THEN hat es die `quelle` 20 971 522, und die Nutzdaten des Log-Eintrags enthalten sie. `region_erschliessen` aus AC-8 vergibt keine `quelle`.

---

## Implementation Notes

- `fehlbestand(L) = max(0, schiffe_bedarf(L) − schiffe_zugeteilt(L))`; `ki_soll(L) = schiffe_zugeteilt(L) + min(frei, fehlbestand(L))`; Wahl größter Fehlbestand, dann kleinere `quelle`.
- S4-Bedingung `kasse ≥ kaufpreis + ki_reserve`; Hafen ist der erste Hafen der Linie; Nutzdaten über `InvestitionenKauf.schiff_nutzdaten(hafen, klasse)`.
- `laenge_sm(L)` aus der Lesesicht des Liniennetzes; KI-Linien haben zwei Häfen.
- AC-21 prüft die Formel `ki_reserve` aus story-006 und die S4-Grenze (8 800 000 / 8 799 999) gemeinsam.

---

## Out of Scope

- S6 und die Kette AC-15 (story-008); Laufnummern erschöpft AC-37 (story-012).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: S1, S4), `src/systeme/ki/ki_formeln.gd` (ändern: `fehlbestand`, `ki_soll`, `ki_klasse`)
- `tests/unit/ki/ki_s1_s4_test.gd` (neu), `tests/unit/ki/ki_formeln_test.gd` (neu: AC-21 `ki_reserve`, AC-14 `ki_klasse`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s1_s4_test.gd`, `tests/unit/ki/ki_formeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-006-pruefleiter-s7-region-und-reserve.md`, `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`
- Unlocks: `production/epics/ki/story-008-s6-linienwahl-hub-und-kaufschwelle.md`
