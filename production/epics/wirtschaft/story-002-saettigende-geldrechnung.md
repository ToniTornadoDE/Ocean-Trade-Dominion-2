# Story 002: Sättigende Geldrechnung und Fehlerzähler-Senke

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas, Absatz „Geld“; Edge Cases „Wenn eine Summe 2^63−1 erreicht“)
**Requirement**: `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Summen in Konto, Hauptbuch und Summe seit Spielbeginn sättigen bei ±(2^63−1) und erhöhen den Fehlerzähler. Diese Story baut die eine Funktion, die alle späteren Stories für Additionen und Subtraktionen von Geld nutzen, und die schmale Senke, über die sie den Fehler meldet. GDScript-Ganzzahlen laufen bei Überlauf stillschweigend um; die Prüfung geschieht deshalb vor der Rechnung.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (int64 ohne Bitverlust); ADR-0005: Fachsystem-Modulvertrag (§13 Fehlerzähler)
**ADR Decision Summary**: int64-Werte bis 2^63−1 kommen im Zustand vor und dürfen nie eine JS-Zahl durchlaufen. Fehlaufrufe lassen den Zustand stehen und erhöhen E über die einzige Methode `Kern.fehler_melden(art, schluessel)`.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `int` ist in GDScript 64 Bit und läuft beim Überlauf um, ohne zu melden. Das Verhalten am Rand ist am Build 4.7.2 zu prüfen, nicht aus dem Gedächtnis anzunehmen.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe melden über `Kern.fehler_melden(art, schluessel)`; kein eigener Zähler
- Forbidden: Fließkomma; Geld über eine JS-Zahl
- Guardrail: Die CI prüft E einzeln

---

## Acceptance Criteria

*Aus GDD `design/gdd/wirtschaft-und-abrechnung.md` (Formulas „Geld“; AC-34 prüft die Sättigung im Stichtag, Story 015). Das GDD hat für die Funktion allein keine eigene AC-Nummer:*

- [ ] GIVEN a = 2^63−1−100 und b = 1 000, WHEN `geld_addieren(a, b, senke)` rechnet, THEN ist das Ergebnis 2^63−1, und die Senke zählt genau 1 Fehler.
- [ ] GIVEN a = −(2^63−1)+100 und b = −1 000, WHEN gerechnet wird, THEN ist das Ergebnis −(2^63−1), und die Senke zählt genau 1 Fehler.
- [ ] GIVEN a = 2^63−1−100 und b = 100, WHEN gerechnet wird, THEN ist das Ergebnis genau 2^63−1, und die Senke zählt 0 Fehler (die Grenze selbst ist gültig).
- [ ] GIVEN zwei Werte, deren Summe in GDScript umliefe (2^63−1 und 1), WHEN gerechnet wird, THEN liefert die Funktion 2^63−1 und kein negatives Ergebnis.

---

## Implementation Notes

- Klasse `GeldRechnung` mit statischen reinen Funktionen in `src/systeme/wirtschaft/geld_rechnung.gd`; die Fehlersenke ist ein `Callable` oder ein kleines Objekt `FehlerSenke`, das Wirtschaft später an `Kern.fehler_melden` bindet. So braucht der Test keinen Kern.
- Die Prüfung vergleicht gegen die Grenze, bevor sie addiert (`b > 0 and a > MAX - b`), nie nach der Addition.
- Subtraktion ist Addition des Gegenwerts; −(2^63−1) ist die untere Grenze, nicht −2^63.
- Alle Divisionen laufen über `rund_div` des Kerns (Epic `simulationskern`, Story 002); diese Story baut nur Addition und Subtraktion.

---

## Out of Scope

- Story 015: Sättigung der Kasse und der Summe seit Spielbeginn im Stichtag (AC-34)
- Story 003 bis 005: Formeln

---

## Files

- `src/systeme/wirtschaft/geld_rechnung.gd`
- `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_geld_rechnung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-002-festkomma-arithmetik.md`
- Unlocks: `production/epics/wirtschaft/story-006-datenmodell-konto-und-hauptbuch.md`, `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`
