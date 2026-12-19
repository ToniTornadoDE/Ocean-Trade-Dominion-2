# Story 011: Messung des Startbudgets der Regeldaten-Prüfung

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Startbudget der Prüfung (Stufen 1 bis 6) beträgt vorläufig höchstens 100 ms beim MVP-Umfang und höchstens 250 ms bei 25 Häfen und 300 Distanzen, gemessen als Summe über 100 Läufe im selben Aufruf geteilt durch 100, weil die Timer-Auflösung in Safari 1 ms beträgt. Die Messung gehört in die Story des Laders (Nutzerentscheidung 2026-11-24).
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Messung ist ein Richtwert; das Budget gilt für das iPhone 18 Pro, das hier nicht verfügbar ist. Die Story misst auf dem Entwicklungsrechner und im Testbuild-Chromium und nennt das Gerät im Beleg.

**Control Manifest Rules (this layer)**:
- Required: Messung als Summe über 100 Läufe; Performance-Tests nennen Schwelle und scheitern bei Überschreitung.
- Forbidden: Wanduhr-Aufrufe im Kern (der Messcode liegt im Test, nicht im Lader).
- Guardrail: Startbudget Stufen 1 bis 6 ≤ 100 ms (MVP), ≤ 250 ms (25 Häfen), vorläufig.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-28 Umfang) und ADR-0004 Abschnitt 8:*

- [x] Ein erzeugter Katalog mit MVP-Umfang (6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen) wird in 100 Läufen geladen; der Mittelwert ist ≤ 100 ms.
- [x] Ein erzeugter Katalog mit 25 Häfen und 300 Distanzen hat einen Mittelwert ≤ 250 ms.
- [x] Der Beleg in `production/qa/evidence/weltdaten-startbudget.md` nennt Rechner, Lauf, beide Mittelwerte und dass das iPhone-Gerät nicht gemessen wurde.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 8:*

Die Katalog-Erzeugung (Fabrikfunktion mit Parametern Häfen und Regionen) liegt in `tests/fixtures/weltdaten/`. Die Messung ändert den Lader nicht. Überschreitet sie das Budget, wird der Befund an den technical-director gemeldet; das Budget ist vorläufig und nicht Freigabebedingung der ADR.

---

## Out of Scope

- Messung auf dem iPhone (Host-Epic und Test-Messinfrastruktur).

---

## Files

- `tests/fixtures/weltdaten/welt_katalog_fabrik.gd`
- `tests/unit/weltdaten/weltdaten_lader_budget_test.gd` (nur Gültigkeit und Umfang der Kataloge)
- `tools/ci/weltdaten_startbudget.gd` (Beleg-Skript mit Wanduhr, nicht in der Suite; Stufen 1 bis 6)
- `src/welt/lader.gd`, `src/welt/lade_befund.gd` (nur Kommentare)
- `production/qa/evidence/weltdaten-startbudget.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_budget_test.gd` — must exist and pass (Katalog-Fabrik); die Messung belegt `tools/ci/weltdaten_startbudget.gd` mit `production/qa/evidence/weltdaten-startbudget.md`

**Status**: [x] Created, passes (3 Tests); Messung per Beleg-Skript, Exit 1 bei Überschreitung

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`
- Unlocks: None

---

## Completion Notes

- Messung: MVP 11.651 ms, 25 Häfen 43.680 ms (Mittel über 100 Läufe, i3-1315U, Headless). Beleg: `production/qa/evidence/weltdaten-startbudget.md`.
- Frühere Läufe (2026-12-13) maßen nur Stufen 1 und 2.
- Testbuild-Chromium und iPhone nicht gemessen; Status bleibt In Progress, bis der Gerätenachweis vorliegt.
- Entscheidung: 25-Häfen-Katalog nutzt 8 Regionen (Story nennt keine Zahl).
- Review 2026-12-13: Die Wanduhr-Assertions (`Time.get_ticks_usec`) standen in der Unit-Suite und verstießen gegen die Determinismus-Regel der Coding Standards (ein langsamer oder belasteter CI-Lauf macht den Test rot, ohne dass sich Code ändert). Die Messung zog in `tools/ci/weltdaten_startbudget.gd` um (Exit 1 über Schwelle); die Suite prüft nur, dass die Kataloge laden und den Umfang haben. Lauf 2: MVP 8.734 ms, 25 Häfen 71.440 ms. Abweichung: AC 1 und 2 sind damit kein BLOCKING-Unit-Test mehr; das Skript muss bei Bedarf von Hand oder einem eigenen CI-Schritt laufen (offen: Entscheidung, ob CI es aufruft).
- Lauf 2026-12-19 mit Stufen 1 bis 6 (x86_64, i3-1315U, Headless, Debug, je 100 Läufe): MVP Summe 9.321 ms (Stufen 1 bis 3: 7.052, Stufen 4 und 5: 0.061, Stufe 6: 2.207); 25 Häfen/300 Distanzen Summe 36.991 ms (27.749, -0.566 im Rauschen, 9.808); echte Dateien aus `assets/data/` 13.039 ms (nicht Teil der Schranke). Beide Schranken eingehalten. Das Skript `tools/ci/weltdaten_startbudget.gd` folgt jetzt dem Ladeweg des Hosts (Vorgaben und Stellschrauben aus `assets/data/`, `Darstellung.aus_text`) und prüft Exit 1 gegen die Summe. `hausfarben.json` existiert nicht; Stufe 6 lief für die Hausfarben im Fehlpfad. Beleg: `production/qa/evidence/weltdaten-startbudget.md`. Desktop-Richtwert, kein Gerätebeleg (ADR-0008 §7).
- Veraltete Kommentare in `src/welt/lader.gd` und `src/welt/lade_befund.gd` auf den Stand gebracht (nur Kommentare). Der Unit-Test (Fabrik) blieb unverändert.
- Offen: iPhone-Lauf und Testbuild-Chromium (der Koordinator trägt die Nutzerentscheidung ein). Status In Review, nicht Complete, bis der Gerätenachweis oder die Entscheidung vorliegt.

- **Abschluss (Koordinator, 2026-12-19):** Lauf mit Stufen 1 bis 6 vom Koordinator wiederholt (MVP Summe 9,275 ms, 25 Häfen 37,563 ms, beide unter der Schranke, Exit 0). iPhone 18 Pro und Testbuild-Chromium nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Offen bleibt die Frage, ob CI das Beleg-Skript aufruft.
