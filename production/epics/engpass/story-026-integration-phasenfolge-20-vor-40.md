# Story 026: Integration: Wartende gehen vor neu Ankommenden (Phase 20 vor 40)

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 4 Schlusssatz; Edge Case „leere Warteschlange und Ankunft in derselben Sekunde“; AC-12)
**Requirement**: `TR-engpass-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Weil `liegezeit_ende` in Phase 20 und `ankunft` in Phase 40 laufen, gehen Wartende in derselben Sekunde vor neu Ankommenden an den Kai, auch wenn die Einfügefolge der Ereignisse umgekehrt ist. Der Test läuft mit dem echten Schiffe und Reisen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8)
**ADR Decision Summary**: Phasen stehen in der Regeldatei der Ereignisarten; Phase 20 `liegezeit_ende`, Phase 40 `ankunft`; Kommandos laufen in Phase 255.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Ereignisarten nur mit Namen; Phase aus den Regeldaten
- Forbidden: Phasen oder IDs im Code
- Guardrail: Ergebnis hängt nicht von der Einfügefolge ab

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-12** GIVEN Hafen 2 mit 1 Kai, A am Kai mit `liegezeit_ende` t, W1 wartend seit t − 100, C mit `ankunft` in t, eingefügt in der Folge C, A, WHEN t läuft, THEN kommt `kai_freigeben(A)` (Phase 20) vor `kai_anfragen(C)` (Phase 40), W1 ist am Kai, C wartet, `stau_seit` ist t, die Schwere 0.
- [x] **AC-12 (zusätzlich)** GIVEN zusätzlich W2 wartend seit t − 50, WHEN t läuft, THEN warten danach W2 und C, und `stau_seit` bleibt t − 100.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus engpass/024 AC 3) Das Aufrufprotokoll dieses Tests (ADR-0005 §8, zweiter Test) zeigt, dass Engpass nur die Aufrufpaare der Matrix nutzt: `SchiffeApi` und `WirtschaftApi` hinaus, `EngpassApi` herein, Liniennetz und Fracht nur über Lesesichten; jedes andere Paar lässt den Test scheitern.

---

## Implementation Notes

- Der Test baut `EG-Netz` mit echtem Schiffe und Reisen und dem Aufrufprotokoll. Bei leerer Warteschlange nach Phase 20 und Ankunft in Phase 40 gilt `stau_seit` ab dieser Sekunde neu (Edge Case).
- Ein Lauf mit umgekehrter Einfügefolge muss dasselbe Ergebnis liefern.

---

## Out of Scope

- Story 009: Zuweisungslogik
- Epic `schiffe`: Ereignisse `liegezeit_ende` und `ankunft`

---

## Files

- `tests/integration/engpass/engpass_phasenfolge_test.gd`
- `tests/support/engpass/engpass_schiffe_aufbau.gd` (gemeinsamer Aufbau und Aufrufhüllen, aus `engpass_kurz_laden_test.gd` gezogen)
- `tests/integration/engpass/engpass_kurz_laden_test.gd` (nutzt den Aufbau; weiterhin 5 Fälle, 0 Fehler)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_phasenfolge_test.gd` OR playtest doc

**Status**: [x] Created, 6 Fälle grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/schiffe/story-016-ankunft-und-kai-anfrage.md`, `production/epics/schiffe/story-017-kai-zugewiesen-loeschen-und-laden.md`, `production/epics/schiffe/story-019-liegezeit-ende-und-abfahrt-reservieren.md` (AC dort: `kai_freigeben` vor `kai_anfragen` in derselben Sekunde)
- Unlocks: `production/epics/engpass/story-030-integration-keine-verklemmung.md`

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-12, AC-12 zusätzlich, AC-B1); keine deferred
**Deviations**: None. Kein Fehler im Code gefunden.
**Test Evidence**: `tests/integration/engpass/engpass_phasenfolge_test.gd` (6 Fälle: AC-12 erster Teil und zusätzlich je in beiden Einfügefolgen, Edge Case leere Warteschlange, AC-B1). Gesamtsuite: 3012 Fälle, 0 Fehler, 0 Fehlschläge, Exit 0. Negativprobe: falsche Erwartung (`stau_seit` T−1, Aufrufreihenfolge umgekehrt) ließ den Test scheitern, danach entfernt.
**Reviewed by**: self, no independent review (Engine-Helfer von /code-review nicht gestartet; Testcode ohne src-Änderung)

## Calls beyond the design
- Die Ereignisse laufen durch die echte `EreignisWarteschlange` mit Phasen aus `assets/data/regeldaten/regeldaten.json`; der Kern ist nicht beteiligt (wie in den Schwesterstories) · kept 2026-12-15
- `t_abfahrt` von A wird im Test auf t gesetzt (statt über Liegezeit zu rechnen) · kept 2026-12-15
- AC-B1 prüft Paare über Hüllen um `EngpassApi`/`SchiffeApi` und ein Lesesicht-Spionregister; Matrix aus `ApiRegister.ist_erlaubt` · kept 2026-12-15
