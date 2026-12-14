# Story 012: Auswahl der Schiffe beim Erhöhen der Schiffszahl

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 4; AC-13)
**Requirement**: `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei höherem Soll holt das System zuerst ausscheidende Schiffe dieser Linie zurück, nach aufsteigender `quelle`. Danach folgen unzugeteilte Schiffe desselben Besitzers, geordnet nach der kürzesten Distanz zum näheren Wendehafen (zum eigenen Hafen 0), bei Gleichstand nach aufsteigender `quelle`. Diese Story baut die Auswahl als reine Funktion; sie ändert keinen Zustand.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 berechnete Lesesichten, §4)
**ADR Decision Summary**: Berechnete Auswahlen sind reine Funktionen des Zustands; gleiche Eingabe, gleiche Antwort, keine Wirkung auf Zähler, Zufallsindex oder Fehlerzähler. Die Reihenfolge ist deterministisch und nutzt nie `Dictionary`-Durchlauf.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Sortieren mit einem stabilen Vergleich über Distanz und `quelle`; kein Vertrauen auf die Einfügereihenfolge eines `Dictionary`.

**Control Manifest Rules (this layer)**:
- Required: Feste Reihenfolge, Gleichstand nach aufsteigender `quelle`
- Forbidden: `Dictionary`-Iteration für die Reihenfolge; Zufall
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-13 (Teil 1)** GIVEN L ohne Schiffe und unzugeteilt S1 an Hafen 4 (näherer Wendehafen 150 sm), S2 an 5 (150), S3 an 6 (60), S4 an 1 (0), S5 an 2 (100), WHEN `soll` 1 bis 5 in je eigenem Lauf gesetzt wird, THEN sind es der Reihe nach {S4}, {S4, S3}, {S4, S3, S5}, {S4, S3, S5, S1}, {S4, S3, S5, S1, S2}.
- [x] **AC-13 (Teil 2)** GIVEN zusätzlich ausscheidende S6 und S7 von L und nur S4 unzugeteilt, WHEN `soll` 1, 2, 3 in je eigenem Lauf gesetzt wird, THEN sind es {S6}, {S6, S7}, {S6, S7, S4}.

---

## Implementation Notes

- Die Distanz eines unzugeteilten Schiffs ist die kleinere der Direktfahrten zum ersten und zum letzten Hafen der Linie aus den Weltdaten; liegt das Schiff dort, ist sie 0.
- Eingaben: Liste der Schiffe, Hafenfolge der Linie aus der Lesesicht des Liniennetzes, Distanzen aus der Weltdaten-Lesesicht. Ausgabe: geordnete Liste der Schiffe, die das Kommando zuteilt.
- Gleiche Distanz und gleiche `quelle` kommen nicht vor, weil `quelle` eindeutig ist.

---

## Out of Scope

- Story 013: Auswahl beim Senken
- Story 014: `zuteilung_vorschau`
- Story 015: Anwenden der Auswahl (Überführung, Kai)

---

## Files

- `src/systeme/schiffe/zuteilung_auswahl.gd`
- `tests/unit/schiffe/schiffe_auswahl_erhoehen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_auswahl_erhoehen_test.gd` — must exist and pass

**Status**: [x] Created, passes (10 Tests)

---

## Dependencies

- Depends on: `story-005-datenmodell-schiff-posten-reise.md`, `story-011-schiffszahl-setzen-pruefkette.md`; `production/epics/weltdaten/story-007-welt-leser.md` (Distanzen); `production/epics/liniennetz/story-022-lesesicht-je-linie.md` (Hafenfolge)
- Unlocks: `story-014-zuteilung-vorschau.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Distanzen liest der Welt-Leser aus Weltdaten-Story 007. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. In Sprint 17 vorgezogen (Bahn S); Grundlage schiffe/011, Commit 5303995e.
**Kriterien**: 2/2 belegt durch `tests/unit/schiffe/schiffe_auswahl_erhoehen_test.gd` (AC-13 Teil 1: `test_ac13_teil1_reihenfolge_nach_distanz`, soll 1 bis 5; AC-13 Teil 2: `test_ac13_teil2_ausscheidende_zuerst`, soll 1 bis 3). Dazu Tests für Gleichstand nach `quelle`, ausscheidende nach `quelle`, bereits Zugeteilte, fremde Schiffe, zu wenig Schiffe, soll 0, unbekannte Linie und fehlende Sicht, Wirkungsfreiheit.
**Review**: /code-review nach SKILL.md als Kernphasen (Selbstprüfung gegen Story, GDD Regel 4, ADR-0005 §3/§4, Guardrail 40 Zeilen): keine BLOCKING-Befunde. `erhoehen` hat 34 Zeilen. Das `Dictionary[int, int]` dient nur dem Nachschlagen der Distanz, nie der Reihenfolge.
**Entscheidungen**:
- API: `ZuteilungAuswahl.erhoehen(abschnitt, welt, sicht, besitzer, linie, soll) -> Array[Schiff]` (statisch, rein). Liefert genau `soll - zugeteilte` Schiffe, oder alle verfügbaren, wenn es weniger gibt; leer bei `soll <=` zugeteilt, fehlender Sicht oder unbekannter Linie. Die Regelprüfung bleibt bei `SchiffszahlPruefung`.
- Wendehäfen sind erster und letzter Hafen aus `LinienSicht.haefen`. Distanz 0 am eigenen Wendehafen. Fehlt ein Weltdaten-Eintrag (`WeltLeser.distanz` liefert 0), zählt die Strecke als `DISTANZ_UNBEKANNT` und das Schiff reiht sich hinten ein, statt fälschlich vorn.
- „Unzugeteilt“ heißt `linie == KEINE_LINIE` und gleicher Besitzer, wie in `SchiffszahlPruefung`.
**Offene Punkte**:
- Die Auswahl ist noch nicht an `kommando_anwenden` angeschlossen (Stories 014 und 015).
- Gesamtsuite: 2406 Tests, 1 Fehlschlag in `tests/integration/engpass/engpass_modulvertrag_test.gd::test_lade_regeln_hat_drei_felder_und_ruempfe_melden_keinen_fehler` (Bahn E, `engpass.gd` in Arbeit; nicht diese Story). Alle 10 eigenen Tests grün.

**Review Sprint 17, Teil C (2026-12-14)**: Test `test_anlegereihenfolge_aendert_die_auswahl_nicht` ergänzt (Determinismus unabhängig von der Anlegereihenfolge).

---

## Entscheidung TD 2026-12-14 (Review S17)

**Notiz zur unbekannten Distanz.** Die Regel für Fracht und Schiffe steht in `production/epics/fracht/story-015-wegplan-neurechnen-genau-einmal.md` im gleichen Abschnitt. Kurz: Eine 0 aus `WeltLeser.distanz` heißt „unbekannt“ und ist nie besser als eine bekannte Distanz. `distanz_zum_wendehafen` hält die Regel schon ein (`DISTANZ_UNBEKANNT`, Schiff ans Ende). Einzige Folge für diese Story: Die Konstante zieht nach `WeltLeser` um, und `ZuteilungAuswahl` verweist darauf. Das Verhalten ändert sich nicht, die Tests bleiben gültig.
