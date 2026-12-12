# Story 016: Drosselungs-Erkennung, Durchsatz-Proxy und 30-Hz-Deckel

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Host meldet gedrosselt“; Z. 498)
**Requirement**: Drosselung nach ADR-0003 §7; stützt TR-nachweis-007 (Epic Nachweis); kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: `gedrosselt` ist wahr, wenn der Durchsatz-Proxy greift (Wanduhr-Summe der Kern-Scheiben je gerechnetem Ereignis über `drossel_fenster_s`, Schwelle `drossel_faktor_pm` gegen den besten Fensterwert des Besuchs) oder `frame_us` über das ganze Fenster bei mindestens 30 000 µs liegt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rein rechnerisch; die Wirkung auf dem Gerät (iOS-Stromsparmodus senkt `requestAnimationFrame` auf 30 Hz) ist **zu prüfen** (Story 023). Die Werte setzt die Dauerlast-Messung an Prüfpunkt A.

**Control Manifest Rules (this layer)**:
- Required: Proxy über `drossel_fenster_s` (Platzhalter 10 s) ab `drossel_faktor_pm` (Platzhalter 1 500 ‰) der Besuchs-Referenz; 30-Hz-Deckel bei `frame_us` ≥ 30 000 über das ganze Fenster.
- Required: Die Messung läuft über Summen, nie über einzelne Scheiben unter 10 ms.
- Forbidden: Ein über Besuche gespeicherter Referenzwert (offene Frage laut ADR).

---

## Acceptance Criteria

- [ ] Mit einer Fake-Wanduhr, die die Kosten je Ereignis auf das 1,5-Fache der Referenz hebt, meldet `gedrosselt()` nach `drossel_fenster_s` `true`; bei 1,49-fach bleibt es `false` (ADR-0003 Validation Criteria, Grenzwerte 1 499 und 1 500 ‰).
- [ ] Die Referenz ist der kleinste Fensterwert des laufenden Besuchs; sie wird nicht gespeichert und startet je Besuch neu.
- [ ] Liegt `frame_us` über das ganze Fenster bei mindestens 30 000 µs, gilt `gedrosselt` auch ohne Proxy-Treffer.
- [ ] Fenster ohne gerechnetes Ereignis ändern weder die Referenz noch den Zustand (kein Teilen durch 0).
- [ ] Alle Werte kommen aus der Klasse-B-Datei.

---

## Implementation Notes

- Eigene Klasse `Drosselung` (`src/host/drosselung.gd`), die `HostScheiben.gedrosselt()` abfragt. Eingaben je Iteration: Scheibenzeit, Zahl der Ereignisse, `frame_us`.
- Die Ereigniszahl je Scheibe kommt vom Kern (Rückgabewert der Scheibe, ADR-0001); die Schnittstelle ist in Epic Simulationskern festzulegen.

---

## Out of Scope

- Battery API und Aufheben: Story 017
- Zurückstellen der Kontrollverläufe (Kern, ADR-0001)
- Festlegen der Werte aus der Messung (Prüfpunkt A)

---

## Files

- `src/host/drosselung.gd`
- `src/host/host_scheiben.gd`
- `tests/unit/host/host_drosselung_proxy_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_drosselung_proxy_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`
- Unlocks: `production/epics/host/story-017-drosselung-battery-api-und-aufheben.md`, `production/epics/host/story-023-spike-stromsparmodus-30hz.md`
