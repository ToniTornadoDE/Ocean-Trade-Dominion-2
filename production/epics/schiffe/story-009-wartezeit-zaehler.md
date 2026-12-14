# Story 009: Zähler `wartezeit_kai_s` je Besitzer

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 20; Formulas: Wartezeit am Kai; AC-63)
**Requirement**: `TR-schiffe-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Je Besitzer führt das System drei ganze Zahlen: `wz_summe`, `wz_n` (eigene Schiffe im Zustand Wartet auf Kai) und `wz_t` (Sekunde der letzten Änderung). Tritt ein Schiff in Wartet auf Kai ein oder aus, gilt zuerst `wz_summe += wz_n · (t − wz_t)` und `wz_t = t`, danach ändert sich `wz_n` um 1. Der Zähler gehört zum Abschnitt und zur Prüfsumme und sinkt nie. Nachweis liest ihn.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Abschnitte); ADR-0005: Fachsystem-Modulvertrag (§2)
**ADR Decision Summary**: Zustandsabschnitte und ihre Felder gehen in Prüfsumme und Wertbaum, mit demselben Schreibcode; Werte sind ganzzahlig.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: GDScript-`int` ist 64 Bit mit Vorzeichen; der Wertebereich bis 2^63 − 1 genügt. Ein Überlauf von `wz_summe` ist praktisch unerreichbar, wird aber nicht geklemmt (Wert 0 bis 2^63 − 1 laut Formelbereich).

**Control Manifest Rules (this layer)**:
- Required: Zähler im Abschnitt, in der Prüfsumme
- Forbidden: Fließkomma
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-63** GIVEN S1 von Besitzer 1 tritt in T in Wartet auf Kai ein, S2 von Besitzer 1 in T + 100, S1 verlässt die Warteschlange in T + 400, WHEN in T + 1000 gelesen wird, THEN ist `wartezeit_kai_s` von Besitzer 1 gleich 1 300 (400 + 900), und ein Schiff von Besitzer 2 in der Warteschlange ändert den Wert nicht.
- [x] GIVEN dieselbe Folge, WHEN der Abschnitt geschrieben wird, THEN enthält er `wz_summe`, `wz_n`, `wz_t` je Besitzer, und die Prüfsumme ändert sich bei jeder Fortschreibung.
- [x] GIVEN eine beliebige Folge von Ein- und Austritten, WHEN `wartezeit_kai_s(b, t)` für wachsende t gelesen wird, THEN ist die Folge der Werte nicht fallend.

---

## Implementation Notes

- Die Formel `wartezeit_kai_s(b, t) = wz_summe_b + wz_n_b · (t − wz_t_b)` ist eine reine Lesefunktion. Das Lesen ändert nichts.
- Die Fortschreibung läuft in einer einzigen Methode, die jeder Zustandswechsel von und nach Wartet auf Kai ruft; kein anderer Code ändert die drei Werte.
- Die Lesesicht je Besitzer (Story 030) reicht den Wert nur durch.

---

## Out of Scope

- Story 008: Schreiben des Abschnitts
- Story 030: Lesesicht
- Nachweis: Auswertung des Zählers (eigenes Epic später)

---

## Files

- `src/systeme/schiffe/wartezeit_zaehler.gd`
- `tests/unit/schiffe/schiffe_wartezeit_zaehler_test.gd`
- `src/systeme/schiffe/schiffe_abschnitt.gd` (innere Klasse entfernt)
- `tests/unit/schiffe/schiffe_abschnitt_test.gd` (Verweis auf die neue Klasse)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_wartezeit_zaehler_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_wartezeit_zaehler_test.gd`, 5 Tests, grün

---

## Dependencies

- Depends on: `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`
- Unlocks: `story-016-ankunft-und-kai-anfrage.md`, `story-030-lesesicht.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 3/3 belegt
- AC-63: `test_ac63_beispiel_1300_und_fremder_besitzer`
- Abschnitt und Prüfsumme: `test_abschnitt_enthaelt_drei_werte_und_summe_aendert_sich` (Werte `[0, 1, 1, 700, 1, T+400]`, Prüfsumme je Schritt anders, Rundlauf), `test_lesen_aendert_nichts`, `test_kopie_ist_unabhaengig`
- Nicht fallend: `test_folge_ist_nicht_fallend`, `test_fehlaufrufe_aendern_nichts`

**Entscheidungen**: Der Zähler ist jetzt die globale Klasse `WartezeitZaehler` (Datei laut Story); die innere Klasse in `SchiffeAbschnitt` entfällt. Einzige Fortschreibung: `WartezeitZaehler.wechsel(zeit, +1/-1)`, aufgerufen über `eintritt`/`austritt`. Fehlaufrufe (Zeit vor `wz_t`, `wz_n` unter 0, Austritt ohne Zähler) ändern nichts und liefern false; der Aufrufer (Story 016 ff.) meldet sie über `Fachsystem.fehler_melden`. Lesen vor `wz_t` liefert `summe`.
**Offen**: keine Verdrahtung in die Zustandswechsel (Story 016, 019 u. a.); Lesesicht Story 030.

**Review Sprint 17, Teil C (2026-12-14)**: ADVISORY: `eintritt` und `austritt` liefern bei Fehlaufruf nur `false`; sie melden nichts an den FehlerPort. Der Aufrufer (schiffe/016) muss `fehler_melden` rufen und braucht dafür einen Test.
