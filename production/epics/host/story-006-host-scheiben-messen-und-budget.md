# Story 006: HostScheiben, Messen und Budget-Formel

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Formeln, `scheiben_budget`)
**Requirement**: Scheibenbudget nach ADR-0003 §4 und TR-kern-008 / TR-kern-013 (die TRs gehören ins Epic Simulationskern; der Host liefert das Budget); kein eigenes Host-TR
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: `HostScheiben.messen_us()` liefert `Time.get_ticks_usec()`. `budget_us()` rechnet `clamp(frame_us − render_us − reserve_us, budget_min_us, budget_max_us)`; `frame_us` ist der Median der letzten 30 Abstände, `render_us` gilt für Bilder mit Zeichnen, `render_leer_us` ohne. Angemeldete Bildkosten ziehen ab, nie unter `budget_min_us`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Time.get_ticks_usec()` ist geprüft; im Safari-Tab löst es nur 1 000 µs auf (Spike 1). `OS.get_ticks_msec()` ist verboten.

**Control Manifest Rules (this layer)**:
- Required: Alle `*_us`-Budgets sind Wanduhr-Mikrosekunden des Hauptthreads.
- Required: `budget_us()` rechnet die Kern-Formel minus angemeldete Bildkosten, nie unter `budget_min_us`.
- Forbidden: Nie einzelne Scheiben unter 10 ms als Messwert berichten.

---

## Acceptance Criteria

- [x] Mit `frame_us` 16 667, `render_us` 6 000, `reserve_us` 2 000 liefert `budget_us()` 8 667; bei `render_us` 30 000 liefert es `budget_min_us` (Simulationskern AC-27).
- [x] `frame_us` ist der Median der letzten 30 gemeldeten Abstände; weniger als 30 Werte nutzen die vorhandenen, ohne Werte gilt der Platzhalter 16 667.
- [x] Ist für das Bild `zeichnen_angekuendigt(false)` gesetzt, rechnet die Formel mit `render_leer_us` (Platzhalter 1 000), sonst mit `render_us`; das Ergebnis steigt höchstens bis `budget_max_us`.
- [x] Angemeldete Bildkosten (`bildkosten_anmelden(us)`) ziehen vom Budget ab, aber nie unter `budget_min_us`; nach dem Bild sind sie zurückgesetzt.
- [x] Alle Werte (`render_us`, `render_leer_us`, `reserve_us`, `budget_min_us`, `budget_max_us`) kommen aus der Klasse-B-Datei, nicht aus dem Code.

---

## Implementation Notes

- `HostScheiben extends ScheibenPort`; `gedrosselt()` kommt in den Stories 016 und 017, hier liefert es vorerst `false`.
- Die Abstände füttert der Host-Knoten (Story 008); `HostScheiben` bekommt sie über eine Methode und liest keine Uhr dafür.
- Werte werden über eine injizierte Einstellungs-Struktur gelesen (Loader aus ADR-0004, Epic Weltdaten), im Test über ein festes Fixture.
- Die Zahl 10 ms gilt als Messgrenze; dieses Objekt meldet keine Einzelscheibe als Messwert.

---

## Out of Scope

- Überzugsregel (Story 007)
- Drosselungs-Erkennung (Stories 016 und 017)
- Weitergabe von `zeichnen_angekuendigt` durch die Darstellung (Story 011)

---

## Files

- `src/host/host_scheiben.gd`
- `tests/unit/host/host_scheiben_budget_test.gd`
- `tests/fixtures/host/scheiben_werte.json` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_scheiben_budget_test.gd` — must exist and pass.

**Status**: [x] `tests/unit/host/host_scheiben_budget_test.gd`, 12 Tests grün (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (Basisklasse `ScheibenPort`); `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md` (Klasse-B-Lader)
- Unlocks: `production/epics/host/story-007-host-scheiben-ueberzugsregel.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`, `production/epics/host/story-011-host-dienste-fuer-darstellung.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `ScheibenPort` liefert Kern-Story 005 (Complete); die Epic-Kante auf Weltdaten bleibt unverändert. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `RegeldatenLader.laden` mit den Stellschrauben der Klasse B liefert Weltdaten-Story 008. Ersetzt den Satz „die Epic-Kante auf Weltdaten bleibt unverändert“ vom 2026-12-13. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14. Tests: 12 in `host_scheiben_budget_test.gd`.

- Einstellungs-Struktur: innere Klasse `HostScheiben.Werte` (Felder `frame_us`, `render_us`, `render_leer_us`, `reserve_us`, `budget_min_us`, `budget_max_us`), gebaut mit `Werte.aus_dictionary(d)`; `null` bei fehlendem, nicht ganzzahligem oder negativem Feld. Keine Code-Vorgaben für die Werte. Der Platzhalter 16 667 ohne Abstände ist der Wert `frame_us` der Datei.
- Entscheidungen: gerader Median = abgerundeter Mittelwert der beiden mittleren Werte; ohne Ankündigung gilt `render_us` (zeichnet); `bild_abschliessen()` setzt Bildkosten und Zeichnen-Flag zurück (Host-Knoten ruft es nach `Kern.bild()`, Story 008); `zeichnen_angekuendigt` und `bildkosten_anmelden` liegen hier, `host.gd` (Story 011) reicht sie durch; negative Bildkosten und Abstände werden ignoriert; `_init` nimmt eine Ersatz-Zeitquelle wie `HostUhr`.
- Offen: Der Loader (Weltdaten) liefert noch kein `render_leer_us`-Feld; die Verdrahtung der Werte aus `LadeBefund.stellschrauben` folgt in Story 008.
