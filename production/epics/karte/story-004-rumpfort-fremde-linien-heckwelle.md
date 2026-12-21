# Story 004: Rumpfort auf der Bogenlänge, fremde und KI-Linien, Heckwelle ohne Wirkung

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 2, 8, 9; Formel `rumpf_ort`; AC-9, AC-26); übertragen aus `design/gdd/schiffe-und-reisen.md` AC-53 (Schiffe-Epic, Definition of Done)
**Requirement**: `TR-karte-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Rümpfe aus der Lesesicht von Schiffe und Reisen in die Zeichenliste: fahrende werden zwischen Snapshots auf der Bogenlänge weiterbewegt, stehende stehen. Fremde Linien, auch die der KI-Reederei, kommen als Ebene 3 in Fremd 1 mit 2 dp und ohne Zeichen einer Entscheidung.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §5 Interpolation nur fahrender Rümpfe)
**ADR Decision Summary**: Ein Bild liest einen Snapshot; zwischen zwei Snapshots interpoliert die Karte nur fahrende Rümpfe (KN Regel 9). Die Heckwelle ist reine Darstellung und berührt die Prüfsumme nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bogenlänge über `Curve2D.get_baked_length()`/`sample_baked()` oder eigene Tabelle; die Wahl beim Bau gegen 4.7.2 prüfen (Engine-Referenz).

**Control Manifest Rules (this layer)**:
- Required: Zwischen Snapshots interpoliert die Karte nur fahrende Rümpfe.
- Forbidden: Darstellung schreibt nie in Spielzustand.

---

## Acceptance Criteria

- [x] **AC-9** (`rumpf_ort`) **GIVEN** einen Abschnitt von 10 000 s auf einem Bogen von 120 dp, **WHEN** `t − t_start` 3600 ist, **THEN** steht der Rumpf 43,2 dp hinter dem Start. Bei `t_ankunft = t_start` steht er am Ziel, bei `t < t_start` am Start, bei `t > t_ankunft` am Ziel.
- [x] **AC-26** (KI-Reederei, Engpass) **GIVEN** eine KI-Linie mit Stau und eine eigene Linie, **WHEN** gezeichnet wird, **THEN** ist die KI-Linie 2 dp in `#9C9888` ohne Ringe, Stundenmarken, Messing, Nachweis und Engpass-Marke.
- [x] **Schiffe AC-53** (Logic) **GIVEN** `SR`, **WHEN** es einmal mit Heckwelle und einmal ohne läuft, **THEN** ist P gleich. Die Phase der Heckwelle je Rumpf ist `quelle mod 1600` ms.

---

## Implementation Notes

- `a = clamp((t − t_start) / (t_ankunft − t_start), 0, 1)`, wenn `t_ankunft > t_start`, sonst `a = 1`; Ort = Punkt bei Bogenlänge `a · kartenlaenge_bogen`, nicht beim Kurvenparameter.
- `t` ist die Spielzeit des gezeigten Snapshots plus die vergangene sichtbare Zeit seit dem Snapshot; im Lauf die Zeit von System 16 (Story 014).
- Fremde Linien: Besitzer ≠ Spieler, Farbe Fremd 1 `#9C9888` (KI-Reederei Open Question 6), 2 dp; Engpass, Prognose und Nachweis liest die Karte nur für den Besitzer des Spielers (Regel 1).
- Heckwelle: Phase `quelle mod 1600` ms; sie wird nur gezeichnet, nie gerechnet in den Kern.

---

## Out of Scope

- Story 018: Aussehen der Rümpfe je Zustand und der Heckwelle (Visual)
- Story 009: Takt, mit dem die Rümpfe neu gezeichnet werden
- Story 008: Treffer auf einen Rumpf

---

## Files

- `src/anzeige/karte/ebene_rumpf.gd`, `src/anzeige/karte/ebene_linien.gd` (neu)
- `src/anzeige/karte/karte_bogen.gd` (neu; Polylinie und Bogenlängen-Tabelle, von beiden Ebenen genutzt)
- `assets/data/darstellung/karte.json`, `src/anzeige/karte/karte_werte.gd` (ergänzt um `fremd_1`, `fremd_strich`, `eigene_strich`, `rumpf_l`, `rumpf_strich`, `heckwelle_l`, `heckwelle_ms`)
- `tests/unit/karte/karte_rumpf_ort_test.gd`, `tests/unit/karte/karte_fremde_linien_test.gd` (neu)
- `tests/integration/karte/karte_heckwelle_pruefsumme_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: die drei Testdateien oben — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-002-zeichenliste-und-ebenenfolge.md`
- Unlocks: `production/epics/karte/story-018-beleg-ruempfe-und-heckwelle.md`, `production/epics/karte/story-009-bildrate-und-render-on-demand.md`

---

## Completion Notes

**Completed**: 2026-12-21
**Verdict**: COMPLETE WITH NOTES. ACs 3/3. AC-9 in `tests/unit/karte/karte_rumpf_ort_test.gd`: `test_ac9_nach_3600_s_steht_der_rumpf_43_2_dp_hinter_dem_start`, `test_ac9_klemmung_am_start_und_am_ziel`, dazu `test_ort_folgt_der_bogenlaenge_nicht_dem_parameter` (gekrümmter Bogen, Gegenprobe Kurvenparameter) und `test_bogenlaenge_hamburg_rotterdam_ist_67_1` (Weltdaten Example). AC-26 in `tests/unit/karte/karte_fremde_linien_test.gd`: `test_ac26_ki_linie_ist_2_dp_fremd_1_ohne_zeichen_einer_entscheidung`. Schiffe AC-53 in `tests/integration/karte/karte_heckwelle_pruefsumme_test.gd`: `test_ac53_p_ist_mit_und_ohne_heckwelle_gleich` (echtes `SR` über `SrLauf`, stundenweise Lesesicht, Rümpfe und Heckwellen gebaut; P mit Heckwelle = ohne Heckwelle = ohne Karte, Heckwellen-Elemente > 0, E = 0) und `test_heckwelle_versatz_ist_quelle_mod_1600`.
**Tests**: Karte-Suiten (unit + integration) 51 Tests, Exit 0.
**Test Evidence**: die drei Testdateien oben. Run-and-observe: N/A für diese Logic-Story; die Module sind noch nicht in `Karte._elemente_lesen` verdrahtet (siehe Deviations), sichtbar wird es mit den Belegstories 016 und 018.
**Deviations**:
- ADVISORY: `EbeneRumpf` und `EbeneLinien` sind reine Bausteine und noch nicht in `Karte._elemente_lesen` eingehängt. Es fehlen `Snapshot.sicht()` im Kern (Kern-Story, seit Story 001 offen) und die Darstellungsdaten der Weltdaten (Hafenlagen, Bögen) als Leseweg der Karte. Die Verdrahtung kommt mit Story 009 bzw. der ersten Story, die beides hat.
- ADVISORY: AC-26 Negativteil (keine Ringe, Stundenmarken, Messing, Nachweis, Engpass-Marke) ist im Moment trivial erfüllt, weil diese Zeichen noch nicht gebaut werden. `EbeneLinien.zeichen_erlaubt` ist die Prüfstelle für die Stories, die sie bauen (025, 021, 022).
- ADVISORY: `t` (Spielzeit des Snapshots plus sichtbare Zeit) übergibt der Aufrufer; die Quelle im Lauf (System 16) verdrahtet Story 014.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- Bogenlänge über eigene Tabelle auf der 64-teiligen Polylinie (`KarteBogen`), nicht `Curve2D` (Engine Notes: bitgleich, keine Back-Auflösung) · kept 2026-12-21
- Ort und Richtung im Referenzraum gerechnet: Der Anteil der Bogenlänge ist unter dem gleichförmigen Maßstab gleich; nur unter der Stauchung im Lauf weicht er leicht ab · kept 2026-12-21
- Eigene stehende Rümpfe auf Ebene 7 mit Sortierschlüssel `quelle + 2^48`, damit fremde darunter liegen (Regel 8) · kept 2026-12-21
- Heckwelle: Element `rumpf` gegen die Fahrtrichtung, Länge `heckwelle_l · (0,5 + 0,5 · Phase)`, Phase `((sicht_ms + quelle mod 1600) mod 1600) / 1600`; Aussehen endgültig in Story 018 · kept 2026-12-21
- Platzhalterwerte `rumpf_l` 16, `rumpf_strich` 4, `heckwelle_l` 10, `eigene_strich` 3 in `karte.json` bis Story 018 · kept 2026-12-21
- Fahrend sind `FAEHRT` und `UEBERFUEHRUNG` (Zuordnung im Integrationstest; der Leseweg in der Karte folgt mit der Verdrahtung) · kept 2026-12-21

**Nachtrag 2026-12-22 (Verdrahtung):** In `Karte._elemente_lesen` eingehängt; Weltdaten über `KarteWeltdaten` (Host aus `Darstellung`), Lesesichten über `Snapshot.sicht` mit injizierter Quelle als Rückfall; `karte.tscn` auf `MOUSE_FILTER_STOP`. Beleg: `production/qa/evidence/karte-verdrahtung/`.
