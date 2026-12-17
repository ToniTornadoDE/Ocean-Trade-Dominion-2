# Story 066: Determinismus durch den echten Kern: Live, Nachholen, Laden und Fork mit allen produktiven Systemen

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (Test umgesetzt, In Review; angelegt durch producer, Planung Sprint 21; Befund B6, Einordnung S20-A2)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 1 bis 5, 20 bis 22, 25, 26)
**Requirement**: `TR-kern-001`, `TR-kern-008`, `TR-kern-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B6 (`production/sprints/sprint-020-td-befunde.md`): Die Determinismus-Tests der Systeme laufen über Testläufer wie `SrLauf`, nicht über `Kern.fork`, `Kern.laden_starten` und die Journal-Wiedergabe. Story 058 deckt Fork und Journal-Wiedergabe nur mit Testsystemen ab; der Golden Run (043) prüft nicht Live gegen Nachholen gegen Laden. Mit dem in Sprint 19 fehlenden E2E-Test durch den echten Kern ist das die größte Beweislücke vor Prüfpunkt A.

**ADR Governing Implementation**: ADR-0001 (Determinismus, Nachholen, Fork); ADR-0008 (Test- und Messinfrastruktur); ADR-0005 §1 und §8 (Verdrahtung, Nachtrag 2026-12-16)
**ADR Decision Summary**: Der Kern ist ganzzahlig und deterministisch; Live, Nachholen in Zeitscheiben und Laden mit Journal-Wiedergabe ergeben dieselbe Prüfsumme. Ein Fork mit Ersatz-Seed ändert den Hauptverlauf nicht. Fachsysteme holen fremde APIs nur über `apis_verdrahten`.
**ADR Version**: 2026-12-13 (ADR-0001, Last Verified); 2026-12-07 (ADR-0008, Last Verified); 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; headless.

---

## Acceptance Criteria

- [x] **AC-1** Mit SZ-M und den produktiven Systemen (Liniennetz, Schiffe, Engpass, Fracht, Wirtschaft) ergeben ein Live-Lauf über N Tage, ein Nachholen über dieselbe Zeit sowie Sichern, Laden und Weiterlaufen dieselbe Prüfsumme. N steht im Test als benannte Konstante.
- [x] **AC-2** Ein `Kern.fork` mit eigenem Kommando ändert Prüfsumme, Log und Schlange des Hauptverlaufs nicht. Ein Journal-Kommando nach dem Laden ergibt dieselbe Prüfsumme wie live.
- [x] **AC-3** Der Test deckt die E2E-Kette Ankunft, Laden, Abliefern und Erlös ab und schließt den offenen DoD-Punkt aus Sprint 19.
- [x] **AC-4** Der Test baut den Kern ohne Testläufer (`SrLauf`) und ohne Setzaufrufe des Hosts; Engpass erhält die `WirtschaftApi` über das Register (engpass/037).

---

## Implementation Notes

- Der Test baut den Kern selbst auf; er hängt nicht am Startweg des Epics Einstieg.
- Findet der Test einen Fehler in einem Fachsystem, hält die Story an und meldet ihn; sie schreibt nicht in `src/systeme/`.
- Laufzeit im Blick behalten: N so wählen, dass mindestens zwei Stichtage und eine Ablieferung im Lauf liegen.

---

## Out of Scope

- Messung am Gerät
- Brennpunkte-Determinismus (brennpunkte/018)
- Änderungen an `design/` und `docs/`

---

## Files

- `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd` (neu)
- `tests/support/simulationskern/echter_kern_aufbau.gd` (Helfer aus B1/B2; hier: `stand_sichern` nimmt die Platz-Sicht `abschnitte_schreiben(true)` und kopiert die Werte tief)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

## Completion Notes

- Test: `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd`, N = `N_TAGE` = 3 (mindestens 2 Stichtage, geprüft über `periode.nummer`), Sicherungspunkt `PUNKT_S` = Tag 1 + 5 h (Schiff unterwegs).
- AC-1: `test_ac1_live_nachholen_und_laden_ergeben_dieselbe_pruefsumme` (Live gegen Nachholen, Zustand NACHHOLEN geprüft, gegen Sichern/Laden/Weiterlaufen, E = 0) und `test_ac1_laden_dann_nachholen_ergibt_dieselbe_pruefsumme`.
- AC-2: `test_ac2_fork_mit_eigenem_kommando_aendert_den_hauptverlauf_nicht` (Prüfsumme, Schlange, Kern-Abschnitt mit Log, Konto unverändert; Hauptverlauf danach gleich Referenz) und `test_ac2_journal_kommando_nach_dem_laden_ergibt_dieselbe_pruefsumme_wie_live` (`kredit_aufnehmen`).
- AC-3: `test_ac3_kette_ankunft_laden_abliefern_erloes` (Ankunft, Ladung > 0, Periode-TEU > 0, Erlös > 0).
- AC-4: `test_ac4_engpass_holt_die_wirtschaftapi_ueber_das_register` (kein SrLauf, keine Setzaufrufe; `Engpass.wert_ersatz` gleich `erloes_je_teu` der Wirtschaft, größer 0). Engpass hat keinen Getter für die API, daher die Wirkung als Beleg.
- Mutationsproben (Test-Seite, `src/` blieb unberührt): Journal-Eintrag leer, Nachholen 1 s zu kurz, `wirtschaft_setzen(null)`, Fork-Kommando in den Hauptverlauf: jeweils rot. Gegenprobe: Ohne tiefe Kopie in `stand_sichern` war die Journal-Prüfsumme rot (Liniennetz-Abschnitt).
- Beobachtung: `AbschnittSchreiber.werte()` teilt Listen mit dem laufenden System; ein gesicherter Stand läuft mit, wenn der Kern weiterrechnet. Im Spiel schreibt der Speicher sofort, daher kein Fehler gefunden; nur Hinweis.
- Kredit wird zum Stichtag getilgt; der Test prüft die Buchung, nicht die Restschuld.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-026-integration-fracht-erloes.md` (Complete), `production/epics/engpass/story-037-wirtschaftapi-ueber-apis-verdrahten.md` (sonst bricht der Test, sobald 037 die Setzmethode entfernt)
- Unlocks: keine
- Review-Nachbesserung: `EchterKernAufbau.summe()` liefert bei nicht bildbarer Summe einen nie gleichen Wert (`NICHT_BILDBAR_n`); der Test prüft vor jedem Vergleich, dass die Summe bildbar ist. Fork-Isolation (eigene Wirtschaft und eigenes Konto) und Log-Größe (genau 1 Kern-Abschnitt) werden geprüft.
- Offene Lücke: Sichern und Laden laufen über den `LadeStand` im Speicher, nicht über einen Roundtrip Platz schreiben, Platz lesen. Der Platz-Pfad gehört dem Epic Spielstand und hat dort eigene Tests; im Testkommentar benannt.
- Gesamtsuite am 2026-12-17 mit dem Stand dieser Story: 3356 Testfälle, 0 Fehler, 0 Failures, Exit 0.
