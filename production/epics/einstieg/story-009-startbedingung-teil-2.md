# Story 009: Startbedingung von Teil 2

> **Epic**: Einstieg
> **Status**: Blocked
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

> **BLOCKED**: TR-einstieg-009 hat keine ADR-Entscheidung. ADR-0005 offene Frage 2: Einstieg soll `schliessen_halten_ms` und `schliessen_max_ms` (Klasse B des Nachweises) lesen, aber ADR-0004 gibt die Stellschrauben nur an Kern, Host und Spielstand, und ADR-0005 §7 erlaubt dem Einstieg nur Lesesichten und den Kern-Status. Erst eine Entscheidung von technical-director (`/architecture-decision`, Nachtrag zu ADR-0005 oder ADR-0007) gibt den Leseweg frei; `docs/architecture/architecture.md` nennt den Termin „vor `/create-epics` der Presentation-Schicht“.

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 9; Edge Cases Nachweis und Brennpunkt verschwindet; AC-9, AC-10)
**Requirement**: `TR-einstieg-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Teil 2 beginnt nur, wenn alle Bedingungen aus Regel 9 gelten: `teil1_fertig` true, `teil2_fertig` false, 17 in Ruhe, kein Lauf von 16, Einstieg nicht in Teil 1, kein Nachweis in Bereit, Kern Live und ein unbearbeiteter Brennpunkt mit annehmbarer Maßnahme. Geprüft wird zu vier Ereigniszeitpunkten. Nach einem Nachweis wartet Teil 2 `einstieg_nachweis_warten_ms` (2 000 ms), bei reduzierter Bewegung nicht.

**ADR Governing Implementation**: ADR: N/A — keine Entscheidung zum Leseweg (ADR-0005 offene Frage 2). Mittelbar: ADR-0007 §2 (Kern-Status über `LesesichtPort.kern_status()`), ADR-0002 §15 (Fortschritt aus Story 002)
**ADR Decision Summary**: Offen. Bekannt ist nur: Der Einstieg liest Kern-Status und Brennpunkt-Liste über `LesesichtPort`; den Leseweg der Klasse-B-Werte des Nachweises gibt es nicht.
**ADR Version**: 2026-12-11 (ADR-0005, offene Frage 2; ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Reine Zustandslogik über Fakes (`FAKE_17`, `FAKE_BRENNPUNKTE`, `FAKE_SPIELSTAND`); headless.

---

## Acceptance Criteria

- [ ] **AC-1 Bedingungen (GDD AC-9, erster Teil).** Gelten alle Bedingungen aus Regel 9, beginnt Teil 2; ist je eine davon einzeln falsch (`teil1_fertig` false, `teil2_fertig` true, 17 in Folge, Lauf, Einstieg in Teil 1, Nachweis in Bereit, Kern in Nachholen, kein Brennpunkt, Brennpunkt bearbeitet, keine annehmbare Maßnahme), beginnt er nicht.
- [ ] **AC-2 Wartezeit (GDD AC-9, zweiter Teil).** Gelten alle Bedingungen außer „kein Nachweis in Bereit“ und wechselt der Nachweis nach Gesehen, beginnt Teil 2 nicht vor Ablauf von `einstieg_nachweis_warten_ms` und dann ohne neuen Eintritt in Ruhe; bei reduzierter Bewegung sofort.
- [ ] **AC-3 Auswahl (GDD AC-10).** Meldet die Liste zwei Brennpunkte, der erste ohne annehmbare Maßnahme, zeigt T2-1 die Marke des zweiten. Meldet die Liste in Ruhe ohne Brennpunkt einen passenden, beginnt Teil 2 ohne Wechsel des Zustands von 17.

---

## Implementation Notes

- 16 (Zeitraffer, Rückkehr, Logbuch) und 17 (Entscheidungs-Oberfläche) haben noch keine Epics; die Story arbeitet gegen Fakes ihrer Zustände. Die Schritte T2-1 und T2-2 (GDD AC-11) gehören nicht hierher.
- `einstieg_nachweis_warten_ms` ist ein Tuning-Wert des Einstiegs und kommt aus den Daten, nicht aus dem Code.

---

## Out of Scope

- Schritte T2-1, T2-2 und „Verstanden“ (GDD AC-11; braucht Karte und Entscheidungs-Oberfläche)
- Edge Cases AC-17 bis AC-19

---

## Files

- `src/anzeige/einstieg/teil2_bedingung.gd` (neu)
- `tests/unit/einstieg/einstieg_teil2_bedingung_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_teil2_bedingung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-006-brennpunkte-adapter-im-host.md`
- Blockiert durch: Entscheidung zum Leseweg der Klasse-B-Werte des Nachweises (ADR-0005 offene Frage 2)
- Wartet auf (ohne Story): Zustände von Zeitraffer, Rückkehr, Logbuch (16) und Entscheidungs-Oberfläche (17); bis dahin Fakes
- Unlocks: Schritte von Teil 2 (spätere Story)
