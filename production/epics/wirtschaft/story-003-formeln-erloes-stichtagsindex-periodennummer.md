# Story 003: Formeln Erlös je TEU, nächster Stichtag und Periodennummer

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas: Erlös, Nächster Stichtag, Periodennummer; AC-1 bis AC-3)
**Requirement**: `TR-wirtschaft-005`, `TR-wirtschaft-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut drei reine Formeln: `erloes_je_teu(herkunft, ziel)` und `erloes`, den Index und die Sekunde des nächsten Stichtags und die Periodennummer. `erloes_je_teu` ist die Funktion, die Engpass und Prognose später synchron lesen; sie ändert nie Zustand und nie den Fehlerzähler. `ab_div` ist in Wirtschaft nur an zwei Stellen erlaubt: im Stichtagsindex und in der Periodennummer.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 reine Funktionen, §8 Fachaufrufe); ADR-0001: Simulationskern (Festkomma, `rund_div`, `ab_div`)
**ADR Decision Summary**: Berechnete Größen ohne Zustand sind reine Funktionen ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler. Alle Rechnung ist ganzzahlig; Divisionen laufen über `rund_div`, `ab_div` nur an den in den Formulas genannten Stellen.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ganzzahldivision `/` auf `int` kürzt in GDScript, aber der Quelltext-Scan (Story 025) erlaubt `/` nur innerhalb von `rund_div` und `ab_div`.

**Control Manifest Rules (this layer)**:
- Required: Berechnete Größen ohne Zustand sind reine Funktionen ohne Wirkung auf E
- Forbidden: Fließkomma; `/` außerhalb von `rund_div` und `ab_div`
- Guardrail: `ab_div` hat in Wirtschaft genau zwei Aufrufstellen

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, AC-1 bis AC-3:*

- [x] **AC-1** GIVEN die Werte der Tabelle (Hamburg–Rotterdam 65 sm: 5 250 je TEU; 400 sm, 30 TEU: 22 000 und 660 000; 30 sm: 3 500; 1 000 sm: 52 000; Bereichsgrenze `erloes_grund` 0, `erloes_je_sm` 10^6, `menge` 10^4: 10^9 und 10^13; Herkunft 1 gleich Ziel 1 und Paar 1–99: je 2 000 und bei 10 TEU 20 000), WHEN `erloes_je_teu` und `erloes` rechnen, THEN gilt die Ergebnisspalte, und E bleibt gleich. Der reine Aufruf von `erloes_je_teu` erhöht E auch bei 1–1 und 1–99 nicht.
- [x] **AC-2** GIVEN t = 0, 21 599, 21 600, 64 799, 64 800, 86 399, `T_W` und 2^40, WHEN `naechster_stichtag` rechnet, THEN sind die Ergebnisse 21 600, 21 600, 64 800, 64 800, 108 000, 108 000, `T_W` + 21 600 und 1 099 511 647 200. Das Ergebnis ist stets größer als t und höchstens t + 43 200, und modulo 86 400 liegt es bei 21 600 oder 64 800. Bei t = 0 liefert `ab_div` die 21 600; ein `rund_div` lieferte 64 800.
- [x] **AC-3** GIVEN t_stichtag = 21 600, 64 800, 108 000, `T_W` + 21 600, `T_W` + 64 800, `T_W` + 108 000, `T_W` + 626 400 und 1 099 511 647 200, WHEN `periode_nr` rechnet, THEN sind die Ergebnisse 1, 2, 3, 41 531, 41 532, 41 533, 41 545 und 25 451 659. Bei 21 600 liefert `ab_div` die 1; ein `rund_div` lieferte 2.

---

## Implementation Notes

*Aus den Formulas der GDD und ADR-0005 §3:*

- Klasse `WirtschaftFormeln` in `src/systeme/wirtschaft/wirtschaft_formeln.gd` mit reinen statischen Funktionen: `erloes_je_teu(grund, je_sm, distanz)`, `erloes(menge, je_teu)`, `naechster_stichtag(t)`, `periode_nr(t_stichtag)`.
- Die Distanz liefert die Weltdaten-API; fehlt das Paar oder ist Herkunft gleich Ziel, gilt `distanz` 0 und nur der Grundanteil. Die Weltdaten-API wird als Double eingesetzt (Fixture `W1`: 1–2 ergibt 7 000, 1–3 ergibt 17 000, 2–3 ergibt 12 000, Story 007).
- Der Fehlerzähler für fehlende Paare steigt nur im Buchungspfad von `fracht_abgeliefert` (Story 009), nie hier.
- `T_W` = 1 794 096 000 liegt auf 00:00 Weltzeit (`T_W` mod 86 400 = 0, `ab_div(T_W, 43200)` = 41 530).
- Die Funktionen laufen in Formeln der Wirtschaft; sie ruft später Engpass über `WirtschaftApi` (Story 008).

---

## Out of Scope

- Story 004 und 005: Betriebskosten, Zinsen, Tilgung, Kreditrahmen
- Story 009: Buchung der Ablieferung und Fehlerzähler bei fehlendem Paar

---

## Files

- `src/systeme/wirtschaft/wirtschaft_formeln.gd`
- `tests/unit/wirtschaft/wirtschaft_formeln_erloes_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_formeln_erloes_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_formeln_erloes_test.gd` besteht (9 Tests)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-001-regeldaten-wirtschaft-pruefen.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md`
- Unlocks: `production/epics/wirtschaft/story-009-erloes-buchen.md`, `production/epics/wirtschaft/story-017-ereignis-stichtag.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: AC-1 bis AC-3 erfüllt. AC-1: `test_ac1_erloes_tabelle_ohne_fehler`, `test_ac1_gleicher_hafen_und_fehlendes_paar_nur_grundanteil`, `test_ac1_w1_paare_mit_wa0`. AC-2: `test_ac2_naechster_stichtag_tabelle`, `test_ac2_eigenschaften_...`, `test_ac2_t_null_ab_div_nicht_rund_div`. AC-3: `test_ac3_periode_nr_tabelle`, `test_ac3_bei_21600_ab_div_nicht_rund_div`.
**Entscheidungen**: `naechster_stichtag(t, fehler)` und `periode_nr(t_stichtag, fehler)` nehmen einen `Fehlerzaehler`, weil `Festkomma.ab_div` ihn verlangt; der Divisor ist konstant, der Zähler steigt nie. `erloes_je_teu(grund, je_sm, distanz)` und `erloes` sind ohne Fehlerzähler (rein). Die Distanz holt der Aufrufer aus den Weltdaten (im Test `WeltdatenW1`).
**Files**: `src/systeme/wirtschaft/wirtschaft_formeln.gd`, `tests/unit/wirtschaft/wirtschaft_formeln_erloes_test.gd`
**Suite**: `bash tools/ci/run-tests.sh` Exit 0, 1236 Tests, 0 Fehler.


Unabhängiger Review 2026-12-13: APPROVED. Wirkungslose E-Assertion im Test entfernt (die Signatur von erloes_je_teu hat keinen Fehlerzähler). story-done: COMPLETE.
