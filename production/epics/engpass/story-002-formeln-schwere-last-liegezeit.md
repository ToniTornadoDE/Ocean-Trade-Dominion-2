# Story 002: Formeln Schwere, Kai-Last und kurze Liegezeit

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-2** GIVEN die Tabelle der GDD (`jetzt − stau_seit`, Warteschlange, w), WHEN `schwere_pm` rechnet, THEN gilt die Ergebnisspalte, darunter 21599 s mit 0 (unter Schwelle), 21654 und 21653 s mit 1003 und 1002, w 602 mit 1003, w 599 mit 0 und 2^33 s mit 397682157.
- [ ] **AC-4 (Teil Rechnung)** GIVEN `kurz_teu` 60, WHEN `liegezeit_kurz_s` für (geloescht, geladen) rechnet, THEN ergibt (300, 300) 3360, (120, 120) 2280, (100, 40) 2040, (0, 0) 1200.
- [ ] **AC-8** GIVEN die Tabelle der GDD (`anlaeufe_tag`, `halt_s`, `kais`), WHEN `kai_last_pm` und `kais_noetig` rechnen, THEN gilt die Ergebnisspalte, darunter 1667, 833, 556, 417 für 48 und 3000 mit 1 bis 4 Kais, 313 für 312,5 und `kais_noetig` 1 bei genau 86400 s; der Zustand bleibt unverändert.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-001-regeldaten-pruefen.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md`
- Unlocks: `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`
