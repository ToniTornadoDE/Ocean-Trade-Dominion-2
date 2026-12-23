# Story 016: Beleg Ruhebild, Graustufen, Fokus und KI-Linie

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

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

- [x] **AC-28** `kn-ruhe.png` und `kn-ruhe-grau.png` **GIVEN** `KN_M` in Ruhe, **WHEN** aufgenommen, **THEN** liegt in der Übersicht kein Kartenelement in der Freihaltezone und kein Hafen in den 20-dp-Rändern seitlich oder im 24-dp-Rand unter der Safe Area; in Graustufen sind Route, fremde Linie, Prognose, Nachweis und Engpass-Marke unterscheidbar.
- [x] **AC-29** `kn-fokus.png` **GIVEN** Fokus auf Rotterdam, **WHEN** aufgenommen, **THEN** sind Land und Küste nicht abgedeckt, der Rand der Freistellung ist weich (16 dp), und es gibt keine Kreiskante in der Landfläche.
- [ ] **KI-Reederei AC-46** (Visual) **GIVEN** den Web-Build mit dem Zustand nach AC-15 (KI-Linien [5, 6] und [5, 7]) und einer Linie von Besitzer 1, **WHEN** die Karte bei 390 × 844 gezeigt wird, **THEN** hat der Mittelpixel jeder KI-Linie `#9C9888` und die KI-Linie ist 2 dp breit, die eigene Route 3 bis 5 dp (Karte und Netzdarstellung, Regel 8, Ebenen 3 und 4; Open Question 6); die KI-Rümpfe haben die gedämpfte Knochenweiß-Stufe; an KI-Linien gibt es kein Zinnober, kein Messing und keine Nachweis-Kerbe. Nachweis: `production/qa/evidence/ki-reederei-fremd1-[datum].png` mit Freigabe der Lead-Rolle.
- [x] **Brennpunkte AC-35** (Visual) **GIVEN** die Lage aus AC-12, **WHEN** `bm-karte-ruhe.png` und nach dem Öffnen von FB(1, A) `bm-karte-fokus.png` entstehen, **THEN** gilt: Im Ruhebetrieb zeigt die Karte kein eigenes Brennpunkt-Zeichen; nur Engpass(3) trägt die Engpass-Marke. Im Fokus liegt Petrol `#0C3440` mit 70 % Deckkraft nur über den Netz-Ebenen; Küste und Land sind unverändert. Hafen 1 und die ganze Route A bleiben frei. Ohne Wahl gibt es kein Messing. Nach der Wahl liegt eine Messing-Strichelung 6 dp an, 4 dp aus auf eigener Bahn 4 dp neben Route A (GDD 55a39666). Bei reduzierter Bewegung erscheint nur das Schlussbild.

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

- `production/qa/evidence/kn-ruhe.png`, `kn-ruhe-grau.png`, `kn-fokus.png`, `ki-reederei-fremd1-[datum].png`, `bm-karte-ruhe.png`, `bm-karte-fokus.png`, `bm-karte-fokus-wahl.png` (neu)
- Land und Küste (Ebene 2, Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1): `tools/weltdaten/werkzeug_lauf.gd` (Export
  `assets/data/darstellung/kuesten.json`), `src/welt/darstellung.gd` (`kuesten()`), `src/host/host.gd` (durchreichen),
  `src/anzeige/karte/karte_weltdaten.gd` (`land_umrisse()`), `src/anzeige/karte/karte.gd` (Ebene 2)
- `production/qa/evidence/karte-016-evidence.md` (neu, mit Sign-off)
- Szenen-Fixture für den Web-Build unter `tests/web/karte/` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben in `production/qa/evidence/` + Sign-off in `production/qa/evidence/karte-016-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-016-evidence.md`; nur Bildabnahme offen, iPhone nicht gemessen

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
- Unlocks: None

---

## Completion Notes

**Nachtrag 2026-12-22 (AC-35 nach GDD 55a39666)**: Das Brennpunkte-GDD verlangt jetzt die Messing-Bahn 4 dp neben Route A
(Bahnabstand nach Nutzerentscheidung 8a). AC-Text angeglichen und gegen `bm-karte-fokus-wahl.png` (aufgenommen in 53e66e7f, nach
1f975600) und die Messung geprüft: Strichelung 6 dp an, 4 dp aus, erste Bahn `bahn_abstand` 4 dp neben dem Rand der Route
(Mitte 5,5 dp von der Routenmitte). Erfüllt, abgehakt.

**Stand**: 2026-12-22 (zweiter Lauf, Nachtrag AC-35)
**Verdict**: BLOCKED (bleibt In Progress). Alle Screenshots liegen vor; der Sign-off der Lead-Rolle (`art-director`)
fehlt (Visual/Feel, BLOCKING), der iPhone-Lauf fehlt. Die Blockade „Land und Küste“ ist gelöst.
**ACs**: 3/4 — AC-28 und AC-29 im Chromium-Testbau erfüllt; Brennpunkte AC-35 erfüllt (4 dp nach GDD 55a39666); KI-Reederei AC-46 erfüllt bis auf den Zustand aus einem echten KI-Lauf (AC-15) und die
Lead-Freigabe.
- Neu (Commit dd3f6a76): Das Bauwerkzeug schreibt `assets/data/darstellung/kuesten.json` im selben atomaren Lauf (Option
  `--darstellung`, Standard: Ordner `darstellung` neben dem Ziel). `Darstellung.aus_text(roh, welt, hausfarben_roh,
  kuesten_roh)`, `Darstellung.kuesten()`, `Darstellung.kuesten_protokoll()`. Der Host liest die Datei
  (`Host.PFAD_KUESTEN`, `Eingaben.kuesten_roh`) und gibt `Darstellung.kuesten` an `KarteWeltdaten.neu(…, kuesten_quelle)`.
  Die Karte zeichnet Ebene 2: Fläche Petrol-Hoch (`FORM_LAND`) und Küstenlinie 1 dp (Werte `petrol_hoch`, `kueste`,
  `kueste_strich` in `karte.json`); die Abdeckung bleibt auf den Ebenen 3 bis 12.
- Belege neu: `kn-ruhe.png`, `kn-ruhe-grau.png`, `kn-fokus.png`, `ki-reederei-fremd1-2026-12-22.png`,
  `bm-karte-ruhe.png`, `bm-karte-fokus.png`, `bm-karte-fokus-wahl.png`; Beleg-Szene auf der echten Weltkarte (`KN_M`)
  mit Prognose, Engpass(3) und Wahl (Fälle `r16_ruhe`, `r16_fokus`, `r16_bm_ruhe`, `r16_bm_fokus`, `r16_bm_wahl`).
- Erledigt: Die frühere Abweichung im Bahnabstand von AC-35 (3 dp statt 4 dp) ist mit GDD 55a39666 aufgelöst.
- Offen: Sign-off `art-director`, iPhone-Lauf (nicht gemessen), KI-Zustand aus echtem Lauf (AC-15).
- Befund: Die Platzwahl erhält die Land-Umrisse noch nicht (`PlatzwahlHafen.Eintrag.land` leer; Story 005/017).
**Tests**: Karte (unit + integration) und Weltdaten-unit: 425 Tests, 1 fremder Fehlschlag
(`karte_platzwahl_lauf_test` erwartete 8000 nach ebc9e32b; inzwischen von anderer Session in 1483ef71 behoben);
Weltdaten-Bau und -Bestand 22 Tests, Exit 0; Host-Durchreichen 2 Tests, Exit 0.

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): Bilder mit den neuen Küsten neu aufgenommen; KI AC-46 aus einem echten KI-Lauf belegt und gemessen, das Kästchen wartet nur auf die verlangte Freigabe. iPhone nicht gemessen. Status „In Review“.
