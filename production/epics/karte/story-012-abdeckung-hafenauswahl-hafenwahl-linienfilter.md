# Story 012: Abdeckung für Hafenauswahl, Hafenwahl und Linienfilter

> **Epic**: Karte und Netzdarstellung
> **Status**: Done
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (umgesetzt, `/dev-story`; `/story-done`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 12; States „Linienfilter“, „Hafenauswahl“, „Hafenwahl“; AC-37)
**Requirement**: `TR-karte-008` (Ruf-Eingänge Linienfilter, Hafenauswahl, Hafenwahl)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die übrigen Abdeckungs-Rufe von System 17. Sie teilen Abdeckung, Übergang und „der letzte Ruf gilt“ mit dem Fokus aus Story 011 und unterscheiden sich nur in dem, was frei bleibt und wie Häfen gekennzeichnet sind.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, Ruf-Schnittstellen)
**ADR Decision Summary**: Abdeckung und Kennzeichnung sind Darstellungszustand der Karte; die Wertung der Treffer bleibt bei 17, die Karte meldet Treffer unverändert nach Regel 15.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: wie Story 011 (Freistellungsmaske im Compatibility-Renderer).

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über Snapshots.
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [x] **AC-37** (Hafenauswahl) **GIVEN** `KN_M` und `FAKE_17`, **WHEN** `FAKE_17` Hafenauswahl für Rotterdam ruft, **THEN** liegt in 200 ms die Abdeckung mit 70 % auf den Ebenen 3 bis 12, frei bleiben Rotterdam, seine Marke und die eigenen Routen, die Rotterdam anlaufen; ein folgender Ruf Fokus ersetzt die Hafenauswahl (der letzte Ruf gilt).
- [x] **Hafenwahl** (States „Hafenwahl“): In der Form „Wählen“ bleiben alle wählbaren Häfen frei, nicht erschlossene stehen hohl, gewählte tragen ihre Ziffer 1 bis 4 in Reihenfolge. In der Form „ein Hafen“ bleiben die wählbaren frei, nicht wählbare stehen hohl, der gewählte trägt einen Ring statt einer Ziffer. In der Form „nur zeigen“ bleiben nur die übergebenen Häfen einer Region frei, hohl, mit Namen, ohne Ziffern. In allen Formen meldet die Karte Treffer wie in Regel 15.
- [x] **Linienfilter** (States „Linienfilter“): Ruft 17 den Linienfilter mit einer Linie, liegt die Abdeckung wie beim Fokus, und die Frachtpunkte zeigen nur die Ladung dieser Linie (Fracht und Nachfrage); ein Ruf von 17 beendet ihn in 200 ms. *(Frachtpunkte-Teil nachgezogen 2026-12-22 mit Story 019: Ebene 10 zeigt an den Häfen der Linie nur `linie_wartend`, `hin` und `rueck` getrennt; Aussehen belegt Story 020.)*

---

## Implementation Notes

- Ruf-Signatur (abgestimmt mit der EO-Session am 2026-12-21): `hafenwahl(haefen: PackedInt64Array, form: StringName = &"waehlen", hohl: PackedInt64Array = PackedInt64Array())`; Formen `&"waehlen"` (Ziffern 1 bis 4), `&"ein_hafen"` (Ring am gewählten Hafen), `&"nur_zeigen"` (Namen, keine Ziffern); `hohl` sind die nicht erschlossenen bzw. nicht wählbaren Häfen. Ende ist `hafenwahl(PackedInt64Array(), &"")` (Nachtrag 2026-12-22).
- Gemeinsamer Zustand „Abdeckung“ mit Art (Fokus, Linienfilter, Hafenauswahl, Hafenwahl-Form, Einstieg) und Freistellungsliste; ein neuer Ruf ersetzt den alten.
- Hafenwahl-Kennzeichnung (hohl, Ziffer, Ring) als eigene Einträge in Ebene 11; die Kennzeichnung ändert keine Platzwahl.
- Frachtpunkte je Linie und Richtung aus der Lesesicht von Fracht und Nachfrage; das Aussehen belegt Story 020 (Fracht AC-61).
- Übergang 200 ms; reduzierte Bewegung: Schlussbild.

---

## Out of Scope

- Story 011: Fokus und Auto-Versatz
- Story 020: Beleg Linienfilter (Fracht AC-61)
- Entscheidungs-Oberfläche: Wertung der Treffer in Hafenwahl (EO Regel 19)

---

## Files

- `src/anzeige/karte/karte_abdeckung.gd`
- `tests/integration/karte/karte_abdeckung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_abdeckung_test.gd` mit `FAKE_17`, grün.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-008-treffer.md`
- Unlocks: `production/epics/karte/story-020-beleg-frachtpunkte-filter-und-schwinden.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 3/3 in `tests/integration/karte/karte_abdeckung_test.gd` (Rufe wie von `FAKE_17`), der
Frachtpunkte-Teil des Linienfilters mit Vorbehalt (unten). AC-37:
`test_ac37_hafenauswahl_rotterdam_laesst_hafen_und_eigene_anlaufende_routen_frei` (nach 100 ms dazwischen, nach 200 ms 0,7;
frei Rotterdam mit Name und die eigenen Routen 10 und 11, abgedeckt eigene Route 12, fremde Linie, Hamburg und der Rumpf),
`test_ac37_folgender_fokus_ersetzt_die_hafenauswahl` (auch: `hafenauswahl(-1)` beendet den neuen Fokus nicht).
Hafenwahl: `test_hafenwahl_waehlen_ziffern_in_reihenfolge_hohl_und_alle_haefen_frei` (auch: kein Platzwahl-Lauf),
`test_hafenwahl_ein_hafen_ring_statt_ziffer`, `test_hafenwahl_nur_zeigen_nur_die_region_frei_hohl_mit_namen`,
`test_hafenwahl_treffer_wie_regel_15_und_ende_in_200_ms`. Linienfilter: `test_linienfilter_wie_fokus_und_ende_in_200_ms`.
Reduzierte Bewegung: `test_reduzierte_bewegung_schlussbild_sofort`.
**Tests**: Karte-Suiten (unit + integration) 147 Tests, Exit 0.
**Test Evidence**: Integrationstest oben. Web-Screenshots in `production/qa/evidence/karte-010-013/` (siehe `evidence.md`).
**Deviations**:
- ~~ADVISORY (Linienfilter, Frachtpunkte)~~ erledigt 2026-12-22 (Story 019): Ebene 10 liest die Sicht `fracht`; im Linienfilter
  zeigen die Häfen der Linie nur die Ladung, deren Wegplan die Linie nennt (`linie_wartend`, `hin` innerer, `rueck` äußerer
  Bogen). Test `test_linienfilter_zeigt_nur_die_ladung_der_linie` in `tests/unit/karte/karte_frachtpunkte_test.gd`. Web-Beleg
  (Fracht AC-61) bleibt bei Story 020.
- ADVISORY (Hafenwahl): „wählbar“ wird nicht übergeben. In „Wählen“ und „ein Hafen“ bleiben alle Häfen der Weltdaten frei
  (Kern und Name), `hohl` steht hohl. In „nur zeigen“ bleiben nur die übergebenen frei und hohl.
- ADVISORY (Hafenwahl, Ende): `hafenwahl([])` mit Form `waehlen` und leerem `hohl` ist das Ende; ebenso leere Häfen mit Form
  `&""`. „Wählen“ mit leerer Folge und ohne nicht erschlossene Häfen ist davon nicht zu unterscheiden und endet deshalb. Die
  EO kann für das Ende `&""` senden; ein Beginn mit leerer Folge zeigt die Abdeckung, sobald `hohl` gefüllt ist oder der
  erste Hafen gewählt ist.
- ADVISORY: Kennzeichnung als Einträge in Ebene 11 (Quelle = Hafen): hohl = Petrol-Füllung mit Ring in Knochen-Zwei
  (`hohl_strich` 1,5), Ziffer neben dem Kern, Ring `wahl_ring_d` 18 / `wahl_ring_strich` 2. Werte vorläufig, Aussehen nach Art
  Bible offen (Story 016).
- ADVISORY: Hafenauswahl stellt die eigenen anlaufenden Routen ohne ihre Rümpfe frei (GDD nennt nur Routen).
- End-Rufe wirken nur auf ihre eigene Art (der letzte Ruf gilt).
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- `hohl_strich` 1,5, `wahl_ring_d` 18, `wahl_ring_strich` 2 in `karte.json` · kept 2026-12-22
- Neue öffentliche Felder: `KarteAbdeckung.frei_routen`, `hafenwahl_form`, `hafenwahl_haefen`, `hafenwahl_hohl`,
  `FORM_*` · kept 2026-12-22

**Nachtrag 2026-12-22 (Review vor dem Push, Befund a):** Ende der Hafenwahl ist nur noch die Form `&""`
(`Hafenwahl.FORM_KEINE`). „Wählen“ mit leerer Folge und ohne hohle Häfen beginnt eine Hafenwahl; die ADVISORY „Hafenwahl,
Ende“ oben ist damit überholt. Signatur unverändert. Aufrufer in `src/` senden das Ende schon mit `FORM_KEINE`
(`hafenwahl.gd`, `oberflaeche.gd`). Test `test_waehlen_ohne_folge_und_ohne_hohl_beginnt_die_hafenwahl` in
`tests/integration/karte/karte_abdeckung_test.gd`, vor dem Fix rot.
