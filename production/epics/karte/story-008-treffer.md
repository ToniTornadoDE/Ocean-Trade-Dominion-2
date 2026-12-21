# Story 008: Treffer: genau ein Ziel je Tipp nach Vorrang

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 15; Formel `treffer`; Edge Cases „Daten“, „zwei Häfen im Trefferradius“, Kerbe über Rumpf, zwei Kerben; AC-7, AC-19, AC-45)
**Requirement**: `TR-karte-008` (Ausgang Treffer mit Art, Kennung und Bildpunkt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Tipp meldet genau ein Ziel an System 17: Kerbe > Brennpunkt > Hafen > eigene Linie > fremde Linie > leer. Rümpfe sind kein Ziel; ein Rumpf trifft seine Linie, ein Rumpf ohne Linie den nächsten Hafen. Der Kreis `r_hafen` gehört dem Hafen. Die Kerbe des Nachweises ist mit `r_hafen` um ihre Mitte tippbar; mehrere Kerben im Radius gehen in eine Meldung. Fehlende Darstellungsdaten: gerade Linie, Hafen ohne Lage wird weder gezeichnet noch getroffen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Lesen aus dem Snapshot des Bildes, §7 Eingabe)
**ADR Decision Summary**: Die Antwort auf einen Tipp liest aus dem Snapshot des Bildes und wartet nicht auf den Kern; die Karte meldet nur, was getroffen wurde, und sendet nie ein Kommando.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: reine Rechnung auf der Zeichenliste; Abstand zum Bogen über die Punktfolge, die auch gezeichnet wird.

**Control Manifest Rules (this layer)**:
- Required: Treffer aus dem Snapshot des Bildes, in dem der Tipp endet.
- Forbidden: Referenz auf `KommandoPort`.

---

## Acceptance Criteria

- [x] **AC-7** (`treffer`) **GIVEN** `KN_M` in der Übersicht, **WHEN** getippt wird, **THEN** gilt: 10 dp neben Rotterdam und 6 dp neben der Route Rotterdam–Dakar → Hafen Rotterdam; dasselbe mit Engpass in Rotterdam → Brennpunkt; auf einen fahrenden Rumpf → seine Linie; auf einen Rumpf im Reede-Feld → nächster Hafen; 23 dp neben allem → leer; gleicher Abstand zu zwei Häfen → kleinere Kennung; ist die Linie Rotterdam–Dakar aus dem Takt, meldet ein Tipp 10 dp neben Rotterdam den Hafen und ein Tipp auf den Bogen außerhalb beider Hafenkreise den Brennpunkt der Linie; bei x = 20 oder in der Freihaltezone → keine Meldung.
- [x] **AC-19** **GIVEN** `KN_M` ohne Bögen für Rotterdam–Dakar und ohne Lage für Perth, **WHEN** gezeichnet und auf Perths Referenzlage getippt wird, **THEN** ist Rotterdam–Dakar eine gerade Linie, ein Rumpf darauf liegt auf ihr, Perth fehlt in der Zeichenliste, und der Tipp meldet nicht Perth.
- [x] **AC-45** (`treffer`, Kerbe; Nachzug aus Nachweis AC-72) **GIVEN** `KN_M` in der Übersicht mit einer Kerbe in der Mitte der Bahn Rotterdam–Dakar, ein fahrender Rumpf unter der Kerbe und die Linie mit Brennpunkt, **WHEN** 21 dp und 23 dp entlang der Bahn neben die Mitte der Kerbe getippt wird, **THEN** meldet der erste Tipp an `FAKE_17` das Ziel Kerbe mit der Log-Position ihres Eintrags, auch über dem Rumpf und trotz Brennpunkt, und der zweite den Brennpunkt der Linie. Mit zwei Kerben, deren Mitten 16 dp auseinanderliegen, meldet ein Tipp zwischen beiden genau einen Treffer mit beiden Einträgen. Liefert die Fake-Lesesicht eine Kerbe, deren Mitte 10 dp neben Rotterdam liegt, meldet ein Tipp auf sie den Hafen. Ohne Kerbe (Strichelung oder „nicht ermittelt“) meldet derselbe Tipp die Linie.

---

## Implementation Notes

- Kandidat, wenn `d(z) ≤ r(z)`; Ergebnis ist der kleinste `(rang, d, kennung)`; Rang 0 Kerbe, 1 Brennpunkt, 2 Hafen, 3 eigene Linie, 4 fremde Linie. `r_hafen` (Hafen, Marke, Kerbe) und `r_linie` je 22 dp aus Daten.
- Kerbe: Ort aus der Nachweis-Lesesicht im Snapshot (Bahn/Kerbe, Einträge in Log-Reihenfolge); Kennung ist die Log-Position des Eintrags. Liegen mehrere Kerben im Radius, trägt die eine Meldung alle Einträge. Ohne Kerbe im Snapshot kein Ziel Kerbe.
- Liegt der Tipp in einem Hafenkreis, sind nur Ziele dieses Hafens Kandidaten; Linien (auch mit Brennpunkt) nur außerhalb aller Hafenkreise und über ihre Rümpfe.
- Meldung: Art, Kennung, Bildpunkt; Brennpunkt mit Art und Ort. „Leer“ wird gemeldet (17 schließt damit Panel oder Fokus).
- Fremde Linie: Treffer „fremde Linie“ mit ihrer `quelle`; die Infokarte zeigt 17 (KI-Reederei AC-47, Story 017).

---

## Out of Scope

- Story 007: wann ein Tipp ein Tipp ist
- Story 013: Tipp auf Rumpf oder Frachtpunkte während eines Einstiegs-Schritts
- Story 022: Beleg am Gerät, dass der Tipp auf die Kerbe das Sheet öffnet (Nachweis AC-72)

---

## Files

- `src/anzeige/karte/treffer.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/unit/karte/karte_treffer_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_treffer_test.gd` — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-004-rumpfort-fremde-linien-heckwelle.md`, `production/epics/karte/story-007-gesten-erster-finger.md`
- Unlocks: `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`, `production/epics/karte/story-017-beleg-nahsicht-klein-stufe1.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 3/3, alle in `tests/unit/karte/karte_treffer_test.gd`. AC-7: `test_ac7_hafen_schlaegt_die_route`,
`test_ac7_engpass_am_hafen_meldet_den_brennpunkt`, `test_ac7_fahrender_rumpf_trifft_seine_linie`,
`test_ac7_rumpf_im_reede_feld_trifft_den_naechsten_hafen`, `test_ac7_23_dp_neben_allem_ist_leer`,
`test_ac7_gleicher_abstand_zu_zwei_haefen_meldet_die_kleinere_kennung`, `test_ac7_linie_aus_dem_takt_hafenkreis_gehoert_dem_hafen`,
`test_ac7_tipp_bei_x_20_oder_in_der_freihaltezone_meldet_nichts` (über `_gui_input` mit `InputEventScreenTouch`). AC-19:
`test_ac19_ohne_boegen_gerade_ohne_lage_kein_ziel` (echte Karte, Zeichenliste). AC-45: `test_ac45_kerbe_gewinnt_ueber_rumpf_und_brennpunkt_bis_r_hafen`
(21 dp Kerbe, 23 dp Brennpunkt der Linie), `test_ac45_zwei_kerben_im_radius_in_einer_meldung`, `test_ac45_kerbe_im_hafenkreis_meldet_den_hafen`,
`test_ac45_ohne_kerbe_meldet_derselbe_tipp_die_linie`. Dazu Signal, Brennpunkt- und Kerben-Quelle an der Karte.
**Tests**: Karte-Suiten (unit + integration) 110 Tests, Exit 0.
**Test Evidence**: Testdatei oben (Logic). Run-and-observe: keine neue Zeichnung; der Tipp im echten Spiel ist mit Story 022
am Gerät zu belegen.
**Deviations**:
- ADVISORY: Datei `src/anzeige/karte/karte_treffer.gd` (Klasse `KarteTreffer`) statt `treffer.gd`, im Muster der übrigen
  Karte-Module.
- ADVISORY: Die Fixture ist eine kleine KN_M-artige Lage in Bild-dp (Rotterdam, Dakar, Häfen 3/4, Perth), nicht die volle
  `KN_M`; die Abstände der ACs (10, 6, 21, 23, 16 dp) sind genau so gesetzt.
- ADVISORY: Brennpunkt meldet nur die Kennung (Hafen oder Linie); die Signatur `treffer(art, kennungen, bildpunkt)` bleibt
  fest. Die EO löst die Kennung selbst auf (`Oberflaeche._brennpunkt_zu`: erst Hafen, dann Linie).
- NACHTRAG 2026-12-22 (mit der EO abgestimmt): Bei `brennpunkt` sendet die Karte `kennungen = [kennung, ort]` (Regel 15
  „mit Art und Ort“). Neue Konstanten `Karte.BRENNPUNKT_ORT_HAFEN` (0) und `Karte.BRENNPUNKT_ORT_LINIE` (1). Ein Rumpf ohne
  Linie am Brennpunkt-Hafen meldet Ort Hafen. Tests nachgezogen (AC-7, AC-45, `test_brennpunkt_aus_der_quelle`, neu
  `test_ac7_rumpf_ohne_linie_am_brennpunkt_hafen_meldet_den_ort_hafen`). Die Signatur bleibt.
- Brennpunkt-Quelle: Der Host reicht sie in `Host._karte_quellen_setzen` aus `HostOberflaeche.brennpunkt_liste_quelle`
  durch (je Snapshot Häfen und Linien mit Brennpunkt des Spielers).
- OFFEN: Kerben-Quelle (`Karte.kerben_quelle_setzen`) hat noch keinen Lieferanten: Lage der Kerbe auf der Bahn kommt mit den
  Nachweis-Zeichen der Karte (Stories 021/022).
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- Häfen, Linien und Rümpfe für den Treffer aus der Zeichenliste des gezeichneten Bildes (Engine Notes) · kept 2026-12-22
- Rumpf ohne Linie (unzugeteilt oder Überführung) zählt als Punkt am nächsten Hafen; Radius um den Rumpf `r_linie` · kept 2026-12-22
- `r_hafen` 22 und `r_linie` 22 als Darstellungswerte in `karte.json` · kept 2026-12-22
