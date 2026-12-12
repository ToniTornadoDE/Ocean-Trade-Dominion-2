# Story 005: Datenmodell Schiff, Posten, Zustand und Reise

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 1, 17, 18; States and Transitions; Edge Cases „`kapazitaet` sinkt“)
**Requirement**: `TR-schiffe-001`, `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Schiff ist ein Stammobjekt mit allen Feldern aus Regel 1, ohne Tag-Liste. Ein Posten besteht aus Kennung, Menge in TEU und Ausstiegshafen. Eine Reise ist ein Bewegungsobjekt, dessen Kennung aus der `quelle` des Schiffs und einem Zähler je Schiff besteht. Diese Story legt nur die Datentypen und die einfache Ladungsrechnung an.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Zustandsabschnitt, §10 Tag-Listen entfallen)
**ADR Decision Summary**: Fachsysteme tragen, kopieren und geben keine Tags zurück; Listen von Stammobjekten liegen aufsteigend nach `quelle`. Die Zustandsfelder stehen in einer im Code dokumentierten festen Reihenfolge.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand in Packed-Arrays wird nie über einen Setter beobachtet (seit 4.7 läuft der Setter beim Schreiben eines Elements nicht mehr). Änderungsverfolgung steht in ausdrücklichen Methoden.

**Control Manifest Rules (this layer)**:
- Required: Stammobjekte aufsteigend nach `quelle`
- Forbidden: Kein Fachsystem trägt, kopiert oder gibt Tags zurück
- Guardrail: Keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md` (Regeln 1, 17, 18, AC-7 Feldteil, AC-34):*

- [ ] GIVEN ein neu erzeugtes Schiff, WHEN seine Felder gelesen werden, THEN hat es `quelle`, `besitzer`, `klasse`, `linie` 0, `hafen`, `richtung`, `abschnitt`, `zustand` Unzugeteilt, `t_start`, `t_ankunft`, `t_abfahrt`, `planungsnummer` 0, `ausscheidend` falsch und keine Posten, und es hat kein Feld für Tags.
- [ ] GIVEN die sechs Zustände Unzugeteilt, Überführung, Fährt, Wartet auf Kai, Am Kai und Wartet auf Abfahrt, WHEN sie als Aufzählung geprüft werden, THEN gibt es genau diese sechs, und der Wert „Am Kai“ ist der einzige mit Kai.
- [ ] **AC-34 (Teil)** GIVEN ein Schiff mit 110 TEU an Bord und `kapazitaet` 100, WHEN `frei` gelesen wird, THEN ist es 0 (`max(0, kapazitaet − Ladung)`) und alle Posten bleiben an Bord; nach dem Löschen von 60 TEU ist `frei` 50.

---

## Implementation Notes

- Klassen: `Schiff`, `Posten`, `SchiffZustand` (Aufzählung), `ReiseKennung` (Wert aus `quelle` und Zähler). Ganzzahlen nur.
- Der Reisezähler je Schiff beginnt bei 0 und zählt jede Reise und jede Überführung einzeln hoch; er ist 32 Bit breit (2^32 Reisen je Schiff). Was bei Erschöpfung geschieht, regelt Story 020.
- `ladung_teu` ist die Summe der Mengen der Posten. Die Summe überschreitet `kapazitaet` nie; einzige Ausnahme ist die gesunkene `kapazitaet` (Edge Case).

---

## Out of Scope

- Story 008: Schreiben und Lesen des Zustandsabschnitts
- Story 010: Anlegen neuer Schiffe
- Story 018: Prüfung gelieferter Posten gegen `frei`

---

## Files

- `src/systeme/schiffe/schiff.gd`
- `src/systeme/schiffe/posten.gd`
- `src/systeme/schiffe/schiff_zustand.gd`
- `src/systeme/schiffe/reise_kennung.gd`
- `tests/unit/schiffe/schiffe_datenmodell_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_datenmodell_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: Epic `simulationskern` (Besitzer und `quelle`, Stammobjekt-Regeln)
- Unlocks: `story-007-modulhuelle-api-und-anmeldung.md`, `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-010-schiff-anlegen.md`
