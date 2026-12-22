# Story 015: „Ende der Rückkehr“ an die Entscheidungs-Oberfläche

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 12, 13 und 14, Zustände Rückkehr und Logbuch, Edge Case „Abwesenheit unter `lauf_min_s` ohne Eintrag“)
**Requirement**: `TR-zeitraffer-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Knopf „Weiter“ und Wischen nach unten schließen das Halbblatt und melden der Entscheidungs-Oberfläche „Ende der Rückkehr“; was folgt, legt deren Regel 18 fest. Ein Logbuch, das aus dem Halbblatt hochgezogen wurde (Merker `aus_rueckkehr`), meldet beim Schließen ebenso; ein über „Logbuch öffnen“ gerufenes nicht. Je Besuch geht die Meldung höchstens einmal hinaus. Gibt es kein Halbblatt, weil beide Blöcke leer sind, geht sie direkt nach der Einsetz-Folge hinaus. Die Story testet gegen ein Double der EO, wie die GDD es verlangt.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§2)
**ADR Decision Summary**: Nur die Entscheidungs-Oberfläche hält `KommandoPort`; Karte und Zeitraffer erhalten nie eine Referenz darauf. Der Zeitraffer meldet der EO nur „Ende der Rückkehr“ und ruft keine ihrer Oberflächen selbst.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Meldung als Signal oder schmale Schnittstelle; keine post-cutoff API.

**Control Manifest Rules (this layer)**:
- Forbidden: Karte, Zeitraffer, Identität (UI) und Einstieg erhalten nie eine Referenz auf `KommandoPort`; ein Architektur-Scan prüft das.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-19** (Logic, Regel 12, Edge Cases) GIVEN 20 min Abwesenheit ohne Eintrag, THEN erscheint kein Halbblatt, die Meldung „Ende der Rückkehr“ geht direkt nach der Einsetz-Folge hinaus, und das Logbuch zeigt unter „Neu“ die Ruhezeile.
- [ ] **AC-20** (Integration, Regel 13) GIVEN ein Halbblatt und ein Double der Entscheidungs-Oberfläche, THEN lautet der Knopf „Weiter“ unabhängig von der Zahl der Brennpunkte; WHEN getippt wird, THEN schließt das Halbblatt, und das Double erhält „Ende der Rückkehr“ genau einmal und höchstens 100 ms nach dem Tipp. WHEN stattdessen nach unten gewischt wird, THEN gilt dasselbe. THEN ruft dieses System in keinem Fall eine Oberfläche des Doubles selbst.
- [ ] **AC-37** (Integration, Regel 14, Blocker 1 des Reviews) GIVEN ein Halbblatt und ein Double der Entscheidungs-Oberfläche, WHEN zum Logbuch hochgezogen und das Logbuch geschlossen wird, THEN erhält das Double „Ende der Rückkehr“ genau einmal, beim Schließen und nicht beim Hochziehen. GIVEN ein Logbuch über „Logbuch öffnen“, WHEN es geschlossen wird, THEN erhält das Double nichts. GIVEN ein Logbuch mit Merker `aus_rueckkehr`, WHEN ein neues „Öffnen“ kommt, THEN erhält das Double nichts, und der Lauf beginnt.

---

## Implementation Notes

*Derived from ADR-0007 §2 and GDD Regeln 13/14:*

- Ein Merker „Ende gemeldet“ je Besuch, zurückgesetzt bei „Öffnen“.
- Ohne Halbblatt: „Ende der Rückkehr“ direkt nach „Ende der Einsetz-Folge“ der Karte; `gesehen_bis_s` rückt dabei vor (Story 008). Die Ruhezeile steht nur im Logbuch „Neu“ (Textschlüssel).
- Neues „Öffnen“ bei offenem Logbuch mit Merker: schließen ohne Meldung, Lauf beginnt (Story 004).
- Die EO hat noch keine Stories; die Schnittstelle „Ende der Rückkehr“ hier als Signal mit Doku anlegen und im EO-Epic referenzieren.
- Die 100-ms-Grenze misst der Integrationstest mit injizierter Zeitquelle.

---

## Out of Scope

- Story 014: Größe und Inhalt des Halbblatts.
- Story 016: Logbuch-Vollblatt.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer.gd (Meldung ende_der_rueckkehr, Merker je Besuch, logbuch_oeffnen)`
- `src/anzeige/zeitraffer/rueckkehr_halbblatt.gd (Signal schliessen_verlangt, nach_unten_gewischt)`
- `src/anzeige/zeitraffer/logbuch_blatt.gd (zuletzt_durch_oeffnen)`
- `tests/integration/zeitraffer/ende_der_rueckkehr_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/ende_der_rueckkehr_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-013-ende-und-einsetz-folge.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`
- Unlocks: Folge der Entscheidungs-Oberfläche (EO Regel 18; EO-Epic noch ohne Stories)

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (AC-19, AC-20, AC-37)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/zeitraffer/ende_der_rueckkehr_test.gd (11 Fälle, grün, EO-Double, injizierte Uhr); Gegenproben: ohne Merker doppelte Meldung rot, ohne zuletzt_durch_oeffnen Meldung bei Öffnen rot
**Run result**: Zeitraffer unit und integration: 196 Fälle grün, Exit 0
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Merker _ende_gemeldet startet true und wird beim Wechsel aus RUHE und beim neuen Öffnen (nach oeffnen_kam) zurückgesetzt · kept 2026-12-21
- Gemeldet wird nur in RUHE ohne wartendes Öffnen; den zweiten Tipp fängt der Merker · kept 2026-12-21
- Neue öffentliche Methode Zeitraffer.logbuch_oeffnen() öffnet mit Filter Alle und ohne Merker (Filter eigene Wahl) · kept 2026-12-21
- Wischen nur als Methode nach_unten_gewischt(); echte Gesten-Auswertung offen · kept 2026-12-21
- logbuch_blatt.gd: Merker zuletzt_durch_oeffnen() statt neuem Signal, geschlossen bleibt unverändert · kept 2026-12-21
- 100-ms-Grenze: Meldung synchron im selben Aufruf (0 ms) · kept 2026-12-21
- Schnittstellenzeile für das EO-Epic nicht selbst eingetragen (EO-Datei mit fremden Änderungen), an die EO-Session geschickt · kept 2026-12-21
- Offen, Folgearbeit Host: Zeitraffer anlegen und einrichten(..., logbuch) übergeben; bis dahin Hochziehen, logbuch_oeffnen und Wischen nur im Test · kept 2026-12-21
