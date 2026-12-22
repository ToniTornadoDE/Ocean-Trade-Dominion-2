# Story 005: Platzwahl je Hafen: Sektoren, Bahnenband und Dichte-Stufe

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 10; Formeln `platz_kosten`, `dichte_stufe`; Edge Cases „Platz“; AC-4, AC-5, AC-16)
**Requirement**: `TR-karte-006` (Rechnung je Hafen; die Aufteilung in Schritte liegt in Story 006)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Platzwahl für genau einen Hafen als reine Funktion: feste Elemente, dann Engpass-Marke, Frachtpunkte, Name samt Ereignis-Winkel, zuletzt Reede-Feld, je über 12 Sektoren nach `platz_kosten`; dazu Dichte-Stufe mit Hysterese und der Fall „Ringstapel überlappen“. Ergebnis je Element: Sektor, Dichte-Stufe, Umbruch oder Kürzung.

**ADR Governing Implementation**: ADR-0007: Darstellung (§6 Platzwahl gegen Rechenscheibe)
**ADR Decision Summary**: Die Platzwahl rechnet Häfen in fester Reihenfolge; ein Hafen ist die kleinste, nie geteilte Einheit, und das Ergebnis muss dem eines Laufs am Stück gleichen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: reine GDScript-Rechnung; Dauer am Referenzgerät offen (KN OQ-1, ADR-0007 Verification Required 1).

**Control Manifest Rules (this layer)**:
- Required: Ergebnis je Hafen hängt nur von Snapshot-Geometrie, Ausschnitt und Daten ab (Voraussetzung für „gleich einem Lauf am Stück“).
- Forbidden: Platzwahl je Bild oder beim Ziehen starten.

---

## Acceptance Criteria

- [x] **AC-4** (`platz_kosten`) **GIVEN** Rotterdam mit Routen in den Sektoren 0, 1, 3, 4, 10, Landsektoren 2, 5, 6, Name `land` und einem Engpass, **WHEN** die Platzwahl läuft, **THEN** steht die Marke in Sektor 7 und der Name in Sektor 2. Kollidiert die Marke in allen Sektoren, rückt sie zuerst auf der Winkelhalbierenden von Sektor 7 nach außen, dann in den nächstgrößeren routenfreien Sektor; erst wenn beides scheitert, steht sie im Sektor mit den wenigsten Kollisionen. Ohne Engpass steht der Name ebenfalls in Sektor 2. Sind alle 12 Sektoren für den Namen kollidierend, wird er umgebrochen und erst dann gekürzt.
- [x] **AC-5** (`dichte_stufe`) **GIVEN** einen Hafen, dessen Korridor eine fremde Route berührt, **WHEN** die Platzwahl läuft, **THEN** ist die Stufe 2. Wird die Route entfernt und ist der Korridor nur ohne `dichte_puffer` frei, bleibt Stufe 2; ist er mit Puffer frei, ist die Stufe beim nächsten Lauf 1. Ankünfte und Abfahrten ohne Platzwahl ändern die Stufe nie. Ohne Platz für Reihe und Reede ist die Stufe 3.
- [x] **AC-16** (Regel 10, Bahnenband) **GIVEN** Rotterdam mit Engpass, **WHEN** die Platzwahl ohne Prognose und mit 3 bestätigten und 1 gewählten Bahn läuft, **THEN** stehen Marke, Frachtpunkte und Name beide Male im selben Sektor.

---

## Implementation Notes

- `platz_kosten = 1000 · kollisionen + 10 · schritte_vorzug + 0,01 · sektor_nr`; Sektor 0 beginnt rechts, Zählung im Uhrzeigersinn; Bildrand mit 12 dp zählt als ein Element (in der Nahsicht der Rand der Welt).
- Vorzug Name: `namen_seite` `land`/`see` über den Sektormittelpunkt im Abstand `vorzug_r`; Vorzug Marke: Mitte der größten zusammenhängenden routenfreien Folge (bei gerader Länge die kleinere Mitte).
- Fest: Hafenkern, Ringstapel (immer vier Ringe), Routen, Korridor der Abfahrtsreihe, Bahnenband `bahnenband` 14 dp auf der Seite gegenüber den Stundenmarken, immer belegt.
- Frachtpunkte wählen ihren Sektor immer, auch bei 0 Punkten, mit der Ausdehnung von 5 Punkten plus Zahl (Entscheidung des Nutzers 2026-11-21).
- Rückfall der Marke nach Engpass und Grundsätze (Edge Cases); Name: wandern, umbrechen, kürzen (Art Bible); gekürzte Namen protokollieren (für Story 017, AC-32).
- `dichte_stufe`: `korridor_l = 3 · rumpf_l_max + 2 · rumpf_luft` (70 dp); Hysterese über `dichte_puffer`. Die Stufe des letzten Laufs ist Eingabe des nächsten.
- Ringstapel-Überlappung über die Formel aus Story 003: beide Häfen zeigen einen Ring und die Ziffer (Liniennetz und Takt AC-85).

---

## Out of Scope

- Story 006: Auslöser, Schritte über mehrere Bilder, Anmeldung beim Host, Übergang 150 ms
- Story 017: Beleg auf 320 × 568 und Stufe-1-Dichte

---

## Files

- `src/anzeige/karte/platzwahl.gd`, `src/anzeige/karte/platzwahl_hafen.gd` (neu)
- `assets/data/darstellung/karte.json`, `src/anzeige/karte/karte_werte.gd` (ergänzt um `bahnenband`, `vorzug_r`, `dichte_puffer`, `platz_rand`, `platz_luft`, `platz_abstand`, `marke_mass`, `fracht_b`, `fracht_klein_b`, `zeile_h`, `korridor_start`, `korridor_achse`, `korridor_b`)
- `tests/unit/karte/karte_platzwahl_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_platzwahl_test.gd` — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-003-massstab-versatz-ringe.md`
- Unlocks: `production/epics/karte/story-006-platzwahl-in-schritten.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 3/3 in `tests/unit/karte/karte_platzwahl_test.gd` (15 Tests). AC-4: `test_ac4_marke_in_sektor_7_und_name_in_sektor_2`, `test_ac4_ohne_engpass_name_in_sektor_2`, Rückfall der Marke `test_ac4_rueckfall_marke_rueckt_in_sektor_7_nach_aussen`, `test_ac4_rueckfall_naechstgroesserer_sektor`, `test_ac4_rueckfall_wenigste_kollisionen`, Name `test_ac4_name_wird_umgebrochen_dann_gekuerzt` (mit Protokoll der gekürzten Namen), dazu `test_groesste_freie_mitte`, `test_sektor_zaehlt_im_uhrzeigersinn_ab_rechts`. AC-5: `test_ac5_dichte_stufe_mit_hysterese`, `test_ac5_marke_im_korridor_gibt_stufe_2`, `test_ac5_ohne_platz_fuer_reihe_und_reede_stufe_3`, `test_ac5_stufe_bleibt_ohne_geaenderte_geometrie`. AC-16: `test_ac16_bahnenband_haelt_die_sektoren`. Dazu Ringstapel (`test_ringstapel_ueberlappen_beide_einzeln`) und „gleich einem Lauf am Stück“ (`test_lauf_am_stueck_gleich_hafen_fuer_hafen`).
**Tests**: Karte-Suiten (unit + integration) 66 Tests, Exit 0.
**Test Evidence**: `tests/unit/karte/karte_platzwahl_test.gd`. Run-and-observe: N/A (Logic); sichtbar mit Story 017.
**Deviations**:
- ADVISORY: Modell auf Sektorebene statt voller Geometrie der Art Bible. Routen belegen ihren Sektor; Bahnenband und Korridor jeder eigenen Route zählen als je ein festes Element in deren Sektor. Kandidaten sind achsparallele Rechtecke auf der Winkelhalbierenden im Abstand `platz_abstand`; Hindernisse anderer Häfen kommen als Rechtecke. Die Sektorergebnisse der GDD-Beispiele gelten so direkt. Die Feinlage im Sektor prüft der Beleg (Story 017).
- ADVISORY: AC-5 „Ankünfte und Abfahrten ändern die Stufe nie“ gilt durch den Aufbau. Die Stufe entsteht nur in `PlatzwahlHafen.rechnen` und hat keinen Eingang aus Ankünften. Wann der Lauf startet, legt Story 006 fest.
- ADVISORY: AC-16 gilt durch den Aufbau, weil das Bahnenband immer belegt ist. `Eingabe.bahnen` ist ohne Wirkung; der Test vergleicht 0 und 4 Bahnen.
- ADVISORY: Noch nicht in die Karte verdrahtet (Auslöser, Schritte und Eingabe aus dem Snapshot: Story 006; Lagen aus Weltdaten fehlen wie in Story 004).
**Reviewed by**: lean (Gates übersprungen)

**Nachtrag 2026-12-22 (Befund, Auftrag C zu Story 026)**: Der Frachtpunkt-Platz ist kein Rechteck mehr, sondern der Bogen
der gezeichneten Punkte (`EbeneFracht.platz`, 5 Plätze etwa 54°, dazu die Zahl). Kandidaten stehen außerhalb des
Viererstapels (`PlatzwahlHafen.r_aussen`). Ohne freien Sektor gilt ein geometrischer Rückfall (Routen als Strahlen) mit
Rücken nach außen. AC-4, AC-5 und AC-16 bleiben grün (`karte_platzwahl_test.gd`); Status unverändert Done with Notes.

## Calls beyond the design
- Name im Sektor der Frachtpunkte steht außen hinter ihnen (Art Bible: Kern, Ringe, Frachtpunkte, dann Name); sonst nähmen die zuerst wählenden Frachtpunkte dem Namen in AC-4 den Sektor 2 · kept 2026-12-22
- Rückfall der Marke: nach außen in Schritten von `marke_mass`, höchstens 6; „nächstgrößerer Sektor“ = Mitte der nächstgrößeren routenfreien Folge, bei gleicher Länge die mit dem kleineren Anfang · kept 2026-12-22
- Umbruch halbiert die Breite und verdoppelt die Höhe; Kürzung nutzt `name_kurz_breite` der Eingabe · kept 2026-12-22
- Frachtpunkte ohne Platz: Form „1 Punkt plus Zahl“ (`fracht_klein_b`), Sektor dann neu gewählt · kept 2026-12-22
- Stufe 3: weder kurzer Korridor (1 Rumpf plus Ziffer, im Bildrand) noch Reede ohne Kollision; Stufe 2: Korridor (31 dp ab Kern, Achse 9 dp neben der Route, Breite `korridor_b` 8) näher als halbe Breite an fremder Route, Marke oder Bahnenband einer anderen eigenen Route; Hysterese `min(stufe_vorher, Stufe mit Puffer)` · kept 2026-12-22
- `rumpf_l_max` 22 und `rumpf_luft` 2 als Konstanten (GDD „constant“), Platzhalter `platz_abstand` 30, `marke_mass` 16, `fracht_b` 36, `fracht_klein_b` 16, `zeile_h` 12, `korridor_b` 8, `platz_luft` 4 in `karte.json` · kept 2026-12-22
- Ringstapel-Überlappung je Paar, wenn bei mindestens einem der beiden eine eigene Linie wendet · kept 2026-12-22

**Nachtrag 2026-12-22 (Verdrahtung):** In `Karte._elemente_lesen` eingehängt; Weltdaten über `KarteWeltdaten` (Host aus `Darstellung`), Lesesichten über `Snapshot.sicht` mit injizierter Quelle als Rückfall; `karte.tscn` auf `MOUSE_FILTER_STOP`. Beleg: `production/qa/evidence/karte-verdrahtung/`.

**Nachtrag 2026-12-22 (Review vor dem Push, Befunde b und c):** Im Produktionsweg setzte `Karte._platzwahl_eingaben` zwei
Felder der Eingabe nie, AC-4 und AC-5 waren nur mit selbst gefüllter Eingabe belegt.
- b: `Eingabe.land` blieb leer, der Namensvorzug nach `namen_seite` wirkte nicht. Jetzt trägt jede Eingabe die Umrisse aus
  `KarteWeltdaten.land_umrisse()` in Bild-dp (GDD Formel `platz_kosten`: Vorzugssektor, dessen Mittelpunkt im Abstand
  `vorzug_r` im Land liegt).
- c: `Eingabe.fremde_strecken` blieb leer, Stufe 2 durch eine fremde Route entstand nie. Jetzt zählen alle Stücke fremder
  Linien und alle Stücke eigener Linien, die den Hafen nicht berühren, sofern ihre Hülle die Reichweite des Korridors
  (`korridor_start + KORRIDOR_L + korridor_achse + korridor_b/2 + dichte_puffer`) schneidet. Eigene Routen ab dem Hafen
  prüft die Platzwahl weiter über ihr Bahnenband; ihre eigene Route läge sonst mit Puffer immer im Korridor. Eigene
  Auslegung von „fremde Route“ (GDD Formel `dichte_stufe`; Schiffe und Reisen, Tabelle Dichte: „Nachbarroute“).
- Übrige Felder: `bahnen` wird nie gesetzt und ist laut Eingabe ohne Wirkung (Bahnenband immer belegt, AC-16); alle anderen
  setzt die Karte oder der Lauf (`belegt_vorher`).
- Tests über die echte `Karte`: `tests/integration/karte/karte_platzwahl_eingabe_test.gd`
  (`test_ac4_land_aus_den_weltdaten_traegt_den_namensvorzug`, `test_ac5_fremde_route_am_korridor_gibt_stufe_2`), beide vor
  dem Fix rot gesehen. Folge: Namen an Küstenhäfen und Dichte-Stufen ändern sich sichtbar; die Belege sind neu aufgenommen
  (Story 018, Evidence).
