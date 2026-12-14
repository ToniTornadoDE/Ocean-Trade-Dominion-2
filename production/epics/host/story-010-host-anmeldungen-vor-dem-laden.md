# Story 010: Adapterwahl und Anmeldungen vor dem Laden

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Laden, Nachweis) und ADR-0002 §15
**Requirement**: Anmeldungen nach ADR-0003 §2; kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Bevor der Kern das Laden startet (`laden_starten`), meldet der Host beim Spielstand mit `eigenabschnitt_anmelden` die Quellen von Einstieg, Zeitraffer/Rückkehr/Logbuch (nur Web-Build) und Test-Messung an und meldet den Nachweis genau einmal mit `Kern.nachweis_anmelden(port)` beim Kern an.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.has_feature("web")` wählt den Adapter (`IdbAdapter` im Web, `FakeAdapter` headless und in Tests).

**Control Manifest Rules (this layer)**:
- Required: Der Host meldet jede Quelle vor `laden_starten` mit `eigenabschnitt_anmelden` an; nur die drei reservierten Schlüssel, je einer. Ein anderer Schlüssel oder eine zweite Quelle lässt den Start scheitern.
- Required: `Kern.nachweis_anmelden(port)` vor dem Start des Ladens, genau einmal; ein zweiter Aufruf ist ein Programmfehler.
- Forbidden: Der Host ruft `SpeicherPort` für Sicherungen nicht selbst.

---

## Acceptance Criteria

- [x] Der Host wählt im Web-Build den `IdbAdapter`, sonst den `FakeAdapter` (Quelle des Web-Merkmals injiziert, im Test beide Zweige).
- [x] Mit Fakes ordnet ein Aufruf-Protokoll alle `eigenabschnitt_anmelden` und `Kern.nachweis_anmelden` vor `laden_starten`; die Logbuch-Quelle fehlt außerhalb des Web-Builds.
- [x] Der Nachweis wird genau einmal angemeldet; ein zweiter Versuch lässt den Start scheitern.
- [x] `laden_starten` wird erst nach den Anmeldungen und nur einmal je Start gerufen.

---
- [x] **AC-B1** (aus host/009, Koordinator 2026-12-14) `platz_schreiber_bauen` erhält dieselbe `HostUhr`-Instanz, die der Kern bekam (`Host.Ergebnis.uhr`); Identitätsvergleich im Test.
- [x] **AC-B2** (Review Sprint 15, aus host/009, weltdaten/023, brennpunkte/001, ereignisse/001) `Host.starten` reicht `LadeBefund.brennpunkte_regeln`, `LadeBefund.ereignis_regeln` und `LadeBefund.protokoll` (Stufe 5/6 und Prüfung 7) heute an niemanden weiter; nur `befund.regeln` erreicht den Kern. Festlegen und im Test belegen, wer die Klasse-B-Befunde erhält (Fachsysteme per Konstruktor oder Anmeldung) und wohin das Entwicklerprotokoll geht. Der Kern-Teil (Konstruktorparameter von `Kern`) gehört zu Bahn K / simulationskern/055.
- [x] **AC-B3** (offener Befund aus host/016, Koordinator 2026-12-14) Der Host ruft `HostScheiben.drosselung_setzen()` beim Start und `HostScheiben.scheibe_gemessen()` je Iteration nicht auf. Beides verdrahten und im Test belegen. **Offen:** `Kern.bild()` liefert die Ereigniszahl der Scheibe nicht (void), und eine Klasse-B-Datei des Hosts mit `drossel_*` fehlt unter `assets/data/`. Teil erledigt: `Eingaben.drossel_werte` baut die `Drosselung` und ruft `drosselung_setzen` beim Start (`test_ac_b3_teil_drosselung_wird_beim_start_gesetzt`). Rest: Befund an Bahn K (Ereigniszahl) und Datei-Befund unten. **Übertrag 2026-12-14 (Koordinator):** Der Rest geht als AC-B1 nach `story-012-leerlaufmodus.md`.

## Implementation Notes

- Die Quellen selbst liefern ihre Epics (Einstieg, Zeitraffer, Rückkehr, Logbuch, Messung); die Story nutzt Fakes mit demselben Schnittstellen-Typ.
- Im Testgerüst übernimmt das Testgerüst diese Anmeldung, nicht der Host.

---

## Out of Scope

- Verdrahtung von Kern und Ports: Story 009
- Inhalt der Eigenabschnitte und des Nachweises (Epics der Fachsysteme)

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_anmeldungen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_anmeldungen_test.gd` — must exist and pass.

**Status**: [x] `tests/integration/host/host_anmeldungen_test.gd` (16 Tests grün; Gesamtsuite 2159 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`; `production/epics/spielstand/story-009-eigenabschnitte.md`, `production/epics/spielstand/story-027-idb-adapter.md`, `production/epics/spielstand/story-004-fake-adapter-kern.md` (`eigenabschnitt_anmelden`, `IdbAdapter`, `FakeAdapter`), `production/epics/simulationskern/story-013-spielzeit-und-zielzeit.md`, `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md` (`nachweis_anmelden`, `laden_starten`)
- Unlocks: `production/epics/host/story-015-gruendung-und-welt-seed.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Eigenabschnitte liefert Spielstand-Story 009, die Adapter 027 und 004, `nachweis_anmelden` Kern-Story 013, `laden_starten` Kern-Story 049. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Stand**: 2026-12-14 (S16-03, Bahn H). Status Complete; der Rest von AC-B3 ist nach host/012 AC-B1 übertragen (Koordinator 2026-12-14). Verdikt story-done: COMPLETE WITH NOTES für AC 1 bis 4, AC-B1, AC-B2; Story als Ganzes BLOCKED durch AC-B3.

**AC-Belege** (alle in `tests/integration/host/host_anmeldungen_test.gd`):
- AC-1: `test_web_waehlt_idb_adapter`, `test_ohne_web_waehlt_fake_adapter`
- AC-2: `test_anmeldungen_stehen_vor_laden_starten`, `test_logbuch_fehlt_ausserhalb_des_web_builds`
- AC-3: `test_nachweis_genau_einmal`, `test_zweiter_nachweis_verhindert_das_laden`, `test_zweite_quelle_je_schluessel_laesst_den_start_scheitern`
- AC-4: `test_laden_starten_nur_einmal_je_start`, `test_neuer_start_erlaubt_neues_laden`, `test_laden_vor_start_ohne_kern_liefert_false`
- AC-B1: `test_ac_b1_platzschreiber_erhaelt_dieselbe_host_uhr` (Identität von `Ergebnis.uhr` und Adapter beim Platzbau)
- AC-B2: `test_ac_b2_klasse_b_befunde_liegen_im_ergebnis`, `test_ac_b2_protokoll_geht_an_die_senke`, `test_ac_b2_protokoll_senke_wird_im_start_gerufen`
- AC-B3 (Teil): `test_ac_b3_teil_drosselung_wird_beim_start_gesetzt`, `test_ohne_drossel_werte_keine_drosselung`

**Eigene Entscheidungen** (Empfehlung):
- Web-Merkmal über die vorhandene `Eingaben.tag_quelle` (Tag `web`); kein eigener Callable.
- `Host.starten` meldet Quellen und Nachweis an (Reihenfolge einstieg, logbuch nur Web, messung, dann Nachweis). `Host.laden_beginnen(e, stand_quelle)` ruft `Kern.laden_starten` danach, einmal je Start; nach einem Fehler in `Ergebnis.fehler` nicht. Grund: `starten` startet bestehende Tests nicht ins Laden.
- Neue Fehlerarten `FEHLER_ANMELDUNG` (`Spielstand.anmeldefehler()` nicht leer) und `FEHLER_NACHWEIS` (zweiter Nachweis).
- `Host.platz_schreiber_bauen(e, ...)` reicht `e.uhr` und `e.adapter` an `Spielstand.platz_schreiber_bauen`; den Aufruf nach dem Laden setzt Kern-Teil A/Ladeweg (Bahn K).
- AC-B2: Wer erhält was. Die Klasse-B-Regeln (`brennpunkte_regeln`, `ereignis_regeln`) liegen als dieselben Instanzen in `Host.Ergebnis`; die Fachsysteme erhalten sie per Konstruktor, sobald `Kern` (oder die Fachsystem-Fabrik) sie durchreicht. Das Entwicklerprotokoll (`befund.protokoll`) geht an `Eingaben.protokoll_senke`, Standard `push_warning`.
- Die `kern_fabrik`-Signatur (sechs Parameter) blieb unverändert.

**Befunde**:
- Bahn K: `Kern._init` nimmt `brennpunkte_regeln` und `ereignis_regeln` nicht an (Teil von AC-B2, simulationskern/055). Der Host hält sie bereit.
- Bahn K: `Kern.bild()` liefert die Ereigniszahl der Scheibe nicht (void). Nötig: Rückgabewert oder Lesefunktion (z. B. `ereignisse_gerechnet_letzte_scheibe() -> int`). Erst dann kann `Host._kern_scheibe` `HostScheiben.scheibe_gemessen(scheibe_us, ereignisse)` je Iteration rufen. AC-B3 bleibt offen.
- Daten: Unter `assets/data/` gibt es keine Klasse-B-Datei des Hosts (weder Scheibenbudget noch `drossel_*`; `stellschrauben.json` und `vorgaben.json` gehören anderen Systemen). Die drei Drosselwerte stehen nur in `tests/fixtures/host/drosselung_werte.json`. Eine Host-Datei samt Lader-Weg ist anzulegen (Koordinator); bis dahin liefert `Eingaben.drossel_werte` die Werte.
- Der Host ruft noch kein `Spielstand.lade_pipeline_bauen` und kein `platz_schreiber_bauen` selbst; das gehört zum Ladeweg (055 Teil A, merged zuerst).
