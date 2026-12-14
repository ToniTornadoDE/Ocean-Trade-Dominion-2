# Story 008: `kai_anfragen`

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 2 und 3; AC-10)
**Requirement**: `TR-engpass-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kai_anfragen(schiff, hafen)` ist der synchrone Aufruf von Schiffe und Reisen bei der Ankunft. Ist `belegt < kais`, steigt `belegt` um 1 und die Antwort ist `am_kai`. Sonst kommt das Schiff mit `anfrage_t` gleich jetzt in die Warteschlange, die Antwort ist `warten`, und war die Warteschlange leer, gilt `stau_seit` gleich jetzt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix Schiffe → Engpass)
**ADR Decision Summary**: Fachsysteme rufen sich direkt und synchron nur in den Richtungen der Matrix auf; Fehlaufrufe lassen den Zustand und melden über `Kern.fehler_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Besitzer des Schiffs aus seiner `quelle`; ein Schiff belegt nur Kais seines Besitzers
- Forbidden: Signale, `call_deferred`, Autoloads; Zeit aus `OS` oder `Time`
- Guardrail: Antwort im selben Schritt, keine geplanten Ereignisse

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-10** GIVEN Hafen 2 mit 1 Kai, WHEN `kai_anfragen` in T für S1, in T + 10 für S2 und in T + 20 für F1 kommt, THEN lauten die Antworten `am_kai`, `warten`, `am_kai`; Besitzer 1 hat `belegt` 1, Warteschlange nur S2 mit `anfrage_t` T + 10, `stau_seit` T + 10.
- [x] GIVEN S2 wartet schon seit T + 10, WHEN S3 in T + 30 `warten` bekommt, THEN bleibt `stau_seit` T + 10.
- [x] GIVEN Besitzer 2 mit vollem Kai an Hafen 5, WHEN ein Schiff von Besitzer 1 anfragt, THEN steht es nie in der Warteschlange von Besitzer 2.

---

## Implementation Notes

- Der Aufruf liest die Zeit aus dem Kern (Laufzeit des Verlaufs), nie aus einer Systemuhr.
- Fehlaufrufe (Schiff schon am Kai oder in der Warteschlange) behandelt Story 010.

---

## Out of Scope

- Story 009: `kai_freigeben` und Zuweisung
- Story 010: `kai_verlassen` und Fehlaufrufe

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kai_anfragen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kai_anfragen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_kai_anfragen_test.gd`, 4 Tests, grün (erst rot, dann Code)

---

## Dependencies

- Depends on: `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`
- Unlocks: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-010-kai-verlassen-und-fehlaufrufe.md`

---

## Completion Notes

**Completed**: 2026-12-14 (Bahn E, Sprint 17)
**Criteria**: 3/3 belegt.
- AC-10: `test_ac10_am_kai_warten_am_kai`
- `stau_seit` bleibt: `test_stau_seit_bleibt_beim_ersten_wartenden`
- Fremde Schiffe nie in fremder Warteschlange: `test_fremdes_schiff_nie_in_fremder_warteschlange`
- Zusätzlich: `test_zeit_aus_lesesichten`, `test_ungueltiger_aufruf_aendert_nichts`

**Dateien**: `src/systeme/engpass/engpass.gd` (`kai_anfragen`, `lesesichten_setzen`, Hooks `startzustand_anlegen` und `nach_laden_ableiten`, Rumpf der API ruft durch), `tests/unit/engpass/engpass_kai_anfragen_test.gd`.

**Eigene Entscheidungen**:
- Laufzeit aus `LesesichtRegister.laufzeit_s()` wie in Fracht; Engpass merkt das Register in den Hooks `startzustand_anlegen` und `nach_laden_ableiten`. Ohne Register gilt 0. Eine Fork-Kopie ist unverdrahtet (wie Fracht), der Kern verdrahtet sie.
- Besitzer aus `Kennungen.besitzer_von(schiff)`; `schiff` und `quelle` der Anfrage sind dieselbe Zahl.
- Ungültige `quelle` oder Hafen ohne Kais: Zustand unverändert, Antwort `WARTEN`, keine Fehlermeldung. Die Fehlaufrufe (auch Schiff schon am Kai oder in der Warteschlange) gehören Story 010.
- Die Warteschlange wird in Einreihfolge angehängt; die Ordnung nach `quelle` stellt das Schreiben des Abschnitts her (Story 006).

**Abweichungen**: keine.
