# Story 004: Rumpfort auf der Bogenlänge, fremde und KI-Linien, Heckwelle ohne Wirkung

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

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

- [ ] **AC-9** (`rumpf_ort`) **GIVEN** einen Abschnitt von 10 000 s auf einem Bogen von 120 dp, **WHEN** `t − t_start` 3600 ist, **THEN** steht der Rumpf 43,2 dp hinter dem Start. Bei `t_ankunft = t_start` steht er am Ziel, bei `t < t_start` am Start, bei `t > t_ankunft` am Ziel.
- [ ] **AC-26** (KI-Reederei, Engpass) **GIVEN** eine KI-Linie mit Stau und eine eigene Linie, **WHEN** gezeichnet wird, **THEN** ist die KI-Linie 2 dp in `#9C9888` ohne Ringe, Stundenmarken, Messing, Nachweis und Engpass-Marke.
- [ ] **Schiffe AC-53** (Logic) **GIVEN** `SR`, **WHEN** es einmal mit Heckwelle und einmal ohne läuft, **THEN** ist P gleich. Die Phase der Heckwelle je Rumpf ist `quelle mod 1600` ms.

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
- `tests/unit/karte/karte_rumpf_ort_test.gd`, `tests/unit/karte/karte_fremde_linien_test.gd` (neu)
- `tests/integration/karte/karte_heckwelle_pruefsumme_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: die drei Testdateien oben — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-002-zeichenliste-und-ebenenfolge.md`
- Unlocks: `production/epics/karte/story-018-beleg-ruempfe-und-heckwelle.md`, `production/epics/karte/story-009-bildrate-und-render-on-demand.md`
