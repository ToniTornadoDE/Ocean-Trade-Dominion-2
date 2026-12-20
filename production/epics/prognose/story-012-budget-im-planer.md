# Story 012: Budget und Rangfolge im Planer

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, wartet auf unabhängiges Review)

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

- `src/systeme/prognose/prognose_rechner_verbund.gd` (neu; statt `prognose_rechner.gd`, siehe Completion Notes)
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

**Status**: [x] `tests/unit/prognose/prognose_budget_test.gd` angelegt, 19 Tests grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
- Unlocks: `production/epics/prognose/story-019-determinismus-keine-wirkung.md`, `production/epics/prognose/story-021-messung-pruefpunkt-a.md`

---

## Completion Notes

- **Umsetzung**: `PrognoseRechnerVerbund` füllt den einen Prognose-Platz des `RechenPlaner`: Abschlüsse nach Eingriffs-ID aufsteigend (`abschluss_setzen/-entfernen`), dann der sichtbare Lauf; nicht verbrauchtes Budget geht weiter. `erstanzeige()` ist wahr, wenn der Lauf angezeigt hat oder der Lauf keine Arbeit hat und Abschlüsse laufen; sonst falsch (je Lauf, weil der Lauf-Rechner `erreicht >= 1` des jüngsten Laufs meldet). `verwerfen()` trifft Lauf und Abschlüsse. `PrognoseLaufRechenzeit` (`lauf_us`, `bilder`, `lauf_wand_us`) rechnet die Formel mit `Festkomma.rund_div`.
- **Planer unverändert**: `RechenPlaner` erfüllt AC-2 und AC-3 schon (Reserve ab `erstanzeige()`, Kodier-Rückbehalt); die Erstanzeige-Regel ohne sichtbaren Lauf liegt im Verbund, `src/kern/rechen_planer.gd` blieb unberührt.
- **Abweichung Dateiname**: Ein globales `class_name PrognoseRechner` scheitert („hides a global script class“), weil `RechenPlaner.PrognoseRechner` existiert. Datei und Klasse heißen daher `prognose_rechner_verbund.gd` / `PrognoseRechnerVerbund`.
- **Abweichung Formel**: Die Story verweist auf `Planung.prognose_rechenzeit`; die schneidet ab. Die GDD-Werte (1 665 964 µs) ergeben sich nur mit `rund_div`, deshalb rechnet `PrognoseLaufRechenzeit` selbst.
- **Nicht verdrahtet**: `Prognose.rechner()` (prognose.gd, Bahn E) gibt weiter den `PrognoseLaufRechner` zurück; der Verbund wird erst mit Story 013 (Abschlüsse) in `Prognose` und dem Kern gesetzt. Es gibt noch keine echten Abschluss-Rechner; getestet sind Doubles.
- **c_max_us**: Der Test prüft den Vertrag an Doubles mit Ereignisrand. Dass `PrognoseLaufRechner` (Scheibe 60 Spielsekunden) `c_max_us` einhält, misst Story 021.
- Rot-Proben: ohne `_ids.sort()` und ohne die Nur-Abschlüsse-Regel in `erstanzeige()` je ein Test rot.
- **Folgearbeit (Review)**: `PrognoseLaufRechner.SCHEIBE_S = 60` bleibt vorläufig; Story 012 legt ihn nicht fest. Er soll ein datengetriebener Wert werden, die Messung liefert Story 021.
- **Offener Punkt (Review)**: `clampi(rechner.rechnen(budget), 0, budget)` (Verbund und `RechenPlaner._verbrauch`) begrenzt den gemeldeten Verbrauch; ein Überlauf über `c_max_us` ist am Planer daher nicht beobachtbar. Der Beleg kommt mit Story 021.
- **Review-Nachtrag**: Der Verbund iteriert über `_ids.duplicate()`, damit Abschlüsse sich während `rechnen()` entfernen können (Story 013). Verwaiste `prognose_rechner.gd.uid` gelöscht.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE mit vier ADVISORY-Befunden; behoben bzw. als Folgearbeit vermerkt. prognose_budget_test 19/19 grün; tests/unit/prognose und tests/integration/prognose grün; volle Suite davor 3962 Fälle, 0 Fehler, 0 Failures.
