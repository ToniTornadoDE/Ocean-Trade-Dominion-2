# Story 015: Rückkehr-Einsetzen und Nachweis-Folge im Besuch

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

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

- [ ] **AC-42** (Rückkehr-Einsetzen, 16) **GIVEN** `KN_M` und `FAKE_16`, **WHEN** `FAKE_16` „Ende“ meldet, **THEN** meldet die Karte genau einmal „Ende der Einsetz-Folge“, und zwar: mit einem bereiten Nachweis im Bild, in dem das Schlussbild seiner letzten Bahn steht; nach einem Tipp während der Folge im Bild des Schlussbilds; ohne bereiten Nachweis im Bild, in dem die Marken stehen (nach 200 ms); bei reduzierter Bewegung im ersten Bild. Dasselbe gilt, wenn `FAKE_16` „Ende“ ohne vorherigen Lauf meldet.
- [ ] **AC-43** (Nachweis-Folge im Besuch) **GIVEN** `KN_M` in Ruhe, **WHEN** ein Nachweis der Fake-Lesesicht Bereit wird, **THEN** läuft seine Folge sofort, und weder `FAKE_16` noch `FAKE_17` erhalten eine Meldung. **GIVEN** ein offener Fokus, **WHEN** der Nachweis Bereit wird, **THEN** bleibt die Strichelung stehen, und die Folge läuft, sobald `FAKE_17` den Fokus beendet. **GIVEN** eine laufende Folge, **WHEN** `FAKE_17` Fokus ruft, **THEN** steht im selben Bild das Schlussbild, danach blendet der Fokus in 200 ms ein.
- [ ] **Nachweis AC-74** (Logic, Folge, Cross-Review I11) **GIVEN** drei bereite Fenster F1 (ältestes), F2 und F3 und eine freie Karte, **WHEN** die Folge läuft, **THEN** schließen F1 und dann F2 mit Halten und Schließen innerhalb von 2 000 ms ab Schritt 1, F3 zeigt im ersten Bild nach Schritt 0 sein Schlussbild, und alle drei sind Gesehen.
- [ ] **Meldung an den Host** (ADR-0007 §2, Nachtrag): Für jedes Fenster ruft die Karte zu Schritt 0 genau einmal `Host.nachweis_folge_begonnen(t_z)`, auch wenn die Folge ohne Animation endet (Schlussbild, reduzierte Bewegung, Bahn außerhalb des Ausschnitts).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Unlocks: `production/epics/karte/story-021-beleg-bahnen-prognose-und-nachweis.md`, `production/epics/karte/story-022-beleg-nachweis-auf-der-karte.md`
