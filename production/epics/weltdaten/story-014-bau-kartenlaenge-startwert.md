# Story 014: Bauwerkzeug, Kartenlänge und Startwert einer Distanz

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Das Bauwerkzeug ist headless GDScript unter `tools/weltdaten/`, nutzt denselben Parser, Kodierer und Abdruck-Code wie der Lader, hält seine Konstanten in `tools/weltdaten/werkzeug.json` (gehören zu keiner Datenklasse) und läuft nie auf dem Gerät.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Aufruf mit dem Binärprogramm aus `.godot-sdk/` im Modus `--headless --script`. Fließkomma ist im Werkzeug zulässig (IEEE-754-Double, nur `+ − × /` und `sqrt`, feste Summationsreihenfolge).

**Control Manifest Rules (this layer)**:
- Required: Konstanten (`segmente`, `toleranz_pm`, `sm_je_dp` und weitere) aus `werkzeug.json`; Testpfad `tests/unit/weltdaten_bau/`.
- Forbidden: Geometrieprüfungen auf dem Gerät; Werkzeug-Konstanten als Zahlen im Code.
- Guardrail: `tools/` ist vom Export ausgeschlossen.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Formeln Kartenlänge und Startwert, AC-01, AC-04):*

- [x] A (192, 102), K (160, 120), B (175, 160) ergibt `kartenlaenge` 6710; mit K = A ist der Bogen gerade und es ergibt sich die Sehne 6044.
- [x] Die Länge eines Pfads aus zwei Bögen ist die Summe der Bogenlängen, gerundet als `floor(x + 0,5)` nach der Summe.
- [x] Aus den Längen 6710 und 11650 ergibt `distanz_start` 67 und 117, jeweils im Toleranzband.

---

## Implementation Notes

*Aus GDD Formeln und ADR-0004 Abschnitt 7:*

`tools/weltdaten/geometrie.gd` (reine Funktionen) mit `kartenlaenge(boegen, segmente)` und `distanz_start(kartenlaenge, sm_je_dp)`. Die Formel `distanz_start` steht in den Formeln des GDD (Abschnitt „Startwert einer Distanz“); der Entwickler liest sie dort, bevor er `sm_je_dp` und die Rundung festlegt. `werkzeug.json` legt diese Story mit den Konstanten an, die sie braucht, und die späteren Stories ergänzen ihre eigenen.

---

## Out of Scope

- Story 015: Toleranzband und Dreiecksregel.
- Story 016 und 017: Land und Umriss.

---

## Files

- `tools/weltdaten/geometrie.gd`
- `tools/weltdaten/werkzeug.json`
- `tools/weltdaten/werkzeug_konstanten.gd` (neu, liest `werkzeug.json`)
- `tests/unit/weltdaten_bau/weltdaten_bau_kartenlaenge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_kartenlaenge_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-015-bau-toleranzband-dreiecksregel.md`, `production/epics/weltdaten/story-016-bau-umriss-segmentierung.md`, `production/epics/weltdaten/story-018-bau-bogenzahl-knick-ueberlauf.md`, `production/epics/weltdaten/story-019-bau-hafenabstand-referenzraum.md`

---

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (AC-01 `test_kartenlaenge_beispielbogen`, `test_kartenlaenge_gerader_bogen_ist_sehne`; AC 2 `test_pfad_aus_zwei_boegen_ist_summe`, `test_pfad_rundet_nach_der_summe`, `test_rundung_halbe_aufwaerts`; AC-04 `test_distanz_start_beispiele_im_band`, `test_distanz_start_halbe_aufwaerts`)
**Deviations**: Guardrail `tools/` vom Export ausgeschlossen: erfüllt, `export_presets.cfg` führt `tools/*` im `exclude_filter` (Commit c3f6d4aa). ADVISORY: `WerkzeugKonstanten.gueltig()` hält die Obergrenze 300 für `toleranz_pm` als Literal im Code; sie gehört mit Story 015 in `werkzeug.json` oder eine benannte Konstante. ADVISORY: `boegen` ist ein untypisiertes `Array` aus `Array[Vector2i]` (GDScript kennt keine verschachtelten typisierten Arrays).
**Test Evidence**: `tests/unit/weltdaten_bau/weltdaten_bau_kartenlaenge_test.gd`, Suite Exit 0
**Reviewed by**: lead-programmer, unabhängiges Review nach SKILL.md (APPROVED WITH SUGGESTIONS); kein Engine-Helfer

## Calls beyond the design
- `WerkzeugKonstanten` (`tools/weltdaten/werkzeug_konstanten.gd`) als Leser von `werkzeug.json`, damit Konstanten nie als Zahlen im Code stehen · kept 2026-12-13
- `sm_je_dp` und `segmente` sind Parameter der reinen Funktionen, nicht fest verdrahtet · kept 2026-12-13
- `distanz_start` nutzt `Festkomma.rund_div` aus dem Kern (Halbe von null weg, bei positiven Werten aufwärts); nur Ergebnis des Formelteils, Runden auf 5 und Dreiecksregel gehören Story 015 und der Handarbeit · kept 2026-12-13
- Bögen als `Array[Vector2i]` [A, K, B] mit Skalar-Double-Rechnung, nicht `Vector2` (Single-Präzision) · kept 2026-12-13
- `segmente` unter 1 liefert 0 mit `push_error` · kept 2026-12-13
- Das Band im Test ist inline gerechnet; die Band-Funktion bringt Story 015 · kept 2026-12-13
