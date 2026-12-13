# Story 007: Wirkung von `linie_anlegen` und Vergabe der `quelle`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Kommandos, Vertrag: Stammobjekte; AC-1, AC-2, AC-36)
**Requirement**: `TR-liniennetz-001`, `TR-liniennetz-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Als Teilwirkung von `linie_kaufen` legt das System eine aktive Linie an. Die `quelle` stammt vom Kern (Bereich 0 für Spielerkommandos, Bereich 1 für KI und Startzustand) und wird von der Prüfung des Kerns vorgemerkt. Danach meldet das System `linie_angelegt` synchron an Fracht und Nachfrage.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Anwendung, §6 Besitzer und IDs, §8 Fachaufrufe)
**ADR Decision Summary**: `quelle = besitzer · 2^23 + laufnummer`. Die Wirkung läuft in Phase 255 am Ende der Sekunde; Meldungen wie `linie_angelegt` sind direkte Aufrufe und keine Ereignisarten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Signale; die Meldung ist ein Methodenaufruf auf die `FrachtApi` (nicht die konkrete Klasse), die `Liniennetz.apis_verdrahten` über das `ApiRegister` holt (ADR-0005 §1, Nachtrag 2026-12-12), nicht per Konstruktor.

**Control Manifest Rules (this layer)**:
- Required: `kommando_anwenden` wiederholt die vollständige Prüfung, bevor es wirkt
- Forbidden: Meldungen nie als Kern-Ereignisse; keine Eingriffs-ID in der Linie
- Guardrail: Das Anlegen berührt nur den Abschnitt `liniennetz` und die Meldung

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-1** GIVEN Besitzer 1 ohne Linien und `linie_anlegen` mit Häfen [1, 2, 3], Stufe 3, Eingriffs-ID 7, WHEN es angenommen ist, THEN existiert genau eine Linie mit `quelle` 8388608, `besitzer` 1, `haefen` [1, 2, 3], `takt_stufe` 3, Status Aktiv; `takt_seit`, `letzte_abfahrt` und `letzte_gefahren` sind −1, beide `abstaende` leer, und die Linie enthält die ID 7 nirgends.
- [x] **AC-2** GIVEN die Linie aus AC-1, WHEN Besitzer 1 eine zweite Linie anlegt und KI-Besitzer 2 seine erste, THEN ist die `quelle` 8388609 beziehungsweise 20971520 (Bereich 1).
- [x] **AC-36** GIVEN eine aufgelöste Linie, WHEN dieselbe Hafenfolge neu angelegt wird, THEN wird das Kommando angenommen, mit neuer `quelle`.
- [x] `linie_angelegt(linie)` kommt genau einmal an die Fracht-API, im selben Aufruf, ohne dass ein Ereignis geplant wird.

---

## Implementation Notes

*Aus ADR-0005 §4 und §6:*

- Die `quelle` kommt über die Vergabe-Schnittstelle des Kerns; das Liniennetz zählt nie selbst. Ist der Bereich erschöpft, lehnt der Kern vorher mit `quelle_erschoepft` ab (Prüfreihenfolge Schritt 3).
- `kommando_anwenden` prüft zuerst mit der Kette aus Story 006 erneut. Scheitert sie: Spieler im Hauptverlauf E+1, KI ohne E, Kontrollverlauf ohne E; das übernimmt die gemeinsame Kern-Logik.
- Startwerte: `zaehler_abfahrt` 0, Status Aktiv, Richtungsfelder −1.
- Die Hafenfolge wird kopiert, nie als Referenz auf die Eingabe gespeichert.

---

## Out of Scope

- Story 006: die Prüfung
- Kosten, Erlaubnis und `linie_kaufen` selbst: Epic `investitionen`
- Anzeige im Panel: Presentation-Epics

---

## Files

- `src/systeme/liniennetz/wirkung/linie_anlegen_wirkung.gd`
- `src/systeme/liniennetz/liniennetz.gd` (Anbindung über `apis_verdrahten`)
- `src/systeme/fracht/api/fracht_api.gd`, `src/systeme/fracht/fracht.gd` (`linie_angelegt`, `linie_aufgeloest`, Rümpfe ohne Wirkung)
- `tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd` (Fake der `FrachtApi`)
- `tests/integration/liniennetz/liniennetz_linie_anlegen_test.gd`
- `tests/integration/liniennetz/liniennetz_modulvertrag_test.gd` (meldet den Fake an, weil `apis_verdrahten` die FrachtApi verlangt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_linie_anlegen_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün (inkl. Fork-Kopie); Suite siehe Nacharbeit

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md` (Besitzerbereiche und `quelle`-Vergabe, Phase 255)
- Unlocks: `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Besitzer und `quelle` liefert Kern-Story 015, Annahme und Phase 255 Kern-Story 018. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

## Completion Notes

**Completed**: 2026-12-13
- AC-1: `test_ac1_neue_linie_hat_die_startwerte`, `test_ac1_linie_enthaelt_keine_eingriffs_id`, `test_haefen_werden_kopiert`. AC-2: `test_ac2_zweite_linie_und_ki_linie_bekommen_ihre_quelle`. AC-36: `test_ac36_aufgeloeste_folge_darf_neu_angelegt_werden`. Meldung: `test_meldung_genau_einmal_nach_dem_anlegen`. Dazu Fehlpfade und Wirkungsfreiheit der Prüfung.
- Entscheidung: `FrachtApi` existiert noch nicht (Fracht Story 002). Statt Konstruktor-Übergabe (Story-Text) oder `ApiRegister` (ADR-0005 Nachtrag 2026-12-12) gibt es den abstrakten Port `LinienMelder.linie_angelegt(linie: int)` und `Liniennetz.melder_setzen()`. Offen: Fracht 002/015 oder der Host verdrahtet ihn auf `FrachtApi`; danach `apis_verdrahten` nutzen und Port ersetzen.
- Entscheidung: Die Wirkung wiederholt die Kette und prüft zusätzlich `quelle` (gültig, Besitzer passt, nicht belegt); Verstoß = `fehler_melden(anwenden_ohne_pruefung)`, kein Effekt. `quelle_erschoepft` bleibt beim Kern.
- `t_jetzt` bleibt ungenutzt (`takt_seit` = −1).

**Unabhängiges Review 2026-12-13 (lead-programmer): CHANGES REQUIRED, Status zurück auf In Progress.**
- BLOCKING, ARCHITECTURAL VIOLATION: `Liniennetz.melder_setzen` (`src/systeme/liniennetz/liniennetz.gd`) ist eine eigene Verdrahtungsmethode je System. ADR-0005 §1 (Nachtrag 2026-12-12, „Verdrahtung in zwei Phasen“) schließt sie aus: fremde APIs kommen nur im Hook `apis_verdrahten` über das `ApiRegister`. `Liniennetz` überschreibt `apis_verdrahten` nicht; der Port `LinienMelder` steht außerhalb der Matrix (`ApiRegister.MATRIX` kennt `liniennetz>fracht>FrachtApi`, keine Port-Rolle `LinienMelder`).
- BLOCKING, Folge davon: `Liniennetz.kopieren()` übernimmt den Melder nicht. Ein Fork legt Linien an, ohne `linie_angelegt` zu melden; der Kern verdrahtet Kopien nur über `apis_verdrahten`, dort fehlt der Melder. Live und Fork laufen damit auseinander, sobald Fracht die Meldung braucht. Kein Test deckt das ab.
- AC „kommt genau einmal an die Fracht-API“ ist nur gegen den Port belegt, nicht gegen `FrachtApi`.
- Nicht in eigener Hand behebbar: `FrachtApi.linie_angelegt` fehlt (`src/systeme/fracht/api/fracht_api.gd`, andere Instanz). Schließen: Fracht ergänzt `linie_angelegt`, dann `Liniennetz.apis_verdrahten` holt `register.api(&"fracht", &"FrachtApi")`, `melder_setzen` und `LinienMelder` entfallen, ein Test prüft die Meldung auch an einer Fork-Kopie.
- Wirkungsfreiheit der Prüfkette (ADR-0005 §4): in Ordnung, `test_pruefen_bleibt_wirkungsfrei` belegt Zustand, Meldung und Laufnummer.

**Nacharbeit 2026-12-13 (Review-Befunde behoben):**
- `FrachtApi` hat `linie_angelegt(linie)` und `linie_aufgeloest(linie)` (Rümpfe in `Fracht.Aufrufe` ohne Wirkung; Wegplan folgt in Fracht 014 bis 017). `Liniennetz.apis_verdrahten` holt `register.api(&"fracht", &"FrachtApi")`; `melder_setzen` und `LinienMelder` sind entfernt (grep ohne Treffer).
- Tests laufen über die verdrahtete `FrachtApi` (Fake, `tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd`). Neu: `test_fork_kopie_meldet_nach_verdrahten_genau_einmal`, `test_ohne_verdrahtung_wirkt_das_anlegen`. `liniennetz_modulvertrag_test.gd` meldet den Fake an, weil der Kern-Start ohne angemeldete FrachtApi scheitert.
- Folge für den Host: Jeder Start mit Liniennetz braucht `api_anmelden(&"fracht", &"FrachtApi", ...)`.
- Alle ACs belegt, Status Complete.
