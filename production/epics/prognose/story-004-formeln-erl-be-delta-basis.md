# Story 004: Formeln erl, be, delta und basis_m

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 5; Formeln `erl`/`be`, `delta`, `basis_m`; AC-13, AC-16, AC-17, AC-18; Doubles und Fixtures)
**Requirement**: `TR-prognose-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Formeln sind reine Ganzzahl-Funktionen über `wert_kumuliert` im Fork. Weil `wert_kumuliert` in der Wirtschaft-Lesesicht noch fehlt (Prognose OQ-7), rechnet diese Story nur gegen den `WA-Double`; den echten Leseweg baut Story 020. Die Story legt auch die gemeinsamen Fixtures `P0` und „zweites Schiff“ sowie den `WA-Double` unter `tests/fixtures/prognose/` an.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, Lesesicht Wirtschaft im Fork); ADR-0001: Simulationskern (Ganzzahl-Pflicht, `rund_div`)
**ADR Decision Summary**: Die Prognose liest im Fork die Wirtschaft-Lesesicht (`wert_kumuliert`); alle Rechnungen sind Ganzzahlen, Divisionen nutzen `rund_div`, das Vorzeichen wird außen gesetzt.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: int64; kein Fließkomma (Fließkomma-Scan aus ADR-0008 greift auf `src/systeme/prognose/`).

**Control Manifest Rules (Feature)**:
- Required: Messwerte mit ausdrücklich übergebener Sekunde lesen (ADR-0006 Implementation Guidelines).
- Forbidden: kein Fließkomma in Simulationsrechnungen (Global Rules).

---

## Acceptance Criteria

- [ ] **AC-1 erl und be (GDD AC-13).** Liefert der `WA-Double` für den Basis-Fork `wert_kumuliert` linear nach `PG-1` (2 332 000 Erlös und 800 000 Betrieb je Tag) und für start_s den Wert 0, gilt erl(Basis) = 97 167 / 388 667 / 1 166 000 / 2 332 000 / 4 664 000 und be(Basis) = 63 834 / 255 334 / 766 000 / 1 532 000 / 3 064 000 an 1 / 4 / 12 / 24 / 48 h.
- [ ] **AC-2 delta (GDD AC-16).** Für den Kandidaten „zweites Schiff“ (Mehr-Erlös 0 / 100 000 / 500 000 / 1 300 000 / 2 800 000, Mehr-Betrieb 33 333 / 133 333 / 400 000 / 800 000 / 1 600 000) gilt delta = −33 333 / −33 333 / +100 000 / +500 000 / +1 200 000.
- [ ] **AC-3 Klemme (GDD AC-17).** Liefert der `WA-Double` be(k) − be(Basis) = 9·10^15 + 1 und an einem zweiten Messpunkt −(9·10^15 + 1), ergibt delta +9·10^15 beziehungsweise −9·10^15 ohne Überlauf.
- [ ] **AC-4 basis_m (GDD AC-18).** Mit `bk_min` 800 000 gilt: m 3 600 mit erl 97 167 ergibt 97 167, m 3 600 mit erl 0 ergibt 33 333, m 172 800 mit erl 0 ergibt 1 600 000. Der Wert ist nie 0, auch mit `bk_min` 1.

---

## Implementation Notes

- `deckel` = 9·10^15 ist eine Konstante (unter 2^53), wie im Nachweis.
- `basis_m = max(min(erl, deckel), max(1, rund_div(m · bk_min, 86 400)))`; `bk_min` kommt aus den Weltdaten (kleinstes `betriebskosten_tag`).
- Die Formeln teilen sich mit dem Nachweis die Form von `basis` und `stufe`; doppelte Implementierung vermeiden, falls der Nachweis sie später braucht (gemeinsamer Ort im Modul).

---

## Out of Scope

- Story 020: `wert_kumuliert` aus der echten Wirtschaft-Lesesicht (GDD AC-14, AC-49)
- Story 009: Messung erst nach allen Ereignissen der Messsekunde (GDD AC-15)

---

## Files

- `src/systeme/prognose/formeln/messung.gd` (neu)
- `tests/fixtures/prognose/` (`P0`, „zweites Schiff“, `WA-Double`; neu)
- `tests/unit/prognose/prognose_formel_messung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_formel_messung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
