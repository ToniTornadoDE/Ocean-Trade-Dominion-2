# Story 023: Zuweisung beim Laden bei gestiegenem `start_kais`

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Edge Case „neue Regeldaten ändern `start_kais`“, Regel 4)
**Requirement**: `TR-engpass-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Steigt `start_kais` eines Hafens durch neue Regeldaten, weist Engpass beim Laden nach Regel 4 zu, damit kein Neuankömmling an Wartenden vorbeikommt: nach der Übernahme des Spielstands und dem Neubau des Fracht-Wegplans, vor der Invarianten-Prüfung und bevor die Journal-Einträge wirken (Schritt 9 der Ladefolge). Für jedes zugewiesene Schiff ruft das System im selben Schritt `kai_zugewiesen`. Diese Story baut die Zuweisung als Logik; das Einhängen in die Ladefolge ist Story 025. Zu den GDD-ACs gibt es dafür kein eigenes Kriterium; die ACs unten stammen aus dem Edge Case.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Schritt 9); ADR-0005 (§9)
**ADR Decision Summary**: Die Ladefolge ist fest; die Kai-Zuweisung bei gestiegenem `start_kais` kommt nach dem Fracht-Wegplan, weil ein Schiff am Kai über Fracht lädt, und vor der Invarianten-Prüfung.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Zuweisung Schiff für Schiff mit Rückruf; Ordnung nach Story 013 und 014; Einstieg über den Hook `nach_laden`
- Forbidden: Zuweisung in `nach_laden_ableiten` (dort nur Lesesichten früherer Systeme)
- Guardrail: keine Zuweisung, wenn die Zahl nicht steigt

---

## Acceptance Criteria

*Aus dem Edge Case der GDD (kein GDD-AC):*

- [x] GIVEN ein Zustand mit Wartenden an Hafen 2 und 1 Kai ohne Abweichung, WHEN `start_kais` von 1 auf 3 steigt und die Zuweisung nach dem Laden läuft, THEN erhalten die ersten Wartenden nach der Ordnung je ein `kai_zugewiesen` im selben Schritt, bis `belegt` 3 erreicht.
- [x] GIVEN eine gespeicherte Abweichung an (1, 2), WHEN `start_kais` an Hafen 2 steigt, THEN weist das System nicht zu, denn die Abweichung gilt.
- [x] GIVEN `start_kais`, das unter `belegt` sinkt, WHEN geladen wird, THEN bleiben die Schiffe am Kai, und neue Zuweisungen gibt es erst bei `belegt < kais`.

---

## Implementation Notes

- Einstieg ist der Hook `nach_laden(ladekontext)` der Basisklasse `Fachsystem` (ADR-0005 §2, Nachtrag 2026-12-12). Der Kern ruft ihn nur beim Laden, in Systemordnung nach allen `nach_laden_ableiten`, also nach dem Fracht-Wegplan und vor der Invarianten-Prüfung. Engpass überschreibt ihn und weist dort zu; `kai_zugewiesen` ruft es auf der in `apis_verdrahten` geholten `SchiffeApi`. Die frühere Annahme `nach_laden_zuweisen()` entfällt.
- Welche Häfen gestiegen sind, ergibt sich aus dem Vergleich von `start_kais` neu mit der Zahl der Kais, die der gespeicherte Zustand voraussetzt (`belegt` und Warteschlange); der Zustand speichert den alten `start_kais` nicht.

---

## Out of Scope

- Story 025: Reihenfolge in der Ladefolge und Journal
- Epic `weltdaten`: Regeldatenwechsel selbst

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_nach_laden_zuweisung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_nach_laden_zuweisung_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-012-kais-setzen-wirkung.md`, `production/epics/engpass/story-014-alterssicherung.md`
- Unlocks: `production/epics/engpass/story-025-integration-ladefolge-schritt-9.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-1 `test_ac1_gestiegener_start_kais_weist_erste_wartende_zu`, `test_ac1_leere_warteschlange_beendet_stau`; AC-2 `test_ac2_abweichung_gilt_keine_zuweisung`; AC-3 `test_ac3_sinkender_start_kais_laesst_schiffe_am_kai`; Leitplanke `test_unveraenderter_start_kais_weist_nicht_zu`, `test_nur_gestiegener_hafen_wird_bedient`)
**Deviations**: None
**Test Evidence**: `tests/unit/engpass/engpass_nach_laden_zuweisung_test.gd`
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt; kein Engine-Helfer gestartet)

## Calls beyond the design
- `Engpass.nach_laden` zieht Paare in Schlüsselordnung (Besitzer, Hafen) heran und ruft `eintrag_bereinigen` nach der Zuweisung; die Story nennt die Reihenfolge der Häfen nicht · kept 2026-12-14
- Erkennung der Steigerung: Paar mit Wartenden und `belegt` < `kais_von`; kein gespeicherter Altwert · kept 2026-12-14
