# Story 009: Erlös buchen: `fracht_abgeliefert`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rules 5 und 6; Edge Cases „Erlös“; AC-9, AC-11, AC-12)
**Requirement**: `TR-wirtschaft-005`, `TR-wirtschaft-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Meldet Fracht und Nachfrage `fracht_abgeliefert(besitzer, herkunft, ziel, menge)`, rechnet Wirtschaft den Erlös mit `erloes_je_teu` und bucht ihn sofort in die laufende Periode des Besitzers, nicht in die Kasse. Besitzer 0 oder ohne Konto bucht nichts und erhöht E um 1. Fehlt das Paar oder ist Herkunft gleich Ziel, gilt nur der Grundanteil, und die Buchung erhöht E um 1; der reine Aufruf von `erloes_je_teu` ändert E nie.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Fracht → Wirtschaft, Engpass → Wirtschaft)
**ADR Decision Summary**: Fachsysteme rufen sich innerhalb eines Ereignisses synchron und direkt auf, nur in den Richtungen der Matrix; Fehlaufrufe lassen den Zustand stehen und erhöhen E über `Kern.fehler_melden`.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Signale; der Aufruf ist ein direkter Methodenaufruf über `WirtschaftApi`.

**Control Manifest Rules (this layer)**:
- Required: Aufrufe nur in den Richtungen der Matrix; Fehlaufrufe über `Kern.fehler_melden`
- Forbidden: Signale, `call_deferred`; Tags in der Signatur
- Guardrail: Die reine Funktion `erloes_je_teu` hat keine Wirkung auf E, P oder Zufallsindex

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-9** GIVEN Konto 1 mit `kasse` 10 000 000, WHEN bei +100 `fracht_abgeliefert(1, 1, 3, 30)` kommt, THEN hat die laufende Periode Erlöse 510 000 und 30 TEU, und `kasse` bleibt 10 000 000.
- [x] **AC-11** GIVEN `fracht_abgeliefert` mit Besitzer 0 beziehungsweise 3, WHEN der Aufruf kommt, THEN wird nichts gebucht, und E steigt je Aufruf um 1.
- [x] **AC-12** GIVEN Konto 1, WHEN `fracht_abgeliefert(1, 1, 1, 10)` und `fracht_abgeliefert(1, 1, 99, 10)` kommen, THEN bucht jeder Aufruf 20 000 als Erlös, und E steigt je Aufruf um 1; 1 000 Aufrufe von `erloes_je_teu(1, 1)` liefern jeweils 2 000 und lassen P und E gleich.

---

## Implementation Notes

- Methode `fracht_abgeliefert` in `wirtschaft.gd`, Signatur nach `WirtschaftApi` (Story 008); Rechnung über `WirtschaftFormeln` (Story 003), Buchung über die Periode (Story 006).
- Das Fehlen des Paars erkennt die Weltdaten-API (`distanz` fehlt); der Fehler wird nur im Buchungspfad gemeldet.
- `menge` ≤ 10^4 ist Wertebereich aus Fracht; das GDD legt kein Verhalten für größere Mengen fest (siehe offene Punkte des Berichts), die Story fügt keine Prüfung hinzu.
- Der Erlös geht nie sofort in `kasse`; erst der Stichtag (Story 014) setzt den Saldo.

---

## Out of Scope

- Story 014: Saldo auf die Kasse
- Story 026: Ablieferung durch die echte Fracht

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Methode `fracht_abgeliefert`)
- `tests/unit/wirtschaft/wirtschaft_erloes_buchen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_erloes_buchen_test.gd` — must exist and pass

**Status**: [x] Created, 4 Tests grün (`tests/unit/wirtschaft/wirtschaft_erloes_buchen_test.gd`)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`; Aufrufer: `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`
- Unlocks: `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`, `production/epics/wirtschaft/story-026-integration-fracht-erloes.md`

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-9, AC-11, AC-12 durch `wirtschaft_erloes_buchen_test.gd`)
**Deviations**: None. Advisory: Fachsystem-Engine-Review nicht gelaufen (kein Helper-Agent in diesem Lauf).
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_erloes_buchen_test.gd`; Gesamtsuite 2722 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst ausgeführt)

## Calls beyond the design
- Fehlerarten `wirtschaft_ablieferung_ohne_konto` und `wirtschaft_ablieferung_ohne_strecke` (`wirtschaft.gd`); die Story nennt nur "E + 1" · kept 2026-12-14
- Fehlende Strecke zählt E nur, wenn die Buchung zustande kommt; `menge` <= 0 bucht und meldet nichts (Story: keine Mengenprüfung) · kept 2026-12-14
- E steigt bei Besitzer 0 oder ohne Konto für Spieler und KI gleich (anders als `kauf_buchen`), nach AC-11 · kept 2026-12-14
- Offen: `Fracht.apis_verdrahten` holt `WirtschaftApi` noch nicht, Host meldet Wirtschaft noch nicht an (Story 026)
