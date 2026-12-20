# Story 020: Messwert im echten Fork

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (2026-12-20 umgesetzt, In Review; entsperrt durch Wirtschaft/030; angelegt 2026-12-19 mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 5; Formel `erl`/`be`; AC-14, AC-49; Open Questions 7)
**Requirement**: `TR-prognose-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Gemessen wird das Betriebsergebnis aus der Lesesicht von Wirtschaft im Fork (`wert_kumuliert`). In `src/` gibt es `wert_kumuliert` noch nicht (`WirtschaftLesesicht` bietet heute nur `deckt`). Prognose OQ-7 hat die Frist „vor den Stories“ und ist offen. Diese Story verbindet die Formeln aus Story 004 mit der echten Wirtschaft im Fork.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, Prognose liest im Fork `wert_kumuliert`); ADR-0006: Prognose- und Nachweis-Pipeline (§3, gesättigte Summanden)
**ADR Decision Summary**: Die Prognose liest im Fork die Wirtschaft-Lesesicht (`wert_kumuliert`); Messwerte werden mit ausdrücklich übergebener Sekunde gelesen, gesättigte Summanden setzen `gueltig` auf falsch.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Integrationstest mit echtem Kern und echter Wirtschaft; Fixture `PG-1`.

**Control Manifest Rules (Feature)**:
- Required: Messen mit ausdrücklich übergebener Sekunde; gesättigte Summanden setzen `gueltig` auf falsch.

---

## Acceptance Criteria

- [x] **AC-1 Nur Betrieb (GDD AC-14).** Bei einem Kandidaten mit +1 Schiff, Kauf, Kreditaufnahme, Zins und Tilgung im Fork enthält `be` die Betriebskosten des zusätzlichen Schiffs, aber keinen Kaufpreis, keinen Kredit, keinen Zins und keine Tilgung.
- [x] **AC-2 Echter Fork (GDD AC-49).** Mit `PG-1` im echten Kern und echtem Wirtschaft und Abrechnung gilt an jedem Messpunkt m des Basis-Forks: `erl(Basis, m)` ist die Summe der Erlöse aller `fracht_abgeliefert` in den Sekunden start_s + 1 bis start_s + m, und `be(Basis, m)` ist `erl(Basis, m)` minus den anteiligen Betriebskosten nach `betrieb_periode` über dieselben Sekunden. Zwischen zwei Ablieferungen bleibt `erl` gleich.

- [x] **AC-3 Verdrahtung im Produktionsstart (aus Story 009).** Der Host ruft im Start `Prognose.einstellungen_setzen(PrognoseEinstellungen)`, `Prognose.bk_min_setzen(bk_min)` (kleinstes `betriebskosten_tag` der Weltdaten) und `Prognose.messung_verdrahten(quelle_fabrik, ScheibenPort.messen_us)`. Ohne diese Aufrufe startet kein Lauf (`lauf_anfordern` vergibt nur die Nummer, einmal `push_warning`); ein Test über den Produktionsstart prüft, dass `messung_bereit()` danach wahr ist.

---

## Implementation Notes

- Entsperrt durch Entscheidung des Nutzers am 2026-12-20 (Option A): Folgestory im Epic Wirtschaft, `production/epics/wirtschaft/story-030-lesesicht-wert-kumuliert-und-testvektor-anteiliger-betrieb.md`. Sie liefert `wert_kumuliert(art, t)` und `wert_gueltig(art, t)` in der `WirtschaftLesesicht` mit denselben Signaturen wie `PrognoseWertQuelle` und den Testvektor für den anteiligen Betrieb (Tabellen V1 bis V3). Der Betriebsanteil von `be` in AC-2 ist die Differenz zweier kumulierter Werte, nicht `rund_div(m · betriebskosten_tag, 86 400)`; bei start_s = 1 und m = 3 600 sind das 33 334 statt 33 333. V3 (zweiter Küstenfrachter) dient AC-1.
- Ursprünglicher Sperrgrund: Wirtschaft und Abrechnung nennt `wert_kumuliert(erloes|betriebsergebnis, t)` und `wert_gueltig` in der Lesesicht und liefert den Testvektor für den anteiligen Betrieb (OQ-7). Die Erweiterung der Lesesicht gehört dem Wirtschaft-Epic oder einer eigenen Folgestory dort, nicht dieser Story.
- Den Nachweis betrifft derselbe Leseweg (`messwerte_lesen`); eine gemeinsame Funktion vermeidet doppelte Arbeit.
- Fixture `PG-1` unter `tests/fixtures/prognose/`: 1 Spieler-Linie mit 1 Küstenfrachter, 65 sm, Füllung 50 %.

---

## Out of Scope

- Story 004: Formeln gegen den `WA-Double`

---

## Files

- `src/systeme/prognose/prognose_wirtschaft_quelle.gd` (neu; Leseweg über die Wirtschaft-Lesesicht; `prognose_lauf.gd` gibt es nicht)
- `src/systeme/prognose/prognose.gd` (Quellen in `_lauf_anlegen` bauen), `src/systeme/prognose/prognose_abschluss.gd` (kein später Fallback), `src/systeme/prognose/prognose_lauf_rechner.gd`
- `src/host/host_start.gd` (AC-3: Verdrahtung)
- `tests/integration/prognose/prognose_lauf_reihum_test.gd` (ein Test löst die Verdrahtung des Starts)
- `tests/fixtures/prognose/` (`PG-1`)
- `tests/integration/prognose/prognose_messwert_fork_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_messwert_fork_test.gd` — must exist and pass

**Status**: [x] `prognose_messwert_fork_test.gd` besteht (3 Fälle)

---

## Dependencies

- Depends on: `production/epics/prognose/story-009-lauf-rechner-reihum.md`, `production/epics/wirtschaft/story-030-lesesicht-wert-kumuliert-und-testvektor-anteiliger-betrieb.md`
- Unlocks: None

---

## Completion Notes

- `PrognoseWirtschaftQuelle` hält die Sicht der Startsekunde (Konstruktor, Fork steht noch in `start_s`) und die der letzten Lesesekunde; jede andere Sekunde ist ungültig (0). Der Rechner baut die Quellen deshalb vor dem ersten Schritt, nicht erst beim ersten Messpunkt.
- PG-1 ist `EchterKernAufbau` (ein Küstenfrachter auf Linie 1) nach `live(10, 1)`; kein eigener Fixture-Ordnereintrag. Messpunkte und Ablieferungssekunden hängen am Seed des Laufs und sind im Test dokumentiert.
- AC-2-Orakel: Spion an `fracht_abgeliefert` (Fracht-Naht `wirtschaft_setzen`) in einem zweiten Fork; Betrieb je Periode mit `rund_div`, über einen Stichtag hinweg.
- AC-1: Schiff per Direktaufruf (`schiff_anlegen`, `kauf_buchen`) im Kandidaten-Fork, Kredit und Tilgung als Kommandos (Tilgung nach dem ersten Lauf, weil sie erst dann eine Schuld sieht).
- AC-3: Test über `EchterKernAufbau` (HostStart), ohne `HostScheiben`: dann bleibt die Uhr ungesetzt. Der Produktionshost legt `HostScheiben` immer an; der Zweig mit Scheiben hat einen eigenen Test.
- Erledigt (Review): `PrognoseAbschluss` baute bei `null` eine Quelle spät (am Messpunkt); das ginge für die Startsekunde schief, kommt aber nicht vor, solange der Lauf mindestens einen Schritt rechnete.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (BLOCKING: späte Quellen im Abschluss nach dem ersten Schritt; bk_min-Test, Kosten unter 1, Uhr ohne Scheiben); behoben, Regressionstest rot am alten Code. Volle Suite vom Koordinator (suite-7): 4210 Fälle, 0 Fehler, 0 Failures; danach Absturz beim Aufräumen (Signal 11, Exit 132), schon vor dieser Story vorhanden (suite-5), eigene Folgearbeit.
