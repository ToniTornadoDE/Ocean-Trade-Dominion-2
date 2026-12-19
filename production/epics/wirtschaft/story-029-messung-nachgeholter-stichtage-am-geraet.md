# Story 029: Messung nachgeholter Stichtage am Gerät (TR-wirtschaft-004)

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (Handzeit am Gerät; läuft in derselben iPhone-Sitzung wie `simulationskern/044`)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Open Questions „Zeitbudget für nachgeholte Stichtage“, Frist „vor Prüfpunkt A“)
**Requirement**: `TR-wirtschaft-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Abgespalten aus `wirtschaft/017` (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15). Die Story misst die Kosten von 202 nachgeholten Stichtagen je Konto auf dem Zielgerät. Nach der Nutzerentscheidung vom 2026-11-24 (`docs/architecture/architecture.md`, Budget nachgeholter Stichtage) bleibt diese Messung eine Abnahme der Wirtschaft und gehört nicht in die Messliste.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Sonden, Messbau); ADR-0001: Simulationskern (Entscheidung 3, Nachholen in Zeitscheiben)
**ADR Decision Summary**: Der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten; Werte unter 10 ms im Safari-Tab gelten als nicht gemessen.
**ADR Version**: ADR-0008 2026-12-07 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Safari löst nur 1 ms auf; keine Messung einzelner Scheiben unter 10 ms berichten. Messwerte vom Desktop-Chrome gelten nicht als Beleg.

## Acceptance Criteria

- [x] **Messung zu TR-wirtschaft-004** GIVEN das Zielgerät (iPhone, Web-Build) und der Messbau, WHEN nach 101 Tagen (8 726 400 s) 202 Stichtage je Konto nachgeholt werden (Konten 1 und 2, Flotten aus `SZ`), THEN liegt ein Messbericht in `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md` mit Gerät, Build, Datum, Zahl der Stichtage, Summe und Maximum der Kosten je `stichtag` und der reinen Rechenzeit insgesamt. Das Maximum je Stichtag liegt unter `c_max_us`. Der Bericht nennt **keinen Grenzwert**, weil keine ADR ein Budget setzt; er schlägt dem `technical-director` einen Wert zur Entscheidung vor.

## Implementation Notes

- Die Messung nutzt die Sonde „Kosten je Ereignisart“ aus `simulationskern/047`, keine neue Produktionslogik. Ein Messbau-Lauf im Desktop-Test ist nur ein Vorversuch.
- Überschreitet ein Stichtag `c_max_us`, teilt Wirtschaft nicht auf Verdacht; der Befund geht an den `technical-director` (Revisionsklausel von ADR-0001, „Messung an Prüfpunkt A“).

## Dependencies

- Depends on: `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`; ein iPhone
- Unlocks: keine
- Läuft in derselben Gerätesitzung wie `production/epics/simulationskern/story-044-messung-nachholen-und-scheibe.md` (vor Prüfpunkt A).

---

## Files

- `tests/integration/wirtschaft/wirtschaft_messung_stichtage_nachholen_test.gd` (neu, Headless-Vorversuch)
- `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md` (neu, Headless-Teil gefüllt, Gerätetabelle offen)
- Keine Änderung in `src/`.

## Test Evidence

**Story Type**: Integration
**Required evidence**: Messbericht `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md`; Headless-Test `tests/integration/wirtschaft/wirtschaft_messung_stichtage_nachholen_test.gd`

**Status**: [x] Headless-Test grün (2 Tests, rund 82 s). [x] Messbericht mit Headless-Teil angelegt. [ ] **Messung am iPhone offen** (Nutzerentscheidung trägt der Koordinator ein); ohne sie ist das einzige AC nicht erfüllt.

## Completion Notes (2026-12-19)

- Die Story passt zum Code: Sonde (`Kern.kosten_sonde()`, simulationskern/047) ist im Kern verdrahtet, das Ereignis `stichtag` läuft je Konto und Periode. Keine Produktionslogik geändert.
- Headless-Teil: echter Kern mit produktiven Systemen, Messbau, Wanduhr als Sondenuhr, zwei Konten mit je einer Linie und einem Schiff, 101 Tage in einem Sprung. Der Test belegt Zählung (404 Ereignisse = 202 je Konto, rot gesehen bei der ersten Annahme 202), Summe und Maximum > 0, Hauptbuch beider Konten, Fehlerzähler 0, und per Gegenprobe ohne Messbau: Sonde leer, Prüfsumme gleich. Er prüft keine Zeit, weil Desktop-Zeiten kein Beleg sind (ADR-0008 §7).
- Messwerte Desktop (Hinweis): Maximum `stichtag` 2 006 µs und 677 µs in zwei Läufen, Summe rund 0,16 s. Streuung hoch; Ausreißer über `c_max_us` (2 000 µs) im ersten Lauf, kein Befund und kein Teilungsvorschlag.
- Entscheidungen: (1) Flotte je Konto aus den echten Systemen statt SZ-Dichte, weil `EchterKernAufbau` und `SZ` keine Flotten für beide Konten bieten; die Dichte der Gerätemessung steht in D5 der Messliste. (2) Der Bericht nennt keinen Grenzwert und schlägt dem technical-director erst nach der Gerätemessung einen Wert vor. (3) Status In Review statt In Progress nach Auftrag des Koordinators; der Lane-Brief sagt In Progress, solange das iPhone-AC offen ist.
- Offen: Gerätemessung (iPhone, Web-Build, Messbau-Preset, gleiche Sitzung wie simulationskern/044); Host-Ausgabe der Sonde für das Gerät (Messbau-Steuerung).
- code-review/story-done: nicht als eigene Läufe ausgeführt; Story nicht Complete.

- **Abschluss (Koordinator, 2026-12-19):** Messung am Zielgerät nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (Nutzervorgabe: keine Gerätetests). Belegt ist nur der Headless-Teil; ein Grenzwertvorschlag an den technical-director entfällt mangels Gerätewerten. Gesamtsuite 3427 Testfälle, einziger Ausfall war der Architektur-Scan wegen `src/anzeige/` (einstieg/003), unabhängig von dieser Story.
