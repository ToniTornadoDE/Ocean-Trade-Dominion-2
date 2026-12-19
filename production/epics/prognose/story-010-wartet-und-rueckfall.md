# Story 010: Wartet außerhalb von Live und Rückfall nach Nachholen

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 10; Zustand Wartet; Edge Case „Kern nicht in Live“; AC-30, AC-28 Teil Rückfall)
**Requirement**: `TR-prognose-009`, `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liefert eine Oberfläche Kandidaten außerhalb von Live, startet kein Fork; der Lauf wartet und startet beim Wechsel auf Live mit dessen Startsekunde. Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, werden alle Forks verworfen, die Kandidaten bleiben aber erhalten, und der Lauf geht nach Wartet. Heute setzt `RechenPlaner.durchlauf` den Prognose-Platz außerhalb von Live auf `null` (`prognose_verwerfen`); danach gäbe es keinen Rechner mehr, der beim nächsten Live neu startet.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Rückfall bei offener Oberfläche (W-A)“, „Zeitpunkt“); ADR-0001: Simulationskern (Entscheidung 3, `kern_status()`)
**ADR Decision Summary**: Bei Rückfall nach Nachholen und offener Oberfläche bleiben die Kandidaten erhalten; Lauf und Abschlüsse werden verworfen, der Lauf geht nach „Wartet“ und startet beim nächsten Wechsel auf Live vom dann aktuellen Stand neu. Ist der Kern beim Verarbeiten der Warteschlange nicht in Live, geht der Lauf nach Wartet.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustände aus `KernZustand`; keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Bei Pausiert oder Rückfall nach Nachholen werden Lauf und Abschlüsse verworfen; bei offener Oberfläche bleiben die Kandidaten, der Lauf geht nach „Wartet“.

---

## Acceptance Criteria

- [x] **AC-1 Nicht-Live (GDD AC-30).** Ist der Kern in Laden oder Nachholen und liefert eine Oberfläche Kandidaten, startet kein Lauf, der `Kern-Double` zählt 0 Forks, der Zustand ist Wartet, und die Lesesicht meldet den Zustand, zu dem die Oberfläche „wird gerechnet“ zeigt. Beim Wechsel auf Live startet der Lauf mit der Startsekunde dieses Wechsels. Liefert in Wartet eine andere Oberfläche Kandidaten, ersetzen sie die wartenden; Pausiert ändert in Wartet nichts.
- [x] **AC-2 Rückfall bei offener Oberfläche (GDD AC-28, Teil Rückfall).** Fällt der Kern bei einem Lauf mit 2 offenen Kandidaten wegen Rückstand von Live nach Nachholen zurück, sind alle Forks des Laufs verworfen, der Lauf steht auf Wartet, und beim Wechsel auf Live startet er mit den 2 Kandidaten vom neuen Stand (neue Startsekunde, gleiche Anforderungsnummer).
- [x] **AC-3 Planer behält die Prognose.** `RechenPlaner.durchlauf` verwirft außerhalb von Live die Forks der Prognose, gibt ihr aber kein Budget und entfernt den Rechner nicht so, dass der Neustart beim nächsten Live verloren geht. Bestehende Planer-Tests bleiben grün; die zwei Prüfungen „Rechner ist nach dem Rückfall null“ werden auf „Rechner bleibt gesetzt“ umgestellt.

---

## Implementation Notes

- Der Rechner der Prognose muss in Nachholen ohne Arbeit sein (`hat_arbeit()` falsch), damit der Planer ihn nicht aufruft; das Verwerfen der Forks übernimmt `verwerfen()`.
- Neustarts ohne Anforderung behalten die Nummer des Laufs (ADR-0006 §2, „Anforderungsnummer“).

---

## Out of Scope

- Story 014: Abschlüsse enden bei Rückfall und Pausiert als „Abgelegt unvollständig“
- Story 011: Pausiert und Schließen im sichtbaren Lauf

---

## Files

- `src/systeme/prognose/prognose.gd`, `src/systeme/prognose/prognose_lauf.gd`
- `src/kern/rechen_planer.gd` (Verwerfen außerhalb von Live)
- `tests/integration/prognose/prognose_wartet_rueckfall_test.gd` (neu)
- `tests/integration/simulationskern/simulationskern_kern_planer_test.gd`, `simulationskern_rangfolge_test.gd` (je eine Zeile: Rechner bleibt gesetzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/prognose/prognose_wartet_rueckfall_test.gd` — must exist and pass

**Status**: [x] `tests/integration/prognose/prognose_wartet_rueckfall_test.gd` besteht

---

## Dependencies

- Depends on: `production/epics/prognose/story-009-lauf-rechner-reihum.md`
- Unlocks: `production/epics/prognose/story-011-neustart-verwerfen-nummer.md`

---

## Completion Notes

- Umsetzung: `Prognose.rueckfall()` verwirft alle Läufe und stellt den jüngsten Lauf als wartende Anforderung wieder ein (gleiche Nummer, gleiche Kandidaten), wenn er noch zur letzten Anforderung gehört und keine neuere wartet. `PrognoseLaufRechner.verwerfen()` ruft sie. `RechenPlaner.prognose_verwerfen()` setzt den Rechner nicht mehr auf null.
- Nicht-Live (AC-1) war schon durch `Kern.bild()` gegeben (Verarbeiten nur in Live); der Test belegt es. Laden ist durch `test_ac1_laden_startet_keinen_lauf_und_wartet` belegt.
- Abweichung: AC-3 verlangt „Planer-Tests bleiben grün“ und zugleich, dass der Rechner bleibt. Zwei bestehende Zeilen prüften `prognose() == null` nach dem Rückfall; sie prüfen jetzt `is_same(...)`.
- Offen: Abschlüsse („Abgelegt unvollständig“) und Pausiert gehören zu Story 014 und 011. `Kern.bild()` prüft `prognose() == null` weiterhin (harmlos, jetzt totes Sicherheitsnetz). Der Kommentar `src/kern/kern.gd` Z.596 („Planer hat den Rechner verworfen“) stimmt nicht mehr; die Datei trägt Änderungen einer anderen Bahn und blieb unberührt, der Koordinator korrigiert beim Commit.
- `kommando_senden` arbeitet auf einer Kopie des Kommandos; `rueckfall()` braucht keine Kopien (Test `test_rueckfall_reiht_unveraenderte_kandidaten_ein`).
- Der Test liegt unter `tests/integration/prognose/`, weil er einen echten Kern baut.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED, beide BLOCKING-Punkte behoben: Test liegt unter `tests/integration/prognose/`, AC-1 „Laden“ hat einen eigenen Test. ADVISORY erledigt: AC-3 präzisiert, `kommando_senden` arbeitet mit Kopien (belegt durch `test_rueckfall_reiht_unveraenderte_kandidaten_ein`). Der Kommentar in `src/kern/kern.gd` Z.596 wird mit identitaet/004 korrigiert, weil die Datei dort ebenfalls geändert ist. Nachlauf Koordinator: `prognose_wartet_rueckfall_test` (12), `simulationskern_kern_planer_test` (10), `simulationskern_rangfolge_test` (7), `prognose_lauf_reihum_test` (12) grün. Status Complete.
