# Story 019: Ersetzen — Ablauf mit neuer Generation

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13, §18)
**ADR Decision Summary**: Das Ersetzen beansprucht eine neue Generation, schreibt Platz A und B nacheinander bestätigt und danach in einer Journal-Transaktion das alte Journal löschen und die Einträge des Blocks mit der neuen Generation schreiben; dann lädt das Spiel neu. Beide Plätze tragen die Sicherungszeit des Blocks.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`; das Neuladen löst der Host aus, hier endet der Ablauf mit einem Signal.

**Control Manifest Rules (Foundation)**:
- Required: Höchstens eine Platztransaktion ist offen; zwei bestätigte Plätze, dann eine Journal-Transaktion.
- Required: Marke `ersetzen_offen` im Beanspruchen schreiben (nur bei mindestens einem Journal-Eintrag im Block), in der Journal-Transaktion löschen.
- Required: Das Ersetzen übernimmt die Sicherungszeit des Blocks, nicht die der Geräteuhr.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-31, Teil Ablauf; Prüfsummen-Gleichheit und zweite Kern-Instanz in Story 034):*

- [ ] **AC-31** GIVEN eine bestätigte Ersetzung bei lokalen Plätzen mit den Nummern 7 und 8, WHEN sie läuft, THEN ist die Reihenfolge im Protokoll: Generation, Platz A bestätigt mit Nummer 9, Platz B bestätigt mit Nummer 10, eine Journal-Transaktion, die das alte Journal löscht und die Einträge des Blocks mit der neuen Generation schreibt, Neuladen.
- [ ] **AC-31** (Sicherungszeit) Beide Plätze tragen die Sicherungszeit des Blocks, auch wenn `U` eine andere Zeit zeigt.

---

## Implementation Notes

- Die Marke `ersetzen_offen` ist hier Teil des Ablaufs, ihre Auswertung nach einem Scheitern (Meldung „Einträge fehlen“) liegt in Story 020.
- Die Journal-Einträge des Blocks behalten die Kommandoart als Namen (Befund K1); der Spielstand liest sie nicht um.

---

## Out of Scope

- Story 020: Scheitern nach dem ersten Platz oder in der Journal-Transaktion.
- Story 034: Prüfsumme nach Wiedergabe, zweite Kern-Instanz, offener Journal-Eintrag (AC-33).

---

## Files

- `src/spielstand/ersetzen.gd`
- `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-018-import-vergleich.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-013-journal-kuerzen.md`
- Unlocks: Story 020, 034
