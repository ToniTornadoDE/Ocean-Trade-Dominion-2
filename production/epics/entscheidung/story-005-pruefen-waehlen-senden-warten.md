# Story 005: Prüfen, Wählen, Senden und Warten auf das Journal

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 9, 10, 11; AC-14, AC-15, AC-16); übernommen aus `design/gdd/brennpunkte-und-massnahmen.md` AC-27 (Übertrag im Epic Brennpunkte)
**Requirement**: `TR-oberflaeche-002`, `TR-oberflaeche-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kommandoweg der Oberfläche: Jedes Feld wird vor dem Zeigen mit `kommando_pruefen` geprüft (bei gleicher Snapshot-ID nicht erneut), ein Tipp wählt, ein zweiter hebt auf, „bestätigen“ sendet über `kommando_senden`. Danach nimmt die Oberfläche keine Eingabe an, bis das Journal bestätigt oder `nicht_gesichert` kommt; ab `sichern_verzug_ms` steht „Wird gesichert“.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2); ADR-0005: Fachsystem-Modulvertrag (§7)
**ADR Decision Summary**: `kommando_pruefen` ist wirkungsfrei und vergibt keine Eingriffs-ID; nach `kommando_senden` sperrt die EO alle Primärknöpfe bis `kommando_bestaetigt` oder `kommando_abgelehnt`; immer nur ein Kommando unterwegs.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Wahl und Druckzustand als eigener Darstellungszustand, nicht Godot-Fokus (Dual-Focus 4.6).

**Control Manifest Rules (this layer)**:
- Required: `kommando_pruefen` beim Öffnen und bei jeder neuen `snapshot_id`; Sperre nach `kommando_senden`; ein Kommando unterwegs.
- Forbidden: Kommandos an Karte, Zeitraffer oder Einstieg weitergeben.
- Guardrail: Wahl im nächsten Bild sichtbar (≤ 16 ms).

---

## Acceptance Criteria

- [x] **AC-14** (Regel 9) **GIVEN** `FAKE_KERN` lehnt `takt_setzen(Süd, 43 200)` mit `takt_unveraendert` ab, **WHEN** das Sheet von `BM_R` öffnet, **THEN** ist das Feld gedimmt und trägt „Dieser Takt gilt schon.“; es erscheint kein Dialog, und die Prognose erhält nur 2 Kandidaten.
- [x] **AC-15** (Regel 10) **GIVEN** das Sheet von `BM_R`, **WHEN** „Kurz laden“ einmal, dann noch einmal getippt wird, **THEN** ist es nach dem ersten Tipp gewählt (Umriss 3 dp Knochenweiß, keine Füllung) und der Primärknopf frei, nach dem zweiten nicht mehr gewählt und der Knopf gesperrt. `FAKE_KERN` hat kein Kommando erhalten. **GIVEN** ein Linien-Panel mit 4 Schiffen, **WHEN** + und danach − getippt wird, **THEN** besteht nach + eine Wahl mit Ziel 5, nach − ist das Ziel wieder 4 und die Wahl aufgehoben (P8).
- [x] **AC-16** (Regel 11) **GIVEN** `FAKE_KERN` mit 300 ms Verzögerung und Antwort „angenommen“, **WHEN** „Kurz laden“ gewählt und bestätigt wird, **THEN** zeigt der Knopf bis 100 ms den Druckzustand und von 100 bis 300 ms „Wird gesichert“; bei 50 ms Verzögerung erscheint der Text nie. In der ganzen Wartezeit ändern Tipps auf Felder, Griff und Karte nichts; danach trägt der Eintrag „Maßnahme gesetzt“, das Sheet ist offen, und der `Stufen-Double` protokolliert einen neuen Lauf mit 2 Kandidaten. Mit Antwort `nicht_gesichert` steht der Text des Kerns am Knopf, und die Wahl bleibt.
- [x] **Brennpunkte AC-27** (Logic) **GIVEN** das `Kern-Double` sichert mit 300 ms Verzögerung, **WHEN** zweimal getippt wird, **THEN** geht genau ein Kommando hinaus. Ein per Test-Hook eingeschleustes zweites Kommando wird mit `wartet_auf_sicherung` abgelehnt. **GIVEN** die Antwort `nicht_gesichert`, **THEN** bekommt die Maßnahme keine ID, wirkt nicht, und das Sheet bleibt mit derselben Wahl offen und zeigt den Text des Kerns am Knopf (Volltext: `design/gdd/brennpunkte-und-massnahmen.md` AC-27).

---

## Implementation Notes

- Eine Klasse `KommandoWeg` kapselt Prüfen-Cache je Snapshot-ID, Wahl, Senden und Warten; Sheets nutzen sie.
- Sperre über `EingabeSperre` aus Story 001 (Vorrang „Warten auf das Journal“).
- „Wird gesichert“ ab `sichern_verzug_ms` (Startwert 100, data-driven), Text über Schlüssel `eo_*`.
- Der neue Prognose-Lauf nach dem Bestätigen ist Sache von Story 007; hier nur das Protokoll im `Stufen-Double`.

---

## Out of Scope

- Story 006: Kern nicht Live
- Story 007: Prognose-Steuerung
- Story 009: Bestätigungsstreifen und Folgen nach der Annahme

---

## Files

- `src/anzeige/oberflaeche/kommando_weg.gd`
- `assets/data/darstellung/kommando_weg.json`
- `tests/unit/entscheidungs_oberflaeche/kommando_weg_test.gd`
- `tests/unit/entscheidungs_oberflaeche/fakes/fake_kern_journal.gd`
- `tests/unit/entscheidungs_oberflaeche/fakes/fake_stufen.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/kommando_weg_test.gd`, grün.

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`
- Unlocks: Stories 006, 007, 008, 009, 012, 015, 017 dieses Epics


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 4/4 (AC-14, AC-15, AC-16, Brennpunkte AC-27; dazu TR-oberflaeche-002)
**Deviations**: ADVISORY: Noch nicht in `oberflaeche.gd`/Sheets eingehängt (Einhängepunkte im Code-Kommentar). Regel 11 „keine Eingabe“ während des Wartens: Griff und Karte müssen `KommandoWeg.nimmt_eingabe()` abfragen, weil `EingabeSperre` JOURNAL nur die Primärknöpfe sperrt (Nachzug in Story 006).
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/kommando_weg_test.gd`, 18 Tests grün (2026-12-21, Exit 0); Gegenprobe Schwelle `>=`→`>` schlägt fehl
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- Feldwahl und Zählerziel schließen sich aus (Regel 10, `tippen`/`zaehler_tippen`) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Gesperrt gewordenes gewähltes Feld verliert die Wahl (`_pruefen`) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Neuer Snapshot während des Wartens wird erst nach der Journal-Antwort geprüft · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Zweites Kommando lehnt schon der Weg mit `KommandoDienst.GRUND_WARTET` ab · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Ablehnungstext des Kerns steht bis zur nächsten Wahländerung am Knopf · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `offene_kandidaten()` ohne gesperrte und gesetzte Felder · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `kommando_weg.json`: `sichern_verzug_ms` 100, Bereich 50 bis 300, Texte `eo_sichern`, `eo_gesetzt` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
