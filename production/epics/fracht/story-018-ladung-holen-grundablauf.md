# Story 018: `ladung_holen`: Kandidaten und Ordnung

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 9; AC-28, AC-30, AC-40)
**Requirement**: `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut den Kern von `ladung_holen(hafen, linie, richtung, frei)`: Kandidaten sind wartende Ladungen am Hafen mit `besitzer` 0 oder dem Besitzer des Schiffs, deren Wegplan genau diese Linie und Richtung nennt. Sortiert wird nach `aelteste` (früheste `warten_seit`, dann kleinere Kennung); die Ladung wird als Posten (Kennung, Menge, Ausstiegshafen) übergeben, `besitzer` und `lade_hafen` werden gesetzt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Schiffe → Fracht `ladung_holen`)
**ADR Decision Summary**: Synchroner Fachaufruf mit Wirkung; Fehlaufrufe lassen den Zustand unverändert und zählen über `fehler_melden`. Posten tragen keine Tags.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur über `FrachtApi`; Rückgabe nur Werte
- Forbidden: Variadische Argumente; Tags im Posten
- Guardrail: `ladung_holen` erzeugt keine Ereignisse

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-28** GIVEN Netz `WP`, Hafen 1 mit den wartenden Ladungen A bis E der Tabelle (Kennungszähler 7), WHEN `SR-Double` in T für ein Schiff von Besitzer 1 `ladung_holen(1, L, hin, 50)` ruft, THEN kommen genau zwei Posten zurück ((A, 30 TEU, Ausstieg 3), ((Hafen 1, 7), 20 TEU, Ausstieg 2)); A und der fahrende Teil von B haben `besitzer` 1 und `hafen` 0; B bleibt mit 20 TEU wartend; der fahrende Teil von B hat `warten_seit` T − 500 und `lade_hafen` 1; C, D und E bleiben unverändert; der Kennungszähler von Hafen 1 ist 8, der Index n bleibt gleich.
- [x] **AC-30** GIVEN Netz `WP` mit wartender Ladung an Hafen 1, WHEN `ladung_holen` mit `frei` 0, mit Linie 99 (unbekannt) oder mit einer aufgelösten Linie kommt, THEN ist das Ergebnis jeweils eine leere Liste, und P ist gleich.
- [x] **AC-40** GIVEN zwei Welt-Ladungen mit gleicher `warten_seit` und Kennungen (Hafen 2, 4) und (Hafen 2, 6), WHEN `ladung_holen` 10 TEU frei hat, THEN fährt ein Teil von (Hafen 2, 4) zuerst.

---

## Implementation Notes

- Die Wahl „Beim Laden“ des Besitzers kommt über `lade_regeln` (Story 019); hier gilt der Standard `aelteste`.
- Das Teilen der letzten Ladung ist Teil dieser Story (AC-28 prüft es); Zählerregeln und Sonderfälle regelt Story 019.
- Der Test ruft über `SR-Double`; die Prüfung nutzt `ladung_anlegen` zum Aufbau.

---

## Out of Scope

- Story 019: `lade_regeln` von Engpass, Höchstmenge, Teilen mit Zähler des Ursprungshafens
- Story 027: Zusammenspiel mit dem echten Schiffe-System

---

## Files

- `src/systeme/fracht/fracht.gd`
- `src/systeme/fracht/laden.gd`
- `tests/unit/fracht/fracht_ladung_holen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ladung_holen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_ladung_holen_test.gd` (4 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/fracht/story-002-modulgeruest-und-api.md`, `production/epics/fracht/story-014-wegplan-rechnung.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`
- Unlocks: Stories 017, 019, 020, 027

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-28, AC-30, AC-40 durch `fracht_ladung_holen_test.gd`)
**Deviations**: Klassenname `FrachtLaden` statt `Laden` (`Laden` belegt `src/kern/laden.gd`); die Datei heißt wie in `## Files` `laden.gd`. Advisory: GDD AC-30 sagt nicht, ob Fehlaufrufe in E zählen; sie zählen hier nicht (Prüfsumme bleibt gleich).
**Test Evidence**: tests/unit/fracht/fracht_ladung_holen_test.gd
**Reviewed by**: self, no independent review (code-review-Phasen selbst ausgeführt, kein Engine-Helfer)
**Gesamtsuite**: Exit 100 durch fremde Tests der Schiffe-Bahn: `schiffe_zuteilen_ueberfuehrung_test.gd::test_ac14_hafen_4_k_ziel_3` und `simulationskern_fehler_melden_test.gd::test_architektur_scan_findet_keinen_eigenen_zaehler_ausser_bekannten` (`schiffe/schiffe_zuteilung.gd:46`).

## Calls beyond the design
- Posten-Kennung = `(kennung_quelle << 32) | (kennung_zaehler & 0xFFFFFFFF)` (`FrachtLaden.posten_kennung`); ADR und GDD nennen die Abbildung der zweiteiligen Kennung auf die eine Ganzzahl des Postens nicht. Story 020/021 müssen sie zurückrechnen. · kept 2026-12-14
- Besitzer des Schiffs = Besitzer der Linie aus der Lesesicht des Liniennetzes (die API trägt keinen Besitzer). · kept 2026-12-14
- Zähler eines geteilten Teils: Ursprungshafen = `kennung_quelle` der Ladung. · kept 2026-12-14
- Fehlaufrufe (frei < 1, unbekannte oder aufgelöste Linie) zählen nicht in E. · kept 2026-12-14
