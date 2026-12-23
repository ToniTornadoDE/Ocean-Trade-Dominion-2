# Story 020: Darstellung: Bewegung reduzieren und Textgröße im Geräte-Speicher

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (Karte von der Textgröße ausgenommen, GDD Regel 25, Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 8 Darstellung, 24, 25; Tuning Knob `textgroesse_stufen`; AC-46, AC-48)
**Requirement**: `TR-oberflaeche-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Sheet „Darstellung“ im Kontor trägt die Geräte-Einstellungen „Bewegung reduzieren“ (System / An / Aus) und, nur wenn die Textgröße des Systems nicht lesbar ist, „Textgröße“. Beide liegen im Geräte-Speicher außerhalb des Spielstands. Die Oberfläche stellt den wirksamen Wert der reduzierten Bewegung für Karte und Zeitraffer bereit.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung, §8 Geräte-Speicher, Schriftskalierung); ADR-0007: Darstellung (§8)
**ADR Decision Summary**: Geräte-Einstellungen sind kein Spielstand, stehen nicht im Export, bleiben bei „Neue Welt“ und Import; scheitert das Schreiben, gilt die Wahl bis zum Neuladen. „System“ folgt `prefers-reduced-motion`.
**ADR Version**: ADR-0009 2026-12-14; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Systemtextgröße im Web auf iOS nicht lesbar (ADR-0009, P8): Feld „Textgröße“ als Ersatzweg; Schriftrolle über Theme-Skalierung.

**Control Manifest Rules (this layer)**:
- Required: Karte, Zeitraffer und EO lesen nur den wirksamen Wert von „Bewegung reduzieren“.
- Forbidden: Geräte-Einstellungen im Spielstand oder Export.
- Guardrail: Wirkung ohne Bestätigen im nächsten Bild.

---

## Acceptance Criteria

- [ ] **AC-46** (Regeln 8 und 24, Visual/Audio, BF3 B) **GIVEN** `EO_REF`, das Kontor offen und ein frischer Gerätespeicher, **WHEN** „Darstellung“ geöffnet wird, **THEN** steht das Feld „Bewegung reduzieren“ auf „System“ mit der Lesezeile „Gilt nur auf diesem Gerät.“, alle drei Segmente messen mindestens 44 × 44 dp und liegen unter `daumen_oben`, und kein Kommando geht an den Kern. **WHEN** „An“ gewählt und die Leiste „Kontor“ geschlossen wird, **THEN** zeigt eine Bildaufnahme alle 100 ms kein Zwischenbild; die Wahl gilt nach einem Neustart weiter, steht nicht im Export des Spielstands und bleibt nach „Neue Welt“ und nach einem Import erhalten (Regel 24). **GIVEN** ein Gerätespeicher, der nicht schreiben kann, **WHEN** „An“ gewählt wird, **THEN** wirkt die Wahl sofort, die Lesezeile lautet „Gilt nur bis zum Neuladen.“, und nach dem Neuladen steht wieder „System“ (Regel 24, UR4; `kontor.md` KO-12).
- [ ] **AC-48** (Regel 25, Tuning Knob `textgroesse_stufen`, Edge Cases Textgröße; Nutzerentscheidung 2026-12-14) **GIVEN** ein Fake der Plattform, das keine Textgröße des Systems liefert, und ein leerer Geräte-Speicher, **WHEN** Kontor → „Darstellung“ öffnet, **THEN** steht unter „Bewegung reduzieren“ das Feld „Textgröße“ mit den Stufen 100, 115, 130, 150, 175 und 200 %, gewählt ist 100 %. **WHEN** 200 % gewählt wird, **THEN** misst die Schriftrolle Feld 30 dp statt 15 dp im nächsten Bild, ohne Bestätigen, und nach „Neue Welt“ und nach einem Import ist weiter 200 % gewählt; der Export enthält keinen Eintrag zur Textgröße. **GIVEN** das Fake liefert eine lesbare Textgröße des Systems von 160 %, **WHEN** Kontor → „Darstellung“ öffnet, **THEN** fehlt das Feld „Textgröße“ und die Darstellung gilt mit 150 % (abgerundet auf eine Stufe); liefert es 250 %, gilt 200 %. **GIVEN** ein Geräte-Speicher, der nicht schreiben kann, **WHEN** 130 % gewählt wird, **THEN** gilt 130 % sofort, die Lesezeile lautet „Gilt nur bis zum Neuladen.“, und nach dem Neuladen gilt der Startwert. Screenshot `eo-textgroesse-200.png` des Brennpunkt-Sheets bei 200 % auf 390 × 844: kein Bedienelement über `daumen_oben`, kein Text abgeschnitten.

---

## Implementation Notes

- Geräte-Speicher über den Port aus dem Web-Plattform-Epic (ADR-0009 §8); im Test ein Fake, das Schreiben scheitern lassen kann.
- Wirksamen Wert der reduzierten Bewegung als Lesung an Karte und Zeitraffer weitergeben (karte/story-001 sieht bis dahin eine injizierte Quelle vor).
- Segment-Schalter nach `interaction-patterns.md` E9.
- Die Schriften auf der Karte (Hafennamen, Zahlen) folgen der Textgröße nicht, sie bleiben fest (GDD Regel 25, Ausnahme Karte, Entscheidung des Nutzers 2026-12-23). Sheets, Panels und Blätter wachsen mit.

---

## Out of Scope

- Epic Web-Plattform: Speicherweg im Browser selbst
- Epic Einstieg: Schrift bis 200 % (TR-einstieg-010) im Einstieg

---

## Files

- `src/anzeige/oberflaeche/darstellung_sheet.gd` (neu), `src/anzeige/oberflaeche/geraete_einstellungen.gd` (neu)
- `tests/integration/entscheidungs_oberflaeche/geraete_einstellungen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/geraete_einstellungen_test.gd`, grün; Screenshot `eo-textgroesse-200.png` und Bildfolge zu AC-46 in `production/qa/evidence/`.

**Status**: [ ] Teilweise, 2026-12-23: `eo-textgroesse-200.png` und Bildfolge `eo-bewegung-an-folge-2026-12-23.png` vorhanden. Die Textgröße wirkt seit 3a926d4f auf alle Sheets und Panels. Die Beschriftung der Karte bleibt fest (GDD Regel 25, Entscheidung des Nutzers 2026-12-23). Hinweisband, Rückkehr-Halbblatt und Logbuch wachsen seit 2026-12-23 mit (`eo-textgroesse-blaetter-band-320-2026-12-23.png` und `-393-`). Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`. Im Abrechnungsbogen bleibt die Kasse seit 2026-12-23 auch bei 200 % auf 320 × 568 ganz lesbar (`eo-abrechnungsbogen-200-320-2026-12-23.png`).

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-007-reduzierte-bewegung.md`, `production/epics/web-plattform/story-008-geraete-speicher.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: `production/epics/karte/story-009-bildrate-und-render-on-demand.md` (wirksamer Wert der reduzierten Bewegung)


## Stand 2026-12-21 (vor `/story-done`)
- Headless umgesetzt: `src/anzeige/oberflaeche/geraete_einstellungen.gd`, `darstellung_sheet.gd`, `assets/data/darstellung/darstellung.json`; `tests/integration/entscheidungs_oberflaeche/geraete_einstellungen_test.gd` 19 Tests grün; EO-Gesamtlauf 180 grün.
- Offen: Einhängen (Kontor „Darstellung“ als Ebene 2 in `oberflaeche.gd`; Host legt eine `GeraeteEinstellungen` je Sitzung an); `bewegung_geaendert` an Zeitraffer; Karte (`karte.gd:187`) und Host (`host.gd:1241`) lesen heute `lage.reduzierte_bewegung_system` direkt statt der wirksamen Einstellung; zentrale Theme-Skalierung aller Schriftrollen über `schrift_geaendert` (Story 023); Screenshot `eo-textgroesse-200.png`; Bildfolge 100 ms zu AC-46; Web-Belege über web-plattform/007 und 008.
- Eigene Entscheidungen: Schlüssel `otd.geraet.bewegung_reduzieren`, `otd.geraet.textgroesse`; `chip_luecke` 4 dp; Farben KO-12; Lesezeile außerhalb `bedien_h` (320 × 568 offen); „Gilt nur bis zum Neuladen.“ bleibt nach einem Fehlschlag stehen; Chips ohne „%“; Startwert abgerundet auf Stufe.


## Wortlaut-Prüfung 2026-12-21
- darstellung.json: alle GDD-fest (kontor.md:158–165). Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
