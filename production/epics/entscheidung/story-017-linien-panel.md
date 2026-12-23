# Story 017: Linien-Panel: Schiffszahl, Schiffe der Linie und wartende Fracht

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Linien-Panel, Regel 10); übernommen aus `design/gdd/schiffe-und-reisen.md` AC-54, AC-55, AC-58, `design/gdd/fracht-und-nachfrage.md` AC-67, `TR-schiffe-012` und `TR-liniennetz-012`
**Requirement**: `TR-oberflaeche-002`; übernommen `TR-schiffe-012`, `TR-liniennetz-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Linien-Panel zeigt Takt, Ist-Abstand und Lage (Liniennetz), Schiffszahl mit Plus, Minus und „Auf Bedarf“ (Schiffe) und die wartende Fracht je Richtung (Fracht). Eine Wahl der Schiffszahl ändert nur die Anzeige; erst „Schiffszahl setzen“ sendet.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2, §5, §7)
**ADR Decision Summary**: Wahl im nächsten Bild sichtbar, ohne auf den Kern zu warten; die Karte ändert sich erst nach der Journal-Bestätigung.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Prüfen vor dem Zeigen; ein Kommando unterwegs.
- Forbidden: Karte vor der Bestätigung ändern.
- Guardrail: Tippantwort ≤ 100 ms ohne Kommando (TR-schiffe-012, TR-liniennetz-012).

---

## Acceptance Criteria

- [ ] **Schiffe AC-54** (UI) **GIVEN** ein fahrender Rumpf der Linie Nord, **WHEN** auf seine Mitte getippt wird, **THEN** meldet die Karte den Treffer eigene Linie Nord, und das Panel der Linie öffnet; ein Schiffs-Panel öffnet nicht. **GIVEN** das Panel der Linie Nord, **WHEN** „Schiffe dieser Linie“ und dann ein Schiff getippt wird, **THEN** öffnet dessen Schiffs-Panel; dasselbe gilt für die Schiffsliste im Hafen-Panel. Beleg: `sr-schiff-ansehen.png`.
- [ ] **Schiffe AC-55** (UI) **GIVEN** das Panel der Linie und das Schiffs-Panel, **WHEN** die Größen gemessen werden, **THEN** messen Plus, Minus, „Auf Bedarf“, „Schiffszahl setzen“ und „Zur Linie“ je mindestens 44 × 44 dp. Beleg: `sr-tippflaechen.png` mit eingeblendeten Rahmen.
- [ ] **Schiffe AC-58** (UI) **GIVEN** das Panel der Linie, **WHEN** Plus, Minus oder „Auf Bedarf“ getippt wird, **THEN** ändert sich die Zielzahl, Log, P und Karte bleiben unverändert; die Wahl besteht nur bei Ziel ≠ aktuell, Ziel zurück auf aktuell hebt sie auf (UX-Spec `panels.md`, P8). Minus sperrt bei 0, Plus bei Ziel = aktuell + freie Schiffe mit dem Text zu `zu_wenig_schiffe` (UX-Spec `panels.md`, Z2), höchstens aber bei `flotte_max` 150, „Auf Bedarf“ setzt `schiffe_bedarf` der aktuellen Stufe, höchstens aktuell + freie Schiffe; bei 4 Schiffen, 2 freien und Bedarf 7 ist das Ziel 6 und der Text zu `zu_wenig_schiffe` steht, bei Bedarf = aktuell ist „Auf Bedarf“ gesperrt (UX-Spec `panels.md`, Z2, Entscheidung des Nutzers 2026-12-08). Erst „Schiffszahl setzen“ erzeugt ein Kommando, die Karte ändert sich erst nach der Journal-Bestätigung. Bei reduzierter Bewegung erscheint nur das Schlussbild.
- [ ] **Fracht AC-67** (UI) **GIVEN** Netz `WP` mit der Lage aus AC-41, **WHEN** der Screenshot `fn-linien-panel.png` für L entsteht, **THEN** nennt das Linien-Panel je Richtung die wartenden TEU, deren Wegplan L nennt: `hin` 70, `rueck` 20 an Hafen 2.

---

## Implementation Notes

- Der Treffer auf den Rumpf (erster Teil von Schiffe AC-54) gehört der Karte (Treffer-Vorrang, karte/story-008); hier zählt, dass die Oberfläche auf „eigene Linie“ das Linien-Panel öffnet und kein Schiffs-Panel.
- Schiffszahl-Wahl liefert 1 Kandidaten an die Prognose (Story 007); Prognose-Zeile unter dem Feld.
- „Linie auflösen“ öffnet den Bestätigungsstreifen (Story 009).

---

## Out of Scope

- Story 018: Schiffs-Panel, Ablehnungen
- Story 009: „Linie auflösen“

---

## Files

- `src/anzeige/oberflaeche/linien_panel.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/linien_panel_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `sr-schiff-ansehen.png`, `sr-tippflaechen.png`, `fn-linien-panel.png` in `production/qa/evidence/`; Unit-Test oben für die Regeln der Schiffszahl.

**Status**: [x] Vorhanden, 2026-12-23. Die Schiffsliste im Hafen-Panel (AC-54) steht seit 78422e5f; Bild `sr-hafen-schiffsliste-2026-12-23.png`. Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`. `fn-linien-panel.png` und `sr-tippflaechen.png` am Abend des 2026-12-23 mit Takt-Feld und Daumenzone neu aufgenommen.
Die Einträge unter „Schiffe dieser Linie“ zeigten bis 2026-12-23 nur „0 von 120 TEU“. Jetzt steht „Name · Zustand, Ladung“ wie in `panels.md`, zum Beispiel „Küstenfrachter · hin, 0 TEU ›“; die Kapazität nennt das Schiffs-Panel. Test `test_host_oberflaeche_leser_linie_schiffseintrag_nennt_name_zustand_und_ladung` (vor der Änderung rot), Bilder aus dem Spiel `sr-linien-panel-schiffseintrag-spiel-390.png` und `-320.png`. Eigene Wortlaute, weil `panels.md` dafür kein Beispiel nennt: „Überführung, leer“ und „scheidet aus“; die Liegezustände heißen wie im Hafen-Panel.
Der Vorschau-Satz der Schiffszahl fehlte bis 2026-12-23 im Spiel, weil der Host ihn nie lieferte. Er kommt jetzt aus `zuteilung_vorschau`; Test `test_host_oberflaeche_leser_linie_vorschau_nennt_schiffe_und_ankunft_zur_wahl`, Bild aus dem Spiel `production/qa/evidence/sr-linien-panel-vorschau-spiel-320.png` (Minus) und `sr-linien-panel-vorschau-spiel-390.png` (Plus).

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`, `production/epics/entscheidung/story-007-prognose-steuerung-und-zeile.md`, `production/epics/entscheidung/story-016-hafen-panel.md`
- Unlocks: `production/epics/entscheidung/story-018-schiffs-panel-ablehnungen-fremde-linie.md`


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/linien_panel.gd`, `assets/data/darstellung/linien_panel.json`, `tests/unit/entscheidungs_oberflaeche/linien_panel_test.gd` (16 Tests grün); EO-Gesamtlauf 262 grün.
- **Offen, blockiert:** Screenshots `sr-schiff-ansehen.png`, `sr-tippflaechen.png`, `fn-linien-panel.png` (Rendern auf DISPLAY :10.0 hängt; Belegszene fehlt noch).
- Offen: Einhängen bei Art `LINIE` in `oberflaeche.gd`; Leser auf Liniennetz/Schiffe/Fracht; Wortlaute brauchen Freigabe ux-designer.
- Nicht gebaut (keine AC dieser Story, Empfehlung: Folge-Story statt Ausweitung): Takt-Chips mit `takt_setzen` (Wireframe `panels.md`), N18-Warnung und wartende Schiffe der Linie (GDD Regel 8).
- Eigene Entscheidungen: Ablehnungssätze fertig aus `Daten`; `flotte_max` vor `zu_wenig_schiffe`; „Auf Bedarf“ nur bei Bedarf = aktuell gesperrt; Zähler richtet sich nur bei Änderung von aktuell/Grenze neu ein; TEU auf 10 gerundet; gesperrt mit 40 %.


## Wortlaut-Prüfung 2026-12-21
- linien_panel.json: alle GDD-fest außer `wartend` (vorläufig); Einzahl für `anzeige` ergänzt. Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).

## Nachtrag 2026-12-22 (Review vor dem Push)
- Nachgezogen: „Linie auflösen“ öffnet den Bestätigungsstreifen im Panel und sendet `linie_aufloesen` mit Eingriffs-ID. Die Anforderung ist die Ganzzahl 1: Der Wertbaum des Journals kodiert kein `bool`.
- Offen: Zeichen „⊘“ am Umriss-Knopf, Nachweis-Zeile und Nachweis-Warnung N18 im Streifen (`panels.md`); die Quelle fehlt wie in Story 011.
- Offen: `linien_panel.gd` und `oberflaeche.gd` lesen Zeit und Dateien selbst (`Time`, `FileAccess`), statt sie vom Host zu erhalten.

## Nachtrag 2026-12-22: Titel zeigte nur „·“
- Ursache: Der Host-Leser ließ Name und Lage leer. Linien haben in der Simulation keinen Namen; sie heißen jetzt nach ihren Häfen wie auf den Ergebniskarten („Hamburg – Rotterdam · wird gemessen“). Die fünf Lage-Wörter stehen in `linien_panel.json`. Ohne Lage entfällt der Trenner. Auch das Schiffs-Panel nennt die Linie so.
- Die UX-Spec zeigt „Linie Nord“ als Beispiel; eigene Liniennamen gibt es in keinem GDD.
- Ohne Messwert zeigte die Takt-Zeile „Ist 0 h“; jetzt steht „Soll 24 h, Ist wird gemessen“ (Liniennetz AC-70). Bei zwei Messwerten zählt der größere (Liniennetz, Lage), bisher war es immer der Hinweg.
- Offen: Bei Stillstand fehlt der Satz „Seit mehr als zwei Takten keine Abfahrt“ (Liniennetz AC-91).
- Bild: `production/qa/evidence/eo-griff-titel.png`.
