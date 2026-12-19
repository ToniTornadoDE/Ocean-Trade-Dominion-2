# Story 009: Lauf-Rechner reihum über die Messpunkte

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 6; States and Transitions „Lauf“; Messkonvention der Formel `erl`/`be`; AC-15, AC-19)
**Requirement**: `TR-prognose-003`, `TR-prognose-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Forks rechnen reihum Messpunkt für Messpunkt (3 600 / 14 400 / 43 200 / 86 400 / 172 800 s): Kein Fork erreicht Messpunkt j + 1, solange ein anderer j nicht erreicht hat. An jedem Messpunkt misst der Rechner nach allen Ereignissen der Messsekunde und hält `delta`, `erl(Basis)` und `stufe_idx` je Kandidat fest. Der Lauf geht von Rechnet nach Reift am ersten Messpunkt und nach Fertig am Horizont.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§1 Rechner, §2 Lauf-Rechner)
**ADR Decision Summary**: Ein Lauf-Rechner rechnet die n + 1 Forks reihum Messpunkt für Messpunkt, damit alle Kandidaten gleichzeitig die nächste Stufe erreichen. Rechner enden an Ereignisrändern und überschreiten das Budget höchstens um `c_max_us`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeit in Tests nur aus Scheibenzählungen (`scheiben_bis(m)`), nie Wanduhr (ADR-0008).

**Control Manifest Rules (Feature)**:
- Required: Prognose-Lauf mit n + 1 Forks, reihum Messpunkt für Messpunkt. Rechner enden an Ereignisrändern und überschreiten das übergebene Budget höchstens um `c_max_us`.
- Guardrail: Prognose-Lauf 3,2 s (Spike) bzw. 15,5 s (Platzhalter), wartet auf Messung A.

---

## Acceptance Criteria

- [ ] **AC-1 Reihum (GDD AC-19).** Bei 4 Forks mit verschiedener Rechenlast hat nach jeder Scheibe kein Fork Messpunkt j + 1 erreicht, solange ein anderer Fork Messpunkt j noch nicht erreicht hat. Alle Forks enden bei `horizont_s` = 172 800.
- [ ] **AC-2 Messkonvention (GDD AC-15).** Fällt ein Stichtag genau in die Sekunde start_s + 3 600, ist er an Messpunkt 1 h bereits eingerechnet; die Messung liest erst nach allen Ereignissen dieser Sekunde.
- [ ] **AC-3 Zustände.** Der Lauf steht nach dem Anlegen der Forks auf Rechnet, am ersten Messpunkt auf Reift (erste Stufe sichtbar, `erstanzeige()` des Rechners wahr) und nach dem letzten Messpunkt auf Fertig. Je Messpunkt hält er `delta`, `erl(Basis)` und `stufe_idx` je Kandidat fest; die Lesesicht aus Story 006 zeigt sie.
- [ ] **AC-4 Lesesicht über das Register (aus Story 006).** Die Prognose liefert `PrognoseLesesicht.aus_lauf(...)` bzw. `leer(...)` über das LesesichtRegister des Verlaufs (Hook `lesesicht(register)`), mit gesetztem Zustand und gesetzter Anforderungsnummer; Test über `LesesichtRegisterLesend`.

---

## Implementation Notes

- Der Kern bietet `KernFork.bis(zielzeit_s)`; die Zielzeit-Barriere ist der nächste Messpunkt.
- Der `RechenPlaner` hat heute einen einzigen Prognose-Platz mit `hat_arbeit`, `rechnen`, `erstanzeige` und `verwerfen`, nicht die Schnittstelle `schritt`, `fertig`, `klasse` aus dem Manifest. Diese Story baut den Lauf-Rechner gegen die vorhandene Schnittstelle; die Abweichung im Abschluss vermerken, nicht umentscheiden.
- Messwerte mit ausdrücklich übergebener Sekunde lesen; hier über den `WA-Double` (Story 004).

---

## Out of Scope

- Story 012: Verteilung des Budgets zwischen Abschlüssen, Lauf und Kontrollverläufen
- Story 018: ungültige Messpunkte (`wert_gueltig`)

---

## Files

- `src/systeme/prognose/prognose_lauf.gd`
- `src/systeme/prognose/prognose_rechner.gd` (neu)
- `tests/unit/prognose/prognose_lauf_reihum_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_lauf_reihum_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-004-formeln-erl-be-delta-basis.md`, `production/epics/prognose/story-006-lohnt-ab-und-lesesicht.md`, `production/epics/prognose/story-008-forks-anlegen.md`
- Unlocks: `production/epics/prognose/story-010-wartet-und-rueckfall.md`, `production/epics/prognose/story-012-budget-im-planer.md`, `production/epics/prognose/story-020-messwert-im-echten-fork.md`
