# Story 011: Fokus mit Auto-Versatz über Sheet und Rückkehr-Halbblatt

> **Epic**: Karte und Netzdarstellung
> **Status**: Done
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (umgesetzt, `/dev-story`; `/story-done`)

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

- [x] **AC-24** (Regel 7, 17) **GIVEN** `KN_REF`, `FAKE_17` und den Brennpunkt Rotterdam (Fokus-Rechteck 160 bis 520), **WHEN** `FAKE_17` Fokus ruft und die Sheet-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp, die Abdeckung liegt mit 70 % auf den Ebenen 3 bis 12; beim Schließen fährt sie in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.
- [x] **AC-41** (Regel 7, Halbblatt, 16) **GIVEN** `KN_REF`, `FAKE_16` und ein bereiter Nachweis, dessen Bahn das Fokus-Rechteck 160 bis 520 bildet, **WHEN** `FAKE_16` die Halbblatt-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp. Zeigt der Block NACHWEIS keine Bahn, ist `dy` 0. Schließt das Halbblatt oder wird es zum Logbuch hochgezogen, fährt die Karte in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.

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

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`
- Unlocks: `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`, `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`, `production/epics/karte/story-016-beleg-ruhebild-und-fokus.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 2/2 in `tests/integration/karte/karte_fokus_versatz_test.gd` (`KN_REF`, Rufe wie von
`FAKE_16`/`FAKE_17` direkt an die Karte). AC-24: `test_ac24_fokus_rotterdam_mit_sheet_470_verschiebt_um_minus_66_in_200_ms`
(Fokus-Rechteck 160 bis 520, nach 100 ms dazwischen, nach 200 ms −66; Abdeckung 0,7 auf Ebene 4, frei Hafen und Marke, Land
0; Schließen fährt in 200 ms zurück), `test_ac24_reduzierte_bewegung_ohne_uebergang`,
`test_verschwindet_der_brennpunkt_bleiben_freistellung_und_versatz`. AC-41: `test_ac41_halbblatt_470_mit_bahn_verschiebt_um_minus_66`
(auch zurück beim Schließen und beim Hochziehen zum Logbuch), `test_ac41_ohne_bahn_ist_dy_null`,
`test_ac41_reduzierte_bewegung_ohne_uebergang`.
**Tests**: Karte-Suiten (unit + integration) 139 Tests, Exit 0.
**Test Evidence**: Integrationstest oben. Web-Screenshots `kn-fokus-rotterdam-sheet.png`, `kn-fokus-dakar-auto-versatz.png` in
`production/qa/evidence/karte-010-013/`; das Aussehen der Freistellung belegt Story 016 (AC-29).
**Deviations**:
- ADVISORY: Abdeckung ohne Maske: Jeder nicht freigestellte Eintrag der Ebenen 3 bis 12 trägt die Deckkraft
  (`Zeichenliste.Eintrag.abdeckung`) und wird um diesen Anteil zum Petrol-Grund gemischt. So bleiben Land und Küste sicher
  frei (Regel 12), es entsteht keine Kreiskante. Der weiche Rand 16 dp fehlt; Aussehen und Rand gehören Story 016. Ebene 13
  bekommt noch keinen eigenen Eintrag.
- ADVISORY: Auto-Versatz hängt an jeder Abdeckung mit offenem Sheet (auch Hafenauswahl und Linienfilter, Regel 7
  „freigestellte Elemente“). `dy` wird neu gerechnet bei Sheet- oder Halbblatt-Oberkante, Abdeckungs-Ruf und Bildmaß-Änderung
  (dort ohne Übergang), nicht je Bild. Die Bildhöhe oder mehr heißt „kein Sheet“ (so meldet die EO das Schließen).
- ADVISORY: Halbblatt: Die Nachweis-Lesesicht hat noch keine Bahn-Geometrie. Neue Quelle
  `Karte.nachweis_bahnen_quelle_setzen(func(snapshot) -> Array[PackedVector2Array])` (Referenzraum); Lieferant fehlt (16/021).
  Oberkante ≤ 0 heißt „zum Logbuch hochgezogen“ (Annahme).
- ADVISORY: `fokus(elemente)`: Element `[kennung, ort]` (wie im Treffer) oder eine Kennung allein (Hafen, wenn die
  Brennpunkt-Quelle oder Weltdaten/Bild den Hafen kennen, sonst Linie). Freistellung Hafen: Kern, Name, Marke, Frachtpunkte;
  Linie: Route, ihre Rümpfe, Kerne und Namen ihrer Häfen. Die volle Tabelle aus Brennpunkte und Maßnahmen folgt mit Story 016.
- ADVISORY: Messing im Fokus (Regel 12): Die Karte zeichnet noch keine Prognose-Bahnen (Ebene 6); nichts zu tun.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- `abdeckung_ms` 200, `versatz_ms` 200, `abdeckung_deckkraft` 0,7 in `karte.json` · kept 2026-12-22
- Neue öffentliche API: `KarteAbdeckung` (neu), `Karte.abdeckung()`, `Karte.fokus_rechteck()`,
  `Karte.nachweis_bahnen_quelle_setzen()`, `KarteBild.versatz_dy`, `Zeichenliste.Eintrag.abdeckung` · kept 2026-12-22
