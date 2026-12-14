# Story 006: Zustandsabschnitt `ereignisse` v1 schreiben, lesen und kopieren

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 12; Edge Case „Spielstand laden“; AC-19)
**Requirement**: `TR-ereignisse-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Abschnitt `ereignisse`, Version 1, enthält `quelle` des Weltplans, k, die nächste Planung, die Ereignisliste (Kennung, Hafen, Anlass, Faktor, Beginn, Dauer, Zustand) nach Kennung aufsteigend und F. Derselbe Code schreibt in Prüfsumme und Spielstand. `kopieren()` liefert eine tiefe Kopie für den Fork.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2, §13)
**ADR Decision Summary**: Feste, dokumentierte Feldreihenfolge über `AbschnittSchreiber`; `abschnitt_lesen` auf einer Kopie, migriert Version für Version, gibt bei Scheitern `false` zurück.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand nicht in Packed-Arrays über Setter beobachten (seit 4.7 läuft der Setter beim Elementschreiben nicht); tiefe Kopie mit `duplicate(true)`.

**Control Manifest Rules (this layer)**:
- Required: feste Feldreihenfolge; Abgeleitetes nicht im Abschnitt
- Forbidden: Referenzen auf Zustandsobjekte in Kopien; Tags
- Guardrail: `kopieren()` in der Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-19** GIVEN den Zustand nach AC-10 (hier über `ereignisse_setzen` hergestellt: k 6, nächste Planung S + 103 550, Ereignisse an den Häfen 1, 2, 3 und (W, 5)), WHEN der Abschnitt `ereignisse` serialisiert wird, THEN enthält er Version 1, `quelle` W, k 6, die nächste Planung S + 103 550, die 4 Ereignisse nach Kennung aufsteigend mit Kennung, Hafen, Anlass, Faktor, Beginn, Dauer und Zustand, und F.

---

## Implementation Notes

- Zusätzlicher Rundlauftest: schreiben, in frische Instanz lesen, erneut schreiben ergibt dieselben Bytes; eine unbekannte Version liefert `false`.
- Der Anlass wird als Schlüssel gespeichert, nicht als Listenindex (Edge Case „Anlass fehlt“, Story 013).
- Nach Story 007 prüft der Test AC-19 zusätzlich mit dem echten Zustand nach AC-10.

---

## Out of Scope

- Story 015: Laden in frische Instanz über den Spielstand (AC-28)

---

## Files

- `src/systeme/ereignisse/zustand/ereignis_eintrag.gd`
- `src/systeme/ereignisse/zustand/ereignisse_zustand.gd`
- `tests/unit/ereignisse/ereignisse_abschnitt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_abschnitt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md`, `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/ereignisse/story-015-integration-nachholen-und-laden.md`
