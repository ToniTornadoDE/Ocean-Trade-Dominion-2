# Story 012: Leerlaufmodus nach offener Arbeit

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Z. 498, schlimmster Fall 72 s je 48 h; Zeitscheiben)
**Requirement**: W6 nach ADR-0003 §5; Rahmen für TR-karte-003 (Render-on-Demand, Epic Karte); kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Rechnen und Zeichnen sind getrennt. Mit offener Arbeit (`arbeit_offen`) setzt der Host `Engine.max_fps = 0`, jede Iteration bekommt eine Scheibe. Ohne offene Arbeit gilt Leerlauf: `Engine.max_fps = leerlauf_takt_fps` (Startwert 0, kein Deckel). Leerlauf gilt nur, wenn `arbeit_offen` falsch ist.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Engine.max_fps` (Standard 0) existiert; ob es die Hauptschleife im Web drosselt, ist **zu prüfen** (Story 020).

**Control Manifest Rules (this layer)**:
- Required: Mit offener Arbeit `Engine.max_fps = 0`; ohne offene Arbeit `Engine.max_fps = leerlauf_takt_fps`.
- Required: Leerlauf nur bei `arbeit_offen == false`.
- Forbidden: Kein Deckel über 0 vor der Akku-Messung an Prüfpunkt A.

---

## Acceptance Criteria

- [ ] Meldet der Fake-Kern `arbeit_offen = true`, setzt der Host `max_fps` auf 0 und jede Iteration erhält eine Scheibe (`bild()` je Iteration, Budget > 0).
- [ ] Meldet er `false`, setzt der Host `max_fps` auf `leerlauf_takt_fps` aus der Klasse-B-Datei (Startwert 0).
- [ ] Der Wechsel von `false` auf `true` wirkt in derselben Iteration, nicht erst in der nächsten (Test mit umschaltendem Fake).
- [ ] Die Engine-Schnittstelle (`max_fps` setzen) ist hinter einem injizierbaren Objekt gekapselt, damit der Test ohne `Engine` läuft.

---

- [ ] **AC-B1** (Übertrag aus host/010 AC-B3, Koordinator 2026-12-14) Der Host ruft `HostScheiben.scheibe_gemessen(scheibe_us, ereignisse)` je Iteration auf; Test belegt den Aufruf mit der Ereigniszahl der Scheibe. Voraussetzung im Kern (Bahn K): `Kern.bild()` liefert die Zahl der gerechneten Ereignisse der letzten Scheibe, als Rückgabewert oder Lesefunktion. Dazu legt die Story eine Klasse-B-Datei des Hosts unter `assets/data/` mit `drossel_fenster_s`, `drossel_faktor_pm` und `drossel_deckel_us` an, samt Ladeweg; heute stehen die Werte nur in `tests/fixtures/host/drosselung_werte.json`.

## Implementation Notes

- Das Feld `arbeit_offen` kommt aus dem Kern-Status über `LesesichtPort` (Ergänzung zu ADR-0001).
- `leerlauf_takt_fps` über 0 ist erst nach der Akku-Messung erlaubt; die sichere Spanne laut ADR: 0 oder 10 bis 60.
- Rückfallregel für `OS.low_processor_usage_mode`: Story 021.

---

## Out of Scope

- Karte zeichnet nichts im Leerlauf (Epic Karte, ADR-0007)
- Rückfallregel: Story 021
- Messung im Web: Story 020

---

## Files

- `src/host/host.gd`
- `src/host/host_takt.gd`
- `tests/unit/host/host_leerlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_leerlauf_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-008-host-knoten-hauptschleife.md`, `production/epics/host/story-011-host-dienste-fuer-darstellung.md`; `production/epics/simulationskern/story-055-kern-arbeit-offen.md` (`arbeit_offen`)
- Unlocks: `production/epics/host/story-020-spike-process-takt-und-max-fps.md`, `production/epics/host/story-021-rueckfallregel-low-processor-mode.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Keine Kern-Story liefert `arbeit_offen`; die Lücke ist gemeldet. Bis eine Story sie baut, wartet diese Story auf das ganze Epic.
- Vermerk 2026-12-14 (producer, Sprint-15-Planung): Die Epic-Kante auf Simulationskern ist auf `simulationskern/story-055` eingeengt, die `arbeit_offen` jetzt liefert. Ersetzt den Vermerk „Die Epic-Kante bleibt stehen“ vom selben Tag. Die Story bleibt Ready und wartet weiter auf host/008 und host/011.
