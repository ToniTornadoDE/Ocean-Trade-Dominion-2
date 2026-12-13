# Story 002: Formeln Schwere, Kai-Last und kurze Liegezeit

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Formulas `schwere_pm`, `kurz_teu`, `kai_last_pm und kais_noetig`; AC-2, AC-4, AC-8)
**Requirement**: `TR-engpass-005`, `TR-engpass-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die reinen Ganzzahl-Formeln des Systems als statische Funktionen ohne Zustand: `schwere_pm`, `kai_last_pm`, `kais_noetig` und `liegezeit_kurz_s`. Alle Divisionen nutzen `rund_div`; einzige Ausnahme ist `kais_noetig` mit `ab_div`. Die Formeln lesen keinen Zustand und ändern keinen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Constraints: Ganzzahl-Pflicht)
**ADR Decision Summary**: Alle Rechnung der Simulation ist ganzzahlig, Divisionen laufen über die Festkomma-Funktionen des Kerns; kein Fließkomma.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen; GDScript-Ganzzahlen sind 64 Bit, kein Überlauf bei `2^33 · 1000`.

**Control Manifest Rules (this layer)**:
- Required: `rund_div` für alle Divisionen; Ausnahme `ab_div` nur in `kais_noetig`
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen
- Guardrail: Jede öffentliche Methode hat einen Doc-Kommentar; keine Methode über 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-2** GIVEN die Tabelle der GDD (`jetzt − stau_seit`, Warteschlange, w), WHEN `schwere_pm` rechnet, THEN gilt die Ergebnisspalte, darunter 21599 s mit 0 (unter Schwelle), 21654 und 21653 s mit 1003 und 1002, w 602 mit 1003, w 599 mit 0 und 2^33 s mit 397682157.
- [x] **AC-4 (Teil Rechnung)** GIVEN `kurz_teu` 60, WHEN `liegezeit_kurz_s` für (geloescht, geladen) rechnet, THEN ergibt (300, 300) 3360, (120, 120) 2280, (100, 40) 2040, (0, 0) 1200.
- [x] **AC-8** GIVEN die Tabelle der GDD (`anlaeufe_tag`, `halt_s`, `kais`), WHEN `kai_last_pm` und `kais_noetig` rechnen, THEN gilt die Ergebnisspalte, darunter 1667, 833, 556, 417 für 48 und 3000 mit 1 bis 4 Kais, 313 für 312,5 und `kais_noetig` 1 bei genau 86400 s; der Zustand bleibt unverändert.

---

## Implementation Notes

*Aus den Formulas der GDD und ADR-0001:*

- `schwere_kai = rund_div((jetzt − stau_seit) · 1000, stau_dauer_s)` nur bei Kai-Grund (Warteschlange nicht leer und `jetzt − stau_seit ≥ stau_dauer_s`), sonst 0. `schwere_umstieg = rund_div(wartend_b · 1000, umstieg_grenze_teu)` nur bei `wartend_b ≥ umstieg_grenze_teu`. `schwere_pm = max(beide)`.
- `kai_last_pm = rund_div(anlaeufe_tag · halt_s · 1000, 86400 · kais)`; `kais_noetig = ab_div(anlaeufe_tag · halt_s + 86400 − 1, 86400)`. `anlaeufe_tag` kommt als Parameter (die Summe über Linien bildet Story 019).
- `liegezeit_kurz_s = grund_s + je_teu_s · (geloescht_teu + min(geladen_teu, kurz_teu))`.
- `rund_div` und `ab_div` kommen aus dem Festkomma-Modul des Kerns (`production/epics/simulationskern/story-002-festkomma-arithmetik.md`).
- Regeldaten kommen als Parameter aus `EngpassRegeldaten` (Story 001), nie als Literale.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 019: Aufbau von `anlaeufe_tag` und `halt_s` aus dem Liniennetz
- Story 021: Ordnung der Engpassliste nach Schwere
- Story 018: `wert_ersatz`

---

## Files

- `src/systeme/engpass/engpass_formeln.gd`
- `tests/unit/engpass/engpass_formeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_formeln_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_formeln_test.gd` besteht (Suite 679 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/engpass/story-001-regeldaten-pruefen.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md`
- Unlocks: `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`

---

## Completion Notes

**Completed**: 2026-12-13 | **Tests**: 5 neue, Suite 679/679 grün (`bash tools/ci/run-tests.sh`, Exit 0)

- AC-2: `test_ac2_schwere_tabelle`, `test_ac2_leere_warteschlange_ohne_kai_grund`. AC-4 (Rechnung): `test_ac4_liegezeit_kurz`. AC-8: `test_ac8_kai_last_pm`, `test_ac8_kais_noetig` (Formeln sind rein, kein Zustand).
- Entscheidung (überholt durch Review): `Festkomma` hatte kein `ab_div`; `EngpassFormeln` hielt eine private `_ab_div`.
- Signaturen: `schwere_pm(stau_alter_s, warteschlange_nicht_leer, wartend_b, regeldaten, fehler)`, `kai_last_pm(anlaeufe_tag, halt_s, kais, fehler)`, `kais_noetig(anlaeufe_tag, halt_s, fehler)`, `liegezeit_kurz_s(geloescht_teu, geladen_teu, grund_s, je_teu_s, regeldaten)`.
- Review (Selbstprüfung der Kernpunkte): statisch typisiert, Doc-Kommentare, keine Methode über 40 Zeilen, kein Fließkomma, keine Literale für Regeldaten. Keine Befunde.

**Review 2026-12-13 (unabhängig, lead-programmer)**: CHANGES REQUIRED, behoben. Befund 1: Die Story verlangt `ab_div` aus dem Festkomma-Modul; das GDD und TR-fracht-004/TR-engpass-005 nennen `ab_div` als gemeinsame Funktion mehrerer Systeme (Schiffe `e_schiff_max`, Fracht, Engpass), eine private Kopie je System widerspricht dem. Behoben: `Festkomma.ab_div(a, d, fehler)` in `src/kern/festkomma.gd` (Abrunden zur kleineren Ganzzahl, Division durch 0 ergibt 0 und zählt), Tests in `tests/unit/simulationskern/simulationskern_festkomma_ab_div_test.gd`; `kais_noetig` nutzt es und nimmt dafür den `fehler`-Parameter, `_ab_div` entfernt. Befund 2: AC-8 „`kais_noetig` 1 bei genau 86400 s“ war nicht getestet; ergänzt (24 x 3600 ergibt 1, 24 x 3601 ergibt 2). Suite 726/726, Exit 0.
