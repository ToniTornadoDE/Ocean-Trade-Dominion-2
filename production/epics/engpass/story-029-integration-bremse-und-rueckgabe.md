# Story 029: Integration: Umsteige-Bremse und zurückgegebene Ladung

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 10 bis 12; Edge Cases „Ladung über `ladung_zurueck`“, „Weg ändert sich“; AC-21, AC-24)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft die Bremse mit dem echten Fracht: Ein Schiff von Besitzer b lädt Welt-Ladung nur, wenn an keinem Umsteigehafen ihres Wegs bereits `umstieg_grenze_teu` oder mehr Ladung von b wartet. Eigene Ladung wird nie gebremst. Die Bremse prüft bei jedem `ladung_holen` die aktuelle Kette, es gibt keinen gespeicherten Bremszustand.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Fracht ruft `lade_regeln` für die Grenze und wendet die Bremse mit der eigenen Lesesicht der wartenden Ladung an; Engpass liest dieselbe Lesesicht für den Umstieg-Grund.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Testseam `ladung_anlegen`; Wegplan aus dem echten Fracht
- Forbidden: Bremszustand im Abschnitt `engpass`
- Guardrail: Prüfsumme gleich nach Lesen der Bremse

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-21** GIVEN ein X-Schiff an Hafen 1 Richtung 2, frei 120, dort Welt-Ladung 1→4 60 TEU, 1→3 30, 1→2 30, WHEN mit w(2), w(3) = (599, 599), (600, 0), (0, 600) geladen wird, THEN lädt es 1→4, 1→3, 1→2 / nur 1→2 / 1→3, 1→2. 700 TEU Welt-Ladung an Hafen 2 und 700 TEU von Besitzer 2 an Hafen 3 ändern w nicht.
- [ ] **AC-24** GIVEN 600 TEU von b über `ladung_zurueck` an Hafen 2, WHEN an Hafen 1 Welt-Ladung 1→4 laden soll, THEN bleibt sie liegen, und Hafen 2 meldet Umstieg. Enthält der Wegplan danach Hafen 2 nicht mehr, wird sie beim nächsten `ladung_holen` geladen.

---

## Implementation Notes

- Fracht-Stand: `production/epics/fracht/story-021-ladung-zurueck.md` für `ladung_zurueck`.

---

## Out of Scope

- Story 030 und 031: Läufe über mehrere Tage

---

## Files

- `tests/integration/engpass/engpass_bremse_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_bremse_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-027-integration-beim-laden-wahlen.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/fracht/story-021-ladung-zurueck.md`
- Unlocks: `production/epics/engpass/story-030-integration-keine-verklemmung.md`
