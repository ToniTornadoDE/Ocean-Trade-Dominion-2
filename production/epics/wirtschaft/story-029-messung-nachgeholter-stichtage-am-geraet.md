# Story 029: Messung nachgeholter Stichtage am Gerät (TR-wirtschaft-004)

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (Handzeit am Gerät; läuft in derselben iPhone-Sitzung wie `simulationskern/044`)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [ ] **Messung zu TR-wirtschaft-004** GIVEN das Zielgerät (iPhone, Web-Build) und der Messbau, WHEN nach 101 Tagen (8 726 400 s) 202 Stichtage je Konto nachgeholt werden (Konten 1 und 2, Flotten aus `SZ`), THEN liegt ein Messbericht in `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md` mit Gerät, Build, Datum, Zahl der Stichtage, Summe und Maximum der Kosten je `stichtag` und der reinen Rechenzeit insgesamt. Das Maximum je Stichtag liegt unter `c_max_us`. Der Bericht nennt **keinen Grenzwert**, weil keine ADR ein Budget setzt; er schlägt dem `technical-director` einen Wert zur Entscheidung vor.

## Implementation Notes

- Die Messung nutzt die Sonde „Kosten je Ereignisart“ aus `simulationskern/047`, keine neue Produktionslogik. Ein Messbau-Lauf im Desktop-Test ist nur ein Vorversuch.
- Überschreitet ein Stichtag `c_max_us`, teilt Wirtschaft nicht auf Verdacht; der Befund geht an den `technical-director` (Revisionsklausel von ADR-0001, „Messung an Prüfpunkt A“).

## Dependencies

- Depends on: `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`; ein iPhone
- Unlocks: keine
- Läuft in derselben Gerätesitzung wie `production/epics/simulationskern/story-044-messung-nachholen-und-scheibe.md` (vor Prüfpunkt A).
