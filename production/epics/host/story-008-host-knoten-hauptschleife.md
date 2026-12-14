# Story 008: Host-Knoten und Hauptschleife

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 21, Zeitscheiben; Zustände)
**Requirement**: Hauptschleife nach ADR-0003 §2; Rahmen für TR-kern-008 und TR-kern-013 (Epic Simulationskern); kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Ein einziger Knoten `Host` (`src/host/host.gd`) ist die Wurzel der Hauptszene und besitzt die Hauptschleife. Er ruft in `_process` genau einmal `Kern.bild()` auf, sein `process_priority` liegt unter dem jedes Darstellungsknotens, und `low_processor_mode` bleibt dauerhaft gesetzt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Node.process_priority` und `OS.low_processor_usage_mode` existieren (geprüft 2026-11-23). Das Verhalten von `_process` mit `low_processor_mode` im Web ist **zu prüfen** (Story 020).

**Control Manifest Rules (this layer)**:
- Required: Der Host ruft in `_process` genau einmal `Kern.bild()` auf und ist der einzige Knoten, der das tut.
- Required: `application/run/low_processor_mode=true` bleibt dauerhaft gesetzt.
- Forbidden: Kein Code außer Host und Spielstand-Adapter verwendet `Time`, `OS`, `Engine` oder `JavaScriptBridge`.

---

## Acceptance Criteria

- [x] Mit einem Fake-Kern ruft ein Host-Lauf über N `_process`-Aufrufe `bild()` genau N-mal auf.
- [x] `process_priority` des Host liegt unter dem eines Test-Darstellungsknotens; in einem Szenenlauf kommt die Host-Scheibe vor dem Darstellungsknoten.
- [x] Der Host meldet je Iteration den Abstand zur vorigen Iteration an `HostScheiben` (Story 006) und stößt die 60-Bilder-Auswertung (Story 007) an.
- [x] `project.godot` setzt `application/run/low_processor_mode=true`; ein Test liest die Einstellung.

---

## Implementation Notes

- `src/host/host.tscn` ist die Hauptszene der Presets Spieler und Messbau (trägt den Pfad aus Story 001 nach).
- Die Schleifenreihenfolge folgt dem Diagramm in ADR-0003: Takt messen, Sichtbarkeit und Lücke, Drossel-Fenster, Budget, `Kern.bild()`, Fristen, `arbeit_offen` → `Engine.max_fps`. Diese Story baut Takt, Budget und `Kern.bild()`; die übrigen Schritte ergänzen die Stories 012 bis 017 an festen Stellen.
- Jede Methode höchstens 40 Zeilen; die Schleife ruft kleine Schritt-Methoden.

---

## Out of Scope

- Verdrahtung von Kern, Ports und Spielstand: Stories 009 und 010
- Leerlauf-Regelung: Story 012
- Sichtbarkeit, Lücke, Drosselung: Stories 013 bis 017

---

## Files

- `src/host/host.gd`
- `src/host/host.tscn`
- `project.godot` (`run/main_scene`, `run/low_processor_mode`)
- `src/host/host.gd.uid`
- `tests/integration/host/host_hauptschleife_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_hauptschleife_test.gd` — must exist and pass.

**Status**: [x] `tests/integration/host/host_hauptschleife_test.gd` besteht (10 Tests)

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`, `production/epics/host/story-007-host-scheiben-ueberzugsregel.md`; `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md` (`Kern.bild()`; den Fake-Kern baut diese Story selbst)
- Unlocks: `production/epics/host/story-009-host-verdrahtung-kern.md`, `production/epics/host/story-012-leerlaufmodus.md`, `production/epics/host/story-013-sichtbarkeit-callbacks.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `Kern.bild()` mit `RechenPlaner.durchlauf` liefert Kern-Story 050; keine Kern-Story baut einen Fake-Kern. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes (2026-12-14)

- AC 1: `test_bild_genau_n_mal_bei_n_process_aufrufen`. AC 2: `test_process_priority_unter_der_der_darstellung`, `test_szenenlauf_host_scheibe_vor_darstellung` (Darstellung zuerst im Baum). AC 3: `test_abstand_je_iteration_an_scheiben`, `test_sechzig_abstaende_stossen_die_auswertung_an`. AC 4: `test_low_processor_mode_ist_in_project_godot_gesetzt`.
- Host-Festlegung zu `bildkosten_anmelden`/`zeichnen_angekuendigt`: Der Host reicht sie sofort an `HostScheiben` durch und ruft `bild_abschliessen()` unmittelbar nach `Kern.bild()`. Eine Meldung der Darstellung (läuft nach dem Host) oder zwischen zwei Bildern greift im nächsten `Kern.bild()`. Eine Meldung während `Kern.bild()` selbst ginge verloren. Tests: `test_bildkosten_greifen_im_naechsten_bild_und_nur_dort`, `test_zeichnen_angekuendigt_gilt_nur_fuer_das_naechste_bild`.
- Takt kommt aus `HostScheiben.messen_us()`, nicht aus `delta`; die erste Iteration meldet keinen Abstand.
- `Host.verdrahten(kern, scheiben)` ist die Naht für Story 009; ohne Aufruf ist `_process` leer. `project.godot`: `run/main_scene` gesetzt, Kommentar "stays unset" entfernt.
- Offen, nicht in dieser Story: `LadeBefund.stellschrauben` nach `HostScheiben.Werte` (Story 009, Verdrahtung). Kein Screenshot: Hauptszene ohne Verdrahtung zeichnet nichts; Start headless 30 Bilder ohne Fehler.
- Gesamtsuite rot durch fremde Bahn K (laufende Kern-Änderungen): `spielstand_kern_neue_welt_test`, `simulationskern_kern_zusammenfuehrung_a_test`. Host-Tests einzeln grün (66 + 10).
