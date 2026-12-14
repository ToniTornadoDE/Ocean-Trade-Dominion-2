# Story 019: `ladung_holen`: `lade_regeln` und Teilen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 5 und 9; AC-29, AC-39)
**Requirement**: `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story schließt `ladung_holen` ab: Vor der Auswahl ruft Fracht `lade_regeln(besitzer, hafen)` von Engpass ab (Umsteige-Bremse, Wahl „Beim Laden“, Höchstmenge `kurz_teu`). Ein Teil einer geteilten Ladung nimmt die Kennung aus dem Zähler des Ursprungshafens. Ladung ohne Weg wartet und zählt zum Deckel.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Fracht → Engpass `lade_regeln`, lesend)
**ADR Decision Summary**: Fracht darf `lade_regeln` über die `EngpassApi` lesend rufen; mehr als die Matrix erlaubt ist verboten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: `EngpassApi` per Konstruktor; Aufruf lesend und wirkungsfrei
- Forbidden: konkrete Klasse von Engpass
- Guardrail: Ein Aufruf von `lade_regeln` je `ladung_holen`

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-29** GIVEN eine Ladung mit `herkunft` 1, die an Hafen 3 wartet (Kennung (Hafen 1, 5), 50 TEU, Ziel 5, `besitzer` 1), Kennungszähler Hafen 1 bei 9 und Hafen 3 bei 4, WHEN `ladung_holen(3, M, hin, 30)` für Besitzer 1 ruft, THEN fährt ein Teil mit Kennung (Hafen 1, 9) und 30 TEU; die Zähler sind danach Hafen 1 bei 10 und Hafen 3 bei 4; die beiden Teile werden nie wieder zusammengeführt.
- [x] **AC-39** GIVEN `WP` ohne Linien, Hafen 2 mit zwei Welt-Ladungen nach 3 (40 TEU, `warten_seit` T − 5000; 20 TEU, T − 100), WHEN zuerst geprüft wird, THEN zählen beide 60 TEU zum Deckel von 2→3 und die Lesesicht meldet für Besitzer 1 „kein Weg“; nach dem Anlegen von L fährt bei `ladung_holen(2, L, hin, 40)` die ältere Ladung ganz und die jüngere wartet.
- [x] Ein `EngpassApi`-Double liefert Streichen, Ladefolge und Höchstmenge; `ladung_holen` füllt bis `min(frei, Höchstmenge)` und streicht Welt-Ladung, deren Weg über einen gebremsten Umsteigehafen führt (Verhalten von `lade_regeln` selbst prüft Epic `engpass`).

---

## Implementation Notes

- Der Test nutzt ein Double für `lade_regeln`, weil das GDD keines nennt; die Wahl des Doubles ist ein offener Punkt des Epics (Epic `engpass` liefert die echte Schnittstelle).
- Ein Standardwert des Doubles entspricht „keine Bremse, `aelteste`, `frei`“.

---

## Out of Scope

- Story 018: Kandidaten und Ordnung
- Epic `engpass`: Inhalt von `lade_regeln`

---

## Files

- `src/systeme/fracht/laden.gd`
- `tests/integration/fracht/fracht_ladung_holen_regeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_ladung_holen_regeln_test.gd` OR playtest doc

**Status**: [x] Created, 7 Tests grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-018-ladung-holen-grundablauf.md`; `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi` mit `lade_regeln`; Fracht testet gegen ihr eigenes Double)
- Unlocks: `production/epics/fracht/story-027-integration-laden-teilen-rueckgabe.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

---

## Completion Notes (Stand 2026-12-14, Status In Progress)
**Umgesetzt**: `FrachtLaden.holen` nimmt `LadeRegeln` (Bremse, Wahl `aelteste`/`direkt`, Höchstmenge); `Fracht.Aufrufe.ladung_holen` ruft `lade_regeln` genau einmal nach der Prüfung. `Fracht.apis_verdrahten` holt die `EngpassApi`, `engpass_setzen` ist die Test-Naht.
**Belege**: `tests/integration/fracht/fracht_ladung_holen_regeln_test.gd` (7 Tests): AC-29, AC-39 (Ladeteil), Höchstmenge, Bremse, `direkt`, ein Aufruf je Holen.
**Offen**: AC-39 „Lesesicht meldet kein Weg“ ist nur über `wegplan_lesen(1).erste_linie(2, 3) == null` belegt; die Lesesicht kommt mit Story 022/023. Story schließt danach.
**Eigene Entscheidungen**: `wertvoll` fällt auf `aelteste` zurück (`wert_ersatz` fehlt in `EngpassApi`, Engpass Story 018). `umstieg_grenze_teu` unter 1 heißt keine Bremse. `EngpassApi` kommt über den Hook `apis_verdrahten` (ADR-0005 Nachtrag 2026-12-12), nicht per Konstruktor wie im Manifest der Story. Drei Fracht-Integrationstests melden nun `EngpassDouble` an, weil der Kern den Start ohne angemeldete `EngpassApi` abbricht.

## Abschluss 2026-12-15
AC-39 (Lesesicht-Teil „kein Weg“) belegt durch `tests/unit/fracht/fracht_lesesicht_wegplan_test.gd::test_ac39_ohne_linien_kein_weg_und_mengen_bleiben` (Story 023). Alle ACs abgehakt, Status Complete.
