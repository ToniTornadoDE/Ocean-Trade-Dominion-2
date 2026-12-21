# Story 009: Bildrate und Render-on-Demand, versteckter Tab, reduzierte Bewegung

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 16; Formel `bildrate`; Edge Cases „Zeit“ und „Snapshot springt zurück“; AC-8)
**Requirement**: `TR-karte-003`, `TR-karte-010`, `TR-karte-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet nur bei neuem Snapshot mit sichtbarer Änderung, während eines Übergangs, beim Ziehen oder im Bewegungstakt nach `bildrate`. Sie kündigt ein Bild im Bild davor beim Host an. Reduzierte Bewegung schaltet Heckwelle und Übergänge ab.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Render-on-Demand); ADR-0003: Host, Hauptschleife und Web-Plattform (`low_processor_mode`, Sichtbarkeit); ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung)
**ADR Decision Summary**: `queue_redraw()` nur in den vier Fällen von §5; Bewegungstakt als ganzzahliger Abstand in ms, gezählt mit `delta`, `rumpf_fps` als `rumpf_fps_milli`. Die Karte meldet im Bild N mit `Host.zeichnen_angekuendigt(true)`, dass sie in N+1 zeichnet, und erzwingt nie ein Bild. Karte liest nur den wirksamen Wert „Bewegung reduzieren“.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `low_processor_mode` im Browser nur durch Spike belegt; `queue_redraw` auf `CanvasItem`.

**Control Manifest Rules (this layer)**:
- Required: Render-on-Demand nach §5; `rumpf_fps_milli` (Startwert 1000, Bereich 200 bis 2 000), Abstand `1 000 000 / rumpf_fps_milli`; `Host.zeichnen_angekuendigt(true)` im Bild davor.
- Required: `KarteSeams.zeichnen_erzwingen(an)` wirkt nur bei `messbau`; sonst sofort ohne Wirkung.
- Forbidden: ein Bild erzwingen, um den Kern rechnen zu lassen; `zeichnen_erzwingen` außerhalb von `KarteSeams` und `MessbauSteuerung` nennen.

---

## Acceptance Criteria

- [x] **AC-8** (`bildrate`) **GIVEN** Fake-Lesesichten, **WHEN** die Bildrate im Leerlauf bestimmt wird, **THEN** ist sie 10 mit einem fahrenden eigenen Rumpf im Bild, 1 mit nur fremden fahrenden, 0 ohne fahrende und 1 bei reduzierter Bewegung mit eigenem fahrenden Rumpf.
- [x] **Versteckter Tab und Sprung zurück** (Edge Cases „Zeit“ und „Daten“; TR-karte-010): Liegt der Tab im Hintergrund, zeichnet die Karte nichts. Bei der Rückkehr kommt das Bild aus dem aktuellen Snapshot ohne Übergang. Springt der Snapshot in der Zeit zurück, zeigt das Bild den neuen Stand ohne Übergang und ohne Rückwärtsfahrt.
- [x] **Umschalten der reduzierten Bewegung** (Edge Case „Zeit“; TR-karte-011): Wird reduzierte Bewegung während eines Besuchs umgeschaltet, hört die Heckwelle sofort auf; Übergänge gelten ab dem nächsten.
- [x] **Seam** (ADR-0007 §5): `KarteSeams.zeichnen_erzwingen(true)` lässt die Karte bei `messbau` in jedem `_process` zeichnen und `zeichnen_angekuendigt(true)` melden; ohne `messbau` ändert der Aufruf nichts.

---

## Implementation Notes

- `bildrate_ruhe = welle_fps`, wenn ein eigener fahrender Rumpf im Bild ist und keine reduzierte Bewegung gilt; sonst `rumpf_fps`, wenn irgendein fahrender Rumpf im Bild ist; sonst 0. Während Übergang oder Ziehen: Bildrate des Geräts.
- `welle_fps` 10 und `rumpf_fps_milli` 1000 aus `assets/data/darstellung/karte.json`; `rumpf_fps_milli` ist Ganzzahl nach ADR-0004 §2.
- „Im Bild“ heißt: in der aktuellen Kartenfläche des Ausschnitts.
- Die Rückkehr aus dem versteckten Tab erkennt die Karte an einem neuen Snapshot nach einer Pause (Schleife stand); kein eigener Sichtbarkeits-Listener.

---

## Out of Scope

- Story 023: Bildrate am Gerät (10 ± 1, ≤ 1) und Schiffe AC-62
- Story 024: Akku der Heckwelle (AC-36)

---

## Files

- `src/anzeige/karte/karte_takt.gd` (neu), `src/anzeige/karte/karte.gd`, `src/anzeige/karte/karte_seams.gd`
- `src/host/messbau_steuerung.gd` (Aufruf `zeichnen_erzwingen`, falls noch nicht verdrahtet)
- `tests/unit/karte/karte_bildrate_test.gd`, `tests/unit/karte/karte_seams_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_bildrate_test.gd` und `tests/unit/karte/karte_seams_test.gd` — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-004-rumpfort-fremde-linien-heckwelle.md`
- Unlocks: `production/epics/karte/story-023-leistung-am-geraet.md`, `production/epics/karte/story-024-gesten-sperre-und-akku-am-geraet.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 4/4. AC-8 in `tests/unit/karte/karte_bildrate_test.gd`: `test_ac8_bildrate_nach_formel`
(10, 1, 0, 1) und `test_ac8_bildrate_der_karte_aus_dem_bild` (aus der Zeichenliste der echten Karte); dazu
`test_im_leerlauf_zeichnet_die_karte_nicht` (120 Bilder, 0 Anforderungen), `test_eigener_fahrender_rumpf_zeichnet_mit_welle_fps`
(60 Bilder à 1/60 s: 9 bis 11), `test_nur_fremde_fahrende_zeichnen_mit_rumpf_fps`, `test_jedes_taktbild_ist_im_bild_davor_angekuendigt`.
Versteckter Tab und Sprung zurück: `test_rueckkehr_nach_pause_ohne_uebergang`, `test_sprung_zurueck_ohne_uebergang`.
Reduzierte Bewegung: `test_reduzierte_bewegung_stoppt_die_heckwelle_sofort`. Seam in `tests/unit/karte/karte_seams_test.gd`:
`test_erzwungen_im_messbau_zeichnet_jedes_bild_und_kuendigt_an`, `test_ohne_messbau_ohne_wirkung`.
**Tests**: Karte-Suiten (unit + integration) 124 Tests, Exit 0.
**Test Evidence**: die zwei Testdateien oben (Logic). Bildrate am Gerät: Story 023.
**Deviations**:
- ADVISORY: „Neuer Snapshot mit sichtbarer Änderung“ heißt: geänderte Signatur der Zeichenliste ohne die Lage fahrender
  Rümpfe und Heckwellen; die bewegt nur der Takt. Ein Snapshot je Scheibe zeichnet so nicht jedes Bild neu.
- ADVISORY: Rückkehr aus dem versteckten Tab erkennt die Karte an einem Bild mit `delta ≥ pause_ms` (1 000 ms, `karte.json`),
  Sprung zurück an kleinerer `spielzeit_s`; beides beendet laufende Übergänge (Wechsel des Ausschnitts, Gleiten der Namen).
  Kein eigener Sichtbarkeits-Listener. Ein Wechsel des Ausschnitts, der im selben Bild beginnt (Tipp weckt die Schleife aus
  dem Leerlauf), bleibt (`test_im_selben_bild_begonnener_wechsel_bleibt_trotz_langem_delta`). Rümpfe stehen immer am Ort ihres Snapshots, eine Rückwärtsfahrt gibt es nicht.
- ADVISORY: Die Karte kündigt in jedem Bild an (`true` oder `false`), weil der Host die Ankündigung je Bild auf `true`
  zurücksetzt (`HostScheiben.bild_abschliessen`).
- ADVISORY: `rumpf_fps_milli` prüft `KarteWerte` auf Ganzzahl im Bereich 200 bis 2 000; ungültig ist ein Startfehler.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- `welle_fps` 10, `rumpf_fps_milli` 1000, `pause_ms` 1000 in `karte.json` · kept 2026-12-22
- „Im Bild“: Lage des Rumpfs in der Kartenfläche des letzten Bildes · kept 2026-12-22
- Zähler `Karte.zeichen_anforderungen()` für Tests und Messungen · kept 2026-12-22
