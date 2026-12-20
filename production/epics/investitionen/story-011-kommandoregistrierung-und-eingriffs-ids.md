# Story 011: Kommandoregistrierung, Eingriffs-IDs und Kontingent `investitionen_nachweis_max`

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 1, 7 bis 9; Edge Case „Fenster hat schon `investitionen_nachweis_max` Investitionen“; AC-6, AC-14, AC-15, AC-16)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wenn alle vier Kaufkommandos stehen, prüft diese Story das Zusammenspiel: genau vier Kommandoarten dieses Systems, keine Teilwirkung als eigenes Kommando, Eingriffs-IDs nur bei `linie_kaufen`, `kai_kaufen` und dem Liniennetz-Kommando `linie_aufloesen`, das nichts kostet. Mit dem echten Kern zählen die Investitionen mit ID gegen `investitionen_nachweis_max`, nicht gegen `eingriffe_nachweis_max`; kein Kauf wird gesperrt.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 5, Eingriffs-IDs); ADR-0005 (§4 Kommandoarten und Nummern); ADR-0006 (§3 Kontrollaufträge je Fenster)
**ADR Decision Summary**: Jede Kommandoart gehört genau einem System, doppelte Arten lassen den Start scheitern. Die Eingriffs-ID steht nur in Kommando, Log und Nachweis-Eintrag. Je Fenster bekommt jede Investition mit Platz einen eigenen Kontrollverlauf; der Platz der Investitionen ist von dem der Maßnahmen getrennt.
**ADR Version**: ADR-0001 2026-12-13; ADR-0005 2026-12-11; ADR-0006 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die Regeln der Kaufstories hinaus.

**Control Manifest Rules (this layer)**:
- Required: Kommandoart-Nummern 40 `linie_kaufen`, 41 `kai_kaufen`, 42 `schiff_kaufen`, 43 `region_erschliessen`; Kontrollaufträge je Investition mit Platz.
- Forbidden: Keine eigene Kommandoart für `schiff_anlegen`, `linie_anlegen`, `kais_setzen` oder für Verkauf, Umrüsten und Rückbau.
- Guardrail: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-6** GIVEN die Kommandoregistrierung, WHEN sie gelesen wird, THEN enthält sie für dieses System `schiff_kaufen`, `linie_kaufen`, `kai_kaufen` und `region_erschliessen`. `linie_aufloesen` ist bei Liniennetz und Takt registriert, nicht doppelt. Es gibt kein eigenes Kommando `schiff_anlegen`, `linie_anlegen` oder `kais_setzen` und keines für Verkauf, Umrüsten, Kai-Rückbau oder `schiffszahl_setzen` aus diesem System. Spieler und KI teilen jeden Eintrag. WHEN ein Kauf angenommen ist, THEN steht genau ein Log-Eintrag mit der Art des Kaufkommandos im Log.
- [x] **AC-14** GIVEN `kasse` 30 000 000 (Seam) und Region 2 erschlossen (Seam, ohne Kauf), WHEN in einer Periode nacheinander `linie_kaufen([1, 3], 0)`, `kai_kaufen(3, 2)`, `schiff_kaufen(1, K)` und `region_erschliessen(3)` angenommen sind, THEN tragen Linien- und Kaikauf die Eingriffs-IDs a < b, Schiff und Region die ID 0; der Zähler der Eingriffs-IDs steigt um genau 2. Die Kaufzeile ist 23 000 000, `kasse` danach 7 000 000. Im Log trägt `linie_kaufen` die ID a und `kai_kaufen` die ID b; Kaufzeile und neue Linie speichern keine ID.
- [x] **AC-15** GIVEN die Startlinie, WHEN `linie_aufloesen` angenommen ist, THEN trägt das Kommando eine Eingriffs-ID c ≠ 0, das `LT-Double` protokolliert die Wirkung mit unveränderten Nutzdaten, und `kasse` und Hauptbuch bleiben unverändert. Für eine unbekannte Linie lautet der Grund `linie_unbekannt` (Liniennetz und Takt).
- [x] **AC-16** (Kern-Teil) GIVEN ein Fenster mit 3 Eingriffen des `MA-Double` (`eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2), WHEN `linie_kaufen`, `kai_kaufen` und `linie_aufloesen` folgen, THEN werden alle drei angenommen, wirken und tragen IDs ≠ 0. `linie_kaufen` und `kai_kaufen` bekommen je einen eigenen Kontrollverlauf, `linie_aufloesen` keinen. Kein Kauf wird gesperrt.

---

## Implementation Notes

*Aus ADR-0001 Entscheidung 5, ADR-0005 §4 und ADR-0006 §3:*

- Das Kontingent rechnet der vorhandene `KontrollPlaner` (`INVESTITIONSARTEN` mit `linie_kaufen`, `kai_kaufen`, `linie_aufloesen`, simulationskern/035); diese Story baut dort nichts neu, sondern prüft es mit den echten Kaufkommandos.
- Der Hinweis „Ohne eigenen Nachweis“ vor `linie_aufloesen` ist eine Anzeige; die Story prüft nur das Kennzeichen, aus dem die Oberfläche ihn ableitet (Muster brennpunkte/015).
- `linie_aufloesen` bleibt ganz bei Liniennetz (liniennetz/009); Investitionen legt nur fest, dass es nichts kostet und keine Kaufzeile entsteht.

---

## Out of Scope

- Story 016: Kontrollverläufe ohne einen Kauf und ihre Differenz (AC-32, AC-33).
- Presentation-Epic der Entscheidungs-Oberfläche: Text „Ohne eigenen Nachweis“ im Bestätigungsstreifen (UI-2).

---

## Files

- `tests/integration/investitionen/investitionen_eingriffs_ids_test.gd` (neu)
- `tests/support/investitionen/in_szenario.gd` (geändert: `linie_kaufen` und `kai_kaufen` des Szenarios `IN` tragen jetzt `kaufpreis`)
- `src/systeme/investitionen/investitionen.gd`: unverändert, die Registrierung hatte keine Lücke

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_eingriffs_ids_test.gd`

**Status**: [x] Erstellt, 8 Fälle grün (`tests/integration/investitionen/investitionen_eingriffs_ids_test.gd`)

| AC | Test |
|---|---|
| AC-6 | `test_ac6_registrierung_hat_genau_die_vier_kaufarten_und_linie_aufloesen_nur_bei_liniennetz`, `test_ac6_angenommener_kauf_hinterlaesst_genau_einen_log_eintrag_mit_der_kaufart`, `test_ac6_ki_kauf_wird_angenommen_und_steht_mit_der_kaufart_im_log` |
| AC-14 | `test_ac14_vier_kaeufe_eingriffs_ids_nur_bei_linie_und_kai` |
| AC-15 | `test_ac15_linie_aufloesen_traegt_eine_id_und_kostet_nichts`, `test_ac15_unbekannte_linie_lautet_linie_unbekannt_und_verbraucht_keine_id` |
| AC-16 (Kern) | `test_ac16_drei_massnahmen_dann_linie_kai_aufloesen_kontingent_trennt_die_plaetze`, `test_kontingentfall_dritter_kaikauf_wirkt_ohne_kontrollverlauf` |

---

## Dependencies

- Depends on: `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`, `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md`, `production/epics/brennpunkte/story-015-hinweis-ohne-eigenen-nachweis.md`
- Unlocks: `production/epics/investitionen/story-016-kontrollverlauf-ohne-kauf.md`, `production/epics/investitionen/story-017-determinismus-live-nachholen-laden.md`

---

## Completion Notes

- AC-14 und AC-15 laufen gegen den echten Kern und die Produktions-Regeldaten statt gegen `IN-Welt` und `LT-Double` (Preise gleich, Summe 23 000 000). `LT-Double` ist dadurch nicht im Test; die Wirkung von `linie_aufloesen` ist an Kasse, Hauptbuch und Log geprüft. Die Nutzdaten stehen unverändert im Log.
- "Region 2 erschlossen (Seam, ohne Kauf)": `Investitionen` hat keinen Seam. Der Test kauft Region 2 vorab, setzt danach die Kasse per Seam auf 30 000 000 und prüft die Kaufzeile als Differenz.
- AC-16: Fenster mit 3 `takt_setzen`; danach `linie_kaufen`, `kai_kaufen`, `linie_aufloesen`. 6 Aufträge (3 Maßnahmen, Linie, Kai, Verlauf ohne alle); `linie_aufloesen` hat keinen. Zusätzlich Kontingentfall mit drei `kai_kaufen`: der dritte wirkt, ist bezahlt, hat ID, aber keinen Auftrag.
- Lücke `in_szenario.gd` behoben: `linie_kaufen` und `kai_kaufen` ohne `kaufpreis` wären von der Prüfung abgelehnt worden (`preis_abweichend`).
- Hinweis "Ohne eigenen Nachweis": nur das Kennzeichen (Investitionsart, `KontrollPlaner.ist_investition`) geprüft, nicht die Anzeige.
- Nicht geprüft: AC-16 UI-Anteil (Out of Scope).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: echter KI-Kauf (Besitzer 2, schiff_kaufen am Heimathafen) wird angenommen und steht mit der Kaufart im Log, Nutzdaten-Schlüssel gegen eine erlaubte Liste geprüft, AC-14-Summe und Kontingente aus den Regeldaten, Preise in in_szenario.gd aus den Regeldaten. Offen: Ein Seam für erschlossene Regionen fehlt (AC-14 kauft Region 2 vorab). Eigene Läufe grün: integration und unit investitionen.
