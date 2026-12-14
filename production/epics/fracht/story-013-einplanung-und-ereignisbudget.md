# Story 013: Einplanung je Hafen und Messung des Ereignisbudgets

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-10** GIVEN `FN-Welt12` mit Dakar `aufkommen` 0, WHEN das Spiel startet und 2 Spieltage rechnet, THEN gibt es für Dakar kein `fracht_entsteht`, Dakar bleibt Ziel anderer Häfen, und für jeden der übrigen 11 Häfen ist zu jedem Zeitpunkt genau ein `fracht_entsteht` geplant.
- [ ] **AC-14** GIVEN Hamburg mit einem `fracht_entsteht` bei T + 86 400, WHEN der Spieltag wechselt, THEN läuft `nachfrage_wandel` (Phase 5) vor `fracht_entsteht` (Phase 10), Hamburgs `aufkommen` ist 504, und der neue Abstand nutzt T = 6000 (`T_lo` 3000, `T_hi` 9000).
- [ ] **AC-55 (Budgetformel)** GIVEN `FN-Welt12`, `R0`, WHEN `E_fracht` rechnet, THEN ist es 130 beim Start (Summanden 14, 18, 13, 8, 9, 6, 4, 7, 18, 20, 7, 5, dazu 1), 257 bei verdoppeltem `aufkommen` und 577 mit allen Häfen an `T_min_s`.
- [ ] **AC-56 (Messung Ereignisbudget)** GIVEN `FN-Welt12`, `R0`, `ZW-Stub` mit Rückfallwerten, WHEN 30 Spieltage ohne Linien laufen, THEN liegt die Zahl der Ereignisse `fracht_entsteht` und `nachfrage_wandel` je Spieltag im Mittel höchstens 10 % über dem `E_fracht` des Tages, an keinem Tag über 1154 (2 · 577), `ladung_holen`, `ladung_abgeben` und `ladung_zurueck` erzeugen keine Ereignisse, und der Messbau meldet je Ereignisart Anzahl, Summe und Maximum der Kosten ohne Überschreitung von `c_max_us`. Das Ergebnis (Mittelwert, Maximum, Anteil an 7800) wird in `production/qa/evidence/fracht-ereignisbudget.md` festgehalten.
- [ ] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/010) `Fracht.startzustand_anlegen` und `Fracht.nach_laden_ableiten` rufen `lesesichten_setzen(...)`, damit `nachfrage_faktor` die Zeit aus `LesesichtRegister.laufzeit_s()` liest statt 0; belegt über einen Kernstart und einen geladenen Stand.
- [ ] **AC-B2** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/011) `Fracht.startzustand_anlegen` und `Fracht.nach_laden_ableiten` setzen die Phasen je Paar (`phasen_setzen`) und rufen das erste `wandel_planen`; das Ereignis `nachfrage_wandel` wird über `geplante_ereignisse()` in die Ereigniswarteschlange eingereiht, und nach jeder Behandlung folgt das nächste zum Folgetag. Belegt über einen Kernstart und einen geladenen Stand, in dem `nachfrage_wandel` an zwei aufeinanderfolgenden Spieltagen wirkt.
- [ ] **AC-B3** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/011) `FrachtZustand` erhält ein Leeren der Tageszähler (`abgeliefert_heute_leeren()` o. ä.), damit `nachfrage_wandel` die Einträge entfernt statt sie auf 0 zu setzen; Test: nach dem Wandel enthält der Abschnitt `fracht` keine Tageszähler mit 0, und die Prüfsumme gleicht der eines Standes ohne diese Einträge.
- [ ] **AC-B4** (Koordinator 2026-12-14 nach Empfehlung, aus fracht/012) `fracht_entsteht` im echten Kern: der Callable aus `Fracht.zufall_setzen` ist an `zufall_wert` des Kerns gebunden (Seed der Welt, Index je (Quelle, Art) über `ZufallZustand`), `regionen_setzen` wird aus den Weltdaten gespeist, das erste `fracht_entsteht` je Hafen wird über `entsteht_planen` mit `w2` aus `fracht_start` eingeplant, und `geplante_ereignisse()` wird beim Start und Laden im Rahmen des Ereignisbudgets eingereiht. Belegt über einen Kernstart, in dem an einem Hafen eine Ladung entsteht und das Folgeereignis eingereiht ist.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-009-formel-anziehung-und-welle.md`, `production/epics/fracht/story-011-ereignis-nachfrage-wandel.md`, `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`; `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Gründung über `startzustand_anlegen`, Bauschalter `messbau`, Kosten je Ereignisart)
- Unlocks: `production/epics/fracht/story-025-determinismus-und-nachholen.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Gründung liefert Kern-Story 042, den Bauschalter `messbau` Kern-Story 007; die Erfassung der Kosten je Ereignisart (ADR-0005 §11) weist keine Kern-Story aus. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
