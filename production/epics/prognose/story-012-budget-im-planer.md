# Story 012: Budget und Rangfolge im Planer

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 11; Formel `lauf_rechenzeit`; AC-29, AC-46, AC-52); `design/gdd/simulationskern.md` (Regel 25, AC-52)
**Requirement**: `TR-prognose-007`, `TR-prognose-008` (Formelteil)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Prognose rechnet nur in Live im Budget, das der Kern ihr zuteilt. Die Rangfolge der Kern-GDD Regel 25 lautet je Durchlauf: Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Kodieren eines Platzes in Scheiben (behält seit spielstand/048 `kodier_anteil` zurück), Prognose, Kontrollverläufe. Innerhalb der Prognose rechnen zuerst die Abschlüsse (älteste Eingriffs-ID zuerst), dann der sichtbare Lauf. Bis zur Erstanzeige des sichtbaren Laufs bekommt die Prognose das ganze Restbudget, danach erhalten offene Kontrollaufträge mindestens `kontroll_anteil_min`; laufen nur Abschlüsse, gilt der Mindestanteil sofort.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§1); ADR-0001: Simulationskern (Entscheidung 3)
**ADR Decision Summary**: Alle Rechner teilen ein Scheibenbudget in fester Rangfolge; die Prognose rechnet Abschlüsse vor dem sichtbaren Lauf und teilt ab der Erstanzeige mit den Kontrollverläufen. Keine fest reservierten Budgets je Rechnerart.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Budget nur über `ScheibenPort.budget_us()`; in Tests Fake-Budget, keine Wanduhr.

**Control Manifest Rules (Feature)**:
- Required: Der Planer verteilt je Bild: Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Prognose (Abschlüsse ältester zuerst, dann sichtbarer Lauf, ab Erstanzeige mit `kontroll_anteil_min` geteilt), Kontrollverläufe. Rechner enden an Ereignisrändern und überschreiten das Budget höchstens um `c_max_us`.
- Forbidden: Keine getrennten, fest reservierten Budgets je Rechnerart (ADR-0006 Alternative 1).

---

## Acceptance Criteria

- [ ] **AC-1 Reihenfolge in der Prognose (GDD AC-29).** Teilt der `Kern-Double` eine Scheibe von 8 667 µs zu und laufen ein sichtbarer Lauf und die Abschlüsse 5 und 7, bekommt zuerst Abschluss 5 Rechenzeit, dann Abschluss 7, dann der sichtbare Lauf. Außerhalb der zugeteilten Scheibe rechnet die Prognose nicht.
- [ ] **AC-2 Anteil der Kontrollverläufe (GDD AC-52).** Mit 8 667 µs Restbudget je Scheibe, `kontroll_anteil_min` 25 %, einem sichtbaren Lauf und einem offenen Kontrollauftrag bekommt der Kontrollauftrag in 60 Scheiben vor der ersten Stufe keine Rechenzeit und in 60 Scheiben danach zusammen mindestens 25 % des Restbudgets. Ohne offenen Kontrollauftrag bekommt die Prognose das ganze Restbudget. Laufen nur Abschlüsse ohne sichtbaren Lauf, gilt der Mindestanteil sofort. Jeder Rechner endet an einem Ereignisrand und überschreitet sein Budget höchstens um `c_max_us`.
- [ ] **AC-3 Rangfolge mit dem Kodieren (Kern Regel 25).** Läuft das Kodieren eines Platzes in Scheiben, rechnet die Prognose erst nach dem Hauptverlauf und dem Kodierer und erhält höchstens das Budget abzüglich des zurückbehaltenen `kodier_anteil`; ein Test mit Fake-Kodierer zeigt die Reihenfolge Live, Kodieren, Prognose, Kontrolle.
- [ ] **AC-4 Rechenzeit-Formel (GDD AC-46).** Mit n = 3, `scheiben_budget_us` 8 667 und `frame_us` 16 667 gilt mit Platzhaltern (fork_us 10 000, q_ns 11 574): 206 664 µs und 24 Bilder bei 1 h, 8 039 948 µs und 928 Bilder bei 48 h; mit Spike-Werten (561, 2 407): 36 904 µs und 5 Bilder bei 1 h, 1 665 964 µs und 193 Bilder bei 48 h.

---

## Implementation Notes

- Der `RechenPlaner` hat genau einen Prognose-Platz. Die Reihenfolge Abschlüsse vor Lauf liegt deshalb in einem zusammengesetzten `PrognoseRechner` des Moduls; `erstanzeige()` meldet wahr, wenn der sichtbare Lauf seine erste Stufe hat oder nur Abschlüsse laufen. Das ist eine Umsetzung gegen den vorhandenen Planer, keine neue Entscheidung.
- Die Erstanzeige gilt je Lauf: Nach jedem Neustart bekommt die Prognose bis zur ersten Stufe des neuen Laufs wieder das ganze Restbudget.
- `lauf_us(m) = (n + 1) · (fork_us + rund_div(m · q_ns, 1000))`; die Kernformel `Planung.prognose_rechenzeit` rechnet einen Fork.

---

## Out of Scope

- Story 021: Messung auf dem Referenzgerät (GDD AC-47)
- Nachweis-Epic: der Kontrollrechner selbst

---

## Files

- `src/systeme/prognose/prognose_rechner.gd`
- `src/systeme/prognose/formeln/lauf_rechenzeit.gd` (neu)
- `src/kern/rechen_planer.gd` (nur falls die Erstanzeige-Regel ohne sichtbaren Lauf dort fehlt)
- `tests/unit/prognose/prognose_budget_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
- Unlocks: `production/epics/prognose/story-019-determinismus-keine-wirkung.md`, `production/epics/prognose/story-021-messung-pruefpunkt-a.md`
