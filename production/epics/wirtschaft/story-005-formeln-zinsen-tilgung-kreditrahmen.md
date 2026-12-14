# Story 005: Formeln Zinsen, Tilgung und Kreditrahmen

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas: Zinsen, Tilgung, Kreditrahmen; AC-5 bis AC-7)
**Requirement**: `TR-wirtschaft-002`, `TR-wirtschaft-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut drei reine Formeln: `zinsen` mit Zinsbasis aus Schuld und Dispo und dem Deckel auf den Periodenerlösen, `tilgung` als Anteil des positiven Saldos, begrenzt durch Schuld und Kasse, und `kreditrahmen` als Anteil des Flottenwerts. Alle Divisionen laufen über `rund_div`.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Festkomma, `rund_div`); ADR-0005: Fachsystem-Modulvertrag (§3 reine Funktionen)
**ADR Decision Summary**: Alle Rechnung ist ganzzahlig und bitgleich; Divisionen laufen über `rund_div`, es gibt kein Fließkomma.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Größtes Produkt 4 · 10^18 (Zinsen) und 10^18 (Tilgung) liegt knapp unter 2^63; die Regeldaten-Prüfung aus Story 001 garantiert das.

**Control Manifest Rules (this layer)**:
- Required: Berechnete Größen ohne Zustand sind reine Funktionen
- Forbidden: Fließkomma; `/` außerhalb von `rund_div` und `ab_div`
- Guardrail: Randwerte der Rundung (0,5 rundet auf) haben je einen Test

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, AC-5 bis AC-7:*

- [x] **AC-5** GIVEN (schuld, kasse_nach_saldo, erloese_periode): (3 600 000, 5 000 000, 1 166 000), (3 600 000, 5 000 000, 100 000), (3 600 000, −1 000 000, 0), (0, −400 000, 1 000 000), (0, 400 000, 1 000 000), (50, 0, 10^6), (49, 0, 10^6), (10^6, 0, 3), (10^6, 0, 4), WHEN `zinsen` rechnet, THEN sind die Ergebnisse 36 000, 15 000 (Deckel greift), 0 (Leerlauf zinsfrei), 4 000 (nur der Dispo trägt), 0 (positive Kasse zählt nicht), 1, 0, 0 und 1.
- [x] **AC-6** GIVEN (saldo, schuld, kasse_nach_zinsen): (766 000, 3 600 000, 5 000 000), (766 000, 100 000, 5 000 000), (766 000, 3 600 000, 50 000), (0, 3 600 000, 5 000 000), (−400 000, 3 600 000, 5 000 000), (766 000, 0, 5 000 000), (766 000, 3 600 000, 0), (766 000, 3 600 000, −1), (1, 3 600 000, 5 000 000), (2, 3 600 000, 5 000 000), (5, 3 600 000, 5 000 000), WHEN `tilgung` rechnet, THEN sind die Ergebnisse 229 800, 100 000, 50 000, 0, 0, 0, 0, 0, 0, 1 und 2. Danach gilt jeweils `kasse` ≥ 0 und `schuld` ≥ 0.
- [x] **AC-7** GIVEN die Flotte 1 K, 2 K, 2 K und 1 H, keine und ein Schiff mit `kaufpreis` 3 bei `rahmen_pm` 500, WHEN `kreditrahmen` rechnet, THEN sind `flottenwert` und `kreditrahmen` 7 200 000 und 3 600 000, 14 400 000 und 7 200 000, 38 400 000 und 19 200 000, 0 und 0, 3 und 2 (1,5 rundet auf).

---

## Implementation Notes

- Formeln: `zinsbasis = schuld + max(0, −kasse_nach_saldo)`; `zinsen = min(rund_div(zinsbasis · zins_bp, 10000), rund_div(erloese_periode · zinsdeckel_pm, 1000))`; `tilgung = 0` bei `saldo` ≤ 0, `schuld` = 0 oder `kasse_nach_zinsen` ≤ 0, sonst `min(rund_div(saldo · tilgung_pm, 1000), schuld, kasse_nach_zinsen)`; `kreditrahmen = rund_div(flottenwert · rahmen_pm, 1000)`.
- Die Funktionen liegen in `wirtschaft_formeln.gd` (Story 003); die Werte `zins_bp`, `zinsdeckel_pm`, `tilgung_pm`, `rahmen_pm` stammen aus `WirtschaftRegeldaten` (Story 001), `kaufpreis` aus der Weltdaten-API (Double).
- Tabellenwerte der AC-5 und AC-6 stehen als Konstanten im Test, nicht inline verteilt.

---

## Out of Scope

- Story 014: Zinsen und Tilgung am Konto anwenden
- Story 011: Nutzung des Kreditrahmens in `kredit_aufnehmen`

---

## Files

- `src/systeme/wirtschaft/wirtschaft_formeln.gd`
- `tests/unit/wirtschaft/wirtschaft_formeln_kredit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_formeln_kredit_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_formeln_kredit_test.gd` besteht (Suite 1479 Fälle, Exit 0)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-001-regeldaten-wirtschaft-pruefen.md`, `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`
- Unlocks: `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`

---

## Completion Notes

**Completed**: 2026-12-14 · Dateien wie unter Files; Test-Datei ist neu.

- API: `zinsen(schuld, kasse_nach_saldo, erloese_periode, zins_bp, zinsdeckel_pm, fehler)`, `tilgung(saldo, schuld, kasse_nach_zinsen, tilgung_pm, fehler)`, `flottenwert(flotte, kaufpreis, senke)`, `kreditrahmen(flottenwert, rahmen_pm, fehler)`. Alle Divisionen über `Festkomma.rund_div`.
- AC-5, AC-6, AC-7: je eine Tabellen-Testfunktion (Tabellen als Konstanten); AC-5 zusätzlich Grenzfall mit den Höchstwerten der Regeldaten ohne Überlauf.
- Entscheidung: `flottenwert` nimmt zwei Wörterbücher (Klasse -> Anzahl, Klasse -> Kaufpreis) wie `betrieb_periode`; Summe über `GeldRechnung.geld_addieren` (sättigt, meldet an `FehlerPort`). Klasse ohne Preis zählt 0.
- Rahmen-Verhältnis `schuld + betrag <= kreditrahmen` bleibt Story 011.

## Review 2026-12-14 (lead-programmer, unabhängig)
Code-Review: APPROVED WITH SUGGESTIONS. Die AC-Kästchen standen trotz Complete auf `[ ]` und sind nachgetragen; die Tabellen von AC-5 bis AC-7 stimmen mit den Testkonstanten überein.
Advisory: `zinsen` prüft `erloese_periode` und die Parameter nicht auf negative Werte (ein negativer Erlös ergäbe negative Zinsen); der Aufrufer (Story 014) muss `erloese_periode >= 0` sichern. `zinsen`/`kreditrahmen` melden Überlauf nur über die Regeldaten-Prüfung (Story 001).
