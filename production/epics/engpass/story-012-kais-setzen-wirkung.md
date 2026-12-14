# Story 012: `kais_setzen`: Teilwirkung

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 6; Edge Cases „Zahl unter `belegt`“, „Zahl erhöht“; AC-9 Teil 2, AC-14)
**Requirement**: `TR-engpass-001`, `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Teilwirkung setzt `kais` für den Besitzer. Wird die Zahl auf `start_kais` zurückgesetzt, wird die gespeicherte Abweichung gelöscht. Steigt die Zahl, weist das System sofort nach Regel 4 zu. Sinkt sie unter `belegt`, bleiben die Schiffe am Kai bis zum Ende ihrer Liegezeit; neue Zuweisungen gibt es erst bei `belegt < kais`. Zurücksetzen und Senken erreicht seit `kein_rueckbau` nur noch ein Test; im Spiel steigt die Zahl nur.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8)
**ADR Decision Summary**: Die Wirkung läuft in Phase 255 im Kommando des besitzenden Systems; die Teilwirkung wiederholt die vollständige Prüfung.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Wirkung wiederholt die Prüfung aus Story 011; Rückruf `kai_zugewiesen` im selben Schritt
- Forbidden: Rückbau im Spielbetrieb (nur Test über die Teilwirkung)
- Guardrail: Abweichung gleich `start_kais` wird nie gespeichert

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-9 (Teil 2)** GIVEN `E0`, WHEN `kais_setzen(3, 2)`, dann `kais_setzen(3, 1)` angenommen sind (nur im Test), THEN ist der Schlüssel `engpass` bitgleich mit dem neuen Zustand.
- [x] **AC-14** GIVEN Hafen 2 mit 1 Kai, S1 am Kai, S2, S3, S4 wartend, WHEN `kais_setzen(2, 3)` in T angenommen ist, THEN kommen in T `kai_zugewiesen(S2)` und `kai_zugewiesen(S3)`, S4 wartet. GIVEN 2 Kais belegt und S3 wartend, WHEN `kais_setzen(2, 1)` angenommen ist (nur im Test), THEN bleibt `belegt` 2; erst das zweite `kai_freigeben` weist S3 zu.
- [x] GIVEN `kais_setzen` mit gleicher Zahl wie die Abweichung, WHEN es wirkt, THEN weist die Wiederholung der Prüfung es als `kais_unveraendert` ab, und der Zustand bleibt.

---

## Implementation Notes

- Nach dem Setzen der Zahl ruft die Wirkung dieselbe Zuweisungsschleife wie `kai_freigeben` (Story 009); kein zweiter Pfad.
- `stau_seit` läuft bei Senkung unter `belegt` weiter; der Engpass ist dann selbst verursacht und wird trotzdem gemeldet.

---

## Out of Scope

- Story 011: Prüfung
- Story 023: Zuweisung beim Laden

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kais_setzen_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kais_setzen_wirkung_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-011-kais-setzen-pruefkette.md`
- Unlocks: `production/epics/engpass/story-023-zuweisung-bei-gestiegenem-start-kais.md`, `production/epics/engpass/story-034-integration-fork.md`

---

## Completion Notes

**Completed**: 2026-12-14 (Sprint 18, S18-10)

- `Engpass.kais_setzen(besitzer, hafen, zahl)` in `src/systeme/engpass/engpass.gd`; `Aufrufe.kais_setzen` ruft es. Ablauf: `kais_setzen_pruefen` wiederholen, Zahl setzen (gleich `start_kais` -> `KEINE`), `zuweisen` (dieselbe Schleife wie `kai_freigeben`), `eintrag_bereinigen`.
- AC-9 Teil 2: `test_ac9_zurueck_auf_start_kais_ist_bitgleich_neuer_zustand`. AC-14: `test_ac14_erhoehen_weist_sofort_zu`, `test_ac14_senken_unter_belegt_haelt_zuweisung_bis_zweite_freigabe`. AC-3: `test_gleiche_zahl_wie_abweichung_wird_abgewiesen_zustand_bleibt`.
- Eigene Entscheidung: Fällt die wiederholte Prüfung durch, ändert sich nichts und E steigt (`FEHLER_KAIS_SETZEN_ABGELEHNT`, `engpass_kais_setzen_abgelehnt`); der Aufrufer (`kai_kaufen`) soll vorher prüfen. Das GDD nennt dafür keine Fehlerart.
- Suite: `tests/unit/engpass` und `tests/unit/schiffe` grün (246 Tests). Gesamtsuite Exit 105 durch fremde Datei `tests/unit/host/host_speicher_sonde_test.gd` (Typ `SpeicherSonde` fehlt, Lane H).
