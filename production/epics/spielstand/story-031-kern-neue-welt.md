# Story 031: Mit dem Kern — neue Welt

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-008`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§16); daneben ADR-0001 (Zustände des Kerns)
**ADR Decision Summary**: Der Kern ruft `welt_anlegen` und wartet auf `welt_angelegt`; bei `ok` geht er nach Live über Nachholen mit 0 Scheiben, bei `nicht_verfuegbar` ohne Platzbestätigung, bei `gescheitert` verwirft er den Startzustand bis zum Neuladen.
**ADR Version**: 2026-12-12 (ADR-0001: 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern.

**Control Manifest Rules (Foundation)**:
- Required: Höchstens eine Gründung ist offen; ein zweiter Aufruf liefert −1.
- Required: Spielerkommandos vor der Bestätigung beider Plätze werden abgelehnt.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-14** GIVEN ein Stand in `FS`, WHEN „neue Welt“ gewählt wird, THEN öffnet zuerst das Gründungsblatt und danach der Bestätigungsstreifen mit „Diese Welt zuerst exportieren“; bricht der Spieler im Gründungsblatt oder im Streifen ab, bleiben beide Plätze bytegleich. Mit Bestätigung steigt die Generation, beide Plätze tragen den Startzustand, und alte Journal-Einträge werden nicht wiedergegeben, auch wenn `FS` ihr Löschen unterdrückt.
- [ ] **AC-15** GIVEN eine neue Welt und ein verzögertes Schreiben der beiden ersten Plätze, WHEN vorher ein Spielerkommando eintrifft, THEN wird es abgelehnt; erst nach zwei Bestätigungen geht der Kern nach Live. Scheitert ein Schreiben, bleibt das Spiel beim Einstieg mit „Speichern nicht möglich“, und das Journal hat 0 Einträge. Wird danach einer der beiden Plätze beschädigt, lädt die neue Welt aus dem anderen.
- [ ] **AC-B1** (Koordinator 2026-12-13 nach Empfehlung, aus dem Review von simulationskern/051; `design/gdd/spielstand.md` „Laden gescheitert → Bereit nach bestätigter neuer Welt“) GIVEN ein Spielstand in „Laden gescheitert“ nach zwei ungültigen Plätzen, WHEN über den echten Kern eine neue Welt gegründet und bestätigt wird, THEN liefert `welt_anlegen` eine gültige Generation, der Platz wird geschrieben und der Spielstand ist Bereit; nur `GESPERRT` (woanders geöffnet) liefert −1.

---

## Implementation Notes

- Gründungsblatt und Streifen sind Oberflächen des Epics Identität/Einstieg; dieser Test treibt sie über deren Stub, bis sie existieren. Die Screenshots der Sheets liefern die UI-Stories dort.

---

## Out of Scope

- Story 021: Gründung auf dem Spielstand allein.

---

## Files

- `tests/integration/spielstand/spielstand_kern_neue_welt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_neue_welt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-021-gruendung-welt-anlegen.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`; `production/epics/simulationskern/story-042-welt-gruenden.md`; Epic identitaet/Einstieg: Gründungsblatt (noch keine Story)
- Unlocks: None
