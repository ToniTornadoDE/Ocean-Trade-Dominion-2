# Story 004: Formel Betriebskosten der Periode

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas: Betriebskosten der Periode; Edge Cases „Daten und Zustand“; AC-4)
**Requirement**: `TR-wirtschaft-008`, `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut `betrieb_periode`: Schiffssekunden je Klasse aus Flotte, Periodenlänge und Kaufmarken, multipliziert mit `betriebskosten_tag`, einmal je Konto und Periode gerundet auf der Summe aller Klassen. Passen Flotte und Kaufmarken nicht zusammen, wird `sekunden_c` der Klasse 0, und der Fehlerzähler steigt um 1 über die Fehlersenke aus Story 002. Die Funktion bekommt die Flotte als Parameter; die Lesesicht von Schiffe liest erst Story 014.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Fachaufrufe, §9 Invarianten)
**ADR Decision Summary**: Kaufmarken sind je Konto und Klasse höchstens so viele wie Schiffe dieser Klasse; zur Laufzeit gilt unverändert die GDD-Regel: Passen Flotte und Kaufmarken nicht zusammen, wird `sekunden_c` der Klasse 0 und E steigt um 1.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Größtes Zwischenprodukt 4,3 · 10^16 liegt in 64 Bit; die Reihenfolge der Klassen darf das Ergebnis nicht ändern, weil nur einmal auf der Summe gerundet wird.

**Control Manifest Rules (this layer)**:
- Required: Rundung mit `rund_div` einmal je Konto und Periode
- Forbidden: Fließkomma
- Guardrail: Zähler E wird über die Fehlersenke gemeldet, nie über einen eigenen Zähler

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, AC-4:*

- [x] **AC-4 (Werte)** GIVEN die Werte der Tabelle, WHEN `betrieb_periode` rechnet, THEN gilt die Ergebnisspalte:

| Regeldaten | t_s–t_e | Flotte | Kaufmarken | betrieb_periode | E |
| ---- | ---- | ---- | ---- | ---- | ---- |
| WA0 | +21 600 bis +64 800 | 1 K | – | 400 000 | ±0 |
| WA0 | +21 600 bis +64 800 | 2 K | K bei t_s + 10 800 | 700 000 | ±0 |
| WA0 | +21 600 bis +64 800 | 1 H | – | 1 300 000 | ±0 |
| WA0 | +21 600 bis +64 800 | 2 K, 1 H | – | 2 100 000 | ±0 |
| WA0 | +0 bis +21 600 | 1 K | – | 200 000 | ±0 |
| WA0 | +30 000 bis +64 800 | 1 K | – | 322 222 | ±0 |
| WA0 | +21 600 bis +21 601 | 1 K | – | 9 | ±0 |
| WA-R | +21 600 bis +21 601 | 1 K, 1 H | – | 1 | ±0 |

- [x] **AC-4 (Reihenfolge)** GIVEN dieselben Fälle, WHEN die Reihenfolge der Klassen vertauscht wird, THEN bleibt jedes Ergebnis gleich. Im Fall WA-R ergibt die Rundung auf der Summe 1; je Klasse gerundet ergäbe sie 2.
- [x] **AC-4 (Abweichung)** GIVEN WA0, Periode +21 600 bis +64 800, 1 K und 1 H mit zwei K-Kaufmarken bei t_s + 30 000, WHEN gerechnet wird, THEN ist `betrieb_periode` 1 300 000 (K gilt 0, H zählt weiter), und die Senke zählt 1 Fehler. GIVEN 0 K und eine K-Kaufmarke bei t_s, WHEN gerechnet wird, THEN ist das Ergebnis 0, und die Senke zählt 1 Fehler.

---

## Implementation Notes

- Formel aus den Formulas: `dauer = t_e − t_s`; `sekunden_c = max(0, n_c · dauer − Σ (t_m − t_s))`; `betrieb_periode = rund_div(Σ_c sekunden_c · betriebskosten_tag_c, 86400)`.
- Schiffe des Startzustands haben keine Kaufmarke und zählen ab `t_s` der ersten Periode.
- Die angezeigten aufgelaufenen Betriebskosten nutzen dieselbe Funktion mit `t_e` = jetzt (Story 024).
- Nicht zusammen passen Flotte und Kaufmarken, wenn es mehr Kaufmarken der Klasse als `n_c` gibt oder `sekunden_c` rechnerisch negativ wäre; der zweite Fall steht in der Edge-Case-Liste („rechnerisch negative Sekunden“).
- Datei: Methode in `wirtschaft_formeln.gd` aus Story 003; `betriebskosten_tag` kommt aus der Weltdaten-API (Double in Tests).

---

## Out of Scope

- Story 014: Lesesicht von Schiffe lesen und die Kosten am Stichtag buchen
- Story 024: Anzeige der aufgelaufenen Betriebskosten

---

## Files

- `src/systeme/wirtschaft/wirtschaft_formeln.gd` (Methode `betrieb_periode`)
- `tests/unit/wirtschaft/wirtschaft_formel_betrieb_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_formel_betrieb_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-002-saettigende-geldrechnung.md`, `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`
- Unlocks: `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`

---

## Completion Notes

**Completed**: 2026-12-13 | Suite: 1371 Tests, Exit 0

- `WirtschaftFormeln.betrieb_periode(flotte, kaufmarken, t_s, t_e, betriebskosten_tag, senke)`; Flotte und Kosten als `Dictionary[StringName, int]`, Marken als `Array[Kaufmarke]`.
- Fehler je betroffener Klasse einmal über `FehlerPort.melden` (Art `betrieb_marken`); `rund_div` einmal auf der Summe, Zähler über `senke.zaehler()`. Summe über `GeldRechnung.geld_addieren`.
- Entscheidung: Eine Marke einer Klasse ohne Schiff gilt als Unstimmigkeit (Fall 0 K, 1 Marke). Marken mit `t_m < t_s` werden wörtlich nach Formel verrechnet (nicht geprüft).
- Test: `tests/unit/wirtschaft/wirtschaft_formel_betrieb_test.gd`.

**Review 2026-12-13 (unabhängig)**: APPROVED WITH SUGGESTIONS, story-done COMPLETE. Alle ACs durch Tests belegt. Behoben: Kopfkommentar in `wirtschaft_formeln.gd` umgebrochen. Advisory: Klassen-Schlüssel der Kaufmarken (`&"1"`, aus `kauf_buchen`) passt nicht zu den Flotten-Schlüsseln (`&"K"`); Abgleich ist Vorbedingung von Story 014/027 (siehe wirtschaft/010). Marken mit `t_m < t_s` verlängern die Sekunden ohne Meldung (Marken werden je Periode geleert; kein Test).
