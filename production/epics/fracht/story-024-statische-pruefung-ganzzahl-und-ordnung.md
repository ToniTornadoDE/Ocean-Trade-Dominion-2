# Story 024: Statische Prüfung: Ganzzahl, `ab_div` und Ordnung

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 12; AC-44, AC-72)
**Requirement**: `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut den Skript-Test, der den Quelltext von Fracht und Nachfrage prüft: kein `float`, keine Fließkomma-Literale, kein `/` auf Ganzzahlen außerhalb von `rund_div` und `ab_div`, `ab_div` nur an den drei benannten Stellen, Iteration über Ladungen, Häfen und Linien nur über nach Kennung geordnete Listen. Zusätzlich prüft sie die Rechentabelle von `ab_div` und `rund_div`.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§4 Fließkomma-Scan); ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Ein statischer Scan sichert das Fließkomma-Verbot im Kern und in den Fachsystemen; Tests bleiben deterministisch und unabhängig.
**ADR Version**: ADR-0008 2026-12-07 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Scan liest die GDScript-Quelldateien als Text; Wahl zwischen eigenem Skript und Wiederverwendung des Scans aus Epic `simulationskern` ist beim Start zu klären.

**Control Manifest Rules (this layer)**:
- Required: Scan als Teil der CI; Ausnahmen nur über ausdrücklich benannte Stellen
- Forbidden: Ausnahmelisten ohne Begründung
- Guardrail: Scan darf nicht still nichts prüfen: findet er keine Quelldatei, schlägt der Test fehl

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-44** GIVEN eine Implementierung, WHEN der Quelltext von Fracht und Nachfrage geprüft wird, THEN enthält er keinen Typ `float`, keine Fließkomma-Literale und keinen `/`-Operator auf Ganzzahlen außerhalb von `rund_div` und `ab_div`, `ab_div` wird nur an den drei im GDD genannten Stellen aufgerufen, und jede Iteration über Ladungen, Häfen oder Linien läuft über nach Kennung geordnete Listen.
- [x] **AC-72** GIVEN `ab_div` und `rund_div`, WHEN sie die Tabelle rechnen, THEN gilt sie (`ab_div(T + 43 199, 86400)` 20 765; `ab_div(T + 86 399, 86400)` 20 765; `ab_div(T + 86 400, 86400)` 20 766; `ab_div(119, 120)` 0; `ab_div(60 − 10, 10) + 1` 6; `rund_div(10 + 60, 2)` 35; `rund_div(10 + 25, 2)` 18).
- [ ] Der Scan prüft mindestens eine Datei in `src/systeme/fracht/` und schlägt fehl, wenn keine gefunden wird; ein absichtlich eingefügtes `float` in einer Probe-Datei lässt ihn fehlschlagen.

---

## Implementation Notes

- Die drei `ab_div`-Stellen: Spieltag aus Sekunden (`anziehung`), Zahl der Stufen (`menge`) und Frachtpunkte der Karte (Presentation, nicht in diesem Epic).
- Das Ergebnis des Fehlschlag-Nachweises (Probe-Datei) gehört in den Testbericht der Story.

---

## Out of Scope

- Der Scan aller anderen Fachsysteme (Epic `simulationskern`)

---

## Files

- `tests/unit/fracht/fracht_ganzzahl_scan_test.gd`
- `tests/unit/fracht/fracht_ab_div_rund_div_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ganzzahl_scan_test.gd` — must exist and pass

**Status**: [x] Erstellt, 4 Tests grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-007-formel-menge-und-deckel.md`, `production/epics/fracht/story-009-formel-anziehung-und-welle.md`, `production/epics/fracht/story-014-wegplan-rechnung.md`
- Unlocks: None

---

## Completion Notes

**Stand**: 2026-12-15, In Progress (BLOCKED nach story-done: AC-44 rot wegen echter Verstöße im Fracht-Code; Fracht-Code in dieser Bahn nicht änderbar).
**Criteria**: AC-72 grün (`tests/unit/fracht/fracht_ab_div_rund_div_test.gd`, 5 Tests). AC-44 und Scan-Kriterium: Scan und Gegenprobe grün (`fracht_ganzzahl_scan_test.gd`: 3 von 4 Tests), `test_quelltext_hat_keine_verletzung` rot.
**Gegenprobe**: `test_gegenprobe_loest_jede_regel_aus` füttert einen Probe-Text mit `float`, Literal, `/`, unsortiertem `.keys()` und einem vierten `ab_div`; jede der fünf Regeln löst aus.
**Verstöße im Fracht-Code (Test bewusst rot)**:
- `src/systeme/fracht/fracht_zustand.gd:315`, `:330`: `(lo + hi) / 2` auf Ganzzahlen (Binärsuche); Fix: `rund_div`/`ab_div` oder `lo + (hi - lo) >> 1`.
- Dictionary-Iteration ohne Sortierung: `fracht_regeln.gd:180` (Fehlerliste in Dictionary-Reihenfolge), `fracht_regeln.gd:267`, `fracht_zustand.gd:302` und `:306` (Kopie), `formeln/ereignisbudget.gd:20` (Summe), neu von Bahn F: `fracht_lesesicht.gd:114` (Kopie). Reihenfolgeunabhängig sind `:302`, `:20`, `fracht_lesesicht.gd:114`; Entscheidung, ob sortieren oder begründete Ausnahme, liegt bei Bahn F / Koordinator.
**Eigene Entscheidungen**: Scan eigenständig (nicht der Kern-Scan wiederverwendet), Probe als Konstante im Test. `ab_div`: genau 1 Aufruf in `formeln/anziehung_rechnung.gd` und `formeln/menge_rechnung.gd`, die dritte Stelle liegt in der Presentation. Ordnungsregel: je Funktion muss auf `.keys()`/`.values()` ein `.sort(`/`sort_custom(` folgen.
**Gesamtsuite**: Exit 100, 2751 Tests, 1 Fehlschlag (der rote AC-44-Test); ein früherer Lauf brach mit 105 an einem Parse-Fehler der Bahn F ab, der inzwischen weg ist.

## Abschluss 2026-12-15
Verstöße im Fracht-Code behoben (Auftrag des Koordinators): `fracht_zustand.gd` `_suchen` und `_einfuegestelle` nutzen `(lo + hi) >> 1`; `kopieren`, `fracht_regeln.gd` (`_pruefe_startwerte`, `_lese_startwerte`) und `formeln/ereignisbudget.gd` (`e_fracht`) sortieren die Schlüssel vor der Iteration. Keine Prüfsumme und kein Testvektor änderte sich. `fracht_ganzzahl_scan_test.gd` 4/4 grün; Gesamtsuite Exit 0, 2758 Tests, 0 Fehlschläge. AC-44 und AC-72 erfüllt, Status Complete.
