# Story 026: Beleg Engpass-Marke: Einsetzen nach dem Zeitraffer, Abstände und Farbsehen

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`, Nachtrag nach Abgleich der Übergaben)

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

- [ ] **Engpass AC-36** **GIVEN** drei Engpässe, **WHEN** `eg-zeitraffer-ohne-marke.png` im Nachholen und `eg-rueckkehr-einsetzen.png` 100 ms nach dem Einsetzen entstehen, **THEN** zeigt das erste keine Marke; laut Playwright-Zeitstempeln setzen alle Marken mit den Frachtpunkten nach den 150 ms des Logstreifens ein und erreichen nach 200 ms 100 % Deckkraft und Größe ohne Überschwingen. Ein neuer Engpass im Besuch bekommt keine Marke, ein endender blendet in 200 ms aus, bei reduzierter Bewegung nur das Schlussbild, kein Ton.
- [ ] **Engpass AC-37** **GIVEN** ein Knoten mit 12 Linien, Dichte-Stufe 2 oder 3 und reservierter Prognose-Bahn sowie ein Hafen 20 dp vom Bildrand, **WHEN** `eg-platzwahl-knoten.png` und `eg-platzwahl-bildrand.png` mit eingeblendeten Abständen entstehen, **THEN** liegt die Marke nie an einer Route, mindestens 4 dp von Ring und Route, 6 dp von Name und Frachtpunkten, 12 dp vom Bildrand.
- [ ] **Engpass AC-38** **GIVEN** die Szene aus AC-35, **WHEN** `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png` entstehen, **THEN** sind Marke, Rand und Kerbe erkennbar, und die Zinnober-Grenzwerte der Art Bible Abschnitt 4 gelten. Lesbarkeit im Freien beurteilt der Spieltest.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-025-beleg-engpass-marke.md`, `production/epics/karte/story-015-rueckkehr-einsetzen-und-nachweis-folge.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: None
