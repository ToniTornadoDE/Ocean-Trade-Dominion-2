# Story 029: Integration: Umsteige-Bremse und zurückgegebene Ladung

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] **AC-21** GIVEN ein X-Schiff an Hafen 1 Richtung 2, frei 120, dort Welt-Ladung 1→4 60 TEU, 1→3 30, 1→2 30, WHEN mit w(2), w(3) = (599, 599), (600, 0), (0, 600) geladen wird, THEN lädt es 1→4, 1→3, 1→2 / nur 1→2 / 1→3, 1→2. 700 TEU Welt-Ladung an Hafen 2 und 700 TEU von Besitzer 2 an Hafen 3 ändern w nicht.
- [x] **AC-24** GIVEN 600 TEU von b über `ladung_zurueck` an Hafen 2, WHEN an Hafen 1 Welt-Ladung 1→4 laden soll, THEN bleibt sie liegen, und Hafen 2 meldet Umstieg. Enthält der Wegplan danach Hafen 2 nicht mehr, wird sie beim nächsten `ladung_holen` geladen.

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

**Status**: [x] Created, passes (4 Tests; Gesamtsuite 2826 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/engpass/story-027-integration-beim-laden-wahlen.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`, `production/epics/fracht/story-021-ladung-zurueck.md`
- Unlocks: `production/epics/engpass/story-030-integration-keine-verklemmung.md`

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (kein iPhone-Nachweis nötig)
**Deviations**: None. Advisory: Die echte Anbindung von `EngpassPaarSicht.Quelle.wartend_b` an die Fracht-Lesesicht steht noch aus (Engpass Story 019 offen); der Test bringt dafür eine eigene Quelle `FrachtQuelle` mit, die `Fracht.lesesicht(T).wartend_besitzer` liest.
**Test Evidence**: `tests/integration/engpass/engpass_bremse_test.gd` (AC-21: `test_ac21_599_599_laedt_alle_drei`, `test_ac21_600_0_laedt_nur_1_nach_2`, `test_ac21_0_600_laedt_1_nach_3_und_1_nach_2`; AC-24: `test_ac24_zurueck_bremst_bis_der_weg_hafen_2_meidet`)
**Reviewed by**: self, no independent review (/code-review als Phasen selbst gelesen und ausgeführt; kein Engine-Helfer gestartet: Engine review NOT ASSESSED)

## Calls beyond the design
- EG-Netz im Test aus Linien X = [1, 2], Y = [2, 3], Z = [3, 4] (Besitzer 1), Linien-IDs 1 bis 3; Welt-Ladung alt zu neu mit `warten_seit` T, T+1, T+2 (Wahl `aelteste`), `ladung_anlegen` als Seam · kept 2026-12-15
- AC-24 "Wegplan ohne Hafen 2": neue Linie W = [1, 3] (ID 4) wird nach der Bremse angelegt; danach lädt 1→4 60 TEU · kept 2026-12-15
- AC-24 "Hafen 2 meldet Umstieg": geprüft über `besitzer_sicht(1).engpaesse` mit Grund UMSTIEG · kept 2026-12-15
