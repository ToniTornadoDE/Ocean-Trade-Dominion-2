# Story 016: Bauwerkzeug, Umrissprüfung und Zerlegung in Strecken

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
**ADR Decision Summary**: Das Werkzeug prüft Land-Kollision offline. Dafür wird jeder Umriss in `segmente` Strecken je Kurvenstück zerlegt; ein Umriss, der nicht geschlossen ist oder sich selbst schneidet, bricht den Build ab und nennt die Landmasse.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless-Lauf; reine Geometrie in Double.

**Control Manifest Rules (this layer)**:
- Required: `segmente` aus `werkzeug.json`; Abbruch nennt die Landmasse.
- Forbidden: Geometrieprüfung auf dem Gerät.
- Guardrail: Feste Summations- und Zerlegungsreihenfolge, damit der Lauf deterministisch ist.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Edge Cases „Beim Bauen der Daten“, Formel Kartenlänge):*

- [x] Ein Umriss, dessen Endpunkt nicht auf dem Anfang liegt, bricht den Build ab und nennt die Landmasse; ein geschlossener Umriss besteht.
- [x] Ein Umriss, dessen Kanten sich außerhalb der Eckpunkte schneiden (Schleife), bricht den Build ab und nennt die Landmasse.
- [x] Ein Bogen wird in genau `segmente` Strecken zerlegt; die Summe der Streckenlängen ergibt dieselbe Kartenlänge wie Story 014.

---

## Implementation Notes

*Aus GDD Edge Cases:*

`tools/weltdaten/umriss.gd` mit `zerlegen(kurve, segmente)` und `umriss_pruefen(umriss)`. Die Fixture `K` (Landmasse von (100,100) bis (200,500) mit Häfen 1 (100,200), 2 (100,400), 3 (50,300), 4 (250,300)) wird hier in `tests/fixtures/weltdaten/geometrie_k.gd` angelegt und von Story 017 weiterverwendet. Was über den Kartenrand reicht, schließt außerhalb des Bildes (GDD Feldtabelle).

---

## Out of Scope

- Story 017: Prüfung der Bögen gegen das Land.

---

## Files

- `tools/weltdaten/umriss.gd`
- `tests/fixtures/weltdaten/geometrie_k.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_umriss_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_umriss_test.gd` — must exist and pass

**Status**: [x] Created, 13 Tests grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-014-bau-kartenlaenge-startwert.md`
- Unlocks: `production/epics/weltdaten/story-017-bau-land-kollision.md`

---

## Completion Notes

**Completed**: 2026-12-13 | **Suite**: `tools/ci/run-tests.sh` Exit 0 (780 Fälle)

- AC 1: `test_geschlossener_umriss_besteht`, `test_offener_umriss_bricht_ab_und_nennt_landmasse`, `test_luecke_zwischen_stuecken_bricht_ab`.
- AC 2: `test_schleife_bricht_ab_und_nennt_landmasse` (+ Berührung, Rückfaltung, gekrümmter Umriss besteht).
- AC 3: `test_bogen_wird_in_genau_segmente_strecken_zerlegt`, `test_streckensumme_ist_die_kartenlaenge` (exakt gleich `Geometrie.roh_laenge`, 6710).
- Entscheidungen: Umriss = Dictionary `name` + `stuecke` (Kurvenstücke `Array[Vector2i]` [A,K,B]); gerade Kante = K in der Mitte; `zerlegen` liefert flaches `PackedFloat64Array` (Double); `punktzug(umriss, segmente)` für Story 017; Fehler als `Array[String]` mit Landmasse (wie `NamePruefung`); Berührung und Rückfaltung zählen als Selbstschnitt; Nullstrecken werden übersprungen.
- Fixture `GeometrieK` (`tests/fixtures/weltdaten/geometrie_k.gd`): Rechteck (100,100)-(200,500), Häfen 1-4 als Konstanten und `haefen()`.
- Offen: keine. `werkzeug.json` und `werkzeug_konstanten.gd` unverändert.

**Unabhängiges Review (2026-12-13)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES. Geprüft: Streckensumme (`Umriss.laenge`) und `Geometrie.roh_laenge` rechnen mit derselben Formel und Summationsreihenfolge, also bitgleich; nur `float` (Double in GDScript), `PackedFloat64Array`, `Vector2i`, kein `Vector2`. Behoben: (1) Ein Umriss, dessen Punkte alle zusammenfallen, bestand die Prüfung; jetzt Fehler "ohne Ausdehnung". (2) `umriss_pruefen` war länger als 40 Zeilen; aufgeteilt in `_pruefe_aufbau`, `_pruefe_verbindung`, `_ohne_ausdehnung`. (3) Drei Tests ergänzt: kollineare Überlappung nicht benachbarter Kanten, Berührung im Endpunkt, Umriss ohne Ausdehnung. 16 Tests grün.
**Offen (ADVISORY)**: Die Selbstschnitt-Prüfung vergleicht Double-Werte exakt auf 0. Das ist für Punkte auf dem Raster t = i/2^k (segmente 64) exakt; bei einer `segmente`-Zahl, die keine Zweierpotenz ist, können Rundungsreste eine Berührung oder Rückfaltung auf gekrümmten Bögen übersehen. `werkzeug.json` ist nicht angefasst (Story 015 parallel); wer `segmente` ändert, muss die Prüfung neu belegen. `GeometrieK.gerade` liegt bei ungerader Koordinatensumme durch die Ganzzahldivision knapp neben der Strecke (alle Fixtures nutzen gerade Werte).
