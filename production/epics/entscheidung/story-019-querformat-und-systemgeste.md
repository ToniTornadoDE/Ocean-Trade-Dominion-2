# Story 019: Querformat-Hinweis und Systemgeste Zurück

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 23; Edge Cases Systemgeste; AC-26, AC-30)
**Requirement**: `TR-oberflaeche-008`, `TR-oberflaeche-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liegt das Gerät quer, deckt die Oberfläche das ganze Bild mit dem Hinweis ab und nimmt keine Eingabe an; Sheets und Wahl bleiben, die Simulation läuft weiter. Die Systemgeste Zurück wirkt in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in Ruhe gar nicht; die Seite wird nie verlassen.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§5 Systemgeste Zurück, §12 Querformat)
**ADR Decision Summary**: Der Host erkennt Querformat und Systemgeste über die Plattform-Schicht und meldet sie der Darstellung; die Darstellung ruft `JavaScriptBridge` nie selbst.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Verhalten nur im Web-Build auf iOS Safari und Home-Screen-App vollständig prüfbar.

**Control Manifest Rules (this layer)**:
- Required: Querformat hat höchsten Vorrang in `EingabeSperre`.
- Forbidden: `JavaScriptBridge` in der Darstellung.
- Guardrail: Seite lädt nie neu.

---

## Acceptance Criteria

- [ ] **AC-26** (Regel 23) **GIVEN** offenes Linien-Panel mit Wahl, **WHEN** das Bild auf 844 × 390 wechselt und zurück, **THEN** zeigt 17 dazwischen nur den Querformat-Hinweis, nimmt keine Eingabe an, und danach ist das Panel mit derselben Wahl offen; `FAKE_KERN` hat kein Kommando erhalten.
- [ ] **AC-30** **GIVEN** die Systemgeste Zurück im Web-Build, **WHEN** sie in Ebene 2, in Ebene 1 und in Ruhe kommt, **THEN** wirkt sie wie „‹ Zurück“, wie Schließen und gar nicht; die Seite lädt nicht neu und wird nicht verlassen.

---

## Implementation Notes

- Signale der Plattform-Schicht (Web-Plattform-Epic Complete) über den Host injizieren; im Test mit `FestePlattform`.
- Ausnahme im Abrechnungsbogen der Folge (AC-47) liegt in Story 010.
- Wortlaut des Hinweises: „Ocean Trade Dominion läuft im Hochformat.“ (Regel 23) über Schlüssel `eo_`.

---

## Out of Scope

- Story 010: Systemgeste im Bogen der Folge (AC-47)
- Story 023: Screenshot `eo-querformat.png` (AC-39)

---

## Files

- `src/anzeige/oberflaeche/querformat_hinweis.gd`
- `src/anzeige/oberflaeche/oberflaeche.gd`
- `src/anzeige/oberflaeche/oberflaeche.tscn`
- `tests/integration/entscheidungs_oberflaeche/querformat_systemgeste_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/querformat_systemgeste_test.gd`, grün; AC-30 zusätzlich im Web-Build mit Playwright, Protokoll in `production/qa/evidence/`.

**Status**: [x] Vorhanden, 2026-12-23. AC-30 im Web-Bau bestanden: Ebene 2, Ebene 1, Ruhe (Tipplauf `systemgeste`). Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-006-systemgeste-zurueck.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: `production/epics/entscheidung/story-010-folge-nach-dem-zeitraffer.md` (AC-47), `production/epics/entscheidung/story-023-beleg-ruhe-sheet-klein-querformat.md`


## Stand 2026-12-21 (vor `/story-done`)
- Headless umgesetzt: AC-26 und AC-30 über `FestePlattform`, 7 Tests in `querformat_systemgeste_test.gd` grün (Exit 0); Scan „kein `JavaScriptBridge`“ grün.
- **Offen, blockiert:** Web-Teil von AC-30 (TR-oberflaeche-008). `PlattformPort.zurueck_geste` wird im Web nie gesendet (`src/host/web_plattform.gd`, `web_bruecke.gd`; kein `popstate`/`pushState`). ADR-0009 §5 hat im Web-Plattform-Epic noch keine Story (EPIC.md Z. 20). An den Koordinator gemeldet 2026-12-21. Playwright-Beleg erst danach.
- Behoben 2026-12-23: Der Grund war nur zu 60 % deckend. Der Host setzt jetzt Petrol-Grund und Knochenweiß über `farben_setzen`. Test: `test_host_oberflaeche_querformat_hinweis_deckt_in_petrol_grund_mit_knochenweisser_schrift`, vorher rot. Bild aus dem Spiel: `production/qa/evidence/eo-querformat-hinweis-spiel.png`.
- Offen: Schlüssel `eo_querformat_hinweis` in die Sprachdatei; Host ruft `oberflaeche.plattform_verbinden(host.plattform(), texte)`.
- Eigene Entscheidungen: voller Text aus GDD Regel 23; Geste wirkt nicht bei gesperrter Eingabe; „dieselbe Wahl“ als Identität des Sheet-Objekts; neue Methode `plattform_verbinden` statt weiterem Parameter in `einrichten`.
