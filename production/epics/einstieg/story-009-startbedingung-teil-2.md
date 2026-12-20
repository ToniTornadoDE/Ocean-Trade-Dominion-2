# Story 009: Startbedingung von Teil 2

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (dev-story: umgesetzt, In Review; 2026-12-19 entsperrt durch technical-director nach Annahme von ADR-0013; angelegt 2026-12-16 durch producer, S21-A1, `/create-stories einstieg`)


## Context

**GDD**: `design/gdd/einstieg.md` (Regel 9; Edge Cases Nachweis und Brennpunkt verschwindet; AC-9, AC-10)
**Requirement**: `TR-einstieg-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Teil 2 beginnt nur, wenn alle Bedingungen aus Regel 9 gelten: `teil1_fertig` true, `teil2_fertig` false, 17 in Ruhe, kein Lauf von 16, Einstieg nicht in Teil 1, kein Nachweis in Bereit, Kern Live und ein unbearbeiteter Brennpunkt mit annehmbarer Maßnahme. Geprüft wird zu vier Ereigniszeitpunkten. Nach einem Nachweis wartet Teil 2 `einstieg_nachweis_warten_ms`, bei reduzierter Bewegung nicht. Die Wartezeit ist kein eigener Wert: Der Einstieg rechnet sie aus dem injizierten `NachweisSchliesszeiten` (ADR-0013 Entscheidung 5; Startwerte 400 + 1 600 = 2 000 ms).

**ADR Governing Implementation**: ADR-0013: Schließzeiten des Nachweises für die Darstellung (Entscheidungen 4 und 5, Key Interfaces, Implementation Guidelines); dazu ADR-0007 §2 (Kern-Status über `LesesichtPort.kern_status()`), ADR-0002 §15 (Fortschritt aus Story 002)
**ADR Decision Summary**: `schliessen_halten_ms` und `schliessen_max_ms` bleiben Klasse B des Nachweises in den Stellschrauben. Der Lader baut daraus das unveränderliche Wertobjekt `NachweisSchliesszeiten`, und der Host übergibt es beim Aufbau an den Einstieg, nicht über den Kern und nicht über eine Lesesicht. Der Einstieg rechnet `warten_ms` = `halten_ms()` + `max_zwei_fenster_ms()`, bei reduzierter Bewegung 0; einen Datenschlüssel `einstieg_nachweis_warten_ms` gibt es nicht. Kern-Status und Brennpunkt-Liste liest der Einstieg weiter über `LesesichtPort`.
**ADR Version**: 2026-12-19 (ADR-0013, Accepted 2026-12-19); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Reine Zustandslogik über Fakes (`FAKE_17`, `FAKE_BRENNPUNKTE`, `FAKE_SPIELSTAND`); headless.

---

## Acceptance Criteria

- [ ] **AC-1 Bedingungen (GDD AC-9, erster Teil).** Gelten alle Bedingungen aus Regel 9, beginnt Teil 2; ist je eine davon einzeln falsch (`teil1_fertig` false, `teil2_fertig` true, 17 in Folge, Lauf, Einstieg in Teil 1, Nachweis in Bereit, Kern in Nachholen, kein Brennpunkt, Brennpunkt bearbeitet, keine annehmbare Maßnahme), beginnt er nicht.
- [ ] **AC-2 Wartezeit (GDD AC-9, zweiter Teil; ADR-0013 V3, V4).** Gelten alle Bedingungen außer „kein Nachweis in Bereit“ und wechselt der Nachweis nach Gesehen, beginnt Teil 2 nicht vor Ablauf von `einstieg_nachweis_warten_ms` und dann ohne neuen Eintritt in Ruhe; bei reduzierter Bewegung sofort. Mit `NachweisSchliesszeiten(400, 1000, 1600)` ist `warten_ms(false)` 2 000 und `warten_ms(true)` 0; mit (500, 1000, 2000) ist `warten_ms(false)` 2 500. Der Test läuft gegen ein injiziertes Objekt aus einer Fixture- oder Factory-Funktion, ohne Host und ohne Datei, mit injizierter Zeitquelle.
- [ ] **AC-3 Auswahl (GDD AC-10).** Meldet die Liste zwei Brennpunkte, der erste ohne annehmbare Maßnahme, zeigt T2-1 die Marke des zweiten. Meldet die Liste in Ruhe ohne Brennpunkt einen passenden, beginnt Teil 2 ohne Wechsel des Zustands von 17.

---

## Implementation Notes

- 16 (Zeitraffer, Rückkehr, Logbuch) und 17 (Entscheidungs-Oberfläche) haben noch keine Epics; die Story arbeitet gegen Fakes ihrer Zustände. Die Schritte T2-1 und T2-2 (GDD AC-11) gehören nicht hierher.
- `einstieg_nachweis_warten_ms` ist abgeleitet, kein Datenschlüssel und keine Konstante (ADR-0013 Entscheidung 5). `teil2_bedingung.gd` erhält `NachweisSchliesszeiten` per Injektion und rechnet `warten_ms(bewegung_reduziert)` nach der Formel; die genaue Signatur legt diese Story fest. „Reduzierte Bewegung“ wird getrennt übergeben (Geräte-Einstellung, ADR-0007 §8).
- Die Wartezeit läuft in sichtbarer Zeit der Darstellung, nicht in Spielzeit; die Zeitquelle wird injiziert (Testing Standards, Determinismus).
- Die Übergabe des Objekts durch den Host an `einstieg.gd` baut `production/epics/nachweis/story-001-schliesszeiten-klasse-b-und-lader.md`; diese Story reicht es von dort an `teil2_bedingung.gd` weiter.

**Control Manifest Rules (Presentation)**:
- Required: Die Darstellung erhält die Schließzeiten des Nachweises nur über `NachweisSchliesszeiten`, das der Host beim Aufbau übergibt; `warten_ms` = `halten_ms()` + `max_zwei_fenster_ms()`, bei reduzierter Bewegung 0 (ADR-0013).
- Forbidden: Nie `stellschrauben.json` oder `vorgaben.json` selbst lesen; nie `2000` oder `1600` als Wartezeit im Code; `einstieg_nachweis_warten_ms` ist kein Datenschlüssel (ADR-0013).
- Forbidden: Der Einstieg erhält nie eine Referenz auf `KommandoPort` (ADR-0007 §2).

---

## Out of Scope

- Schritte T2-1, T2-2 und „Verstanden“ (GDD AC-11; braucht Karte und Entscheidungs-Oberfläche)
- Edge Cases AC-17 bis AC-19

---

## Files

- `src/anzeige/einstieg/teil2_bedingung.gd` (neu)
- Entscheidung (Review 2026-12-20): Ein zweiter Wechsel nach Gesehen während der laufenden Wartezeit startet sie nicht neu; die erste gilt. Der Einstieg hält die `Teil2Bedingung` und baut sie nur einmal.
- Folgearbeit (nicht in dieser Story): Verdrahtung der Prüfzeitpunkte (`ruhe_betreten`, `brennpunktliste_geaendert`, `teil1_beendet`, `tick`) in der Darstellung und der Host-Adapter für `Teil2Quellen`. Aufrufer von `nachweis_gesehen` ist nach ADR-0015 (Lücke 3, 2026-12-20) der Host: Er bindet das Signal `gesehen(t_z)` des Nachweises an `Teil2Bedingung.nachweis_gesehen()` (`production/epics/host/story-028-nachweis-quittung-weiterleiten.md`), nicht die Darstellung.
- `src/anzeige/einstieg/einstieg.gd` (reicht `NachweisSchliesszeiten` aus nachweis/001 an `teil2_bedingung.gd` weiter)
- `src/anzeige/einstieg/teil2_quellen.gd` (neu; lesende Naht zu 16, 17, Brennpunkten, Kern-Status und Zeit)
- `tests/unit/einstieg/einstieg_teil2_bedingung_test.gd` (neu)
- `tests/support/fakes/fake_teil2_quellen.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_teil2_bedingung_test.gd` — must exist and pass

**Status**: [x] Created, 15 Tests grün (AC-1 bis AC-3); Suite tests/unit/einstieg grün

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-006-brennpunkte-adapter-im-host.md`, `production/epics/nachweis/story-001-schliesszeiten-klasse-b-und-lader.md`
- Wartet auf (ohne Story): Zustände von Zeitraffer, Rückkehr, Logbuch (16) und Entscheidungs-Oberfläche (17); bis dahin Fakes
- Unlocks: Schritte von Teil 2 (spätere Story)
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Datei-I/O im Unit-Test, fehlende Tests zu GDD AC-9); behoben, dazu Instanz im Einstieg gehalten und erste Wartezeit gilt bei erneutem Gesehen. tests/unit/einstieg grün (81 Fälle).
