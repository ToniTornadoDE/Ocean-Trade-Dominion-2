# Story 011: Abbrechen und die Wege über „neue Welt“

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 2, 7; States „Laden gescheitert“, „Gründung“; UI Requirements „Abbrechen“; AC-13 erster Teil, AC-19, AC-20)
**Requirement**: `TR-identitaet-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Abbrechen auf dem Blatt verwirft die Eingabe; Plätze und Generation bleiben unverändert, und der vorherige Zustand gilt wieder. Aus „Laden gescheitert“ öffnet das Blatt nur über „neue Welt“ in der Meldung des Spielstands; die Meldung bietet `neue_welt` schon an (`Verteilung`, Zeilen L4 bis L7). Abbrechen führt dorthin zurück.

**ADR Governing Implementation**: ADR-0007 Implementation Guidelines (Abbrechen ruft `gruendung_bestaetigen` nie); ADR-0002 §16 (Generation erst mit der Bestätigung); ADR-0001 Entscheidung 7
**ADR Decision Summary**: Erst die Bestätigung beansprucht eine neue Generation; Abbrechen ruft keinen Dienst und lässt beide Plätze bytegleich.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-16 (ADR-0002); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher `FS`; Bytevergleich der Plätze vor und nach.

**Control Manifest Rules (Presentation)**:
- Forbidden: Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf.
- Required: Auslöser einer neuen Welt ist nur die Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.

---

## Acceptance Criteria

- [ ] **AC-1 Laden gescheitert (GDD AC-20).** Mit zwei ungültigen Plätzen in `FS` und in einem zweiten Lauf mit einem Abschnitt `identitaet` höherer Version öffnet beim Start kein Blatt; der Einstieg zeigt die Meldung, die Lesesicht ist leer, beide Plätze bleiben bytegleich. „neue Welt“ öffnet das Blatt mit „Abbrechen“ links und „Reederei gründen“ rechts (GDD AC-19); Abbrechen führt zur Meldung zurück, beide Plätze bleiben bytegleich.
- [ ] **AC-2 Abbrechen bei bestehender Welt (GDD AC-13, erster Teil).** Mit einer Welt in `FS` öffnet ein Aufruf „neue Welt“ das Blatt mit „Abbrechen“; Abbrechen lässt beide Plätze bytegleich und die Generation unverändert, und die alte Welt gilt weiter.
- [ ] **AC-3 Kein Dienstaufruf.** In beiden Fällen ruft Abbrechen `Host.gruendung_bestaetigen` nie auf (Spion im Test).

---

## Implementation Notes

- Für AC-2 gibt es im Produkt noch keinen Auslöser „neue Welt“ bei gültiger Welt (Spielstand-Menü der Entscheidungs-Oberfläche, kein Epic). Der Test ruft den Einstieg direkt mit dem Fall „bestehende Welt“; die Anbindung an das Menü folgt mit der Entscheidungs-Oberfläche.
- Der Weg „gründen, dann im Bestätigungsstreifen ‚Neue Welt‘ abbrechen, Blatt mit Eingaben zurück“ (GDD AC-13, zweiter Teil) und der Doppeltipp mit Streifen brauchen den Streifen, den es nicht gibt. Sie sind hier nicht enthalten (Wartet auf unten).

---

## Out of Scope

- Bestätigungsstreifen „Neue Welt“ mit Hinweis und „Diese Welt zuerst exportieren“ (UX-Spec `spielstand.md`, SP4): Besitzer Spielstand und Entscheidungs-Oberfläche.
- Story 010: Bestätigung und Schreibfehler bei leerem Speicher.

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (nur der Fall mit Abbrechen und die Rückkehr zur Meldung, falls nicht schon da)
- `src/anzeige/identitaet/gruendungsblatt.gd`
- `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-010-gruendungsblatt-an-host-und-einstieg.md`
- Wartet auf (ohne Story, nicht blockierend): Bestätigungsstreifen „Neue Welt“ und Menüpunkt „neue Welt“ bei gültiger Welt (Spielstand, Entscheidungs-Oberfläche)
- Unlocks: None
