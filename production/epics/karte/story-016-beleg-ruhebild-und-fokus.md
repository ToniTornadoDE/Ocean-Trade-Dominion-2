# Story 016: Beleg Ruhebild, Graustufen, Fokus und KI-Linie

> **Epic**: Karte und Netzdarstellung
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (Teilbeleg, `/story-done` BLOCKED)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Visual/Audio Requirements; Regeln 12 und 13; AC-28, AC-29); übertragen aus `design/gdd/ki-reederei.md` AC-46 (KI-Epic, „An dieses Epic verwiesen“) und `design/gdd/brennpunkte-und-massnahmen.md` AC-35 (Brennpunkte-Epic, Übertrag „Karte im Fokus“)
**Requirement**: `TR-karte-001` (Darstellung der gelesenen Lesesichten); Visual-Kriterien ohne eigene TR
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die erste Bildprüfung der Karte im Web-Build: Ruhebild mit Freihaltezone und Rändern, Graustufen-Unterscheidbarkeit, weiche Freistellung im Fokus, die KI-Linie in Fremd 1 und das Brennpunkt-Bild in Ruhe und Fokus.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §5)
**ADR Decision Summary**: Jedes Bild kommt aus einem Snapshot; Farben der Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web; 2D-Linien ohne Antialiasing-Saum (4.7) — Strichbreiten im Screenshot nachmessen.

**Control Manifest Rules (this layer)**:
- Required: Hausfarbe nur aus der Lesesicht, leer `#40D0B0`.
- Forbidden: Farbtabelle der Hausfarben selbst lesen.

---

## Acceptance Criteria

- [ ] **AC-28** `kn-ruhe.png` und `kn-ruhe-grau.png` **GIVEN** `KN_M` in Ruhe, **WHEN** aufgenommen, **THEN** liegt in der Übersicht kein Kartenelement in der Freihaltezone und kein Hafen in den 20-dp-Rändern seitlich oder im 24-dp-Rand unter der Safe Area; in Graustufen sind Route, fremde Linie, Prognose, Nachweis und Engpass-Marke unterscheidbar.
- [x] **AC-29** `kn-fokus.png` **GIVEN** Fokus auf Rotterdam, **WHEN** aufgenommen, **THEN** sind Land und Küste nicht abgedeckt, der Rand der Freistellung ist weich (16 dp), und es gibt keine Kreiskante in der Landfläche.
- [ ] **KI-Reederei AC-46** (Visual) **GIVEN** den Web-Build mit dem Zustand nach AC-15 (KI-Linien [5, 6] und [5, 7]) und einer Linie von Besitzer 1, **WHEN** die Karte bei 390 × 844 gezeigt wird, **THEN** hat der Mittelpixel jeder KI-Linie `#9C9888` und die KI-Linie ist 2 dp breit, die eigene Route 3 bis 5 dp (Karte und Netzdarstellung, Regel 8, Ebenen 3 und 4; Open Question 6); die KI-Rümpfe haben die gedämpfte Knochenweiß-Stufe; an KI-Linien gibt es kein Zinnober, kein Messing und keine Nachweis-Kerbe. Nachweis: `production/qa/evidence/ki-reederei-fremd1-[datum].png` mit Freigabe der Lead-Rolle.
- [ ] **Brennpunkte AC-35** (Visual) **GIVEN** die Lage aus AC-12, **WHEN** `bm-karte-ruhe.png` und nach dem Öffnen von FB(1, A) `bm-karte-fokus.png` entstehen, **THEN** gilt: Im Ruhebetrieb zeigt die Karte kein eigenes Brennpunkt-Zeichen; nur Engpass(3) trägt die Engpass-Marke. Im Fokus liegt Petrol `#0C3440` mit 70 % Deckkraft nur über den Netz-Ebenen; Küste und Land sind unverändert. Hafen 1 und die ganze Route A bleiben frei. Ohne Wahl gibt es kein Messing. Nach der Wahl liegt eine Messing-Strichelung 6 dp an, 4 dp aus auf eigener Bahn 3 dp neben Route A. Bei reduzierter Bewegung erscheint nur das Schlussbild.

---

## Implementation Notes

- Aufnahmen im Web-Build über das Playwright-Plugin bei 390 × 844 mit Safe Area 47/34 (`FestePlattform` oder Viewport-Emulation); der iPhone-Lauf ist laut GDD Referenz, vorhandene Belege dieses Projekts nehmen Chromium plus Gerätelauf beim Nutzer.
- Graustufen per Bildumrechnung des Screenshots, nicht per eigenem Modus der Karte.
- Sign-off `art-director` (Lead-Rolle) in der Evidence-Datei.
- AC-46 und Brennpunkte AC-35 nennen eigene Dateinamen; sie bleiben so.

---

## Out of Scope

- Story 017: Nahsicht, kleine Geräte, Stufe-1-Dichte
- Story 021: Bahnen im Einzelnen (Prognose AC-44)

---

## Files

- `production/qa/evidence/kn-ruhe.png`, `kn-ruhe-grau.png`, `kn-fokus.png`, `ki-reederei-fremd1-[datum].png`, `bm-karte-ruhe.png`, `bm-karte-fokus.png` (neu)
- `production/qa/evidence/karte-016-evidence.md` (neu, mit Sign-off)
- Szenen-Fixture für den Web-Build unter `tests/web/karte/` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben in `production/qa/evidence/` + Sign-off in `production/qa/evidence/karte-016-evidence.md`.

**Status**: [~] Teilweise (siehe Completion Notes und `production/qa/evidence/karte-016-evidence.md`)

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
- Unlocks: None

---

## Completion Notes

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress). ACs: AC-29 erfüllt (Land und Küste zeichnet die Karte noch nicht: nur bauartbedingt belegt); AC-28, KI-Reederei AC-46 und Brennpunkte AC-35 teilweise.
- Umgesetzt: weicher Rand der Freistellung 16 dp (`abdeckung_rand` in `karte.json`; `KarteAbdeckung.anwenden` gibt abgedeckten
  Linien eine Deckkraft je Punkt, verdichtet auf 8 dp, `smoothstep` von 0 an der Freistellung bis zum vollen Wert nach 16 dp;
  Kern, Rumpf, Name, Marke bleiben ganz frei oder ganz abgedeckt; Zeichnen mit `draw_polyline_colors`). Test
  `tests/integration/karte/karte_weicher_rand_test.gd` (3 Tests). Nachweis-Bahnen nur auf Linien des Spielers (KI AC-46).
- Belege: `kn-ruhe.png`, `kn-ruhe-grau.png`, `kn-fokus.png`, `ki-reederei-fremd1-2026-12-22.png`, `bm-karte-ruhe.png`,
  `bm-karte-fokus.png` in `production/qa/evidence/`, Beschreibung, Messwerte und Offenes in `karte-016-evidence.md`.
  Beleg-Szene `tests/web/karte/karte_ruhebild_beleg.gd` (Route `?szene=karte_zeichenliste&fall=r16_ruhe|r16_fokus|r16_bm_fokus`),
  Messwerkzeug `tests/web/karte/karte_bild_messung.gd`.
- AC-28: Freihaltezone und Ränder erfüllt (0 Einträge, 0 Häfen im Rand); Graustufen für Route, fremde Linie und Nachweis
  erfüllt; Prognose und Engpass-Marke fehlen (Karte zeichnet sie noch nicht: Stories 021, 025/026).
- KI AC-46: Mittelpixel `#9C9888`, Strich 2 dp (Zeichenliste; Pixelmessung 1,25 px ohne Antialiasing), eigene Route 3 dp,
  KI-Rumpf Fremd 1, kein Zinnober/Messing/Kerbe an KI-Linien. Offen: Zustand aus echtem KI-Lauf (AC-15), Lead-Freigabe.
- Brennpunkte AC-35: Ruhe ohne Brennpunkt-Zeichen, Fokus FB(1, A) mit 70 % nur auf Netz-Ebenen, Hafen 1 und Route A frei,
  kein Messing ohne Wahl, reduzierte Bewegung nur Schlussbild. Offen: Engpass(3)-Marke, Messing-Strichelung nach der Wahl.
- Offen: Sign-off `art-director`, iPhone-Lauf, Land und Küste (Ebene 2 zeichnet die Karte noch nicht).
**Tests**: Karte-Suiten (unit + integration) 181 Tests, Exit 0.
**Was die Story schließt**: Stories 021 (Prognose, Nachweis-Aussehen) und 025/026 (Engpass-Marke), danach Neuaufnahme von
`kn-ruhe-grau.png` und `bm-karte-*.png`, Sign-off der Lead-Rolle.
