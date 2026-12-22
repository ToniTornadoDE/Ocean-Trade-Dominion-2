# Story 006: Platzwahl nur bei geänderter Geometrie, in Schritten mit Anmeldung beim Host

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 11; Übergangstabelle „Platzwahl-Wechsel 150 ms“; AC-14, AC-38, AC-44)
**Requirement**: `TR-karte-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte startet einen Platzwahl-Lauf nur bei geänderter Geometrie (Linie angelegt oder aufgelöst, Takt geändert, Wechsel Übersicht/Nahsicht, Öffnen der Rückkehr-Ansicht). Ein Lauf verteilt sich über Bilder: je Bild ganze Häfen bis `platzwahl_bild_us`, jeder Schritt im Bild davor beim Host angemeldet. Bis zum Ende zeichnet die Karte den alten Snapshot mit der alten Platzwahl, dann beide neuen zugleich; Namen gleiten in 150 ms in ihren neuen Sektor.

**ADR Governing Implementation**: ADR-0007: Darstellung (§6 Platzwahl gegen Rechenscheibe); ADR-0003: Host, Hauptschleife und Web-Plattform (Scheibenbudget, `budget_min_us`)
**ADR Decision Summary**: Ein Lauf geht in Schritten über mehrere Bilder; im Bild davor meldet die Karte `Host.bildkosten_anmelden(platzwahl_bild_us)`, und der Host kürzt die Kern-Scheibe um denselben Betrag, nie unter `budget_min_us`. Ein neuer Snapshot mit geänderter Geometrie startet den Lauf neu.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeitmessung über ein eingespeistes Messgerät (Test) bzw. `Time.get_ticks_usec()` (Spiel); Dauer im Web offen (KN OQ-1).

**Control Manifest Rules (this layer)**:
- Required: Jeder Schritt im Bild davor mit `Host.bildkosten_anmelden(platzwahl_bild_us)`; fest Hafen-Reihenfolge, nie einen Hafen teilen; bis zum Ende alter Snapshot samt alter Platzwahl.
- Forbidden: Platzwahl je Bild oder beim Ziehen; Platzwahl am Stück mit Kern-Scheibe auf `budget_min_us`.
- Guardrail: höchstens `platzwahl_bild_us` (Platzhalter 4 000 µs) je Bild; rund 5 Bilder hinter dem Snapshot der EO.

---

## Acceptance Criteria

- [x] **AC-14** (Regel 11) **GIVEN** `KN_M` in der Nahsicht mit Zähler der Platzwahl-Läufe, **WHEN** 60 s gezogen wird und 100 Snapshots ohne geänderte Geometrie eintreffen, **THEN** zählt er 0; eine angelegte Linie ergibt 1, ein Wechsel auf Welt 1.
- [x] **AC-44** (Regel 11, Platzwahl in Schritten) **GIVEN** `KN_M` und ein eingespeistes Messgerät, das je Hafen feste Kosten meldet, **WHEN** die Platzwahl einmal am Stück und einmal mit `platzwahl_bild_us` = 1 000 läuft, **THEN** ist das Ergebnis beider Läufe gleich (Sektor, Dichte-Stufe und Umbruch je Element). Während des Laufs in Schritten zeichnet jedes Bild alle Elemente aus dem alten Snapshot mit der alten Platzwahl, und vor jedem Schritt liegt genau eine Anmeldung beim Host-Double.
- [x] **AC-38** (Platzwahl-Wechsel) **GIVEN** `KN_M` mit dem Namen Rotterdam in Sektor 2, **WHEN** ein neuer Snapshot eine Route durch Sektor 2 legt, **THEN** gleitet der Name in 150 ms in seinen neuen Sektor; bei reduzierter Bewegung steht er im nächsten Bild dort.

---

## Implementation Notes

*Derived from ADR-0007 §6 Implementation Guidelines:*

- Geometrie-Schlüssel je Snapshot (Linien, Häfen der Linien, Takt, Ausschnitt-Art, Bildmaß); nur ein geänderter Schlüssel startet einen Lauf im nächsten Bild.
- Je Bild: Häfen in der festen Reihenfolge eines Laufs am Stück, bis die Summe der gemessenen Kosten `platzwahl_bild_us` erreicht; der Hafen, mit dem die Grenze erreicht ist, wird fertig gerechnet (GDD AC-34).
- `platzwahl_bild_us` ist Klasse B (ADR-0004 §6) in `assets/data/stellschrauben/stellschrauben.json`; die Karte erhält den Wert vom Host, sie liest die Datei nicht selbst.
- Das Messgerät ist eingespeist (Dependency Injection), damit Tests ohne Wanduhr laufen.
- Übergang 150 ms nur für Elemente, deren Sektor wechselt; reduzierte Bewegung: Schlussbild.

---

## Out of Scope

- Story 005: Rechnung je Hafen
- Story 023: Messung eines Laufs am Referenzgerät (≤ 16 ms, KN OQ-1) und AC-34

---

## Files

- `src/anzeige/karte/platzwahl_lauf.gd` (neu), `src/anzeige/karte/karte.gd`
- `src/host/host.gd` (Übergabe `platzwahl_bild_us` an die Karte)
- `assets/data/stellschrauben/stellschrauben.json` (Schlüssel `platzwahl_bild_us`, falls noch nicht vorhanden)
- `tests/integration/karte/karte_platzwahl_lauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/karte/karte_platzwahl_lauf_test.gd` mit Host-Double, grün.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
- Unlocks: `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`, `production/epics/karte/story-023-leistung-am-geraet.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 3/3, alle in `tests/integration/karte/karte_platzwahl_lauf_test.gd`:
AC-14 `test_ac14_ohne_geaenderte_geometrie_kein_neuer_lauf` (100 Bilder mit neuem Snapshot und Ziehen in der Nahsicht: 0;
angelegte Linie: 1; Wechsel auf Welt: 1). AC-44 `test_ac44_lauf_in_schritten_gleicht_dem_lauf_am_stueck` (Messgerät mit
400 µs je Hafen, Budget 1 000: 5 Schritte, je Hafen Sektoren, Stufe, Namensform und Ringstapel gleich dem Lauf am Stück) und
`test_ac44_waehrend_des_laufs_altes_bild_und_eine_anmeldung_vor_jedem_schritt` (Host-Double zählt; jedes Bild des Laufs zeigt
Snapshot und Platzwahl von vorher). AC-38 `test_ac38_name_gleitet_in_150_ms_in_den_neuen_sektor` und
`test_ac38_reduzierte_bewegung_steht_im_naechsten_bild_dort`; dazu `test_klasse_b_wert_kommt_aus_den_stellschrauben`.
**Tests**: Karte-Suiten (unit + integration) 93 Tests, Exit 0; dazu Host-Start, Produktionsstart und Nachweis-Stellschrauben
23 Tests, Exit 0.
**Test Evidence**: Testdatei oben. Run-and-observe: Namen nach dem Lauf in Schritten im echten Spiel (Web-Testbau, Endstand
nach 006/008/009): `production/qa/evidence/karte-verdrahtung/startwelt-endstand-006-009.png`. Das Gleiten selbst ist nicht im
Bild belegt.
**Deviations**:
- ADVISORY: Der Kartenknoten fasst den Lauf in `Karte._platzwahl_fortsetzen`, der Schrittkern ist `PlatzwahlLauf`
  (`src/anzeige/karte/platzwahl_lauf.gd`). Im ersten Bild ohne alte Platzwahl zeichnet die Karte den neuen Snapshot ohne
  Namen, bis der erste Lauf fertig ist (kein alter Stand vorhanden).
- ADVISORY: Das Messgerät misst je Hafen `Time.get_ticks_usec()` vor und nach der Rechnung; Kürzung der Kern-Scheibe erledigt
  der Host (`bildkosten_anmelden`, Host-Scheiben). Dauer am Gerät: Story 023 (KN OQ-1).
- ADVISORY: Der Geometrie-Schlüssel nimmt Linien samt Häfen, Besitzer, `takt_s` und Status, Nahsicht ja/nein, Kartenfläche
  und Maßstab. „Öffnen der Rückkehr-Ansicht“ fehlt noch: Ihr Zustand kommt mit Story 013 und gehört dann in den Schlüssel.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- `platzwahl_bild_us` als String-Ganzzahl `"4000"` in `assets/data/stellschrauben/stellschrauben.json`; der Host liest ihn mit
  `Host.platzwahl_bild_us` und übergibt ihn mit `Karte.platzwahl_bild_us_setzen`; ohne gültigen Wert gilt 4 000 · kept 2026-12-22
- `platzwahl_wechsel_ms` 150 als Darstellungswert in `karte.json`; der Übergang interpoliert den Versatz des Namens vom alten
  zum neuen Platz linear · kept 2026-12-22
- Hysterese: `stufe_vorher` je Hafen aus der zuletzt gültigen Platzwahl · kept 2026-12-22

## Nachtrag 2026-12-22: zu kleine Kartenfläche
- **Anlass:** Ohne Bildschirm ist das Fenster so klein, dass `Rect2.grow(-platz_rand)` negativ wird. Ein Lauf der Host-Suite schrieb
  deshalb rund 1,14 Millionen Mal „Rect2 size is negative“.
- **Geändert:** `PlatzwahlHafen.innenfeld` wird nie negativ und gilt je Eingabe einmal gerechnet (`Eingabe.innen`). Bleibt innerhalb von
  `platz_rand` kein Feld, beginnt die Karte keinen Lauf und behält die letzte Platzwahl; kommt dieselbe Größe zurück, rechnet sie nicht
  neu. `_bildrate_milli` fragt eine Fläche ohne Inhalt nicht mehr mit `has_point`.
- **Unverändert bei normaler Größe:** `karte_platzwahl_soll_test` (147 Häfen gegen Sollwerte) ist grün.
- **Host-Suite** (312 Tests, je ein Lauf, Protokoll gefiltert): vorher 143,9 s, 129,5 s CPU, 1 144 712 Meldungen; nachher 97,5 s, 80,3 s CPU, 0 Meldungen.
