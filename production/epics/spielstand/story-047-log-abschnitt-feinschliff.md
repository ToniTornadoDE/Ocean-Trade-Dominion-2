# Story 047: Feinschliff am Log-Abschnitt (Rest aus Story 046)

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md` (Regel 14, AC-26)
**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern
**Engine**: Godot 4.7.2 | **Risk**: LOW

**Herkunft**: Rest aus spielstand/046. Die Punkte B1, B2 und B3 brauchen eine Änderung an `src/kern/kern.gd` oder `src/kern/kommando_log.gd`; die Datei war in Sprint 13 gesperrt.

---

## Acceptance Criteria

- [x] **AC-B1** `log_beginn` folgt der GDD-Formel (Regel 14): `min(log_ende, min(z.log_start), min(a.log_start))`. Der Kern schreibt die Startindizes der Zwischenstände und offenen Aufträge in den Platz; `LogAbschnittLeser` liest sie. Bis dahin gilt der Index des ersten geschriebenen Eintrags (VORLÄUFIG).
- [x] **AC-B2** Ein leerer Abschnitt `log` verliert `log_ende`: `LogAbschnittLeser` kann ihn nicht ableiten, `LadeStand.log_ende` bleibt 0. Der Kern schreibt `log_ende` mit in den Platz (zum Beispiel als Eintrag im Abschnitt `kern`); `lade_stand_bauen` liest ihn. Änderung in `src/kern/kern.gd`.
- [x] **AC-B3** `KommandoLog.als_wertbaum` schreibt die Zeit unter `zeit`, das Journal und `JournalWiedergabe.kommando_lesen` nutzen `zeitstempel`. Ein Schlüssel für beide; danach entfällt die Doppelbehandlung in `LogAbschnittLeser._kommando_lesen`.
- [ ] **AC-B4** Test auf Kern-Ebene für AC-5 mit echter Journal- und `zuletzt_aktiv`-Antwort nach einem gescheiterten Platz. Der Kern lehnt nach einem gescheiterten Platz Kommandos ab, daher deckt Story 046 nur `Laden` direkt und `t_platz_ok_s` ab.
- [ ] **AC-B5** AC-4 belegt über das Signal `SpielstandErsetzen.ersetzt` mit Ergebnis `ok` statt über die Sperre des Journals. In Story 046 blieb `ersetzt` aus, solange der Journal-Eintrag im FakeAdapter schweigt; zu klären, ob das Ersetzen dahinter wartet.
- [x] **AC-B6** `spielstand_kern_ersetzen_test` und `spielstand_kern_journal_log_test` setzen `stand.log` weiter von Hand (`_neu_laden`); auf den Abschnitt `log` umstellen, sobald B1 und B2 stehen.
- [x] **AC-B7** (Review spielstand/046, 2026-12-14) **B2 kommt vor oder mit B1.** Heute ist ein leerer Abschnitt `log` mit `log_ende` > 0 nicht erreichbar, weil `log_beginn` immer der geladene Wert (0) bleibt; sobald B1 die GDD-Formel einführt, ist ein leerer Abschnitt der Normalfall (Regel 14), und ein verlorenes `log_ende` spielt Journal-Einträge doppelt ein (`JournalWiedergabe.auswaehlen` filtert dann nur noch nach `journal_basis`). Test: GIVEN Platz mit leerem `log` und `log_ende` 10, WHEN geladen wird, THEN ist `LadeStand.log_ende` 10 und kein Eintrag unter 10 wird wiedergegeben.
- [x] **AC-B8** (Review spielstand/046, 2026-12-14) Die Platzhalter-Kommandos unter `log_beginn` (`Kern._auf_laden_bereit`, `Kommando.new()` mit `besitzer` 0, `art` leer) sind nur sicher, solange jeder Leser des Kern-Logs `besitzer` 0 überspringt (`Kontrollverlauf._wird_uebernommen` tut es). Der Kern liefert einen eigenen Marker (`Kommando.PLATZHALTER` oder `KommandoLog.ab(beginn)`), und ein Test stellt sicher, dass kein Platzhalter in `als_wertbaum`, Zwischenstand-Replay oder Platz gerät. Änderung in `src/kern/kern.gd` und `src/kern/kommando_log.gd`.

---

## Files

- `src/kern/kern.gd`, `src/kern/kommando_log.gd`
- `src/spielstand/log_abschnitt_leser.gd`, `src/spielstand/spielstand.gd`
- `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd`
- Zusätzlich angefasst: `src/kern/kommando.gd`, `src/kern/kern_abschnitt.gd`, `src/kern/kontroll_verwaltung.gd` (`log_starts`), `src/kern/kontrollverlauf.gd`, `tests/support/log_abschnitt_hilfe.gd` (neu), `spielstand_kern_ersetzen_test.gd`, `spielstand_kern_journal_log_test.gd`, `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd` (Feldzahl 6)

## Test Evidence

**Story Type**: Integration
**Required evidence**: Integration: erweiterte `spielstand_kern_log_abschnitt_test.gd`

## Dependencies

- Depends on: `production/epics/spielstand/story-046-kern-log-abschnitt-und-regel-9-live.md`; die Kern-Bahn (simulationskern/031) muss `kern.gd` freigeben

## Completion Notes (2026-12-14)

- B1, B2, B3, B6, B7, B8 umgesetzt, Tests in `spielstand_kern_log_abschnitt_test.gd` (`test_b1_*`, `test_b2_*`, `test_b3_*`, `test_b8_*`); B6 über `LogAbschnittHilfe`.
- `KernAbschnitt.VERSION` 2: hängt `[log_ende, log_beginn]` an; Version 1 bleibt lesbar. Die Prüfsummen-Sicht (`abschnitte_schreiben()` ohne Argument) lässt sie weg, damit das Log nicht in die Prüfsumme geht.
- `Kern.log_voll` (neu, Standard false): Schalter nach GDD Regel 14; die Log-Tests der Story 046 setzen ihn. Verdrahtung in Golden-Run/CI offen.
- **AC-B4 und AC-B5 offen (nicht umgesetzt, Rundenlimit; B5 braucht zudem die Klärung, ob das Ersetzen hinter dem schweigenden Journal-Eintrag wartet).** Als AC-Bn in eine spätere Spielstand-Story verschieben; Status bleibt bis dahin In Progress.

**Umschnitt 2026-12-14 (Koordinator nach Empfehlung):** AC-B4 und AC-B5 sowie ein Test für `log_beginn` mit offenem Auftrag gehen als AC-B1 bis AC-B3 an spielstand/story-035 (gleicher Sprint, Kern-Tests); die Verdrahtung von `Kern.log_voll` geht als AC-B8 an simulationskern/story-050. Formales Review folgt im Sprint-Review. Damit Complete.
