# Story 013: `abfahrt_erfolgt` und das Fenster `abstaende`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rule 8; Formulas `ist_abstand`; Edge Cases „Reservieren“)
**Requirement**: `TR-liniennetz-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim tatsächlichen Ablegen ruft Schiffe und Reisen `abfahrt_erfolgt(linie, richtung)`. Das trägt den Abstand zur vorigen gefahrenen Abfahrt in `abstaende` ein, sofern diese nicht vor `takt_seit` liegt, und setzt `letzte_gefahren` auf die Spielzeit. Diese Story baut den Aufruf, das Gleitfenster mit Länge N und `ist_abstand_s`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Direkte synchrone Aufrufe von Schiffe an Liniennetz; Fehlaufrufe lassen den Zustand unverändert und zählen in E.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `rund_div` des Kerns rundet Halbe von null weg; GDScript-Ganzzahldivision schneidet ab und darf hier nicht direkt verwendet werden.

**Control Manifest Rules (this layer)**:
- Required: Rundung nur über `rund_div` des Kerns
- Forbidden: `float`, `Time`, Packed-Array-Setter als Beobachtung
- Guardrail: Der Aufruf berührt ein Fenster mit höchstens N Einträgen (AC-65)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-11** GIVEN eine Reservierung mit Ergebnis 1794121600 und `letzte_gefahren` −1, WHEN bei 1794121600 `abfahrt_erfolgt` läuft, THEN ist `letzte_gefahren` dieser Richtung 1794121600, `letzte_abfahrt` und die andere Richtung bleiben unverändert und `abstaende` bleibt leer. WHEN danach bei 1794143200 erneut `abfahrt_erfolgt` läuft, THEN erhält `abstaende` dieser Richtung 21600.
- [x] **AC-21** GIVEN `abfahrt_erfolgt` bei 1794000000, 1794021600, 1794043200, 1794086400, 1794108000, 1794129600, 1794151200, WHEN `ist_abstand_s` rechnet, THEN ist die Summe 151200 und das Ergebnis 25200.
- [x] **AC-22** GIVEN das Fenster aus AC-21, WHEN bei 1794181200 `abfahrt_erfolgt` läuft, THEN fällt der älteste Wert heraus, das Fenster ist 21600, 43200, 21600, 21600, 21600, 30000 und das Ergebnis 26600.
- [x] **AC-23** GIVEN das Fenster [21600, 21601] beziehungsweise ein leeres Fenster, WHEN `ist_abstand_s` rechnet, THEN ist das Ergebnis 21601 beziehungsweise `KEINE`.
- [x] **AC-38 (Teil `abfahrt_erfolgt`)** GIVEN eine unbekannte und eine aufgelöste Linie, WHEN `abfahrt_erfolgt` läuft, THEN ändert sich nichts und E steigt je Aufruf um 1.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus liniennetz/012) `LiniennetzAbschnitt` lehnt beim Laden einen Zähler `abfahrt` außerhalb 0 bis 2^32 als ungültigen Abschnitt ab; belegt mit einem Stand je Grenzwert und einem außerhalb.

---

## Implementation Notes

*Aus den Formeln der GDD:*

- Ein Abstand wird nur eingetragen, wenn eine vorige gefahrene Abfahrt existiert und `letzte_gefahren_vorher ≥ takt_seit` gilt; die Sonderfälle um die Kommandosekunde prüft Story 014 (AC-88).
- `ist_abstand_s = rund_div(summe, anzahl)` für `anzahl ≥ 1`, sonst `KEINE`. Die Länge N kommt aus den Regeldaten (`abstaende_fenster`).
- Der Wert dient nur der Anzeige und nie als Eingabe der Zeitrechnung.
- Fenster als `Array[int]` mit `push_back` und `pop_front`, keine Beobachtung über Setter.

---

## Out of Scope

- Story 014: `takt_seit` und das Leeren der Fenster
- Story 019 und 020: Urteil `lage` aus den Fenstern
- Story 022: Ausgabe `ist_abstand_h` in der Lesesicht

---

## Files

- `src/systeme/liniennetz/abfahrt/abfahrt_gefahren.gd`
- `src/systeme/liniennetz/abfahrt/abstands_fenster.gd`
- `tests/unit/liniennetz/liniennetz_abfahrt_erfolgt_test.gd`
- `src/systeme/liniennetz/liniennetz.gd` (API `abfahrt_erfolgt`, `ist_abstand_s`)
- `src/systeme/liniennetz/liniennetz_abschnitt.gd` (AC-B1)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_abfahrt_erfolgt_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (`rund_div`)
- Unlocks: `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`, `production/epics/liniennetz/story-019-lage-fensterurteil.md`, `production/epics/liniennetz/story-023-konstante-kosten-der-aufrufe.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `rund_div` liefert Kern-Story 002. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14
- Alle AC belegt in `tests/unit/liniennetz/liniennetz_abfahrt_erfolgt_test.gd` (AC-11, AC-21, AC-22, AC-23, AC-38, AC-B1 je Grenzwert: 0, 2^32, 2^32+1, -1).
- Entscheidung: Der Bereich des Zählers beim Laden ist 0 bis 2^32 einschließlich (2^32 = `AbfahrtKennung.ZAEHLER_ERSCHOEPFT`, der Zustand nach der letzten Vergabe).
- Entscheidung: `ist_abstand_s(linie, richtung)` liegt als Methode auf `Liniennetz` (nicht in `LiniennetzApi`, deren Datei außerhalb der Bahn liegt); Rundung über `Festkomma.rund_div` mit dem Zähler des FehlerPort.
- Gesamtsuite: nur `simulationskern_architektur_scan_test` rot, Ursache fremd: `src/systeme/fracht/ereignisse/nachfrage_wandel.gd` (Bahn F) nutzt den Bezeichner `tags`.
- Grenze: `takt_seit`-Sonderfälle um die Kommandosekunde bleiben Story 014 (AC-88).
