# Story 018: MessbauSteuerung, Erzeugung und `zeichnen_erzwingen`

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] Mit gesetztem Messbau-Tag erzeugt der Host genau eine `MessbauSteuerung` (`_init(karte_seams: KarteSeams)`); ohne Tag erzeugt er keine (Test beider Zweige mit injizierter Tag-Quelle).
- [x] `zeichnen_erzwingen(an)` reicht den Aufruf an `KarteSeams.zeichnen_erzwingen` weiter; im Spieler-Lauf existiert keine Steuerung und damit kein Aufrufer.
- [x] Der Scan-Test aus ADR-0008 findet in `src/` keinen Aufruf von `zeichnen_erzwingen` außerhalb von `KarteSeams` und `src/host/messbau_steuerung.gd`.
- [x] Die Steuerung ruft keine Testbau-Seams (Test mit Fake-Seams, die jeden anderen Aufruf als Fehler melden).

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

## Completion Notes

- Umsetzung: `src/host/messbau_steuerung.gd` (`MessbauSteuerung`, `extends RefCounted`); `Host.starten` erzeugt bei gesetztem Tag `messbau` und gelieferten `Eingaben.karte_seams` genau eine Steuerung (`Ergebnis.messbau_steuerung`), sonst `null`. `host.gd` nennt `zeichnen_erzwingen` nicht.
- AC1: `test_ac1_mit_tag_genau_eine_steuerung`, `test_ac1_ohne_tag_keine_steuerung`, `test_ac1_zwei_starts_...`. AC2: `test_ac2_zeichnen_erzwingen_wird_weitergereicht`, `test_ac2_ueber_den_host_...`; Spieler-Lauf: `test_ac1_ohne_tag_keine_steuerung`. AC3: `test_ac3_scan_kein_aufruf_ausserhalb_der_erlaubten_dateien` (Ausnahmen: `messbau_steuerung.gd`, künftig `src/anzeige/karte/karte_seams.gd`). AC4: `test_ac4_steuerung_ruft_keine_testbau_seams`.
- Abweichung (offen): `_init` ist als `karte_seams: RefCounted` typisiert und ruft dynamisch auf, weil `KarteSeams` noch nicht existiert (Fake nach technical-director). Mit dem Epic Karte auf `KarteSeams` umstellen und den Scan-Test auf die echte Datei prüfen. Deshalb bleibt die Story In Progress.
- Eigene Entscheidung: Tag gesetzt, aber `karte_seams == null`: keine Steuerung, kein Fehler.
- Der Scan-Test liegt in der Story-Testdatei, nicht in einem projektweiten Scan (der aus ADR-0008 §6 existiert noch nicht).

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_messbau_steuerung_test.gd` — must exist and pass.

**Status**: [x] Created, 10 Testfälle grün (Einzellauf und Gesamtsuite 2178 Fälle, Exit 0)

---

## Dependencies

- Depends on: `production/epics/host/story-009-host-verdrahtung-kern.md`; Epic Karte (`KarteSeams`), solange nicht vorhanden mit Fake
- Unlocks: `production/epics/host/story-019-messbau-speicher-sonde.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Das Epic Karte hat noch keine Stories; `KarteSeams` ersetzt bis dahin ein Fake.

**Abschluss (Koordinator 2026-12-14):** COMPLETE WITH NOTES gilt als Abschluss. Die Umstellung von `RefCounted` auf `KarteSeams` in `messbau_steuerung.gd` und `Eingaben.karte_seams` samt Scan auf die echte Datei geht an die erste Story des Epics Karte, die `KarteSeams` anlegt; dort als AC-B aufnehmen, sobald das Epic Stories hat.
