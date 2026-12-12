# Story 031: Integration: Stabilität der Umsteige-Bremse über 60 Tage

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-23** GIVEN `EG`, WHEN 60 Tage laufen und w nach jedem Ereignis gelesen wird, THEN gilt immer w(2) ≤ 839 (599 + 2 · 120) und w(3) ≤ 1678 (599 + 839 + 2 · 120), das Maximum von w(3) in Tag 31 bis 60 übersteigt das in Tag 1 bis 30 nicht, an Hafen 4 kommen in jedem 10-Tage-Fenster ab Tag 11 mindestens 600 TEU an, keine Ladung verschwindet, E ist 0.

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

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_stabilitaet_60_tage_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-030-integration-keine-verklemmung.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`
- Unlocks: `production/epics/engpass/story-032-integration-determinismus.md`
