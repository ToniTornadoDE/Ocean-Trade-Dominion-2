# Story 026: Beleg Engpass-Marke: Einsetzen nach dem Zeitraffer, Abstände und Farbsehen

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (States „Lauf“ und „Rückkehr-Einsetzen“; Regel 10 Platzwahl); übertragen aus `design/gdd/engpass-und-grundsaetze.md` AC-36 bis AC-38 (Engpass-Epic, Definition of Done: Presentation-Kriterien AC-33 bis AC-43)
**Requirement**: `TR-karte-006` (Platzwahl), `TR-karte-011` (reduzierte Bewegung)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Belegt, dass die Marken im Lauf fehlen und nach dem Logstreifen mit den Frachtpunkten in 200 ms einsetzen, dass die Platzwahl die Abstände der Marke auch an dichten Knoten und am Bildrand hält, und dass Marke, Rand und Kerbe in Graustufen und bei Farbsehschwächen erkennbar sind.

**ADR Governing Implementation**: ADR-0007: Darstellung (§5 Übergänge, §6 Platzwahl); ADR-0009 (§7 reduzierte Bewegung)
**ADR Decision Summary**: Übergänge lösen Render-on-Demand aus; die Platzwahl läuft beim Öffnen der Rückkehr-Ansicht; reduzierte Bewegung nur über den wirksamen Wert.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeitstempel der Bilder über das Playwright-Plugin im Web-Build; Farbsehschwächen per Bildumrechnung.

**Control Manifest Rules (this layer)**:
- Required: Reduzierte Bewegung nur über den wirksamen Wert; Platzwahl nie je Bild.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/engpass-und-grundsaetze.md`, Wortlaut unverändert:*

- [x] **Engpass AC-36** **GIVEN** drei Engpässe, **WHEN** `eg-zeitraffer-ohne-marke.png` im Nachholen und `eg-rueckkehr-einsetzen.png` 100 ms nach dem Einsetzen entstehen, **THEN** zeigt das erste keine Marke; laut Playwright-Zeitstempeln setzen alle Marken mit den Frachtpunkten nach den 150 ms des Logstreifens ein und erreichen nach 200 ms 100 % Deckkraft und Größe ohne Überschwingen. Ein neuer Engpass im Besuch bekommt keine Marke, ein endender blendet in 200 ms aus, bei reduzierter Bewegung nur das Schlussbild, kein Ton.
- [x] **Engpass AC-37** **GIVEN** ein Knoten mit 12 Linien, Dichte-Stufe 2 oder 3 und reservierter Prognose-Bahn sowie ein Hafen 20 dp vom Bildrand, **WHEN** `eg-platzwahl-knoten.png` und `eg-platzwahl-bildrand.png` mit eingeblendeten Abständen entstehen, **THEN** liegt die Marke nie an einer Route, mindestens 4 dp von Ring und Route, 6 dp von Name und Frachtpunkten, 12 dp vom Bildrand.
- [x] **Engpass AC-38** **GIVEN** die Szene aus AC-35, **WHEN** `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png` entstehen, **THEN** sind Marke, Rand und Kerbe erkennbar, und die Zinnober-Grenzwerte der Art Bible Abschnitt 4 gelten. Lesbarkeit im Freien beurteilt der Spieltest.

---

## Implementation Notes

- Einsetzen der Marken gehört dem Zustand „Rückkehr-Einsetzen“ (Story 015); „ein neuer Engpass im Besuch bekommt keine Marke“: die Marken-Liste wird nur beim Öffnen übernommen.
- Abstände aus `platz_kosten` (Story 005); eingeblendete Abstände als Debug-Overlay nur im Testbau.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 025: Marke je Grund und Auswahl

---

## Files

- `production/qa/evidence/eg-zeitraffer-ohne-marke.png`, `eg-rueckkehr-einsetzen.png`, `eg-platzwahl-knoten.png`, `eg-platzwahl-bildrand.png`, `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png` (neu)
- `production/qa/evidence/karte-026-evidence.md` (neu, mit Sign-off und Zeitstempeln)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-026-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-026-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-025-beleg-engpass-marke.md`, `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: None

---

## Completion Notes

**Nachtrag 2026-12-22 (Frage 8b, Code b723bb9a)**: Die Abfahrtsreihe liegt auf der Seite der Stundenmarken, gegenüber dem
eigenen Bahnenband (`PlatzwahlHafen.korridor_normale` umgedreht). Für die Dichte-Stufe heißt das: Eine Bahn der eigenen Route
hebt die Stufe nicht mehr; das Band einer anderen eigenen Route zählt nur, wenn es wirklich am Korridor liegt (Test
`test_8b_eigene_bahn_hebt_die_stufe_nicht`). Karte-Suiten 276 Tests, Exit 0. Reihe und Stundenmarke liegen auf derselben
Seite; die Rümpfe dürfen die Marken teilweise verdecken (Nutzerentscheidung, GDD 55a39666).

**Nachtrag 2026-12-22 (Auftrag C)**: AC-37 am Knoten erfüllt. Name und Frachtpunkte weichen nach ihren Stufen aus
(`PlatzwahlHafen._platz_suchen`, harte Sperre der Marke, geometrischer Rückfall, Rücken nach außen); Frachtplatz als Bogen
(`EbeneFracht.platz`, `platz_huelle`; neuer Wert `fracht_zahl_stellen`); `Ergebnis.fracht_radius`, `Eingabe.fremde_marken`,
`Eingabe.belegt_vorher`, `Eingabe.name_umbruch_breite`, `PlatzwahlHafen.marke_rechteck`, `r_aussen`, `name_zeilen`,
`belegte_plaetze`. Belege `eg-platzwahl-knoten.png` (Name 25,0 dp, Punkte 43,2 dp zur Marke) und `eg-platzwahl-bildrand.png`
neu. Tests `karte_platzwahl_ausweichen_test.gd` (4).

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress). ACs 2/3: AC-36 und AC-38 im Karten-Anteil belegt; AC-37 im Kern erfüllt
(Abstände der Marke zu Route, Ring, Name, Frachtpunkten und Bildrand), mit Abweichungen im Bildaufbau: Abstände stehen in
der Konsole, nicht im Bild; der Randhafen liegt in der Übersicht 52,5 dp vom Rand (20 dp nur im Unit-Test); keine
reservierte Prognose-Bahn gesetzt; Dichte-Stufe 2 oder 3 am Knoten nicht geprüft. Offen außerdem Sign-off `art-director`
und die Zinnober-Grenzwert-Messung (AC-38).
- AC-36: keine Marke im Lauf; nach `ende()` setzen alle Marken mit den Frachtpunkten nach der Rückfahrt ein, Deckkraft 0 → 1
  und Größe 70 → 100 % (`marke_start`) ohne Überschwingen in `einsetzen_ms`; neuer Engpass im Besuch ohne Marke, endender
  blendet in 200 ms aus, bei reduzierter Bewegung sofort.
- AC-37: Platzwahl ergänzt (`PlatzwahlHafen.marke_r_min`, `marke_routen_luft`, `groesste_luecke`, `Ergebnis.marke_richtung`,
  neue Werte `marke_luft` 4 und `marke_luft_platz` 6): Marke ≥ 4 dp zu Ring und Route, ≥ 12 dp zum Bildrand, am vollen Knoten
  auf der Winkelhalbierenden der größten Routenlücke. Vorher lag sie 2 dp vom Ringstapel und am Knoten 2,4 dp von einer
  Route. **Offen:** am 12-Linien-Knoten legen Name und Frachtpunkte ihren Rückfall über die Marke (−1,0 und −3,5 dp statt
  6 dp); ihr Ausweichen nach Dichte-Stufen fehlt. `karte_platzwahl_test.gd` (AC-4 wenigste) prüft jetzt `marke_r_min`.
- AC-38: Graustufen, Protanopie, Deuteranopie per Canvas-Filter; Marke, Rand und Einschnitt erkennbar.

**Nachtrag 2026-12-22 (Platzwahl-Fixes):** Korridor der Abfahrtsreihe zählt für Name, Frachtpunkte und Marke geometrisch,
das Bahnenband für Name und Marke (0c91fe39, 15520ad1, Story 018); Land und fremde Routen gehen in die Eingabe (8d6e8f11,
Story 005). Der AC-4-Rückfalltest „wenigste Kollisionen“ erwartet jetzt Sektor 8 statt 5, und das AC-4-Beispiel gilt nur
mit einer eigenen Route: Regel 10 (geometrisch) widerspricht dem rein sektoriellen GDD-Beispiel; gemeldet. Neu
aufgenommen: `eg-platzwahl-bildrand.png` samt Lupe; `eg-platzwahl-knoten.png` und `fn-platzmangel.png` unverändert.

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): AC-37 mit Abständen im Bild, Dichte-Stufe 2, Prognose-Bahn und Randhafen belegt; Marke am Bildrand korrigiert, Test ergänzt. AC-38 aus Bildpixeln gemessen. Status „In Review“.
