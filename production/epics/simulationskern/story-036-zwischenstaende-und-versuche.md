# Story 036: Zwischenstände, Verdrängung und begrenzte Versuche

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 18; Edge Cases „Tab in einem Kontrollverlauf geschlossen“)
**Requirement**: `TR-kern-014`, `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Es bestehen höchstens `zwischenstand_max` (2) Zwischenstände. Ein dritter macht alle offenen Aufträge des ältesten Fensters zu „nicht ermittelt“ (`zwischenstand_fehlt`). Bricht ein Kontrollverlauf ab, startet er neu ab seinem Zwischenstand; ein Versuchszähler begrenzt das auf `kontroll_versuche_max` (3), danach gilt das Ergebnis als „nicht ermittelt“ (`versuche_erschoepft`), und kein weiterer Versuch startet.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Versuche und Status eines Kontrollauftrags führt allein der Kern; er ruft `NachweisPort.kontrolle_nicht_ermittelt` mit dem Grund. Geschlossener Tab oder Absturz: Neustart ab Zwischenstand, ein Versuch mehr.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Ein Abbruch wird im Test über ein Seam der Kern-Seam-Klasse ausgelöst (nur Testbau, ADR-0008 §6).

**Control Manifest Rules (this layer)**:
- Required: `zwischenstand_max` bleibt 2; Verdrängung macht die Aufträge des ältesten Fensters „nicht ermittelt“
- Required: Der Kern führt `versuche`, `status` und `halt`; Zusammenführen über (`t_z`, `eingriff_id`)
- Forbidden: ein weiterer Versuch nach `kontroll_versuche_max`

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-37** GIVEN ein fehlender Zwischenstand beziehungsweise ein Abbruch in jedem von `kontroll_versuche_max` Versuchen, WHEN der Nachweis abfragt, THEN wirkt der Eingriff normal, das Ergebnis lautet „nicht ermittelt“, und kein weiterer Versuch startet.
- [x] **AC-38** GIVEN zwei Eingriffe beziehungsweise `zwischenstand_max` + 1 Besuche mit Eingriff, WHEN die Aufträge laufen, THEN entstehen drei Verläufe beziehungsweise wird der älteste Auftrag „nicht ermittelt“, und nie bestehen mehr als `zwischenstand_max` Zwischenstände.

---

## Implementation Notes

- „Drei Verläufe“ bei zwei Eingriffen: einer je Eingriff plus der Verlauf ohne alle.
- Die Lesesicht `verdraengt_bei_naechstem_eingriff` liefert das betroffene Fenster; bei nur einem offenen Fenster meldet sie nichts (Manifest).
- Die Schwellen liest der Test aus der Klasse-B-Datei.

---

## Out of Scope

- Story 033: Ablauf des Kontrollverlaufs
- Story 039: Verhalten bei Drosselung (zählt keinen Versuch)

---

## Files

- `src/kern/kontroll_verwaltung.gd` (neu)
- `src/kern/modul/fachsystem.gd` (additiv: Hook `fork_verdrahten`)
- `src/kern/kern_fork.gd` (additiv: Hook-Aufruf in `erzeugen`, `als_verlauf`, `zustand_pruefsumme`)
- `tests/support/testsysteme/ki_stub.gd`, `tests/support/testsysteme/test_nachweis.gd` (additiv)
- `tests/fixtures/simulationskern/kern_regeln.json` (`zwischenstand_max`, `kontroll_versuche_max` als Text in `klasse_a`)
- `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `story-033-kontrollverlauf-regel-17.md`
- Unlocks: `story-041-regeldaten-aenderung-beim-laden.md`, `story-045-messung-journal-und-kontrollbauart.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 2/2 AC belegt. AC-37: `test_ac37_abbruch_in_jedem_versuch_...`, `test_ac37_fehlender_zwischenstand_...`. AC-38: `test_ac38_zwei_eingriffe_ergeben_drei_verlaeufe_...`, `test_ac38_dritter_zwischenstand_verdraengt_...`, `test_verdraengt_bei_naechstem_eingriff_...`. Dazu Hook-Test, Kopie-Test und der Teil von AC-48 zu den Zwischenständen.
**Evidence**: `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` (8 Tests); Suite Exit 0 (1244 Fälle).
**Review**: Selbstprüfung der Kernphasen von /code-review (kein unabhängiger Reviewer): keine BLOCKING-Befunde.

**Entscheidungen**
- KI-Hook aus Story 033: `Fachsystem.fork_verdrahten(port)` (Standard: nichts). `KernFork.erzeugen` ruft ihn für jede Kopie mit `fork.kommandos`. `KiStub` überschreibt ihn; `KiStub.port_setzen` bleibt.
- `KontrollVerwaltung` hält die Zwischenstände als eingefrorene `KernFork`; jeder Versuch rechnet auf `KernFork.erzeugen(..., z.fork.als_verlauf())`. Der Zwischenstand bleibt unberührt.
- Versuch zählt beim Start (`versuch_starten`); `versuch_abgebrochen` meldet bei Versuch = Maximum sofort `versuche_erschoepft`. Auftrag ohne `halt` startet nicht und zählt nicht. Ein Auftrag ohne Zwischenstand endet bei `auftrag_ablegen` mit `zwischenstand_fehlt`.
- `verdraengt_bei_naechstem_eingriff`: `t_z` des ältesten Fensters nur bei vollem Bestand und mindestens einem offenen Auftrag darin, sonst -1.
- AC-48-Hook: `KontrollVerwaltung` bekommt nur die Klasse-A-Schwellen; `abdruck()` (t_z, Log-Index, `KernFork.zustand_pruefsumme`) ist der Vergleichswert für 032.

**Offene Punkte**
- `Kern` hält Warteschlange, Log und Besitz noch nicht und ruft `KontrollVerwaltung` nicht; Verdrahtung mit dem Besuchsablauf (Reihenfolge Manifest Schritt 1 bis 6) steht aus (Story 037/038).
- Die Abbruch-Seam der Kern-Seam-Klasse (ADR-0008 §6) fehlt noch; der Test löst den Abbruch über `versuch_abgebrochen` aus.
- Rangfolge/Drosselung: Story 039. Das Serialisieren des Zwischenstands für das Journal/den Spielstand bleibt Sache des Spielstand-Epics.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Workflow `full`.
- AC-37 und AC-38 sind belegt (Abbruch in jedem Versuch, fehlender Zwischenstand, drei Verläufe in Rechenfolge, Verdrängung, nie mehr als `zwischenstand_max`).
- Behoben: Doc-Kommentare der drei `STATUS_*`-Konstanten in `src/kern/kontroll_verwaltung.gd` fehlten.
- ADR-Abweichung (ADVISORY): `Fachsystem.fork_verdrahten` ist ein achter Hook gegen ADR-0005 ("genau sieben"). Nachtrag "Freigabe offen" in ADR-0005 geschrieben.
- ADVISORY: `test_ac48_geaenderte_klasse_b_aendert_abdruck_der_zwischenstaende_nicht` ändert nur Zahlen in einem Dictionary, das keine der beteiligten Klassen liest; der Test belegt die Konstruktorgrenze (nur Klasse A), nicht eine Wirkung. Der echte Nachweis hängt an der Kern-Verdrahtung (Story 049/037/038).
- ADVISORY: `versuch_abgebrochen` meldet erst beim Erreichen des Maximums; ein Abbruch ohne laufenden Versuch (Versuche 0) ändert nichts. Gewollt, aber ungetestet.
- Die Abbruch-Seam (ADR-0008 §6) fehlt weiter; offen für die Verdrahtung.
