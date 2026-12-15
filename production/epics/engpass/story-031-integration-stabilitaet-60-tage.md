# Story 031: Integration: Stabilität der Umsteige-Bremse über 60 Tage

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 11, Säule 4 stabiles Niveau; Szenario `EG`; AC-23)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Wartemenge von b an jedem Umsteigehafen bleibt endlich: Prüfbare Obergrenze je Umsteigehafen h ist `umstieg_grenze_teu − 1` plus die `kapazitaet` der eigenen Schiffe auf Linien, die Ladung nach h bringen, plus die Obergrenzen früherer Umsteigehäfen. Der Lauf umfasst 60 simulierte Tage mit einem Testtreiber, der alle 3600 s 60 TEU Welt-Ladung 1→4 anlegt, solange dort weniger als 600 TEU davon warten.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Nachholen in Scheiben); ADR-0005 (§8)
**ADR Decision Summary**: Läufe über viele Tage laufen headless im Nachholen und sind deterministisch.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: `w` nach jedem Ereignis lesen; E gleich 0
- Forbidden: Echtzeit-Warten im Test
- Guardrail: Lauf von 60 Tagen im Nachholen innerhalb der Messgrenzen der Testbau-Einstellungen

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-23** GIVEN `EG`, WHEN 60 Tage laufen und w nach jedem Ereignis gelesen wird, THEN gilt immer w(2) ≤ 839 (599 + 2 · 120) und w(3) ≤ 1678 (599 + 839 + 2 · 120), das Maximum von w(3) in Tag 31 bis 60 übersteigt das in Tag 1 bis 30 nicht, an Hafen 4 kommen in jedem 10-Tage-Fenster ab Tag 11 mindestens 600 TEU an, keine Ladung verschwindet, E ist 0.

---

## Implementation Notes

- Eigene Story wegen der Laufzeit; bleibt der Lauf im Nachholen über dem Zeitbudget der CI, wird er in den Nachtlauf verlegt und die Story trotzdem im Epic geschlossen (Entscheidung beim Bau).
- Messung nach jedem Ereignis über die Lesesicht aus Story 019.

---

## Out of Scope

- Story 030: Verklemmung

---

## Files

- `tests/integration/engpass/engpass_stabilitaet_60_tage_test.gd`
- `tests/support/engpass/engpass_ereignis_lauf.gd` (Scheduler aus Story 030 herausgezogen, mit Treiber)
- `tests/integration/engpass/engpass_keine_verklemmung_test.gd` (nutzt den Scheduler; unverändert grün)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_stabilitaet_60_tage_test.gd` OR playtest doc

**Status**: [x] vorhanden, grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-030-integration-keine-verklemmung.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`
- Unlocks: `production/epics/engpass/story-032-integration-determinismus.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 1/1 passing (AC-23, drei Tests)
**Deviations**: None. Der Lauf (60 Tage, rund 3500 Ereignisse) braucht etwa 2,5 s headless; kein Nachtlauf nötig.
**Test Evidence**: tests/integration/engpass/engpass_stabilitaet_60_tage_test.gd (3 Tests grün). Negativprobe: mit falscher Erwartung `w2_max <= 100` scheiterte er (gemessen 720), danach entfernt.
**Reviewed by**: self, no independent review (/code-review als Phasen gelesen und selbst ausgeführt; Engine-Helfer nicht gestartet: NOT ASSESSED)
Messwerte: w(2) max 720 (Grenze 839), w(3) max 840 (Grenze 1678), w(3) Tag 31-60 gleich Tag 1-30 (840); abgeliefert 3960 TEU bis Tag 20, 12480 bis Tag 60.

## Calls beyond the design
- Schiffe: X 2 K (Start Hafen 1 und 2), Y 2 K (Hafen 2 und 3), Z 1 K (Hafen 3); Kais je 1 (Aufbau-Vorgabe) · kept 2026-12-15
- Treiber läuft vor einem Ereignis gleicher Zeit; Start bei T, dann alle 3600 s · kept 2026-12-15
- "Keine Ladung verschwindet" geprüft als angelegt = Summe der Ladungen im Fracht-Zustand + abgeliefert aller Besitzer · kept 2026-12-15
- 10-Tage-Fenster aus dem Tagesstand nach dem letzten Ereignis des Tages · kept 2026-12-15
