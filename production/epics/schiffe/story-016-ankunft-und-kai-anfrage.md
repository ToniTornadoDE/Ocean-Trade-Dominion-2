# Story 016: Ereignis `ankunft` und Kai-Anfrage

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 9; States and Transitions; Edge Cases „Fahrt und Kai“; AC-35 Zeilen 4 bis 9)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei der Ankunft gibt das Schiff den Hafen an und ruft bei Engpass `kai_anfragen`. Bei der Antwort `am_kai` geht es an den Kai, bei `warten` in die Warteschlange (Wartet auf Kai, mit Fortschreibung des Zählers `wartezeit_kai_s`). Ein ausscheidendes Schiff legt nicht an: Es wird unzugeteilt und gibt Ladung zurück (Story 024).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen, §8 Fachaufrufe, §13 Fehlerzähler)
**ADR Decision Summary**: `ankunft` läuft in Phase 40; Schiffe ruft Engpass `kai_anfragen` synchron. Fehlaufrufe lassen den Zustand und erhöhen E über `Kern.fehler_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Das Ereignis wird nur über seinen Namen `ankunft` behandelt; Phase und ID stehen in der Regeldatei der Ereignisarten.

**Control Manifest Rules (this layer)**:
- Required: Aufruf Schiffe → Engpass nur über `EngpassApi`
- Forbidden: Konkrete Klasse des Engpass-Systems
- Guardrail: Ein Schiff erzeugt höchstens 2 Ereignisse je Sekunde

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md` (AC-35 Zeilen 4, 5, 7, 8; Regel 9):*

- [x] GIVEN ein Schiff in Überführung oder Fährt, WHEN `ankunft` bei freiem Kai läuft, THEN ruft es genau einmal `kai_anfragen` und ist Am Kai (Zeilen 4 und 7); bei belegtem Kai ist es Wartet auf Kai (Zeilen 5 und 8).
- [x] GIVEN ein Schiff, das in Wartet auf Kai eintritt, WHEN es später den Kai erhält, THEN hat der Zähler `wartezeit_kai_s` seine Wartezeit gezählt (Story 009), und `ankunft` ändert `hafen` und `abschnitt` des Schiffs auf den Ankunftshafen.
- [x] GIVEN zwei Schiffe, die in derselben Sekunde am selben Hafen mit einem Kai ankommen, WHEN `ankunft` läuft, THEN erhält das mit der kleineren `quelle` den Kai, und das andere wartet.

---

- [x] **AC-B2** (Übertrag aus schiffe/015, Sprint 18) Die Ereignisarten von Schiffe (`ankunft` und die weiteren aus dieser Story) stehen mit Kennung und Phase in `assets/data/regeldaten/regeldaten.json`, so wie `ereignisarten` bei Ereignisse. Test: Ein Start über `Startweg` mit den echten Regeldaten und einem zugeteilten Schiff meldet kein `ereignisphase_fehlt` (E bleibt 0). Hintergrund: schiffe/015 meldet Schiffe am Startweg an, die Tests setzen die Phase bisher selbst.

## Implementation Notes

- `kai_anfragen` kommt für jede Ankunft genau einmal. Der Wiedereintritt über `kai_zugewiesen` und die Regel „im Rückruf kein weiteres `kai_anfragen` für dasselbe Paar (Besitzer, Hafen)“ gehören zu Story 017.
- Der Übergang in Wartet auf Kai und aus ihm ruft die Zählerfortschreibung aus Story 009.
- Der Abschnitt des Schiffs rückt bei Ankunft in der Hafenfolge vor; am Wendehafen wechselt die Richtung erst beim Ablegen (Story 019).

---

## Out of Scope

- Story 017: Zuweisung des Kais, Löschen und Laden
- Story 024: Ankunft eines ausscheidenden Schiffs

---

## Files

- `src/systeme/schiffe/schiffe_ankunft.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `tests/integration/schiffe/schiffe_ankunft_test.gd`
- Sprint 19 (AC-B1 Austritt, mit Story 017): `src/systeme/schiffe/schiffe_kai.gd` (neu), `src/systeme/schiffe/schiffe_zuteilung.gd`, `tests/integration/schiffe/schiffe_kai_zugewiesen_test.gd` (neu), `tests/unit/schiffe/schiffe_modulhuelle_test.gd` (Erwartung für `kai_zugewiesen` an unbekanntes Schiff)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_ankunft_test.gd` — must exist and pass

**Status**: [x] `tests/integration/schiffe/schiffe_ankunft_test.gd` (7 Fälle) und `schiffe_startweg_test.gd` (AC-B2)

---

## Dependencies

- Depends on: `story-006-doubles-und-fixtures-fuer-integration.md`, `story-009-wartezeit-zaehler.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`; `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi`)
- Unlocks: `story-017-kai-zugewiesen-loeschen-und-laden.md`, `story-024-ausscheiden-am-ende.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` eingeengt. Diese Story braucht nur die Schnittstelle `EngpassApi`; im Test spricht sie mit dem `EG-Double` aus Story 006. Das ganze Epic enthielt Stories, die selbst auf Stories dieses Epics warten (Engpass Story 004 auf Story 006, Engpass Story 025 auf Story 017), und schloss damit Zyklen über Epic-Grenzen.

---

## Entscheidung TD 2026-12-14 (Review S17)

Bestätigt: Story 016 meldet die Fehlaufrufe des Wartezeit-Zählers an den FehlerPort. `WartezeitZaehler.eintritt` und `WartezeitZaehler.austritt` (Story 009, `src/systeme/schiffe/wartezeit_zaehler.gd`) liefern bei einem Fehlaufruf nur `false` und melden selbst nichts. Den Port erreicht nur das Modul, über den Hook der Basisklasse (`Fachsystem.fehler_melden`).

- [x] **AC-B1** GIVEN einen Übergang in oder aus Wartet auf Kai, bei dem `eintritt` oder `austritt` `false` liefert (zum Beispiel `austritt` ohne Zähler, bei `n` 0 oder mit einer Zeit vor `t`), WHEN `ankunft` bzw. die Zuweisung läuft, THEN ruft Schiffe genau einmal `fehler_melden` mit einer benannten Konstante (zum Beispiel `FEHLER_WARTEZEIT`) und der `quelle` des Schiffs. E steigt um 1, der Zähler bleibt unverändert. Ein eigener Testfall prüft das.

**Reihenfolge zum Kai (aus engpass/022).** `kai_anfragen` kommt, solange das Schiff noch in Fährt oder Überführung ist, also vor dem Wechsel nach Am Kai oder Wartet auf Kai. Engpass prüft künftig über die Lesesicht von Schiffe, ob das Schiff schon am Kai liegt (Entscheidung in `production/epics/engpass/story-022-invariante-belegt.md`).

**Umfang.** Eine Konstante und je eine Prüfung des Rückgabewerts an den beiden Aufrufstellen. Dazu ein Testfall in `tests/integration/schiffe/schiffe_ankunft_test.gd` oder als Unit-Fall.

---

## Completion Notes (In Progress, 2026-12-14)

**Criteria**: AC 1 bis 3 und AC-B2 erfüllt. AC-B1 zur Hälfte: die Prüfung des Eintritts (`SchiffeZuteilung.FEHLER_WARTEZEIT`, Test `test_ablehnung_des_zaehlers_meldet_einen_fehler`) steht. Die Prüfung des Austritts gehört in `kai_zugewiesen` (Story 017) und fehlt noch. Deshalb bleibt die Story In Progress.
**Offen**: AC-B1 Austritt (mit Story 017); AC-14 über die echte Kern-Schlange (simulationskern/058).
**Files**: `src/systeme/schiffe/schiffe_ankunft.gd` (neu), `schiffe_system.gd` (`ereignis_behandeln`), `tests/integration/schiffe/schiffe_ankunft_test.gd`, `schiffe_startweg_test.gd`, Regeldaten (`quelle/regeldaten_quelle.json`, `regeldaten.json`, `abdruecke.json`), Folgeanpassung `weltdaten_mvp_bestand_test.gd`, `ereignisse_anmeldung_test.gd`.
**Eigene Entscheidungen**: Ereignisarten `liegezeit_ende` (ID 10, Phase 20), `abfahrt` (11, 30), `ankunft` (12, 40) nach ADR-0005 §5; `regeldaten_version` 4, weil der Abdruck des Abschnitts `ereignisse` sich ändert (Weltdaten Regel 14). Die Arten liegen in `ereignisse.ereignisarten`, weil der Lader nur dort Phasen liest. Neue Fehlerart `schiffe_ankunft_fehlaufruf` für unpassende `ankunft`. Ziel-Hafen aus Linie, Richtung und Abschnitt über die Lesesicht des Liniennetzes.

---

## Completion Notes (Complete WITH NOTES, 2026-12-15, Sprint 19 S19-10)

**Criteria**: AC 1 bis 3, AC-B1 (Eintritt und Austritt) und AC-B2 erfüllt, außer dem unten genannten Teil von AC 3.
**AC-B1 Austritt**: `SchiffeKai.zugewiesen` prüft den Rückgabewert von `WartezeitZaehler.austritt` und meldet genau einmal `SchiffeKai.FEHLER_WARTEZEIT_AUSTRITT` mit der `quelle`; E steigt um 1, der Zähler bleibt, das Schiff ist Am Kai. Test: `schiffe_kai_zugewiesen_test.gd::test_ablehnung_des_austritts_meldet_einen_fehler`.
**DEFERRED (AC 3, Teil über die echte Kern-Schlange)**: Dass in derselben Sekunde die kleinere `quelle` zuerst läuft, belegt `test_kleinere_quelle_erhaelt_den_kai_das_andere_wartet` nur mit Ereignissen, die der Test in `quelle`-Reihenfolge selbst gibt. Die Reihenfolge im echten Lauf sichert der Kern (`simulationskern/058`, blockiert). Nachweis folgt mit 058.
**Eigene Entscheidungen**: eigene Fehlerart für den Austritt (`schiffe_wartezeit_austritt_abgelehnt`), getrennt von der des Eintritts. Nach einem abgelehnten Austritt wird das Schiff trotzdem Am Kai (der Kai ist vergeben, der Zähler driftet nur).
