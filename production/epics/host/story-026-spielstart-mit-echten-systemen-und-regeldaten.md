# Story 026: Spielstart mit echten Systemen und echten Regeldaten

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt; angelegt durch technical-director; übernimmt AC-2 aus host/024, sonst Zyklus host/024 -> host/025 -> host/024)

## Context

**GDD**: `design/gdd/einstieg.md`; `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0003 (Host, §2 Reihenfolge); ADR-0005 (Anmeldung, §8 `apis_verdrahten`)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

`HostStart.starten` (host/024) nimmt eine fertige Liste. Diese Story baut die Liste in Produktion: alle 9 Stellen der `Kern.SYSTEMORDNUNG` mit echten Klassen, Regeldaten-Objekte aus dem `LadeBefund` (weltdaten/030), und `Host.starten` ruft `HostStart`.

---

## Acceptance Criteria

- [x] **AC-1** (vormals host/024 AC-2) Ein Integrationstest startet über `Host.starten` mit den echten Regeldaten und prüft: alle 9 Stellen mit Klassen aus `src/` besetzt, E bleibt 0, kein `ereignisphase_fehlt`.
- [x] **AC-2** Die Regeldaten-Objekte der Systeme kommen nur aus dem `LadeBefund`; kein Konstruktor bekommt hartcodierte Werte.
- [x] **AC-3** `Host.starten` ruft `HostStart` genau einmal; scheitert der Start, gilt host/024 AC-3 weiter.
- [x] **AC-4** Kein Import aus `tests/support/` in `src/` (Scan oder Test).
- [x] **AC-6** (vormals host/025 AC-4) Der Start mit den echten Regeldaten meldet Wirtschaft an (host/025): Fracht hält die `WirtschaftApi`, Engpass hat `wirtschaft_setzen` erhalten, E bleibt 0.
- [x] **AC-5** Retained Screenshot ... **Entfallen, begründet**: Der Start ändert nichts Sichtbares; `Host.starten` hat noch keinen Produktionsaufrufer, der Einstieg setzt `systeme_starten` erst später.

## Out of Scope

- Fachlogik der Hüllen identitaet, investitionen, ki; Änderungen an `design/` und `docs/`.

## Files

- `src/host/**`
- `tests/integration/host/host_spielstart_test.gd` (neu)
- `src/host/host_systeme.gd` (neu), `src/host/host.gd` (`Eingaben.systeme_starten`), `src/host/host_start.gd` (`_apis_anmelden`)

## Test Evidence

**Story Type**: Integration
**Status**: [x] `tests/integration/host/host_spielstart_test.gd` grün (6 Tests); Host-, Weltdaten-Integrationssuiten 297 Tests grün

## Dependencies

- Depends on: `production/epics/host/story-025-wirtschaft-anmelden-und-verdrahten.md`, `production/epics/weltdaten/story-030-regeldaten-abschnitte-der-fachsysteme-und-ladepfad.md`, `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/investitionen/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/ki/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: Sprintziel „Start mit den echten Regeldaten“ (Definition of Done Sprint 19/20)

## Completion Notes

**Completed**: 2026-12-15 (Code Commit 3e8a9b9b)
**Criteria**: 6/6 passing (AC-5 entfällt begründet: der Start ändert nichts Sichtbares, `Host.starten` hat keinen Produktionsaufrufer)
**Deviations**: keine BLOCKING; ADVISORY siehe Offene Punkte
**Test Evidence**: `tests/integration/host/host_spielstart_test.gd` (6 Tests, grün; AC-1 `test_ac1_...`, AC-2 `test_ac2_...`, AC-3 zwei Tests, AC-4 `test_ac4_...`, AC-6 `test_ac6_...`). Host-, Host-Unit- und Weltdaten-Integrationssuiten: 297 Tests grün. Gesamtsuite lief rot (Exit 105) wegen fremdem Parse-Fehler in `tests/integration/schiffe/schiffe_phasen_test.gd` (`LiniennetzDouble`), nicht in dieser Story.
**Reviewed by**: self, no independent review (code-review: Selbstprüfung gegen SKILL.md-Phasen, Engine-Helfer nicht startbar, daher formal NOT ASSESSED; keine Required Changes gefunden)
**Story-done-Urteil**: COMPLETE WITH NOTES

Umsetzung: `src/host/host_systeme.gd` (neu), `Eingaben.systeme_starten` in `host.gd`, `_apis_anmelden` in `host_start.gd` (meldet Liniennetz-, Schiffe-, Engpass-, Fracht-Api an, sonst Startfehler).

### Offene Punkte (ADVISORY)
- `flotte_quelle` ist `null`: es gibt keine Produktionsklasse mit `flotte(besitzer, klasse, sekunde)` (`SchiffeLesesicht.flotte(besitzer)` hat andere Signatur). Wirtschaft degradiert still.
- `kaufpreis` fehlt am `WeltLeser`; Wirtschaft-Kreditrahmen und Deckung degradieren still (has_method-Prüfung).
- Opt-in `systeme_starten` (Vorgabe `false`) hat keinen Produktionsaufrufer; der Einstieg muss es auf `true` setzen.
- Ereignisse und Identitaet melden keine Api an; kein Konsument bekannt.

## Calls beyond the design
- Opt-in-Schalter `Eingaben.systeme_starten`, Vorgabe `false` (`src/host/host.gd`), damit 21 ältere Host-Tests ohne vollständige Regeldaten laufen · kept 2026-12-15
- Besitzerlisten `BESITZER` [1, 2] und `KI_BESITZER` [2] als Konstanten (`src/host/host_systeme.gd`), nach GDD, nicht aus Regeldaten · kept 2026-12-15
