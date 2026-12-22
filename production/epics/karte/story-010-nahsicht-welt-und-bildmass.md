# Story 010: Nahsicht und Welt auf Ruf, Neuberechnung bei geändertem Bildmaß

> **Epic**: Karte und Netzdarstellung
> **Status**: Done
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (umgesetzt, `/dev-story`; `/story-done`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 4 und 5; States „Ausschnitt“; Edge Case „Bildmaß ändert sich“; AC-17, AC-21)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Nah und Welt, Ausgang Ausschnitt-Zustand), `TR-karte-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

System 17 ruft „Nah“ oder „Welt“; die Karte besitzt Zustand, Mitte und Verschieben. Mitte beim Einschalten ist der zuletzt angetippte Hafen oder Linienpunkt dieses Besuchs, sonst die Mitte der Welt. Wechsel in 250 ms. Ändert sich das Bildmaß (`PlattformLage.lage_geaendert`), rechnet die Karte Maßstab und Platzwahl ohne Übergang neu und behält die Mitte.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Darstellungszustand, Ruf-Schnittstellen); ADR-0009: Web-Plattform-Bündel (§4 Safe Area, `lage_geaendert`)
**ADR Decision Summary**: Ausschnitt und Mitte sind Darstellungszustand der Karte. Jede Änderung der `PlattformLage` löst `lage_geaendert` aus; die Karte rechnet `massstab_ue` und Platzwahl ohne Übergang neu.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Übergänge als `Tween` mit injizierter Zeit im Test; Viewport-Größe über die `PlattformLage`, nicht über `JavaScriptBridge`.

**Control Manifest Rules (this layer)**:
- Required: Darstellungszustand (Kamera, Auswahl) ja, Spielzustand nie.
- Forbidden: `JavaScriptBridge` direkt.

---

## Acceptance Criteria

- [x] **AC-17** (Regel 5) **GIVEN** `KN_REF`, **WHEN** Hamburg angetippt und dann „Nah“ gerufen wird, **THEN** liegt Hamburg nach der Klemmung in der Mitte der Kartenfläche. Ohne Tipp in diesem Besuch liegt die Mitte der Welt dort. Jeder neue Besuch beginnt in der Übersicht.
- [x] **AC-21** **GIVEN** die Nahsicht mit Mitte Hamburg, **WHEN** sich die Bildhöhe von 844 auf 700 dp ändert, **THEN** ist `massstab_ue` neu gerechnet, die Platzwahl ist einmal gelaufen, Hamburg bleibt in der Mitte (nach Klemmung), und es gibt keinen Übergang.

---

## Implementation Notes

- Ausgang „Ausschnitt-Zustand“ (Übersicht/Nahsicht) bei jedem Wechsel, damit 17 den Knopf „Nah“/„Welt“ zeigt.
- Wechsel 250 ms; reduzierte Bewegung: Schlussbild. Während des Laufs wird „Nah“ ignoriert (Story 014).
- Bestehender Auto-Versatz wird bei Bildmaß-Änderung neu gerechnet (Edge Case), ohne Übergang.
- Querformat: dieselbe Formel, die Höhe begrenzt; den Hinweis zeigt 17.
- Ein „Besuch“ beginnt mit dem Öffnen (Rückkehr-Ansicht); die Karte setzt dabei Ausschnitt und letzten Tipp zurück.

---

## Out of Scope

- Story 003: Formeln
- Story 006: Platzwahl-Lauf selbst
- Story 013: Ruf „Welt“ von System 19

---

## Files

- `src/anzeige/karte/karte_ausschnitt.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/integration/karte/karte_ausschnitt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_ausschnitt_test.gd` mit `FAKE_17` und `FestePlattform`, grün.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-006-platzwahl-in-schritten.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-013-einstieg-rechtecke-und-fuehrungsring.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 2/2 in `tests/integration/karte/karte_ausschnitt_test.gd` (mit `FestePlattform`, `KN_REF`;
die Rufe kommen wie von `FAKE_17` direkt an die Karte). AC-17: `test_ac17_nah_nach_tipp_auf_hamburg_steht_hamburg_in_der_mitte_nach_klemmung`,
`test_ac17_ohne_tipp_liegt_die_mitte_der_welt_in_der_mitte`, `test_ac17_jeder_besuch_beginnt_in_der_uebersicht_ohne_letzten_tipp`;
dazu `test_tipp_auf_linienpunkt_ist_die_mitte`, `test_wechsel_dauert_250_ms_und_welt_kehrt_zurueck`,
`test_reduzierte_bewegung_zeigt_sofort_das_schlussbild`. AC-21:
`test_ac21_bildhoehe_844_auf_700_rechnet_neu_ohne_uebergang_und_haelt_die_mitte`,
`test_ziehen_verschiebt_die_mitte_die_beim_bildmass_bleibt`.
**Tests**: Karte-Suiten (unit + integration) 133 Tests, Exit 0.
**Test Evidence**: Integrationstest oben. Web-Screenshots `kn-uebersicht.png`, `kn-nah-rotterdam.png` in
`production/qa/evidence/karte-010-013/` (siehe `evidence.md`).
**Deviations**:
- ADVISORY: Datei `karte_ausschnitt.gd` gab es schon (Story 007); sie bekommt die Mitte der Nahsicht im Referenzraum. Nah, Welt,
  Mitte und Bildmaß wertet `Karte` aus (`nah`, `welt`, `_transform_lesen`).
- ADVISORY: „Besuch beginnt“ hat keinen eigenen Ruf. Annahme: `lauf(true)` und `ende()` von 16 beginnen einen Besuch
  (Übersicht ohne Übergang, letzter Tipp vergessen). Ohne Lauf kommt nur `ende()`.
- ADVISORY: Bildmaß-Änderung erkennt die Karte an geänderter Kartenfläche oder geändertem `massstab_ue` (Bildgröße, Safe Area,
  `leiste_h`, Hinweisband). Dann endet ein Wechsel sofort, der Versatz der Nahsicht kommt aus der gehaltenen Mitte, und die
  Namen gleiten nach dem neuen Platzwahl-Lauf nicht. Der Lauf selbst geht wie immer über Schritte (Regel 11).
- ADVISORY: Wechsel mit ease-out (kubisch); die Kurve legt das GDD nicht fest. Er rückt erst ab dem Bild nach dem Ruf vor.
- ADVISORY: Querformat-Hinweis gehört 17; die Karte rechnet dieselbe Formel.
- FIX 2026-12-22: Die Platzwahl nach einem animierten Wechsel rechnete mit der Transformation am Anfang des Übergangs
  (und mit dem Auto-Versatz). Jetzt rechnet sie mit der Ruhe-Transformation des Ziels (`KarteBild.transform_ruhe`).
  Regressionstest `test_platzwahl_nach_animiertem_wechsel_rechnet_mit_dem_ziel` (vor dem Fix rot gesehen).
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- `ausschnitt_ms` 250 in `karte.json` · kept 2026-12-22
- Neue öffentliche Helfer: `KarteFormeln.nah_versatz_mitte`, `KarteFormeln.mitte_aus_versatz`, `KarteTransform.nach_referenz`,
  `KarteAusschnitt.mitte`, `KarteAusschnitt.anteil_weich` · kept 2026-12-22
