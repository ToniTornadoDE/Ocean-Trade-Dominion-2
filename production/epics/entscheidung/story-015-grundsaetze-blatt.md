# Story 015: Grundsätze-Blatt

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Grundsätze-Blatt, Regeln 10, 11); übernommen aus `design/gdd/engpass-und-grundsaetze.md` AC-39, AC-40, AC-42, AC-43 und `TR-engpass-010` (Epic Engpass)
**Requirement**: `TR-oberflaeche-003`; übernommen `TR-engpass-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Blatt „Grundsätze der Reederei“ mit drei Reitern und acht Wahlen. Eine Wahl ändert nur die Anzeige und liefert der Prognose einen Kandidaten; erst „Grundsatz setzen“ sendet `grundsatz_setzen`.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2, §5, §7)
**ADR Decision Summary**: Prüfen vor dem Zeigen, Sperre nach dem Senden, Wahl im nächsten Bild sichtbar.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reiter als eigene Pillen unter `daumen_oben`, kein `TabContainer`-Fokus (Dual-Focus 4.6).

**Control Manifest Rules (this layer)**:
- Required: Texte und Sätze zur Folge aus Engpass und Grundsätze.
- Forbidden: Zinnober bei Ablehnungen.
- Guardrail: Anzeige ≤ 100 ms nach einer Wahl (TR-engpass-010).

---

## Acceptance Criteria

- [ ] **Engpass AC-39** (UI, Messung am Gerät) **GIVEN** das Blatt „Grundsätze der Reederei“, **WHEN** 20-mal eine andere Wahl getippt wird, **THEN** ändert sich die Anzeige nach höchstens 100 ms (Maximum, JSON), Log und P bleiben unverändert. Bei der geltenden Wahl ist „Grundsatz setzen“ gesperrt, kein Kommando erreicht den Kern.
- [ ] **Engpass AC-40** (UI) **GIVEN** ein Test-Hook verzögert die Antwort des Kerns um 300 ms beziehungsweise 50 ms, **WHEN** „Grundsatz setzen“ getippt wird, **THEN** ist der Knopf ab dem ersten Tipp gesperrt; bei 300 ms zeigt er bis 100 ms (`sichern_verzug_ms`) den Druckzustand und von 100 bis 300 ms „Wird gesichert“, bei 50 ms erscheint der Text nie. Nach der Journal-Bestätigung zeigt das Feld Kerbe und „Maßnahme gesetzt“, im Kopf des Blatts steht „Gilt ab der nächsten Zuweisung.“ (KO2), die Marke bleibt. Eine Ablehnung zeigt den Grund im selben Frame. Beleg: `eg-wird-gesichert.png`.
- [ ] **Engpass AC-42** (UI) **GIVEN** die Ablehnungen aus AC-27 und AC-28, **WHEN** sie erscheinen (`eg-ablehnung-[grund].png`), **THEN** stehen die Texte der Tabelle Ablehnungstexte in Knochenweiß, darunter „Ein Hafen hat 1 bis 4 Kais.“ und „Der Hafen hat schon 2 Kais.“; die Karte bleibt unverändert, kein Zinnober. Unerreichbare Gründe löst ein Test-Hook aus.
- [ ] **Engpass AC-43** (UI) **GIVEN** das Blatt auf dem Reiter Bei Stau mit gewählter oder geltender Wahl Kurz laden, **WHEN** `eg-grundsaetze-blatt.png` und `eg-tippflaechen.png` mit Rahmen entstehen, **THEN** hat es drei Reiter, alle acht Wahlen mit Name, im Kopf den Satz zur Folge der geltenden Wahl und nach einer Wahl den der gewählten (F), `kurz_laden` mit N = 60 im Satz zur Folge, „gilt jetzt“ an der geltenden Wahl, den Hinweis auf Umsteige-Bremse und Alterssicherung, und jedes Bedienelement misst mindestens 44 × 44 dp.

---

## Implementation Notes

- Reiterwechsel verwirft die Wahl, `daumen_oben` bleibt (AC-45 KZ3, Story 009).
- „Kurz laden einstellen“ aus dem Brennpunkt-Sheet öffnet das Blatt auf Reiter Bei Stau.
- Engpass AC-42 nennt Kai-Ablehnungen; diese kommen beim Kaikauf im Investieren-Blatt (Story 011) mit demselben Textweg. Der Beleg entsteht in dieser Story.
- AC-39 ist eine Gerätemessung (JSON in `production/qa/evidence/`), gemeinsam mit Story 026 ausführbar.

---

## Out of Scope

- Story 007: Kandidat an die Prognose
- Story 026: übrige Gerätemessungen

---

## Files

- `src/anzeige/oberflaeche/grundsaetze_blatt.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/grundsaetze_blatt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `eg-wird-gesichert.png`, `eg-ablehnung-[grund].png`, `eg-grundsaetze-blatt.png`, `eg-tippflaechen.png` und die Messung `eg-wahl-antwortzeit.json` in `production/qa/evidence/`.

**Status**: [ ] Teilweise, 2026-12-23: alle Bilder vorhanden, aus der Testszene `eo_blaetter`. Offen: Gerätemessung `eg-wahl-antwortzeit.json` (AC-39). „Der Hafen hat schon 2 Kais.“ (AC-42) steht seit `1e2b2b48` im Kaufstreifen, Bild `eg-ablehnung-kais_unveraendert.png`. Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`, `production/epics/entscheidung/story-007-prognose-steuerung-und-zeile.md`
- Unlocks: None


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/grundsaetze_blatt.gd`, `assets/data/darstellung/grundsaetze_blatt.json`, `tests/unit/entscheidungs_oberflaeche/grundsaetze_blatt_test.gd` (14 Tests grün), Fake `fakes/fake_kern_grundsatz.gd`, Belegszene `tests/web/grundsaetze_blatt_szene.gd/.tscn` (noch nie gelaufen). EO-Gesamtlauf 233 grün.
- **Offen, blockiert:** Screenshots `eg-*.png` (Rendern auf DISPLAY :10.0 hängt, siehe Story 016); Messung `eg-wahl-antwortzeit.json` mit Story 026.
- Offen: `Sheet.liste_min()` rechnet die Reiterzeile nicht ein (bei 3 Feldern mit Knopfzeile schneidet `bedienelemente()` die Reiter weg); Übergang mit eigener `GrundsaetzeBlatt.reiter_flaechen`. Vorschlag: `liste_min()` liefert bei `reiter > 0` mindestens `reiter_h` (Nachzug in `sheet.gd`). Einhängen in `oberflaeche.gd` (Kontor, „Kurz laden einstellen“). `PrognoseSteuerung` braucht ein „abwählen“ (GDD EO Regel 14).
- Eigene Entscheidungen: Wortlaut Hinweis feste Regeln; Kopf-Reihenfolge; Ende von „Gilt ab …“; „gilt jetzt“ bis neuer Snapshot; Ablehnungsort (Tabelle in Zeile 2, Kern am Knopf); Reiter und Wahlen in der Wertedatei, eigene Konstanten `grundsatz_setzen`/`fach`/`wahl`; Reiterwechsel verwirft über `ueberdecken()`+`zurueck([])`.


## Wortlaut-Prüfung 2026-12-21
- grundsaetze_blatt.json: Reiter, Wahlen, Folgen, Ablehnungen GDD-fest (engpass-und-grundsaetze.md:420–465); `eg_feste_regeln` vorläufig. Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
