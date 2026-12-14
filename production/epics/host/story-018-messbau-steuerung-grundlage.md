# Story 018: MessbauSteuerung, Erzeugung und `zeichnen_erzwingen`

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: keines; ADR-0003 §1 und ADR-0008 §6 und §7
**Requirement**: Messbau-Steuerung nach ADR-0003 §1 (Re-Review R4); kein eigenes TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: `MessbauSteuerung` (`src/host/messbau_steuerung.gd`) erzeugt der Host nur bei `OS.has_feature("messbau")`, also nur, wenn auch `KernEinstellungen.messbau = true` gesetzt ist. Sie ist außerhalb von `KarteSeams` der einzige Aufrufer von `KarteSeams.zeichnen_erzwingen`. Sonden außerhalb des Kerns lesen `KernEinstellungen.messbau` nicht selbst.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.has_feature` ist hier nur im Host zulässig; die Steuerung selbst nutzt es nicht.

**Control Manifest Rules (this layer)**:
- Required: Der Host erzeugt `MessbauSteuerung` nur bei `OS.has_feature("messbau")`.
- Required: `testbau` ist im Messbau `false`; beide Schalter zugleich lassen den Start scheitern.
- Forbidden: Außer `MessbauSteuerung` ruft nur `KarteSeams` selbst `zeichnen_erzwingen`; der Scan-Test erlaubt die Ausnahme allein für `src/host/messbau_steuerung.gd`. Die Steuerung ruft keine Testbau-Seams.

---

## Acceptance Criteria

- [ ] Mit gesetztem Messbau-Tag erzeugt der Host genau eine `MessbauSteuerung` (`_init(karte_seams: KarteSeams)`); ohne Tag erzeugt er keine (Test beider Zweige mit injizierter Tag-Quelle).
- [ ] `zeichnen_erzwingen(an)` reicht den Aufruf an `KarteSeams.zeichnen_erzwingen` weiter; im Spieler-Lauf existiert keine Steuerung und damit kein Aufrufer.
- [ ] Der Scan-Test aus ADR-0008 findet in `src/` keinen Aufruf von `zeichnen_erzwingen` außerhalb von `KarteSeams` und `src/host/messbau_steuerung.gd`.
- [ ] Die Steuerung ruft keine Testbau-Seams (Test mit Fake-Seams, die jeden anderen Aufruf als Fehler melden).

---

## Implementation Notes

- `KarteSeams` liefert das Epic Karte; bis dahin dient ein Fake mit derselben Schnittstelle.
- Klasse `extends RefCounted`, Doc-Kommentare an Klasse und Methoden.

---

## Out of Scope

- Speicher-Sonde: Story 019
- Antwortzeit-Sonde an der Darstellung (Epic Darstellung/Karte)
- Scheibenzeit- und Ereignis-Sonden im Kern (Epic Simulationskern, ADR-0008 §7)

---

## Files

- `src/host/messbau_steuerung.gd`
- `src/host/host.gd`
- `tests/integration/host/host_messbau_steuerung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_messbau_steuerung_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`; Epic Karte (`KarteSeams`), solange nicht vorhanden mit Fake
- Unlocks: `production/epics/host/story-019-messbau-speicher-sonde.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Das Epic Karte hat noch keine Stories; `KarteSeams` ersetzt bis dahin ein Fake.
