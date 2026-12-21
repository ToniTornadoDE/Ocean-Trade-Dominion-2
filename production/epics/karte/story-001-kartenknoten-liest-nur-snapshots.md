# Story 001: Kartenknoten im Host, liest nur Snapshots

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 1 und 2; Edge Case „Hausfarbe fehlt“; AC-12, AC-13, AC-20)
**Requirement**: `TR-karte-001`, `TR-karte-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story legt das Gerüst der Karte unter `src/anzeige/karte/` an: einen Darstellungsknoten, den der Host einhängt und mit seinen Eingaben versorgt, und den festen Leseweg über genau einen Snapshot je Bild. Alle späteren Stories bauen auf diesem Knoten auf. Sie legt außerdem die Ruf- und Melde-Schnittstelle aus TR-karte-008 als leere Methoden und Signale an, damit EO, Zeitraffer und Einstieg dagegen bauen können; die Wirkung kommt in den Stories 010 bis 015.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§1, §2); ADR-0008: Test- und Messinfrastruktur (Architektur-Scan); ADR-0003: Host, Hauptschleife und Web-Plattform (Einhängen, `process_priority`); ADR-0013 (Übergabe `NachweisSchliesszeiten`)
**ADR Decision Summary**: Die Darstellung liest je Bild genau einen unveränderlichen Snapshot über `LesesichtPort` und hält nur Darstellungszustand. Die Karte erhält nie `KommandoPort` und nie eine Referenz auf den Nachweis; der Host übergibt beim Aufbau Wertobjekte ohne Zustand (`NachweisSchliesszeiten`, `KarteSeams.messbau`).
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-07 (ADR-0008); 2026-12-14 (ADR-0003); 2026-12-19 (ADR-0013)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract`-Klassen und typisierte Rückgaben (4.5 bis 4.7) liegen nach dem Wissensstand; `low_processor_mode` im Web nur durch Spike belegt (ADR-0003).

**Control Manifest Rules (this layer)**:
- Required: Nach `Kern.bild()` holt die Karte in `_process` genau einmal `LesesichtPort.snapshot()` und liest in diesem Bild nur daraus.
- Required: Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`; leer gilt Minze `#40D0B0`.
- Forbidden: Referenz auf `KommandoPort`, auf den Nachweis, auf das `LesesichtRegister`, auf Kern-Interna oder `JavaScriptBridge`; Laden von Pfaden unter `src/systeme/`.
- Forbidden: Lesen aus mehr als einem Snapshot in einem Bild.

---

## Acceptance Criteria

*From GDD `design/gdd/karte-und-netzdarstellung.md`, scoped to this story:*

- [x] **AC-12** (Regel 1) **GIVEN** `KN_M` mit Prüfsumme P des Simulationszustands, **WHEN** die Karte 1000 Bilder zeichnet und 50 Tipps, 10 Wechsel Nah und Welt und 10 Fokus-Rufe erhält, **THEN** ist das Kommando-Log leer und P unverändert.
- [x] **AC-13** (Regel 2) **GIVEN** zwei Fake-Snapshots mit den Kennungen 7 und 8, **WHEN** ein Bild gezeichnet wird, während Snapshot 8 eintrifft, **THEN** tragen alle Ebenen des Bildes dieselbe Kennung.
- [x] **AC-20** **GIVEN** keine Hausfarbe in der Lesesicht, **WHEN** gezeichnet wird, **THEN** stehen eigene Routen, Ringe und Marken in `#40D0B0`.
- [x] **Einhängen** (ADR-0003, ADR-0007 §1, ADR-0013): Der Host hängt die Karte im Produktionsstart ein und übergibt `LesesichtPort`, `PlattformLage`, `NachweisSchliesszeiten`, die Quelle des wirksamen Werts „Bewegung reduzieren“ und `KarteSeams` mit `messbau`. Der Architektur-Scan findet unter `src/anzeige/karte/` keine Referenz auf `KommandoPort`, `PrognosePort`, den Nachweis oder `LesesichtRegister`.

---

## Implementation Notes

*Derived from ADR-0007 §1, §2 and Key Interfaces:*

- Knoten unter `src/anzeige/karte/`; `process_priority` über dem Host (-1000), damit die Karte nach der Kern-Scheibe liest.
- Je `_process` ein `snapshot()`; das Objekt wird bis zum Zeichnen gehalten. Jede Ebene trägt in der Zeichenliste die `snapshot_id` (Grundlage für AC-13 und Story 002).
- Ruf-Eingänge (TR-karte-008) als Methoden: `nah()`, `welt()`, `fokus(…)`, `linienfilter(…)`, `hafenauswahl(…)`, `hafenwahl(…)`, `sheet_oberkante(dp)`, `lauf(…)`, `t_lauf(…)`, `ende()`, `halbblatt_oberkante(dp)`, `einstieg(…)`. Ausgänge als Signale: Treffer, Ausschnitt-Zustand, Element-Rechtecke, „Tipp im Lauf“, „Ende der Einsetz-Folge“. Namen beim Bau festlegen und in dieser Datei unter Files nachtragen.
- Die einzige Meldung mit Wirkung nach außen ist `Host.nachweis_folge_begonnen(t_z)` (Story 015). Dafür hält die Karte eine schmale Host-Schnittstelle, nicht den Host-Knoten mit allen Methoden, wenn das den Scan vereinfacht.
- Die Quelle des wirksamen Werts „Bewegung reduzieren“ (EO Regel 24) baut noch niemand: als injizierte Quelle mit Fake vorsehen, wie `teil2_quellen.bewegung_reduziert()` im Einstieg; bis EO sie liefert, gilt `PlattformLage.reduzierte_bewegung_system`.
- Tests nutzen Fake-Lesesichten je Fachsystem (Fixture `KN_M`, Dependency Injection, kein Simulationskern) und für AC-12 den echten Kern mit Prüfsumme.

---

## Out of Scope

- Story 002: Inhalt und Ordnung der Zeichenliste
- Stories 010 bis 015: Wirkung der Rufe
- Story 009: wann gezeichnet wird

---

## Files

- `src/anzeige/karte/karte.gd`, `karte.tscn`, `karte_seams.gd`, `karte_bild.gd`, `karte_host_port.gd`, `karte_werte.gd` (neu)
- `assets/data/darstellung/karte.json` (neu)
- `src/host/host.gd` (Einhängen, `_karte_anhaengen`, `Eingaben.karte_werte_roh`, `Ergebnis.karte`)
- `tests/unit/karte/karte_snapshot_test.gd`, `tests/integration/karte/karte_nur_lesen_test.gd`, `tests/support/karte/karte_fakes.gd` (neu)
- Fixtures `KN_REF`, `KN_M`, `KN_S1` als JSON: zurückgestellt auf die Stories, die sie brauchen (hier genügen der Kern SZ und Fake-Ports).

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_nur_lesen_test.gd` (AC-12, Scan) und `tests/unit/karte/karte_snapshot_test.gd` (AC-13, AC-20), grün.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: None (Host, `LesesichtPort`, `NachweisSchliesszeiten` und `PlattformLage` bestehen)
- Unlocks: alle übrigen Stories dieses Epics

---

## Completion Notes

**Verdict**: COMPLETE WITH NOTES (2026-12-21). ACs 4/4 durch Tests gedeckt (AC-12 `karte_nur_lesen_test::test_karte_aendert_den_simulationszustand_nicht`, AC-13 `karte_snapshot_test::test_alle_ebenen_eines_bildes_tragen_dieselbe_kennung`, AC-20 `test_ohne_lesesicht_gilt_minze` u. a., Einhängen/Scan `test_host_haengt_die_karte_im_produktionsstart_ein`, `test_karte_haelt_keine_verbotene_referenz` mit Gegenprobe).
**Commits**: 4296b83d, ae6bf8eb (Stub `hafenwahl` mit `form`/`hohl`).
**Tests**: Karte-Suiten plus `host_messbau_steuerung_test` grün (33 Tests, Exit 0). Volllauf `tools/ci/run-tests.sh` (Stand 2026-12-21 23:xx, Arbeitsbaum mit fremden uncommitteten Änderungen): 5443 Tests, 4 Fehlschläge, Exit 100. Alle vier in fremden Bereichen, keiner in Karte oder Host-Einhängen: `plattform_shell_presets_test` (2, popstate/matchMedia aus der Web-Plattform-Session), `simulationskern_architektur_scan_test` (`systeme/messung/lwme_text.gd:51 wanduhr`), `simulationskern_architektur_scan_systeme_test` (`messung_eingriffe.gd:NachweisZustand`). Alle Karte-Tests grün. Der Volllauf ist damit nicht grün; die vier Fehler gehören den Sessions Web-Plattform und Messung.
**Run result**: N/A — die Karte zeichnet noch nichts (Zeichnen folgt Story 002); es gibt nichts Sichtbares zu belegen.
**Own calls**: (1) Ruf-Parameter der Stubs provisorisch (`fokus([])`, `linienfilter(-1)`, `hafenauswahl(-1)`, `hafenwahl(PackedInt64Array(), form, hohl)` beenden den jeweiligen Zustand); Signal `treffer(art, kennungen: PackedInt64Array, bildpunkt)` mit Konstanten `TREFFER_*`. (2) `KarteBild` mit 14 leeren Ebenen als Gerüst; Inhalt Story 002. (3) Zusätzliche Eingänge `hinweisband_steht(bool)`, `bewegung_reduziert_setzen(bool)` (Vorrang: gesetzter Wert, injizierte Quelle, Systemwert der Lage). (4) Minze-Rückfall in `assets/data/darstellung/karte.json`; ungültige Datei ist Startfehler `karte`. (5) Karte hat `mouse_filter` IGNORE bis zur Eingabe-Story.
**Offene Punkte**: `Snapshot.sicht(schluessel)` fehlt im Kern (eigene Kern-Story der Zeitraffer-Session): bis dahin liest die Karte die Hausfarbe über eine injizierbare Quelle (`einrichten(..., hausfarbe_quelle)`) beziehungsweise `snapshot.sicht` per `has_method`; der Host übergibt keine Quelle, im Spiel gilt Minze. Die Quelle für „Bewegung reduzieren“ (EO Regel 24) liefert noch niemand: Host übergibt keine, es gilt `PlattformLage`. Der Eintrag im Architektur-Scan der Hausfarbe im Spiel ist damit erst mit der Kern-Story wirksam.
