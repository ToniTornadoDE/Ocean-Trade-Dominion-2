# Story 003: Bezugsklasse einer Linie für die Planung

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Folgen für die Planung, Bezugsklasse)
**Requirement**: `TR-schiffe-???` (kein Registry-Eintrag nennt die Bezugsklasse; Schnittstelle zu `TR-liniennetz-*`, im Bericht als offener Punkt geführt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liniennetz und Takt rechnet `schiffe_bedarf` und die Stundenmarken mit `halt_s` und `reise_s` einer Klasse. Diese Story legt fest, welche Klasse das ist: die Klasse mit den meisten zugeteilten Schiffen der Linie, bei Gleichstand die mit der kleineren `geschwindigkeit`, ohne Schiffe oder für eine noch nicht angelegte Linie der Küstenfrachter.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (Lesesichten, §3; Lesewege, §7)
**ADR Decision Summary**: Berechnete Lesesichten ohne Zustand sind reine Funktionen des Snapshots: gleiche Eingabe, gleiche Antwort, keine Wirkung auf Zähler oder Fehlerzähler.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Lesesichten enthalten nur Werte oder tiefe Kopien (`duplicate(true)`); ein flaches `duplicate()` auf verschachtelten Werten ist verboten.

**Control Manifest Rules (this layer)**:
- Required: Berechnete Lesesichten sind reine Funktionen des Snapshots
- Forbidden: Kein Fachsystem nennt eine konkrete Klasse eines anderen Fachsystems
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-6** (Bezugsklasse belegt; der Wertteil `umlauf_s`/Bedarf ist nach schiffe/035 AC-B1 verschoben) GIVEN eine Linie mit einem Abschnitt von 670 sm und `takt_s` 21600, WHEN die Bezugsklasse bestimmt wird, THEN ist sie bei 2 K und 1 H zugeteilten Schiffen K (`umlauf_s` 204840, Bedarf 10), bei 1 K und 2 H ist sie H (`umlauf_s` 140000, Bedarf 7), bei 1 K und 1 H ist sie K (kleinere `geschwindigkeit`), und ohne Schiffe oder für eine noch nicht angelegte Linie ist sie K.
- [x] GIVEN ein ausscheidendes Schiff einer Klasse, WHEN die Bezugsklasse bestimmt wird, THEN zählt es nicht mit (ausscheidende Schiffe zählen nicht in `schiffe_zugeteilt`, Regel 4).

---

## Implementation Notes

- Die Funktion bekommt die Zahl der zugeteilten Schiffe je Klasse als Eingabe und die Klassen mit ihrer `geschwindigkeit` aus der Weltdaten-Lesesicht; sie liest keinen Schiffszustand selbst.
- `schiffe_bedarf` rechnet Liniennetz und Takt. `umlauf_s` liefert Schiffe und Reisen über den Port `UmlaufQuelle` des Liniennetzes (Story 035); die Werte 204840 und 140000 in AC-6 prüft dieser Test mit der Formel aus Story 002 und der Quelle aus Story 035.
- Der Küstenfrachter ist die Klasse mit der kleinsten `geschwindigkeit`; der Code nennt sie nicht über eine Kennung, sondern wählt per kleinster `geschwindigkeit` aus den Weltdaten.

---

## Out of Scope

- Story 002: `reise_s` und `halt_s`
- Story 035: die Umlaufquelle `umlauf_s` für Liniennetz und Takt
- Epic `liniennetz`: `schiffe_bedarf` und die Stundenmarken

---

## Files

- `src/systeme/schiffe/bezugsklasse.gd`
- `tests/unit/schiffe/schiffe_bezugsklasse_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_bezugsklasse_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_bezugsklasse_test.gd` besteht (9 Tests, Suite 1271/1271, Exit 0)

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`; `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/weltdaten/story-007-welt-leser.md` (Klassen und `geschwindigkeit`)
- Unlocks: `story-035-umlauf-quelle-fuer-liniennetz.md`; Epic `liniennetz` (liest die Bezugsklasse)
- Vermerk 2026-12-13 (producer, Planung Sprint 10): Die Abhängigkeit auf das ganze Epic `weltdaten` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Story liest „die Klassen mit ihrer `geschwindigkeit` aus der Weltdaten-Lesesicht“ (Implementation Notes). Das Feld `geschwindigkeit` mit Bereich 300 bis 3000 legt Weltdaten-Story 006 fest, den Zusatzleser `klassen()` Weltdaten-Story 007. Die Epic-Kante hielt die Story hinter den Blocked- und Gerätestories des Epics (`weltdaten/story-011`, `023` bis `026`) gesperrt. Muster: Commit c5a6a5ba.

---

## Completion Notes

**Stand 2026-12-13** (Entwickler, vor der Koordinator-Entscheidung unten): Bezugsklasse umgesetzt und getestet; offen bleibt der Teil von AC-6 mit `umlauf_s` 204840/140000 und Bedarf 10/7, weil er die Umlaufquelle aus Story 035 braucht (Story 035 hängt an dieser Story).

- `Bezugsklasse.bestimmen(welt: WeltLeser, zugeteilt: Dictionary[int, int]) -> int`: meiste Schiffe, bei Gleichstand kleinere `geschwindigkeit`, dann kleinere Kennung. Ohne Schiffe entscheidet allein die kleinste `geschwindigkeit` (Küstenfrachter), keine Kennung im Code. Keine Klassen: `Bezugsklasse.KEINE` (0).
- `Bezugsklasse.zaehlen(schiffe, linie, kennung_von)`: zählt je Klasse, ohne ausscheidende Schiffe und ohne andere Linien.
- Entscheidung: `Schiff.klasse` ist ein `StringName`, die Weltdaten führen Klassen als Ganzzahl-Kennung; `zaehlen` bekommt deshalb einen Callable für die Abbildung. Mapping Name zu Kennung gehört an die Aufrufstelle (Liniennetz/Takt).
- Offen: Requirement `TR-schiffe-???` hat keinen Registry-Eintrag. Das `umlauf_s`-Gegenstück in Story 035 nachholen.

Koordinator 2026-12-13: Der Wertteil von AC-6 (`umlauf_s` 204840/140000, Bedarf 10/7) braucht die Umlaufquelle aus schiffe/035, und 035 hängt an dieser Story. Damit kein versteckter Zyklus entsteht, ist dieser Teil als AC-B1 nach schiffe/035 verschoben. Die Bezugsklasse selbst ist durch 9 Tests belegt; Status Complete.
