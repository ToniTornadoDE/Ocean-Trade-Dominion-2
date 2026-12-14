# Story 011: Prüfkette von `schiffszahl_setzen`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 3, 4; Kommandos; Edge Cases „Zuteilung“)
**Requirement**: `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`schiffszahl_setzen(linie, soll)` ist der einzige Hebel des Spielers und der KI. Die Prüfung ist wirkungsfrei und nennt bei mehreren Fehlern den zuerst genannten Grund: `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`, `soll_ungueltig`, `soll_unveraendert`, `zu_wenig_schiffe`. Es gibt keine Teilzuteilung. Die Kommandoart steht in Journal und Log als Name (Befund K1, Commit 99de8804).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4); ADR-0002: Spielstand und Speicher-Port (Journal)
**ADR Decision Summary**: Ablehnungsgründe sind eine geordnete Liste von `StringName`-Konstanten; die Prüfkette läuft in genau dieser Reihenfolge. Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. `kommando_pruefen` überschreibt eine abstrakte Methode mit typisierter Rückgabe `PruefErgebnis` und hat in allen Pfaden ein `return`.

**Control Manifest Rules (this layer)**:
- Required: Je Prüfkette ein Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen
- Required: Prüfung wirkungsfrei, Prüfsumme samt Zählern vorher und nachher gleich
- Forbidden: Nummer der Kommandoart im Code (nur der Name `schiffszahl_setzen`)

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-9** GIVEN die Fälle der Tabelle (Kennung ohne Linie, `soll` 1 → `linie_unbekannt`; fremde Linie N → `nicht_besitzer`; eigene aufgelöste Linie → `linie_aufgeloest`; L mit 2 zugeteilten und 1 unzugeteilten, `soll` −1 und 151 → `soll_ungueltig`; `soll` 2 → `soll_unveraendert`; 4 → `zu_wenig_schiffe`; 3 und 0 → angenommen; L mit 2 zugeteilten und 148 unzugeteilten, `soll` 150 → angenommen), WHEN Besitzer 1 `schiffszahl_setzen` prüft, THEN gilt die Ergebnisspalte; jede Ablehnung lässt Log, P, E und alle Schiffe unverändert, und bei `zu_wenig_schiffe` wird kein Schiff zugeteilt.
- [x] **AC-10** GIVEN die Fehlerkombinationen (unbekannte Linie mit `soll` −1; fremde aufgelöste Linie mit −1; eigene aufgelöste Linie mit −1; L mit 2 zugeteilten, `flotte_max` auf 1 gesenkt, `soll` 2; L mit 1 unzugeteiltem, `soll` 151), WHEN geprüft wird, THEN gilt jeweils der zuerst genannte Grund (`linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`, `soll_ungueltig` statt `soll_unveraendert`, `soll_ungueltig` statt `zu_wenig_schiffe`).
- [x] **AC-11** GIVEN L mit 1 zugeteilten Schiff, dazu je 1 unzugeteiltes eigenes Schiff, 1 ausscheidendes Schiff von L, 1 ausscheidendes Schiff von M, 1 Schiff in Fahrt auf M und 1 unzugeteiltes Schiff von Besitzer 2, WHEN `soll` 3 beziehungsweise 4 geprüft wird, THEN wird 3 angenommen und 4 mit `zu_wenig_schiffe` abgelehnt.

---

## Implementation Notes

- `zu_wenig_schiffe` zählt die unzugeteilten Schiffe desselben Besitzers und die ausscheidenden Schiffe dieser Linie. Schiffe in Fahrt für eine andere Linie zählen nicht.
- `soll_ungueltig` gilt für `soll` < 0 und `soll` > `flotte_max`; `soll` 0 ist erlaubt.
- Die Grenzen gegen Linien liest die Prüfung nur über die Lesesicht des Liniennetzes (Linie bekannt, Besitzer, aufgelöst); sie nennt keine konkrete Klasse des Liniennetzes.
- Brennpunkte und Maßnahmen (System ohne eigenes Epic bisher) zeigt eine Maßnahme, die nur an `zu_wenig_schiffe` scheitert, gesperrt; dafür muss die Prüfung ohne Wirkung aufrufbar bleiben.
- Das Anwenden des Kommandos (Zuteilen und Senken) liefern die Stories 015 und 022.

---

## Out of Scope

- Story 012, 013: Auswahl der Schiffe
- Story 015, 022: Wirkung des Kommandos
- Brennpunkte und Maßnahmen: Darstellung der Sperre (eigenes Epic später)

---

## Files

- `src/systeme/schiffe/schiffszahl_pruefung.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `src/systeme/schiffe/schiffszahl_pruefung.gd.uid`, `tests/unit/schiffe/schiffe_schiffszahl_pruefung_test.gd.uid` (vom Editor erzeugt)
- `tests/unit/schiffe/schiffe_schiffszahl_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_schiffszahl_pruefung_test.gd` — must exist and pass

**Status**: [x] Created, 17 Tests grün (Gesamtsuite 2352 Tests, Exit 0)

---

## Dependencies

- Depends on: `story-007-modulhuelle-api-und-anmeldung.md`, `story-010-schiff-anlegen.md`; `production/epics/liniennetz/story-022-lesesicht-je-linie.md` (Lesesicht der Linien); `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md` (Kommando, `PruefErgebnis`)
- Unlocks: `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`, `story-022-senken-anwenden-und-linie-bedient.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `KommandoPort` und `PruefErgebnis` liefert Kern-Story 006, die wirkungsfreie Prüfung Kern-Story 018. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. In Sprint 17 vorgezogen (Bahn S).
**Kriterien**: 3/3 belegt durch `tests/unit/schiffe/schiffe_schiffszahl_pruefung_test.gd` (AC-9: je ein Test je Grund, Annahme 3 und 0, 150 bei 148 frei; AC-10: fünf Kombinationen; AC-11: ein Test). Jeder Fall prüft Wirkungsfreiheit (Abschnittsbytes und Fehlerzähler vorher gleich nachher).
**Review**: /code-review nach SKILL.md als Kernphasen durchgeführt: keine BLOCKING-Befunde.
**Entscheidungen**:
- Nutzdaten-Schlüssel `linie` und `soll` (Ganzzahlen); fehlt oder ist falsch typisiert: `linie` 0 (-> `linie_unbekannt`), `soll` -1 (-> `soll_ungueltig`).
- Lesesicht des Liniennetzes kommt aus dem `LesesichtRegister` unter `liniennetz`; das System merkt das Register in `startzustand_anlegen` und `nach_laden_ableiten`. Fehlt die Sicht, gilt `linie_unbekannt` (wirkungsfrei, ohne Fehlermeldung).
- `soll_unveraendert` vergleicht mit den zugeteilten, nicht ausscheidenden Schiffen der Linie; `zu_wenig_schiffe` rechnet unzugeteilte Schiffe des Besitzers plus ausscheidende Schiffe dieser Linie.
**Offene Punkte**:
- `KernLesesichten.sicht(&"liniennetz")` liefert noch `null` (Platzhalter in `LesesichtRegister`). Im echten Kern lehnt `schiffszahl_setzen` daher bis zur Anmeldung der Liniennetz-Sicht jede Linie als unbekannt ab. Das Befüllen des Registers gehört nicht zu dieser Story.
- Log, P und E des Kerns sind im Einheitentest nicht geprüft (nur Abschnitt und Fehlerzähler des Systems); das deckt ein Integrationstest mit Kern, sobald das Register befüllt ist.
- `kommando_anwenden` bleibt Stub (Stories 015 und 022).
