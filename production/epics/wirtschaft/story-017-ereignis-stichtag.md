# Story 017: Ereignis `stichtag`: Planung je Konto, Reihenfolge und Messung nachgeholter Stichtage

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 9; Edge Cases „Zeit und Reihenfolge“; AC-20, AC-22, AC-23; Open Questions „Zeitbudget für nachgeholte Stichtage“)
**Requirement**: `TR-wirtschaft-003`, `TR-wirtschaft-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut `ereignis_behandeln(stichtag)`: Jedes Konto hat genau ein geplantes Ereignis `stichtag` in Phase 50 mit dem Konto als Quelle, um 06:00 und 18:00 Weltzeit. Die Behandlung ruft `stichtag_rechnen` mit allen sechs Schritten (Stories 014 und 015) und plant den nächsten Stichtag. Mehrere Konten laufen nach aufsteigender `quelle`. Die Messung zu TR-wirtschaft-004 (202 nachgeholte Stichtage je Konto) trägt seit 2026-12-15 die Gerätestory `wirtschaft/029` (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisarten, §11 Scheibengrenze); ADR-0001: Simulationskern (Entscheidung 3, Nachholen in Zeitscheiben); ADR-0008: Test- und Messinfrastruktur (Sonden, Messbau)
**ADR Decision Summary**: Systeme melden Ereignisarten nur mit Namen; Phase und ID stehen in der Regeldatei. Ein Ereignis, das `c_max_us` überschreiten kann, teilt das besitzende System. Der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten; Werte unter 10 ms im Safari-Tab gelten als nicht gemessen.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Safari löst nur 1 ms auf; keine Messung einzelner Scheiben unter 10 ms berichten. Messwerte vom Desktop-Chrome gelten nicht als Beleg. Headless-Zeiten sind nur Regressionshinweise.

**Control Manifest Rules (this layer)**:
- Required: Ereignisart nur als Name `stichtag`; Quelle ist das Konto; Messbau über `KernEinstellungen.messbau`
- Forbidden: Phase oder ID im Code; ein erfundener Grenzwert für das Budget
- Guardrail: Fachsysteme je Ereignis teilen 30,6 µs (Planungsmittel 38 µs, Platzhalter); ein Maximum über `c_max_us` fällt im Messbau durch

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-20** GIVEN Konto 1 zu Beginn der Periode +21 600 bis +64 800 mit `kasse` 13 600 000, `schuld` 3 600 000 und 1 K, und Ablieferungen 6 TEU 1→3 (102 000) und 152 TEU 1→2 (1 064 000), zusammen 1 166 000 und 158 TEU, WHEN der Stichtag +64 800 läuft, THEN gelten die Schritte in dieser Reihenfolge: Betrieb 400 000; Saldo 766 000 und `kasse` 14 366 000; Zinsen 36 000 (Deckel 174 900) und `kasse` 14 330 000; Tilgung 229 800, `kasse` 14 100 200 und `schuld` 3 370 200; Periode 41 532 hat genau die Zeilen `erloes` 1 166 000 (158 TEU), `betrieb` 400 000, `zins` 36 000 und `tilgung` 229 800; die neue Periode ist leer, der nächste Stichtag ist +108 000.
- [ ] **AC-22** GIVEN die Konten 1 und 2 mit verschiedenen Flotten und Erlösen, WHEN der Stichtag +21 600 einmal mit der Anlagereihenfolge 1, 2 und einmal mit 2, 1 läuft, THEN laufen die Stichtage nach aufsteigender `quelle`, und alle Kontowerte sind in beiden Fällen gleich.
- [ ] **AC-23** GIVEN ein Konto, das bei +30 000 mit 1 K angelegt wird, WHEN der Stichtag +64 800 läuft, THEN ist `betrieb` 322 222, `periode_nr` 41 532 wie bei allen Konten, und vor +64 800 bucht für dieses Konto kein Stichtag.
- **Messung zu TR-wirtschaft-004**: verlegt nach `production/epics/wirtschaft/story-029-messung-nachgeholter-stichtage-am-geraet.md`; Gerätelauf zusammen mit `simulationskern/044` vor Prüfpunkt A (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15). Die Nutzerentscheidung vom 2026-11-24 bleibt gewahrt: Die Messung bleibt eine Story-Abnahme der Wirtschaft, nicht Teil der Messliste.

---

## Implementation Notes

- Der Stichtag eines Kontos wird beim Anlegen geplant (`startzustand_anlegen`, Story 008) und am Ende der Behandlung für `naechster_stichtag(t)` neu; je Konto steht genau ein Termin im Kalender. Die Quelle des Ereignisses ist `quelle` des Kontos; die Warteschlange ordnet nach Sekunde, Phase, Quelle (Epic `simulationskern`, Story 016).
- Ein Stichtag dauert je Konto konstant lang: keine Schleifen über Hauptbuchzeilen außer der Faltung (höchstens 6 Zeilen je Periode). Wird die Rechenzeit über `c_max_us` gemessen, teilt Wirtschaft nicht auf Verdacht; der Befund geht an den `technical-director` (Revisionsklausel von ADR-0001, „Messung an Prüfpunkt A“).
- Die Messung nutzt die Sonde des Messbaus (Epic `simulationskern`, Story 047), keine neue Produktionslogik. Sie wird als Messbericht abgelegt, nicht als automatischer Test; ein Messbau-Lauf im Desktop-Test ist nur ein Vorversuch.
- Das Nachholen selbst über 101 Tage mit dem echten Kern prüft Story 021.
- Die Stichtag-Ereignisse erscheinen im Ereignisstrom je Konto nach ADR-0007 §3: Wert 2 = `quelle` des Kontos, Wert 3 = Besitzer, Werte 4 und 5 = 0. Das GDD hat dafür kein eigenes AC; die Form steht hier als Implementationsnotiz, die Zeichnung der Marke gehört dem Epic Zeitraffer.

---

## Out of Scope

- Story 018: Stichtagssekunde und Zustandswechsel
- Story 021: Nachholen über 101 Tage (Verhalten, nicht Zeit)
- Presentation-Epic: Darstellung der Stichtags-Marke

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Methode `ereignis_behandeln`, Planung)
- `src/systeme/wirtschaft/konto.gd` (Feld `stichtag_s`)
- `tests/integration/wirtschaft/wirtschaft_stichtag_ereignis_test.gd`
- `tests/integration/wirtschaft/wirtschaft_modul_anmeldung_test.gd` (AC-8 erwartet zwei Termine, einen je Konto)
- `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md` (gehört seit 2026-12-15 zu `wirtschaft/029`, hier nicht erstellt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_stichtag_ereignis_test.gd`; der Messbericht `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md` gehört zu `wirtschaft/029`

**Status**: [x] Created (AC-20, AC-22, AC-23); der Messbericht gehört zu `wirtschaft/029`

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`, `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md`, `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`
- Vermerk 2026-12-15 (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15): Kante auf simulationskern/044 durch simulationskern/047 ersetzt. Grund: Die Sonde „Kosten je Ereignisart“ baut 047 (Complete); 044 ist eine Gerätemessung und liefert kein Werkzeug. Die Mess-AC ist nach wirtschaft/029 verlegt.
- Unlocks: `production/epics/wirtschaft/story-029-messung-nachgeholter-stichtage-am-geraet.md`, `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/wirtschaft/story-019-abschnitt-schreiben-und-lesen.md`, `production/epics/wirtschaft/story-020-nachholen-und-determinismus.md`

---

## Completion Notes

**Stand**: 2026-12-16, Complete. Die Ereignisart `stichtag` (ID 20, Phase 50) steht seit Regeldaten-Version 8 in `regeldaten.json`; der Test liest die Phase jetzt aus den echten Regeldaten statt aus einer lokalen Konstante.
**Criteria**: AC-20, AC-22, AC-23 durch `tests/integration/wirtschaft/wirtschaft_stichtag_ereignis_test.gd` belegt (echter `EreignisLauf` mit Folgeplan); Gesamtsuite Exit 0.
**Entscheidungen**: Der nächste Stichtag steht je Konto in `Konto.stichtag_s`; `Wirtschaft._stichtag_s` entfällt. `naechster_stichtag_s()` liefert den frühesten Termin. `geplante_ereignisse()` liefert je Konto ein Ereignis mit `quelle` des Kontos. Ein `stichtag` ohne Konto meldet `wirtschaft_stichtag_ohne_konto`.
**Offene Punkte**:
- Erledigt am 2026-12-16: `stichtag` in den Regeldaten (Version 8, Abdruck `ereignisse` neu, Weltdaten-Bestandstest auf Version 8 nachgezogen).
- `abschnitt_lesen` stellt `stichtag_s` nicht wieder her (vorläufiges Format, Story 019).
- Engine-Helfer und Review-Gates (Agent) liefen nicht; unabhängiges Review durch `cavecrew-reviewer`: APPROVE, 0 blockierende Befunde. Die Hinweise (Schutz gegen ein veraltetes Ereignis mit `ereignis.zeit != k.stichtag_s`, Prüfung der Fehlerart statt nur der Zahl, Startkapital in AC-23, Test für `kopieren()`) gehen an Story 018 bzw. 022.

## Calls beyond the design
- Feld `Konto.stichtag_s` statt eines Wirtschaft-weiten Termins; `naechster_stichtag_s()` = frühester Konto-Termin · 2026-12-15
