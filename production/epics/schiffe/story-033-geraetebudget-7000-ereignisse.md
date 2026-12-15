# Story 033: Gerätebudget für 7000 Ereignisse und Messung von `ereignisse_pro_tag`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (höchstens 4 h, davon der größere Teil am Gerät)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (AC-61; Open Questions: `ereignisse_pro_tag`, `anteil_schiffe_pm`, Schwellen „Vorschlag“)
**Requirement**: `TR-schiffe-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Auf dem iPhone 18 Pro in Safari mit dem Web-Build werden die 7000 Ereignisse des Fixtures aus Story 032 abgearbeitet, mit echten Ereignis-Handlern, in 5 Läufen nach einem Warmlauf. Median und Maximum werden berichtet. Außerdem misst die Story die offenen Werte `ereignisse_pro_tag` und `anteil_schiffe_pm` am Szenario `SR`, wie es EPIC.md verlangt. Die Schwellen sind ein Vorschlag und brauchen eine Entscheidung des Nutzers.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§7 Sonden für Scheibenzeit, §8 Messungen nur verweisen)
**ADR Decision Summary**: Messungen laufen nur im Messbau und ändern keinen Zustand; Werte unter 10 ms gelten als „nicht gemessen“ und werden über viele Scheiben aggregiert; Median und Maximum nach einem Warmlauf. Headless-Zeiten sind nur Hinweise.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Im Safari-Tab löst `Time.get_ticks_usec()` nur 1 000 µs auf; die Sonde nutzt die Uhr des `ScheibenPort`. Die Grenze `scheiben_budget_us` + `c_max_us` liegt unter der Messschwelle von 10 ms und ist hier nicht prüfbar (AC-61).

**Control Manifest Rules (this layer)**:
- Required: Messbau mit `messbau` an und `testbau` aus; JSON-Ergebnisse in `production/qa/evidence/`
- Forbidden: Seams des Testbaus im Messbau
- Guardrail: 7000 Ereignisse in höchstens 1000 ms Wanduhr, Rückstand unter `live_rueckstand_max_s` 5, höchstens 3 Bildintervalle von 33 ms oder mehr (Schwellen sind Vorschlag)

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-61** GIVEN das iPhone 18 Pro, Safari, der Web-Build, das Fixture mit 3500 Schiffen aus AC-60 und echte Ereignis-Handler, WHEN die 7000 Ereignisse fällig werden, gemessen in 5 Läufen nach einem Warmlauf mit Median und Maximum, THEN bleibt der Kern in allen Läufen in Live, der Rückstand bleibt unter `live_rueckstand_max_s` 5, alle 7000 Ereignisse sind nach höchstens 1000 ms Wanduhr abgearbeitet, und im Messfenster liegen höchstens 3 Bildintervalle bei 33 ms oder mehr. Die Ergebnisse liegen als JSON je Lauf in `production/qa/evidence/`. *(Gemessen in Safari am iPhone: 5 Läufe, je 7000 Ereignisse, Wanduhr 131 bis 141 ms, Median 132, 0 langsame Bilder, größtes Bild 17 ms; alle 5 Läufe in einer Datei `schiffe-geraetebudget-safari.json`. Kern in Live und Rückstand unter 5: das Fixture hat keinen Kern (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] GIVEN das Szenario `SR` über 7 Tage im Messbau, WHEN die Ereignisse je Spieltag nach Art gezählt werden, THEN stehen `ereignisse_pro_tag` (gesamt) und `anteil_schiffe_pm` (Anteil von `liegezeit_ende`, `abfahrt`, `ankunft`) im Bericht; sie ersetzen die Platzhalter 26 000 und 700 ‰ erst nach Entscheidung des `technical-director`. *(Gemessen: 283 Ereignisse in 7 Tagen, Mittel 40,4 je Tag, `anteil_schiffe_pm` 1000; Entscheidung offen)*
- [x] GIVEN die Platzhalter, WHEN der Bericht fertig ist, THEN nennt er die Rechnung des GDD (266000 µs, 31 Scheiben, 516677 µs) neben dem Messwert und markiert die Schwellen als „Vorschlag, nicht entschieden“.

---

## Implementation Notes

- Die Messseite und der Messbau stammen vom Epic `host` (`production/epics/host/story-018-messbau-steuerung-grundlage.md`, `production/epics/host/story-019-messbau-speicher-sonde.md`); diese Story setzt das Fixture ein und liest die Sonde aus.
- Der Teil `SR` über 7 Tage läuft headless und ist ein Zählwert, kein Zeitwert; die Zeit am Gerät misst nur der Gerätelauf.
- Ohne Gerät kann die Story nicht abgeschlossen werden; ein Lauf auf dem Desktop gilt nur als Regressionshinweis und ersetzt AC-61 nicht.

---

## Out of Scope

- TR-schiffe-008 und AC-62 (Render-Budget): ausgelagert in ein späteres Presentation-Epic
- Story 034: Kosten je Ereignisart und `flotte_max`

---

## Files

- `tests/integration/schiffe/schiffe_geraetebudget_test.gd`
- `production/qa/evidence/schiffe-geraetebudget-evidence.md`
- `production/qa/evidence/schiffe-geraetebudget-lauf-1.json` bis `-5.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_geraetebudget_test.gd` OR die Messdokumentation `production/qa/evidence/schiffe-geraetebudget-evidence.md` mit den JSON-Ergebnissen des Geräts

**Status**: [x] `production/qa/evidence/schiffe-geraetebudget-evidence.md` mit `schiffe-geraetebudget-safari.json` (Gerät) und `schiffe-geraetebudget-chrome.json` (Regressionshinweis)

---

## Dependencies

- Depends on: `story-032-burst-grenze-7000-ereignisse.md`; `production/epics/host/story-018-messbau-steuerung-grundlage.md`, `production/epics/host/story-019-messbau-speicher-sonde.md`; `production/epics/simulationskern/story-007-kern-einstellungen.md` (Messbau); ein iPhone 18 Pro
- Unlocks: `story-034-ereignisbudget-je-system-und-flotte-max.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Bauschalter `messbau` liefert Kern-Story 007, die Sonden Kern-Story 044. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-15 (Entscheidung technical-director S20-A1, Option 2 übernommen am 2026-12-15): Kante auf simulationskern/044 entfernt. Der Vermerk vom 2026-12-13 nannte 044 irrtümlich als Lieferant der Sonden; 044 ist eine Gerätemessung. Die Messbau-Steuerung liefern host/018 und host/019.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 abgehakt. Gemessen am iPhone in Safari (iOS 18.7, Safari 27.2 laut User-Agent der Heap-Messung desselben Abends; Modell aus dem User-Agent nicht bestimmbar): 5 Läufe mit je 7000 Ereignissen, Wanduhr 131 bis 141 ms (Median 132), 0 langsame Bilder, größtes Bild 17 ms, alle Ereignisse gelaufen. `SR` über 7 Tage: 283 Ereignisse, Mittel 40,4 je Tag, `anteil_schiffe_pm` 1000; GDD-Rechnung (266000 µs, 31 Scheiben, 516677 µs) und „Vorschlag, nicht entschieden“ im Bericht. Nicht gemessen: Kern in Live und Rückstand unter `live_rueckstand_max_s` 5, weil das Fixture keinen Kern hat; Annahme des Nutzers vom 2026-12-15 („Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert hat“).
**Deviations**: ADVISORY: alle 5 Läufe in einer Datei `schiffe-geraetebudget-safari.json` statt `-lauf-1.json` bis `-5.json`. ADVISORY: `tests/integration/schiffe/schiffe_geraetebudget_test.gd` existiert nicht; die Messdokumentation ersetzt ihn, wie Test Evidence es erlaubt. ADVISORY: Rückstand und Live-Zustand beruhen auf Annahme.
**Befund an `technical-director`**: `ereignisse_pro_tag` 40,4 gegen Platzhalter 26 000, `anteil_schiffe_pm` 1000 gegen 700. Die Platzhalter bleiben bis zur Entscheidung.
**Test Evidence**: `production/qa/evidence/schiffe-geraetebudget-evidence.md`, `schiffe-geraetebudget-safari.json`, `schiffe-geraetebudget-chrome.json`
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
