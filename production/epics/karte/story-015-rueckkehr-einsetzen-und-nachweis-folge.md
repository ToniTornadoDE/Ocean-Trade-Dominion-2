# Story 015: Rückkehr-Einsetzen und Nachweis-Folge im Besuch

> **Epic**: Karte und Netzdarstellung
> **Status**: Done
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22 (Done, `/story-done`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (States „Rückkehr-Einsetzen“ und „Nachweis-Folge (im Besuch)“; AC-42, AC-43); übertragen aus `design/gdd/nachweis.md` AC-74 (Nachweis-Epic, „UI-Kriterien gehören den Presentation-Epics“)
**Requirement**: `TR-karte-008` (Ruf-Eingang Ende von 16; Ausgang „Ende der Einsetz-Folge“); übernommen `TR-nachweis-013` (Rendering-Budget der Schließ-Folge, vom Nachweis-Epic an die Presentation-Epics gegeben; das Zeitraffer-Epic führt sie nicht)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach „Ende“ von 16 setzen Marken und Frachtpunkte ein (200 ms), danach schließt der Nachweis nach seiner Folge (Nachweis, Visual/Audio). Wird ein Nachweis während eines Besuchs Bereit, läuft seine Folge, sobald die Karte frei ist. Zu Beginn jeder Schließ-Folge meldet die Karte `Host.nachweis_folge_begonnen(t_z)`.

**ADR Governing Implementation**: ADR-0013: Schließzeiten des Nachweises für die Darstellung; ADR-0007: Darstellung (§2, Nachtrag 2026-12-20: `nachweis_folge_begonnen`)
**ADR Decision Summary**: Die Karte erhält `schliessen_halten_ms` und `schliessen_max_ms` nur über `NachweisSchliesszeiten` vom Host und rechnet ihre Folge daraus selbst. Den Beginn der Schließ-Folge für Fenster `t_z` (Schritt 0, auch ohne Animation) meldet sie mit `Host.nachweis_folge_begonnen(t_z)`; die Meldung ist idempotent, berührt weder Kernzustand noch Prüfsumme, und die Karte hält keine Referenz auf den Nachweis.
**ADR Version**: 2026-12-19 (ADR-0013); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Wartezeiten in sichtbarer Zeit über eine injizierte Zeitquelle; ADR-0013 selbst LOW, Risiko aus ADR-0007.

**Control Manifest Rules (this layer)**:
- Required: Schließzeiten nur über `NachweisSchliesszeiten`, vom Host beim Aufbau übergeben; Beginn der Folge mit `Host.nachweis_folge_begonnen(t_z: int)`.
- Forbidden: `stellschrauben.json`/`vorgaben.json` selbst lesen; `schliessen_halten_ms`, `schliessen_max_ms` oder `2000`/`1600` als Konstante; Referenz auf den Nachweis.
- Required (Tests): `NachweisSchliesszeiten` aus Fixtures oder Factory; 400 und 1 600 sind Grenzwerte der ACs.

---

## Acceptance Criteria

- [x] **AC-42** (Rückkehr-Einsetzen, 16) **GIVEN** `KN_M` und `FAKE_16`, **WHEN** `FAKE_16` „Ende“ meldet, **THEN** meldet die Karte genau einmal „Ende der Einsetz-Folge“, und zwar: mit einem bereiten Nachweis im Bild, in dem das Schlussbild seiner letzten Bahn steht; nach einem Tipp während der Folge im Bild des Schlussbilds; ohne bereiten Nachweis im Bild, in dem die Marken stehen (nach 200 ms); bei reduzierter Bewegung im ersten Bild. Dasselbe gilt, wenn `FAKE_16` „Ende“ ohne vorherigen Lauf meldet.
- [x] **AC-43** (Nachweis-Folge im Besuch) **GIVEN** `KN_M` in Ruhe, **WHEN** ein Nachweis der Fake-Lesesicht Bereit wird, **THEN** läuft seine Folge sofort, und weder `FAKE_16` noch `FAKE_17` erhalten eine Meldung. **GIVEN** ein offener Fokus, **WHEN** der Nachweis Bereit wird, **THEN** bleibt die Strichelung stehen, und die Folge läuft, sobald `FAKE_17` den Fokus beendet. **GIVEN** eine laufende Folge, **WHEN** `FAKE_17` Fokus ruft, **THEN** steht im selben Bild das Schlussbild, danach blendet der Fokus in 200 ms ein.
- [x] **Nachweis AC-74** (Logic, Folge, Cross-Review I11) **GIVEN** drei bereite Fenster F1 (ältestes), F2 und F3 und eine freie Karte, **WHEN** die Folge läuft, **THEN** schließen F1 und dann F2 mit Halten und Schließen innerhalb von 2 000 ms ab Schritt 1, F3 zeigt im ersten Bild nach Schritt 0 sein Schlussbild, und alle drei sind Gesehen.
- [x] **Meldung an den Host** (ADR-0007 §2, Nachtrag): Für jedes Fenster ruft die Karte zu Schritt 0 genau einmal `Host.nachweis_folge_begonnen(t_z)`, auch wenn die Folge ohne Animation endet (Schlussbild, reduzierte Bewegung, Bahn außerhalb des Ausschnitts).

---

## Implementation Notes

- Folge nach Nachweis, Visual/Audio: Halten `halten_ms()`, Schließen bis `schliessen_max_ms` (Index 0 ein Fenster, Index 1 zwei Fenster); ab dem dritten Fenster nur Schlussbild.
- „Frei“ heißt: kein Sheet, Fokus, Einstieg, Halbblatt; auch direkt nach dem Schließen des Halbblatts.
- Kommt während der Folge ein Abdeckungs-Ruf, steht zuerst das Schlussbild, dann gilt der Ruf.
- Eine Bahn außerhalb des Ausschnitts: Schlussbild ohne Animation, kein Nachholen.
- „Gesehen“ setzt der Nachweis nach der Host-Meldung; der Test prüft das über den Host-Double bzw. im Integrationsaufbau mit echtem Nachweis.

---

## Out of Scope

- Story 021: Aussehen der Strichelung und der Nachweislinie mit Kerbe
- Zeitraffer-Epic: Halbblatt und Rückkehr-Ansicht

---

## Files

- `src/anzeige/karte/karte_folgen.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/integration/karte/karte_einsetzen_test.gd`, `tests/integration/karte/karte_nachweis_folge_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: beide Testdateien oben mit `FAKE_16`, `FAKE_17` und Host-Double, grün.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: `production/epics/karte/story-021-beleg-bahnen-prognose-und-nachweis.md`, `production/epics/karte/story-022-beleg-nachweis-auf-der-karte.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 4/4 in `tests/integration/karte/karte_einsetzen_test.gd` (7 Tests) und
`tests/integration/karte/karte_nachweis_folge_test.gd` (9 Tests); Rufe wie von `FAKE_16`/`FAKE_17`, Host-Double über
`KarteHostPort`, Fenster aus der Lesesicht des Fake-Ports (`FakePort.nachweis`), Schließzeiten aus der Fixture
`tests/fixtures/karte/nachweis_fenster.gd` (400/1 000/1 600).
- AC-42: Meldung `einsetz_folge_beendet()` genau einmal; mit bereitem Nachweis im Bild, in dem das Schlussbild der letzten
  Bahn steht (im Bild davor nicht); nach Tipp im nächsten Bild (Schlussbild); ohne Nachweis nach 200 ms, wenn die Marken
  (Ebene 12) voll stehen; nach Lauf nach 150 ms Breite plus 200 ms Einsetzen; bei reduzierter Bewegung im ersten Bild; ohne
  vorherigen Lauf ebenso. Ein neuer Lauf während der Folge meldet nichts.
- AC-43: In Ruhe beginnt die Folge im ersten Bild, ohne Signal an 16 oder 17; bei offenem Fokus bleibt die Bahn Messing,
  die Folge beginnt im Bild nach `fokus([])`; Fokus während der Folge: im nächsten Bild Schlussbild, Abdeckung blendet in
  200 ms ein. Dazu offenes Halbblatt hält die Folge bis „Halbblatt zu“.
- Nachweis AC-74: drei Fenster; Schritt 0 meldet F1, F2, F3; F3 im ersten Bild danach im Schlussbild; F1 schließt nach dem
  Halten, F2 danach; Ende ≤ 2 000 ms ab Schritt 1. Obergrenze 1 600 ms (zwei Fenster) und 1 000 ms (ein Fenster) gekürzt.
- Meldung an den Host: je Fenster genau einmal `nachweis_folge_begonnen(t_z)`, auch bei reduzierter Bewegung und für eine
  Bahn außerhalb des Ausschnitts (Schlussbild ohne Animation).
**Tests**: Karte-Suiten (unit + integration) 178 Tests, Exit 0 (nach dem Nachtrag 182).
**Test Evidence**: die beiden Integrationstests oben.
**Deviations**:
- ADVISORY: „Gesehen“ ist über die Host-Meldungen geprüft (Host-Double), nicht im Aufbau mit echtem Nachweis; der echte Weg
  `Host.nachweis_folge_begonnen` → `Nachweis.folge_begonnen` besteht (host.gd) und ist dort getestet.
- ADVISORY: Bahnen liest die Karte selbst aus der Nachweis-Sicht (`LesesichtPort.nachweis_lesen`, kein neuer Sicht-Schlüssel):
  je Zeile mit `hat_bahn` die eigene Route der Linie `ziel`. Der Grundsatz-Bogen (Ziel ist kein Linienschlüssel) entfällt bis
  Story 021. Ohne injizierte Quelle nimmt das Halbblatt diese Bahnen (Fenster Bereit oder Gesehen); mit der Zeitraffer-Session
  so abgestimmt.
- ADVISORY: Aussehen nur vorläufig (Story 021): Nachweis-Bahn als durchgehende Linie in Ebene 6, 3 dp neben der Route,
  Messing vor der Folge, im Schließen gleitend zu Knochenweiß; keine Strichelung, keine Kerbe, keine Stufenstärke.
- ADVISORY: Engpass-Marken und Frachtpunkte zeichnet die Karte noch nicht (Ebenen 10, 12 leer im echten Bild); das Einsetzen
  wirkt auf ihre Deckkraft und ist mit der KN_M-Fixture geprüft.
- ADVISORY: Obergrenze überschritten: beide Schließdauern schrumpfen anteilig (GDD: „schrumpft der Versatz“).
- ADVISORY: Tipp während der Einsetz-Folge sendet kein `tipp_im_lauf` (nur im Lauf); der Zeitraffer erhält das Ende über
  `einsetz_folge_beendet` im Bild des Schlussbilds. Zeitraffer-Callable `folge_freigeben` braucht die Karte nicht: Sie startet
  die Folge selbst, sobald sie frei ist (auch nach `halbblatt_oberkante` ≥ Bildhöhe oder ≤ 0).
- ADVISORY: Sheet-Öffnen und jeder Abdeckungs-Ruf während einer Folge setzen das Schlussbild.
- Nachtrag 2026-12-22: Vor dem ersten Besuch (kein `lauf(true)`, kein `ende()`) beginnt keine Schließ-Folge (Nachweis,
  Zustand Bereit: „beim ersten Öffnen danach“); Test `test_vor_dem_ersten_besuch_beginnt_keine_folge` (vor dem Fix rot).
  Offene Frage an die Zeitraffer-Session: Rückkehr aus einer Pause (versteckter Tab) ohne neues `ende()` gilt als derselbe
  Besuch; eine dann bereite Folge läuft sofort bei freier Karte.
- Neu: `KarteFolgen` (`src/anzeige/karte/karte_folgen.gd`), `EbeneLinien.polylinie`, `Karte.folgen()`, `Karte.frei()`,
  static `Karte.versetzt()`; Werte `einsetzen_ms`, `messing`, `schliessen_bahn_ms`, `kerbe_ms`, `bahn_versatz_ms`,
  `nachweis_strich`, `bahn_abstand` in `karte.json`; `FakePort.nachweis`.
