# Story 001: Kartenknoten im Host, liest nur Snapshots

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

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

- [ ] **AC-12** (Regel 1) **GIVEN** `KN_M` mit Prüfsumme P des Simulationszustands, **WHEN** die Karte 1000 Bilder zeichnet und 50 Tipps, 10 Wechsel Nah und Welt und 10 Fokus-Rufe erhält, **THEN** ist das Kommando-Log leer und P unverändert.
- [ ] **AC-13** (Regel 2) **GIVEN** zwei Fake-Snapshots mit den Kennungen 7 und 8, **WHEN** ein Bild gezeichnet wird, während Snapshot 8 eintrifft, **THEN** tragen alle Ebenen des Bildes dieselbe Kennung.
- [ ] **AC-20** **GIVEN** keine Hausfarbe in der Lesesicht, **WHEN** gezeichnet wird, **THEN** stehen eigene Routen, Ringe und Marken in `#40D0B0`.
- [ ] **Einhängen** (ADR-0003, ADR-0007 §1, ADR-0013): Der Host hängt die Karte im Produktionsstart ein und übergibt `LesesichtPort`, `PlattformLage`, `NachweisSchliesszeiten`, die Quelle des wirksamen Werts „Bewegung reduzieren“ und `KarteSeams` mit `messbau`. Der Architektur-Scan findet unter `src/anzeige/karte/` keine Referenz auf `KommandoPort`, `PrognosePort`, den Nachweis oder `LesesichtRegister`.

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

- `src/anzeige/karte/karte.gd`, `src/anzeige/karte/karte.tscn`, `src/anzeige/karte/karte_seams.gd` (neu)
- `src/host/host.gd` (Einhängen, Übergabe der Eingaben)
- `tests/unit/karte/karte_snapshot_test.gd`, `tests/integration/karte/karte_nur_lesen_test.gd` (neu)
- `tests/fixtures/karte/` (Fixtures `KN_REF`, `KN_M`, `KN_S1`, Fake-Lesesichten) (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_nur_lesen_test.gd` (AC-12, Scan) und `tests/unit/karte/karte_snapshot_test.gd` (AC-13, AC-20), grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (Host, `LesesichtPort`, `NachweisSchliesszeiten` und `PlattformLage` bestehen)
- Unlocks: alle übrigen Stories dieses Epics
