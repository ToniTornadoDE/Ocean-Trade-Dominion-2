# Story 021: Hinweisband und Menü Spielstand

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 8 Menü Spielstand, 21; AC-31)
**Requirement**: `TR-oberflaeche-004` (Meldungen des Spielstands über dessen Lesesicht), `TR-oberflaeche-007` (Lage unter der Safe Area)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Hinweisband oben zeigt den Grund mit dem höchsten Vorrang aus den Bändern des Spielstands; ein Tipp öffnet das Menü Spielstand als Ebene 1, dessen Kopf den Grund nennt. Dasselbe Menü öffnet aus dem Kontor als Ebene 2.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2); ADR-0009: Web-Plattform-Bündel (§4 Safe Area)
**ADR Decision Summary**: Meldungen des Spielstands liest die EO über dessen Lesesicht, nicht über den Kern; Lage aus `safe_o` vom Host.
**ADR Version**: ADR-0007 2026-12-11; ADR-0009 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Werte und Texte aus `HinweisbandWerte` und `SpielstandMeldungenWerte` (schon gebaut, Spielstand-Stories 037, 038).
- Forbidden: `JavaScriptBridge` in der Darstellung.
- Guardrail: Trefferfläche ≥ 44 dp Höhe.

---

## Acceptance Criteria

- [ ] **AC-31** (Regel 21, Spielstand) **GIVEN** Start im Safari-Tab, **WHEN** das Hinweisband „Probe im Browser“ erscheint und getippt wird, **THEN** hat es eine Trefferfläche von mindestens 44 dp Höhe, liegt unter der Safe Area und ganz über `kf_oben` (gesperrter Rand 44 dp), und das Menü Spielstand öffnet als Ebene 1; dasselbe Menü öffnet über Kontor → Spielstand. **GIVEN** der Spielstand meldet zugleich „Nicht gesichert“ und „Probe im Browser“, **WHEN** das Band gezeichnet wird, **THEN** steht nur „Nicht gesichert“; ein Tipp öffnet das Menü, dessen Kopf den Grund des Bands nennt. Kommt „Speicher voll“ hinzu, tauscht der Text ohne Bewegung (W1, SP1).

---

## Implementation Notes

- Vorhandene Werteklassen `src/anzeige/hinweisband_werte.gd` und `src/anzeige/spielstand_meldungen_werte.gd` nutzen, nicht neu bauen.
- Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf ein Band nichts (Regel 21, EI-UX-OQ-14).
- Einträge des Menüs (Export, Import, Neue Welt, „Messung teilen“, „In die App umziehen“) kommen aus dem Spielstand; „Neue Welt“ und „Ersetzen“ öffnen den Bestätigungsstreifen (Story 009).

---

## Out of Scope

- Epic Spielstand: Ablauf von Export, Import, Neue Welt
- Story 006: Bedienbarkeit von „Neue Welt“ und „Ersetzen“ außerhalb von Live (AC-17)

---

## Files

- `src/anzeige/oberflaeche/hinweisband.gd` (neu), `src/anzeige/oberflaeche/menue_spielstand.gd` (neu)
- `tests/integration/entscheidungs_oberflaeche/hinweisband_menue_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/hinweisband_menue_test.gd`, grün; Lage im Safari-Tab als Screenshot `eo-hinweisband.png` in `production/qa/evidence/`.

**Status**: [x] Vorhanden: `eo-zeitzeile-band-2026-12-22.png` zeigt das Band im Browser-Tab und steht für `eo-hinweisband.png`. Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`
- Unlocks: None


## Stand 2026-12-21 (vor `/story-done`)
- Bauteile `src/anzeige/oberflaeche/hinweisband.gd` und `menue_spielstand.gd` mit `tests/integration/entscheidungs_oberflaeche/hinweisband_menue_test.gd`, 9 Tests grün.
- Eingehängt 2026-12-21: `oberflaeche.gd`/`.tscn` (Band am Knoten `Hinweisband`, `MenueSpielstand` unter `Sheet`, `einrichten` mit optionaler `SpielstandLesesicht`, `HinweisbandWerte`, `SpielstandMeldungenWerte`; `spielstand_aus_kontor()`; Signale `spielstand_eintrag_gewaehlt`, `spielstand_bestaetigung_gewuenscht`; `hinweisband_steht` nur bei Änderung). Test `tests/integration/entscheidungs_oberflaeche/hinweisband_eingehaengt_test.gd` (6 Tests); EO-Gesamtlauf 141 Tests grün.
- Offen: Screenshot `eo-hinweisband.png`; Host-Aufruf von `einrichten` mit den drei Werten (Story 023).
- `welt_da` (Regel 21) kommt aus `kern_status().zustand != &"laden"` über die Lesesicht (ADR-0007 §2), ohne neue Schnittstelle (Entscheidung 2026-12-21, Weg vom Koordinator vorgegeben).
- „Band steht“ an die Karte (für `rand_oben_band`): vorgeschlagen als Ruf `Karte.hinweisband_steht(steht: bool)`, den die EO bei jeder Änderung und einmal beim Aufbau ruft; von der Karte-Session bestätigt (2026-12-21; in Karte-Story 003 eingetragen, Stub in `karte.gd` mit Karte-Story 001).
- Datenquelle Spielstand unvollständig (nicht blockierend für AC-31): Menüpunkte „Messung teilen“, „In die App umziehen“, fünftes Band „Exportiert, weiter in der App“, Stand-Zeile im Kopf.
- Eigene Entscheidungen: Lage aus `safe_o` statt `HinweisbandWerte.oben`; Pillenbreite folgt dem Text, Wechsel ohne Tween; Trefferfläche so breit wie die Pille; „Neue Welt“ meldet `bestaetigung_gewuenscht`.

## Nachtrag 2026-12-22 (Review vor dem Push)
- Offen: Die Signale `spielstand_eintrag_gewaehlt`, `spielstand_bestaetigung_gewuenscht` und `einstieg_wiederholen_gewuenscht` der Oberfläche haben im Host keinen Empfänger. Exportieren, Importieren, „Neue Welt“ und „Einstieg wiederholen“ sind dadurch im Menü wirkungslos. Die Sheets dahinter baut Story 032.
- Blockiert: „Einstieg wiederholen“ (Kontor). Teil 1 des Einstiegs, den der Eintrag öffnen soll, gibt es im Produkt noch nicht. Der Eintrag bekommt bis dahin keinen Platzhalter; der Host schließt ihn an, sobald Teil 1 da ist. Im Web-Bau vom 2026-12-22 ist der Eintrag sichtbar und ohne Wirkung. Er bleibt vorerst sichtbar, weil GDD (Einstieg Regel 13) und `design/ux/kontor.md` ihn vorsehen; ausblenden oder sperren wäre eine Design-Entscheidung.
- Nachtrag Host-Anschluss: `spielstand_eintrag_gewaehlt` und `spielstand_bestaetigung_gewuenscht` haben mit `src/host/host_spielstand_anschluss.gd` einen Empfänger. Exportieren zeigt den Stand der laufenden Welt; „Text einfügen“ und „Neue Welt“ laufen bis zum Ersetzen durch. „Datei sichern“, „Text kopieren“ und „Datei wählen“ brauchen Wege im `PlattformPort` (Nachtrag zu ADR-0009, nicht entschieden). Beleg: `production/qa/evidence/host-spielstand-anschluss/evidence.md`, Test `tests/integration/host/host_spielstand_anschluss_test.gd`.
