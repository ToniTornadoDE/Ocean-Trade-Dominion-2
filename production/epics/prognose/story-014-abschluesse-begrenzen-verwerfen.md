# Story 014: Abschlüsse begrenzen und verwerfen

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 10 und 12; Zustand „Abgelegt unvollständig“; AC-50 Laufzeitteil, AC-28 Teil Abschlüsse)
**Requirement**: `TR-prognose-006`, `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Höchstens `abschluesse_max` Abschlüsse laufen zugleich; kommt ein weiterer hinzu, endet der älteste als „Abgelegt unvollständig“. Bei Pausiert und beim Rückfall von Live nach Nachholen enden alle laufenden Abschlüsse ebenso; sie werden nie fortgesetzt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2 „Verwerfen“, §4)
**ADR Decision Summary**: Wechselt der Kern nach Pausiert oder wegen Rückstand nach Nachholen, verwirft er Lauf und Abschlüsse; Abschlüsse enden in der Ablage als „Abgelegt unvollständig“. Zugleich höchstens 4 Lauf-Forks und 6 Abschluss-Forks.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Bei Pausiert oder Rückfall nach Nachholen werden Lauf und Abschlüsse verworfen („Abgelegt unvollständig“).
- Forbidden: Prognose-Abschlüsse werden nicht gespeichert und nach dem Laden fortgesetzt.

---

## Acceptance Criteria

- [x] **AC-1 Überlauf (GDD AC-50, Laufzeitteil).** Mit `abschluesse_max` = 3 und laufenden Abschlüssen 5, 7 und 9 endet bei Annahme von Eingriff 11 mit eigenem Nachweis Abschluss 5 als „Abgelegt unvollständig“, und es laufen genau 7, 9 und 11.
- [x] **AC-2 Pausiert (GDD AC-28).** Geht der Kern auf Pausiert, sind alle Forks verworfen, auch die der Abschlüsse; jeder laufende Abschluss endet als „Abgelegt unvollständig“ und behält die Messpunkte bis dahin.
- [x] **AC-3 Rückfall (GDD AC-28).** Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, endet jeder laufende Abschluss als „Abgelegt unvollständig“ und wird beim Wechsel auf Live nicht fortgesetzt.

---

## Implementation Notes

- `abschluesse_max` kommt aus Klasse B (Story 002); der Test nutzt `P0`.
- Die Meldung „Strichelung entfällt“ an die Karte baut Story 017; hier genügt der Zustand des Eintrags.

---

## Out of Scope

- Story 017: Meldung an den `Karte-Double` (GDD AC-48)
- Story 016: Vermerk „unvollständig“ nach Sichern und Laden (GDD AC-38)

---

## Files

- `src/systeme/prognose/prognose_abschluss.gd`, `src/systeme/prognose/prognose.gd`
- `tests/unit/prognose/prognose_abschluesse_verwerfen_test.gd` (neu)
- `tests/integration/prognose/prognose_abschluesse_grenze_test.gd` (neu, echter Kern)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_abschluesse_verwerfen_test.gd` — must exist and pass

**Status**: [x] Created, 5 Unit- und 2 Integrationsfälle grün (Suiten tests/unit/prognose 159, tests/integration/prognose 113, jeweils 0 Fehler)

---

## Dependencies

- Depends on: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`
- Unlocks: `production/epics/prognose/story-017-stehende-strichelung.md`, `production/epics/prognose/story-021-messung-pruefpunkt-a.md`

---

## Completion Notes

- Neu: `Prognose.abschluss_aufnehmen(neu)` (aus `_abschluss_bilden` gerufen) beendet bei `abschluesse_max` den Abschluss mit der kleinsten Eingriffs-ID als „Abgelegt unvollständig“, bevor der neue eintritt. Pausiert (`pausiert()`) und Rückfall (`rueckfall()`) beendeten schon in Story 013/010 alle Abschlüsse; Story 014 belegt das jetzt mit Tests (AC-2, AC-3). `prognose_abschluss.gd` blieb unverändert.
- AC-1: Unit `test_ac1_ueberlauf_beendet_den_aeltesten_abschluss` (IDs 5, 7, 9, 11) und Integration `test_ac1_vierte_annahme_beendet_den_aeltesten_abschluss`. AC-2: `test_ac2_pausiert_beendet_jeden_abschluss_unvollstaendig` und Integration `test_ac2_pausiert_beendet_alle_abschluesse`. AC-3: `test_ac3_rueckfall_beendet_jeden_abschluss_und_setzt_nichts_fort`.
- Der Unit-Test baut Lauf und Abschlüsse von Hand mit leeren `KernFork`-Hüllen (kein Kern); die Messung mit echtem Kern deckt der Integrationstest ab.
- Offen für die Architektur: ADR-0006 §4 nennt höchstens 6 Abschluss-Forks, das Schema erlaubt `abschluesse_max` bis 6 (also 12 Forks). Mit P0 (3) gilt die Grenze.
- Manifest Version der Story (2026-12-16) nicht angehoben; maßgeblich ist 2026-12-20.
- Review-Nachbesserung: Die Tests prüfen den Zustand des Abschlusses (`zustand()`, Platz in der Prognose, Forks), nicht mehr nur `vollstaendig`. Der Integrationstest belegt per `WeakRef`, dass die Forks des verdrängten Abschlusses frei werden, und vergleicht den Hauptverlauf (Log, E, ID-Zähler, Prüfsumme, Spielzeit) mit einem Zwillingskern ohne Prognose (GDD Regel 15). `abschluss_aufnehmen` meldet per `push_error` und nimmt nicht auf bei fehlenden Einstellungen, fremder Prognose (neu: `PrognoseAbschluss.gehoert_zu`), ID <= 0 oder belegter ID; die Vorbedingungen stehen im Doc-Kommentar. Diese Guards sind nicht durch Tests belegt (ein `push_error` würde den Testlauf stören).
- Offene Architekturfrage für den Koordinator: ADR-0006 §4 (höchstens 6 Abschluss-Forks) gegen `welt_schema` MAX 6 für `abschluesse_max` (bis 12 Forks). Nicht geändert.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Prüfung laufend gegen abgelegt unvollständig, Guards in abschluss_aufnehmen, WeakRef-Beleg der verdrängten Forks, Vergleich mit Zwillingskern); behoben. Volle Suite (suite-9) 4306 Fälle grün, Prognose-Suiten nach den letzten Fixes vom Koordinator erneut grün. Offene Architekturfrage: ADR-0006 §4 (6 Abschluss-Forks) gegen welt_schema abschluesse_max bis 6.
