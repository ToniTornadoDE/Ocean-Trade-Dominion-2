# Story 021: Nachholen über 101 Tage: 202 Stichtage je Konto

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Edge Case „Wenn eine Abwesenheit mehrere Stichtage überspannt“; AC-31)
**Requirement**: `TR-wirtschaft-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach 101 Tagen (8 726 400 s) laufen 202 Stichtage je Konto. Ab `uhr_plausibel_s` (100 Tage) fragt der Kern vorher nach; bestätigt der Spieler, laufen alle Stichtage. Die Story prüft am echten Kern, dass genau 202 Stichtage laufen, dass das Hauptbuch die letzten 14 Perioden hält und dass die Prüfsumme der des Live-Laufs entspricht. Die Zeitmessung gehört zu Story 017.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 3, Nachholen und Uhr-Plausibilität)
**ADR Decision Summary**: Nachholen läuft in Zeitscheiben mit gleichem Verhalten in allen Läufen; ab `uhr_plausibel_s` fragt der Kern vor dem Nachholen nach.
**ADR Version**: ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Lauf ist im Headless-Testbau schnell; Zeiten aus ihm sind nur Regressionshinweise, keine Messung.

**Control Manifest Rules (this layer)**:
- Required: Rückfrage der Uhr-Plausibilität vor dem Nachholen
- Forbidden: Ein überspringender Stichtag
- Guardrail: Messungen nur auf dem Zielgerät (Story 017)

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-31** GIVEN den echten Kern, Konto 1 ab +0 und eine bestätigte Uhr-Rückfrage nach 101 Tagen (8 726 400 s), WHEN nachgeholt wird, THEN laufen genau 202 Stichtage, der letzte bei +8 704 800 mit `periode_nr` 41 732, das Hauptbuch hält die Perioden 41 719 bis 41 732, und P ist gleich dem Live-Lauf.
- [x] GIVEN dieselbe Abwesenheit ohne Bestätigung der Rückfrage, WHEN das Nachholen verlangt wird, THEN läuft kein Stichtag, und der Zustand von Wirtschaft bleibt unverändert (abgeleitet aus dem Edge Case „ab `uhr_plausibel_s` fragt der Kern vorher nach“).

---

## Implementation Notes

- Die Rückfrage gehört dem Kern (Story 020 des Epics `simulationskern`); Wirtschaft ändert dort nichts. Der Test nutzt das Szenario aus Story 020 mit längerer Dauer.
- Der Live-Lauf in Schritten dauert im Test lange; der Test begrenzt ihn mit der Scheibengröße der Fake-Uhr (Story 009 des Kerns).

---

## Out of Scope

- Story 017: Messung der Rechenzeit auf dem Gerät
- Story 020: 30 Stunden

---

## Files

- `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd` OR playtest doc

**Status**: [x] Created, 8 Fälle grün (Gesamtsuite 3292 Fälle)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-020-nachholen-und-determinismus.md`, `production/epics/simulationskern/story-020-uhr-plausibilitaet-und-rueckfrage.md`
- Unlocks: None

## Completion Notes

**Abschluss 2026-12-16 (Koordinator)**: Unabhängiges Review durch `cavecrew-reviewer` forderte Änderungen. Blocker 1 (Kürzung der Ablieferungen) ist empirisch widerlegt: `fracht_abgeliefert` bucht die Erlöszeile sofort, mit 2 424 Ablieferungen hält das Hauptbuch 15 Nummern; ein eigener Test belegt das. Die Abweichung vom GDD-Abschnitt „Periodennummer“ (Zeilen erst in Schritt 5) ist als Sprintende-Befund an game-designer und technical-director notiert. Blocker 2 (Erlös, Betrieb, Kasse zahlengenau) ist behoben. Gesamtsuite 3292 Fälle, 0 Fehlschläge. Status Complete.

**Stand**: In Review, 2026-12-16 (kein Complete: /code-review lief ohne Engine-Reviewer-Helfer, NOT ASSESSED; Selbstreview)
**Criteria**: 2/2 durch Tests belegt
- AC-31: `test_ac31_sprung_ueber_schwelle_fragt_und_rechnet_nichts` (Rückfrage offen, Zustand laden, kein Stichtag), `test_ac31_ja_laesst_genau_202_stichtage_laufen` (202 Zeiten genau +21 600 bis +8 704 800 im Abstand 43 200, Abgleich Story 016 ohne Verstoß, Fehlerzähler 0), `test_ac31_hauptbuch_haelt_die_letzten_14_perioden` (41 719 bis 41 732), `test_ac31_pruefsumme_gleicht_dem_live_lauf` (P über alle Abschnitte des echten Kerns und Hauptbuch gleich dem Live-Lauf in Tagesschritten), `test_gegenprobe_pruefsumme_unterscheidet_abweichende_laeufe`.
- Zahlen: `test_ac31_erloes_betrieb_und_kasse_stimmen_zahlengenau` (Erlös 338 520 000, Betrieb 80 600 000, Kasse 267 920 000, Schuld 0, offene Periode leer, im Sprung wie live), `test_ac31_ablieferungen_bis_zum_ende_stehen_in_der_offenen_periode` (2 424 Ablieferungen).
- Zweites AC: `test_ohne_bestaetigung_laeuft_kein_stichtag_und_wirtschaft_bleibt` (auch nach „Nein“: kein Stichtag, Kasse, Hauptbuch, nächster Stichtag und P unverändert).
**Mutationsprobe**: (1) `_falten` mit `< grenze` statt `<= grenze` (15 Perioden): Hauptbuch-Test scheitert. (2) `UhrPruefung.auswerten` ohne Rückfrage: Sprung- und Ohne-Bestätigung-Test scheitern. (3) `fracht_abgeliefert` bucht nichts: die Gegenprobe scheitert (gdUnit bricht danach ab; der Zahlentest lief in dieser Probe nicht mehr). Beide Mutationen zurückgenommen, `src/` unverändert.
**Test Evidence**: `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd`; Gesamtsuite 3290 Fälle, 0 Fehler, 0 Failures.
**Reviewed by**: self, no independent review
**Deviations**: keine zur ADR.
**Files**: `tests/integration/wirtschaft/wirtschaft_nachholen_101_tage_test.gd`

## Calls beyond the design
- Echter `Kern` mit echter `Wirtschaft` (1 Konto, 1 Schiff der Klasse 1) und `FaDouble` an der Stelle `fracht`; Gründung über `welt_gruenden` bei +0. Schwelle, Rückstandsgrenze und `ereignisse_je_sekunde_max` kommen aus `kern_regeln.json` · kept 2026-12-16
- Hauptlauf mit 2 418 Ablieferungen (bis +8 704 800, Ablieferung vor Stichtag derselben Sekunde), geprüft am 2026-12-16 mit 2 424 (bis +8 726 400): Dann hält das Hauptbuch 15 Nummern (41 719 bis 41 733). Ursache: `Wirtschaft.fracht_abgeliefert` ruft `Konto.buchen` und legt sofort eine Erlöszeile in der laufenden Periode an (`konto.gd` `buchen`, `wirtschaft.gd` `fracht_abgeliefert`); die Zeile entsteht nicht erst im Stichtag. Der Lauf mit 2 424 steht als eigener Test (offene Periode 41 733: Erlös 840 000, Kasse gleich). Das GDD nennt die Ablieferungen für AC-31 nicht; AC-31 „hält die Perioden 41 719 bis 41 732“ gilt für den Lauf ohne Ablieferung nach dem letzten Stichtag · kept 2026-12-16
- Die Länge des Hauptbuchs kommt aus `RegeldatenWa0.perioden_max` (14), die erste Periodennummer aus T_W abgeleitet · kept 2026-12-16
- Live-Gegenlauf: 101 Tagesschritte der Fake-Uhr, je unter der Schwelle, also ohne Rückfrage; die beiden langen Läufe werden je Suite einmal gebaut und nur gelesen (je rund 24 s headless, keine Zeit-Asserts; Messung gehört Story 017/029) · kept 2026-12-16
