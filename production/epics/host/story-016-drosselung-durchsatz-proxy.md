# Story 016: Drosselungs-Erkennung, Durchsatz-Proxy und 30-Hz-Deckel

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] Mit einer Fake-Wanduhr, die die Kosten je Ereignis auf das 1,5-Fache der Referenz hebt, meldet `gedrosselt()` nach `drossel_fenster_s` `true`; bei 1,49-fach bleibt es `false` (ADR-0003 Validation Criteria, Grenzwerte 1 499 und 1 500 ‰).
- [x] Die Referenz ist der kleinste Fensterwert des laufenden Besuchs; sie wird nicht gespeichert und startet je Besuch neu.
- [x] Liegt `frame_us` über das ganze Fenster bei mindestens 30 000 µs, gilt `gedrosselt` auch ohne Proxy-Treffer.
- [x] Fenster ohne gerechnetes Ereignis ändern weder die Referenz noch den Zustand (kein Teilen durch 0).
- [x] Alle Werte kommen aus der Klasse-B-Datei.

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
- `tests/fixtures/host/drosselung_werte.json` (Klasse-B-Fixture, ergänzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_drosselung_proxy_test.gd` — must exist and pass.

**Status**: [x] `tests/unit/host/host_drosselung_proxy_test.gd` (14 Tests grün; Gesamtsuite 2082 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`
- Unlocks: `production/epics/host/story-017-drosselung-battery-api-und-aufheben.md`, `production/epics/host/story-023-spike-stromsparmodus-30hz.md`

---

## Completion Notes

**Completed**: 2026-12-14 (S16-04, Bahn H). Verdikt story-done: COMPLETE WITH NOTES.

**AC-Belege** (alle in `tests/unit/host/host_drosselung_proxy_test.gd`):
- AC-1: `test_ac1_proxy_grenzwerte_1499_und_1500_promille`, `test_ac1_zustand_erst_nach_fensterende`, `test_ac1_summe_statt_einzelscheiben`, `test_ac1_zustand_endet_wenn_durchsatz_zurueckkehrt`, `test_host_scheiben_gedrosselt_ueber_drosselung_und_frame_us`
- AC-2: `test_ac2_referenz_ist_kleinster_fensterwert_und_sinkt_mit`, `test_ac2_referenz_startet_je_besuch_neu`
- AC-3: `test_ac3_deckel_ohne_proxy_treffer`, `test_ac3_deckel_greift_nicht_bei_29999_oder_einem_schnellen_bild_je_fenster`
- AC-4: `test_ac4_fenster_ohne_ereignis_aendert_nichts`, `test_ac4_leeres_erstes_fenster_setzt_keine_referenz`
- AC-5: `test_werte_pruefen_pflichtfelder`, `test_ac5_fensterlaenge_aus_der_datei`, `test_ac5_faktor_und_deckel_aus_der_datei`

**Eigene Entscheidungen** (Keep, nach Empfehlung):
- Schnittstelle `Drosselung.scheibe_melden(scheibe_us, ereignisse, frame_us)`; `HostScheiben.drosselung_setzen()` und `scheibe_gemessen()` reichen weiter, `gedrosselt()` fragt die Drosselung.
- Fensterlänge = Summe der gemeldeten `frame_us` (keine eigene Uhr).
- Der 30-Hz-Deckel `drossel_deckel_us` (30 000) steht als dritter Klasse-B-Wert in `Drosselung.Werte`, nicht als Konstante; er fehlt noch in `assets/data/` (ADR-0004 §2 Z. 238 nennt ihn nicht).
- Zustand wird nur am Fensterende gesetzt und bleibt bis zum nächsten Fenster mit Ereignis.
- Scheibenzeit 0 bei Ereignissen > 0 zählt als nicht gemessen (sonst Referenz 0 und Dauer-Treffer).
- Vergleich kreuzweise in Ganzzahlen, kein Runden.

**Offen**:
- Verdrahtung im `Host._process` fehlt: `Kern.bild()` liefert die Ereigniszahl der Scheibe nicht (void); Schnittstelle ist im Epic Simulationskern festzulegen. `host.gd` gehört nicht zu dieser Story; Aufruf von `scheibe_gemessen` folgt mit host/010 oder einer Kern-Story.
- `drossel_*` fehlen in `stellschrauben`/Klasse-B-Datei unter `assets/data/`; die Werte bleiben Platzhalter bis Prüfpunkt A.
- Aufheben und Battery API: Story 017.

**Übertrag (2026-12-14, host/010 S16-03)**: Offen bleibt als AC-B3 in `story-010-host-anmeldungen-vor-dem-laden.md`: Der Host ruft `HostScheiben.drosselung_setzen()` beim Start und `HostScheiben.scheibe_gemessen()` je Iteration nicht auf. Teil erledigt in host/010: `Host.Eingaben.drossel_werte` baut die `Drosselung` und ruft `drosselung_setzen` beim Start. Offen: Ereigniszahl aus `Kern.bild()` (Befund an Bahn K) und eine Klasse-B-Datei des Hosts unter `assets/data/` für die drei Drosselwerte (fehlt).
