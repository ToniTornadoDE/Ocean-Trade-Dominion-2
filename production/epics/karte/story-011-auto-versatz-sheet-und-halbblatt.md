# Story 011: Fokus mit Auto-Versatz über Sheet und Rückkehr-Halbblatt

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 7 und 12; States „Fokus“, „Auto-Versatz“; Edge Cases „Ausschnitt“; AC-24, AC-41)
**Requirement**: `TR-karte-008` (Fokus, Sheet-Oberkante von 17; Halbblatt-Oberkante von 16)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

System 17 ruft Fokus mit einem Brennpunkt und meldet die Sheet-Oberkante; System 16 meldet die Oberkante des Rückkehr-Halbblatts. Die Karte legt die Abdeckung (Petrol-Grund, 70 %, Ebenen 3 bis 12, weicher Rand 16 dp) und verschiebt sich in 200 ms so, dass das Fokus-Rechteck über der Kante liegt; beim Schließen fährt sie zurück.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, Ruf-Schnittstellen; §5 Übergänge lösen Zeichnen aus)
**ADR Decision Summary**: Fokus, Versatz und Abdeckung sind Darstellungszustand der Karte; Übergänge laufen als Tween und lösen Render-on-Demand aus.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Freistellungsmaske mit weichem Rand: Shader oder vorgerechnete Textur; beim Bau gegen den Compatibility-Renderer im Web prüfen.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots; Freistellung nach der Tabelle in Brennpunkte und Maßnahmen.
- Forbidden: Referenz auf `KommandoPort` oder den Nachweis (die Bahnen kommen aus der Lesesicht des Nachweises im Snapshot).

---

## Acceptance Criteria

- [ ] **AC-24** (Regel 7, 17) **GIVEN** `KN_REF`, `FAKE_17` und den Brennpunkt Rotterdam (Fokus-Rechteck 160 bis 520), **WHEN** `FAKE_17` Fokus ruft und die Sheet-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp, die Abdeckung liegt mit 70 % auf den Ebenen 3 bis 12; beim Schließen fährt sie in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.
- [ ] **AC-41** (Regel 7, Halbblatt, 16) **GIVEN** `KN_REF`, `FAKE_16` und ein bereiter Nachweis, dessen Bahn das Fokus-Rechteck 160 bis 520 bildet, **WHEN** `FAKE_16` die Halbblatt-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp. Zeigt der Block NACHWEIS keine Bahn, ist `dy` 0. Schließt das Halbblatt oder wird es zum Logbuch hochgezogen, fährt die Karte in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.

---

## Implementation Notes

- Fokus-Rechteck: Hülle aller freigestellten Elemente samt Namen, in Bildschirm-dp; `auto_versatz` aus Story 003; Übergang 200 ms ease-out; kein Zoom.
- Verschwindet der Brennpunkt bei offenem Sheet, bleiben Freistellung und Versatz, bis 17 den Fokus beendet.
- Messing im Fokus nur dort, wo die Prognose es verlangt (Regel 12).
- Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Einstieg schließen einander aus; der letzte Ruf gilt (gemeinsamer Zustand mit Story 012 und 013).

---

## Out of Scope

- Story 012: Hafenauswahl, Hafenwahl, Linienfilter
- Story 016: Aussehen der Freistellung (AC-29, Brennpunkte AC-35)
- Story 015: Fokus während einer Nachweis-Folge (AC-43)

---

## Files

- `src/anzeige/karte/karte_abdeckung.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/integration/karte/karte_fokus_versatz_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_fokus_versatz_test.gd` mit `FAKE_16` und `FAKE_17`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`
- Unlocks: `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`, `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`, `production/epics/karte/story-016-beleg-ruhebild-und-fokus.md`
