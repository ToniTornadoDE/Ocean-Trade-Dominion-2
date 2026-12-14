# Story 012: Leerlaufmodus nach offener Arbeit

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14 (Sprint 16, Bahn K: AC-B1 Kern-Seite, Status Complete)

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

- [x] Meldet der Fake-Kern `arbeit_offen = true`, setzt der Host `max_fps` auf 0 und jede Iteration erhält eine Scheibe (`bild()` je Iteration, Budget > 0).
- [x] Meldet er `false`, setzt der Host `max_fps` auf `leerlauf_takt_fps` aus der Klasse-B-Datei (Startwert 0).
- [x] Der Wechsel von `false` auf `true` wirkt in derselben Iteration, nicht erst in der nächsten (Test mit umschaltendem Fake).
- [x] Die Engine-Schnittstelle (`max_fps` setzen) ist hinter einem injizierbaren Objekt gekapselt, damit der Test ohne `Engine` läuft.

---

- [x] **AC-B1** (Übertrag aus host/010 AC-B3, Koordinator 2026-12-14) Der Host ruft `HostScheiben.scheibe_gemessen(scheibe_us, ereignisse)` je Iteration auf; Test belegt den Aufruf mit der Ereigniszahl der Scheibe. Voraussetzung im Kern (Bahn K): `Kern.bild()` liefert die Zahl der gerechneten Ereignisse der letzten Scheibe, als Rückgabewert oder Lesefunktion. Dazu legt die Story eine Klasse-B-Datei des Hosts unter `assets/data/` mit `drossel_fenster_s`, `drossel_faktor_pm` und `drossel_deckel_us` an, samt Ladeweg; heute stehen die Werte nur in `tests/fixtures/host/drosselung_werte.json`.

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
- `src/host/host_werte.gd` (Ladeweg der Klasse-B-Datei, neu)
- `assets/data/host/host_werte.json` (neu)
- `tests/unit/host/host_leerlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_leerlauf_test.gd` — must exist and pass.

**Status**: [x] `tests/unit/host/host_leerlauf_test.gd` besteht (9 Tests); Gesamtsuite 2206 Tests, Exit 0 (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/host/story-008-host-knoten-hauptschleife.md`, `production/epics/host/story-011-host-dienste-fuer-darstellung.md`; `production/epics/simulationskern/story-055-kern-arbeit-offen.md` (`arbeit_offen`)
- Unlocks: `production/epics/host/story-020-spike-process-takt-und-max-fps.md`, `production/epics/host/story-021-rueckfallregel-low-processor-mode.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Keine Kern-Story liefert `arbeit_offen`; die Lücke ist gemeldet. Bis eine Story sie baut, wartet diese Story auf das ganze Epic.
- Vermerk 2026-12-14 (producer, Sprint-15-Planung): Die Epic-Kante auf Simulationskern ist auf `simulationskern/story-055` eingeengt, die `arbeit_offen` jetzt liefert. Ersetzt den Vermerk „Die Epic-Kante bleibt stehen“ vom selben Tag. Die Story bleibt Ready und wartet weiter auf host/008 und host/011.

---

## Completion Notes

**Stand 2026-12-14 (Sprint 16, Bahn H): In Progress.** AC-1 bis AC-4 erfüllt und getestet. AC-B1 nur auf der Host-Seite.

- AC-1: `test_offene_arbeit_setzt_max_fps_0_und_jede_iteration_bekommt_eine_scheibe`. AC-2: `test_ohne_offene_arbeit_gilt_leerlauf_takt_aus_der_klasse_b_datei`, `test_startwert_der_realen_klasse_b_datei_ist_kein_deckel`. AC-3: `test_wechsel_auf_offen_wirkt_in_derselben_iteration`. AC-4: `HostTakt.MaxFps` (Fake) und `test_ohne_takt_bleibt_die_engine_unberuehrt`.
- AC-B1 Host-Seite: `test_scheibe_gemessen_je_iteration_mit_ereigniszahl_der_scheibe`, `test_ereignis_quelle_des_hosts_hat_vorrang_vor_dem_kern`, `test_klasse_b_datei_traegt_die_drosselwerte_der_fixture`, `test_klasse_b_datei_lehnt_ungueltige_werte_ab`.
- **Erledigt (Bahn K, 2026-12-14):** `Kern.ereignisse_letzte_scheibe() -> int` liefert die Ereignisse der letzten `bild()`-Scheibe (Hauptrechner; 0 ohne Rechnen). Tests: `tests/integration/simulationskern/simulationskern_ereignisse_scheibe_test.gd`, echter Host mit echtem Kern: `tests/integration/host/host_kern_ereignisse_test.gd`. Ursprünglich offen: `Kern` hat keine Lesefunktion für die Ereigniszahl der letzten Scheibe. Der Host ruft sie als `Kern.ereignisse_letzte_scheibe() -> int` auf. Bis der Kern sie liefert, bleibt AC-B1 unerfüllt und die Drosselung sieht nie ein Ereignis. Der Test nutzt einen Fake-Kern.
- Eigene Entscheidungen: (1) `leerlauf_takt_fps` steht als vierter Wert in `host_werte.json` (AC-2 verlangt ihn aus der Klasse-B-Datei); gültig sind 0 und 10 bis 60 (ADR-0003 §5). (2) Die Scheibenzeit misst eine eigene Uhr (`Eingaben.scheibe_uhr`, Standard Systemuhr), damit bestehende Tests mit einer Zähluhr je Iteration (`host_hauptschleife_test`, `host_dienste_test`) gültig bleiben. (3) Ohne `Eingaben.host_werte_roh` gibt es keinen `HostTakt`, `Engine.max_fps` bleibt unberührt. (4) `max_fps` wird nach der Scheibe gesetzt, damit ein Wechsel in derselben Iteration wirkt.
- Nicht belegt: `Host.starten` mit `host_werte_roh` (Pfad `_takt_bauen`) hat keinen eigenen Test; die Datei wird in `starten` noch nicht aus `res://` geladen (der Aufrufer reicht den Text, `HostWerte.laden()` liest ihn). Story 020 prüft, ob `max_fps` im Web drosselt.

### Review Sprint 16
Stand 2026-12-14, Bahn H. Alle fünf Befunde behoben; Einzelläufe `tests/unit/host` (100 Fälle) und `tests/integration/host` (49 Fälle) grün.
1. **`Host.starten` zu lang: behoben.** Tags, Scheibenwerte und Host-Werte prüft die neue Hilfsmethode `Host._vorpruefen`; `starten` ist unter 40 Zeilen.
2. **`has_method`-Fallback: behoben.** `_ereignisse_lesen` ruft `_kern.ereignisse_letzte_scheibe()` statisch auf (Feld ist als `Kern` typisiert). `KERN_EREIGNISSE` und die Kommentare zu „Bahn K“ entfernt (host.gd, host_leerlauf_test.gd). Der gemeinsame Fake erbt von `Kern`.
3. **int64-Überlauf in `Drosselung`: behoben.** Grenzen `MAX_US` (2^30), `MAX_EREIGNISSE` (2^20), `MAX_FAKTOR_PM` (8000) im Doc-Kommentar; `scheibe_melden` klemmt je Meldung und je Fenster, `Werte.aus_dictionary` lehnt größeres `faktor_pm` ab. Grenztests in `host_drosselung_proxy_test.gd` (`test_ueberlaufgrenze_*`).
4. **Quelltext-Zählung `_karte_seams.`: behoben.** Zählung aus `test_ac4_steuerung_ruft_keine_testbau_seams` entfernt; der Verzeichnis-Scan bleibt.
5. **Doppelte Fakes: behoben.** `tests/support/fakes/fake_host_kern.gd` (`FakeHostKern`) und `fake_aufzeichnende_scheiben.gd` (`FakeAufzeichnendeScheiben`). Der Name `FakeKern` blieb frei, weil `host_hauptschleife_test.gd` eine andere eigene Klasse dieses Namens hat. Die Zählung `.ereignisse` aus der Integration ist im gemeinsamen Fake enthalten.
