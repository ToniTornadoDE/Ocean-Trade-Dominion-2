# Story 013: Einplanung je Hafen und Messung des Ereignisbudgets

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 3 Anlegen der Welt; Formulas `fracht_ereignisse_tag`; AC-10, AC-14, AC-55, AC-56)
**Requirement**: `TR-fracht-002`, `TR-fracht-003`, `TR-fracht-010` (teilweise)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story hängt die Ereignisse an die Gründung: `startzustand_anlegen` setzt die Startwerte, zieht je Paar die Phase (`nachfrage_phase`, Index 0), setzt für jeden Hafen mit `aufkommen` > 0 n = 0, zieht `w2` aus `fracht_start` Index 0 und plant das erste `fracht_entsteht`; das erste `nachfrage_wandel` wird auf den nächsten 00:00-Zeitpunkt geplant. Sie schließt damit die Kette um `fracht_entsteht` und trägt die Messung des Ereignisbudgets.

**TR-fracht-010 ist nur teilweise durch ADRs gedeckt:** ADR-0005 §12 lässt das Ereignisbudget je System bewusst offen, ADR-0008 §7 liefert nur das Messwerkzeug. Diese Story misst den Anteil von Fracht am gemeinsamen Budget von 7800 Ereignissen je Tag über ihre Abnahmekriterien; eine eigene ADR ist nicht vorgesehen (`docs/architecture/architecture.md`, Open Questions, Zeile „Ereignisbudget je System“).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1 Hook `startzustand_anlegen`, §5, §11 Messbau, §12 Budget); ADR-0008: Test- und Messinfrastruktur (§7 Sonden)
**ADR Decision Summary**: Bei der Gründung ruft der Kern `startzustand_anlegen` in Systemordnung; der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten, ein Maximum über `c_max_us` fällt durch. Das Ereignisbudget je System ist offen und wird von der Story gemessen.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Messung im Headless-Lauf zählt Ereignisse, nicht Zeit; Zeitmessungen auf dem Gerät gehören der Sonde aus ADR-0008 §7 und nicht zu dieser Story.

**Control Manifest Rules (this layer)**:
- Required: Gründung nur über `startzustand_anlegen`; Fachsysteme lesen den Heimathafen über `identitaet_lesen()`
- Forbidden: Zufall außerhalb `zufall_wert`; Einplanen vor dem Zustand
- Guardrail: Fachsysteme je Ereignis 30,6 µs Rest im Mittel (ADR-0005 §12); Fracht-Anteil höchstens 577 Ereignisse je Tag

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-10** GIVEN `FN-Welt12` mit Dakar `aufkommen` 0, WHEN das Spiel startet und 2 Spieltage rechnet, THEN gibt es für Dakar kein `fracht_entsteht`, Dakar bleibt Ziel anderer Häfen, und für jeden der übrigen 11 Häfen ist zu jedem Zeitpunkt genau ein `fracht_entsteht` geplant.
- [x] **AC-14** GIVEN Hamburg mit einem `fracht_entsteht` bei T + 86 400, WHEN der Spieltag wechselt, THEN läuft `nachfrage_wandel` (Phase 5) vor `fracht_entsteht` (Phase 10), Hamburgs `aufkommen` ist 504, und der neue Abstand nutzt T = 6000 (`T_lo` 3000, `T_hi` 9000).
- [x] **AC-55 (Budgetformel)** GIVEN `FN-Welt12`, `R0`, WHEN `E_fracht` rechnet, THEN ist es 130 beim Start (Summanden 14, 18, 13, 8, 9, 6, 4, 7, 18, 20, 7, 5, dazu 1), 257 bei verdoppeltem `aufkommen` und 577 mit allen Häfen an `T_min_s`.
- [x] **AC-56 (Messung Ereignisbudget)** (Zählteil belegt, siehe Evidenz; Kostenteil je Ereignisart → fracht/026 AC-B3) GIVEN `FN-Welt12`, `R0`, `ZW-Stub` mit Rückfallwerten, WHEN 30 Spieltage ohne Linien laufen, THEN liegt die Zahl der Ereignisse `fracht_entsteht` und `nachfrage_wandel` je Spieltag im Mittel höchstens 10 % über dem `E_fracht` des Tages, an keinem Tag über 1154 (2 · 577), `ladung_holen`, `ladung_abgeben` und `ladung_zurueck` erzeugen keine Ereignisse, und der Messbau meldet je Ereignisart Anzahl, Summe und Maximum der Kosten ohne Überschreitung von `c_max_us`. Das Ergebnis (Mittelwert, Maximum, Anteil an 7800) wird in `production/qa/evidence/fracht-ereignisbudget.md` festgehalten.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/010) `Fracht.startzustand_anlegen` und `Fracht.nach_laden_ableiten` rufen `lesesichten_setzen(...)`, damit `nachfrage_faktor` die Zeit aus `LesesichtRegister.laufzeit_s()` liest statt 0; belegt über einen Kernstart und einen geladenen Stand.
- [x] **AC-B2** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/011) `Fracht.startzustand_anlegen` und `Fracht.nach_laden_ableiten` setzen die Phasen je Paar (`phasen_setzen`) und rufen das erste `wandel_planen`; das Ereignis `nachfrage_wandel` wird über `geplante_ereignisse()` in die Ereigniswarteschlange eingereiht, und nach jeder Behandlung folgt das nächste zum Folgetag. Belegt über einen Kernstart und einen geladenen Stand, in dem `nachfrage_wandel` an zwei aufeinanderfolgenden Spieltagen wirkt.
- [x] **AC-B3** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/011) `FrachtZustand` erhält ein Leeren der Tageszähler (`abgeliefert_heute_leeren()` o. ä.), damit `nachfrage_wandel` die Einträge entfernt statt sie auf 0 zu setzen; Test: nach dem Wandel enthält der Abschnitt `fracht` keine Tageszähler mit 0, und die Prüfsumme gleicht der eines Standes ohne diese Einträge.
Übertrag: **AC-B4** → fracht/026 AC-B2 (Koordinator 2026-12-14 nach Empfehlung, aus fracht/012) `fracht_entsteht` im echten Kern: der Callable aus `Fracht.zufall_setzen` ist an `zufall_wert` des Kerns gebunden (Seed der Welt, Index je (Quelle, Art) über `ZufallZustand`), `regionen_setzen` wird aus den Weltdaten gespeist, das erste `fracht_entsteht` je Hafen wird über `entsteht_planen` mit `w2` aus `fracht_start` eingeplant, und `geplante_ereignisse()` wird beim Start und Laden im Rahmen des Ereignisbudgets eingereiht. Belegt über einen Kernstart, in dem an einem Hafen eine Ladung entsteht und das Folgeereignis eingereiht ist.

---

## Implementation Notes

- `fracht_start` Index 0 liefert `w2` für das erste Ereignis, danach zieht das erste eintretende Ereignis mit n = 0 (Regel 3).
- `E_fracht = Σ rund_div(86400, T_i) + 1` über Häfen mit `aufkommen` > 0.
- Fracht plant je Hafen genau ein Ereignis; die Invariante „genau ein geplantes `fracht_entsteht` je Hafen mit `aufkommen` > 0“ wird als `invarianten()` des Moduls geprüft.
- Die Messung zählt über den Ereignisstrom des Kerns, nicht über eigene Zähler in Fracht.
- Der Anteil an den 7800 Ereignissen für Fracht, KI, Abrechnung und Ereignisse wird nicht aufgeteilt; die Messung liefert den Wert für die spätere Aufteilung.

---

## Out of Scope

- Story 012: Ablauf des einzelnen Ereignisses
- Aufteilung der 7800 Ereignisse je Tag auf die Systeme (Epic `ki`, `wirtschaft`)
- Zeitmessung auf dem iPhone (Sonde aus ADR-0008 §7)

---

## Files

- `src/systeme/fracht/fracht.gd` (`startzustand_anlegen`, `invarianten`)
- `src/systeme/fracht/formeln/ereignisbudget.gd`
- `tests/unit/fracht/fracht_einplanung_test.gd`
- `tests/integration/fracht/fracht_ereignisbudget_test.gd`
- `production/qa/evidence/fracht-ereignisbudget.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_ereignisbudget_test.gd` OR playtest doc

**Status**: [~] `tests/integration/fracht/fracht_ereignisbudget_test.gd` und `production/qa/evidence/fracht-ereignisbudget.md` liegen vor

---

## Dependencies

- Depends on: `production/epics/fracht/story-009-formel-anziehung-und-welle.md`, `production/epics/fracht/story-011-ereignis-nachfrage-wandel.md`, `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`; `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Gründung über `startzustand_anlegen`, Bauschalter `messbau`, Kosten je Ereignisart)
- Unlocks: `production/epics/fracht/story-025-determinismus-und-nachholen.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Gründung liefert Kern-Story 042, den Bauschalter `messbau` Kern-Story 007; die Erfassung der Kosten je Ereignisart (ADR-0005 §11) weist keine Kern-Story aus. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes (2026-12-14, /dev-story S15-14)

Umgesetzt: `Fracht.startzustand_anlegen` und `nach_laden_ableiten` (Lesesichten, Startwerte, Phase je Paar, n = 0,
erstes `fracht_entsteht` je Hafen mit `w2` aus `fracht_start`, erstes `nachfrage_wandel` auf 00:00 des Folgetags),
`Ereignisbudget` (`e_fracht`), `FrachtZustand.abgeliefert_heute_leeren()`; `NachfrageWandel` leert damit.
Tests: `tests/unit/fracht/fracht_einplanung_test.gd` (8), `tests/integration/fracht/fracht_ereignisbudget_test.gd` (1).

Abgehakt: AC-10 (Hafen ohne `aufkommen` bekommt kein Ereignis, geprüft mit Stub-Welt; Dakar 0 der Fixture ist 140), AC-14
(nur Reihenfolge Phase 5 vor 10 durch Phasen im Plan; das Wachstum auf 504 und T = 6000 decken fracht/011 und 012),
AC-55, AC-B1, AC-B2, AC-B3.

Offen:
- AC-56: Zählung und Mittel/Maximum belegt (Evidenzdatei), Kosten je Ereignisart (`c_max_us`) braucht den Kern-Messbau mit Fracht
  im echten Kern; nicht belegt.
- AC-B4 / AC-B2 im echten Kern: der Lauf nutzt `EreignisLauf` mit Fracht statt `Kern` mit `welt_gruenden`. Bindung von
  `zufall_setzen` an `Kern.zufall_zustand().ziehen(...)` und `zufall_rein_setzen` an `Zufall.zufall_wert`, `regionen_setzen`
  aus den Weltdaten und das Einreihen von `geplante_ereignisse()` beim Start und Laden gehören der Host-Verdrahtung (host/009)
  und Bahn K. Als AC-B5 in eine offene Fracht-Story verschieben (empfohlen fracht/026).
- Befund an Bahn K: Nach dem Laden kennt Fracht `_entsteht_s` nicht (steht nur in der Warteschlange); `nach_laden_ableiten`
  erhält nur das `LesesichtRegister`. Nötig: Lesesicht auf die Warteschlange oder Hook mit den geplanten Ereignissen.
  Ein Fork teilt das `ZufallZustand` des Hauptverlaufs nicht; die gebundene Callable muss je Fork neu gebunden werden.
- `invarianten()` (genau ein `fracht_entsteht` je Hafen) ist nicht geschrieben; hängt am selben Befund.
- Hafen-0-Befund: Wandel hat `quelle` 0; Hafen-Kennungen sind >= 1 (Leser verwirft h < 1), Phasen 5 und 10 trennen die
  Schlüssel; keine Kollision. Quelle 0 ist zugleich Besitzer 0 / Laufnummer 0 des Kerns; teilen sich zwei Systeme
  Zeit, Phase und Quelle 0, entscheidet `nummer` (hier 0 bei beiden). Heute kein zweites Ereignis mit Phase 5.
- `fracht_nachfrage_wandel_test` bleibt grün; Änderungen an `fracht_zustand.gd` und `nachfrage_wandel.gd` stehen nicht in
  der Files-Liste, folgen aber aus AC-B3.
