# Story 018: Rechenbudget: Aufrufgrenzen je Zug und Messung von `ki_zug_us`

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h, davon der Messteil am Gerät)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Formel „Rechenbudget“ Z.258–286; Open Question 9 Z.560; AC-44 Z.535, AC-45 Z.536)
**Requirement**: `TR-ki-009`; `TR-ki-004` (≤ 8 `kommando_pruefen` und ≤ 4 `kauf_vorpruefen` je Zug)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Budget `ki_zug_us` ist ein Planwert: 99. Perzentil ≤ 380 µs je Zug auf dem Referenzgerät, Summe ≤ 72 960 µs für 8 Tage Nachholen (192 Züge, 9 ‰ der Rechenzeit). Diese Story prüft headless die Obergrenzen, die das Budget tragen (Aufrufe und Ereignisse je Zug), und misst `ki_zug_us` mit der vorhandenen Kostensonde des Messbaus (`EreignisKostenSonde`, simulationskern/047) je Ereignisart `ki_zug`. Sie baut keinen neuen Sensor. Ein Zug über `c_max_us` ist ein Befund für den `technical-director`; die KI teilt ihren Zug im MVP nicht vorsorglich (ADR-0005 §11). Der Gerätewert darf „nicht gemessen“ bleiben (Muster schiffe/034, Nutzerentscheidung 2026-12-15: keine Gerätetests); dann ist AC-45 nur headless verdrahtet, und Open Question 9 bleibt offen.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§6 Leseprotokoll und Aufrufprotokoll, §7 Kosten je Ereignisart, Scheibenzeit und „nicht gemessen“); ADR-0005 (§11 Ereignis über `c_max_us`, §12 Ereignisbudget je System)
**ADR Decision Summary**: Der Messbau erfasst je Ereignisart Anzahl, Summe und Maximum in µs mit der vom Host injizierten Uhr; Werte unter dem Zehnfachen der Timer-Auflösung gelten als „nicht gemessen“ und werden über viele Scheiben aggregiert. Ein einzelnes Ereignis über `c_max_us` fällt im Messbau durch; teilen muss das besitzende System erst nach einem Befund.
**ADR Version**: ADR-0008 2026-12-07; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Im Safari-Tab löst `Time.get_ticks_usec()` nur 1 000 µs auf; ein einzelner Zug ist dort nicht messbar, nur die Aggregation über viele. Headless-Zeiten sind Hinweise und ersetzen die Messung am Gerät nicht (ADR-0008 §7).

**Control Manifest Rules (Core/Foundation Layer)**:
- Required: Messung nur im Messbau (`messbau` an, `testbau` aus); Schwellen (`c_max_us`, Budgets) liest ein Test aus der Klasse-B-Datei, nie aus einer Konstante im Test.
- Required: `kauf_vorpruefen` höchstens viermal je Zug — Z.353; KI sendet im `ki_zug` höchstens ein Kommando — Z.351.
- Forbidden: kein Test prüft eine Wanduhrzeit; keine automatische Änderung bei einem Befund.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, Abschnitt „Rechenbudget“:*

- [ ] **AC-44** (Z.535) GIVEN alle Läufe aus AC-8 bis AC-43 und das Aufrufprotokoll, WHEN je Zug gezählt wird, THEN ruft kein Zug mehr als 8 `kommando_pruefen` und mehr als 4 `kauf_vorpruefen`; die KI erzeugt je Sekunde höchstens `besitzer_ki` Ereignisse und je Tag genau 86 400 / `ki_takt_s` = 24 je KI-Besitzer.
- [ ] **AC-45** (Z.536, Integration, Performance; vorläufig bis zum Zeitraffer-Spike) GIVEN Fixture `KI-Voll` (12 KI-Linien, 12 Häfen) auf dem Referenzgerät des Kernbudgets (`q_ns` 11 574) im Web-Build, WHEN 8 Tage nachgeholt werden (192 Züge), THEN liegt das 99. Perzentil von `ki_zug_us` unter `c_max_us`, und kein einzelner Zug überschreitet `c_max_us`. Planwert sind ein 99. Perzentil ≤ 380 µs und eine Summe ≤ 72 960 µs; ein 99. Perzentil zwischen 380 µs und `c_max_us` ist im Messbau eine Warnung, kein Fehlschlag. Ein Zug über `c_max_us` lässt den Messbau durchfallen und ist ein Befund für `technical-director`. Eine automatische Änderung gibt es nicht.

---

## Implementation Notes

- AC-44 sammelt die Aufrufprotokolle aus story-002 über die vorhandenen Läufe der Stories 006 bis 017; ein eigener Zähltest wiederholt die Läufe nicht, wenn die Protokolle der Testfälle zugänglich sind, sonst läuft ein Sammeltest über die Szenarien `KI-Kette`, `KI-Lauf` und `IN`.
- AC-45 headless: Messbau an, `KI-Voll` 8 Tage nachholen, die Sonde liefert für die Art `ki_zug` Anzahl 192, Summe und Maximum; die Durchfall-Regel über `c_max_us` wird mit einem künstlich teuren Zug verdrahtet geprüft (Muster schiffe/034, AC-4). Kein Test vergleicht eine Zeit mit 380 µs.
- AC-45 am Gerät: Werte ins Evidenzdokument; ohne Gerätelauf steht dort „nicht gemessen“ mit Verweis auf Open Question 9. Die Aufnahme in die Messliste `production/estimates/pruefpunkt-a-messliste.md` ist Sache des `producer` (ADR-0005 §12).
- Das 99. Perzentil braucht Einzelwerte je Zug; die Sonde aggregiert nur Anzahl, Summe und Maximum. Reicht das nicht, nennt die Story Maximum und Mittel und vermerkt die Lücke unter „Calls beyond the design“, statt die Sonde zu erweitern.

---

## Out of Scope

- Teilen des Zugs oder Verteilen der Arbeit (nur nach Befund, Entscheidung `technical-director`).
- Neue Sensorik im Kern oder Host; Änderungen an `design/` und `docs/`.
- Nachstellen von `ki_takt_s` oder anderer Regeldaten.

---

## Files

- `tests/fixtures/ki-reederei/ki_voll.gd` (neu: Fixture `KI-Voll`)
- `tests/integration/ki/ki_rechenbudget_test.gd` (neu)
- `production/qa/evidence/ki-zug-us-evidence.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_rechenbudget_test.gd` — must exist and pass (AC-44, Verdrahtung von AC-45)
- Messung: `production/qa/evidence/ki-zug-us-evidence.md` mit den Werten des Geräts oder „nicht gemessen“ (eigene Messung, kein CI-Gate)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-017-migration-abschnitt-ki.md` (AC-44 zählt alle Läufe bis AC-43), `production/epics/ki/story-002-testgeruest-fixtures-und-protokolle.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md`, `production/epics/host/story-027-messbau-klasse-b-werte-und-kostensonde.md`
- Wartet auf (ohne Story, nicht blockierend): Referenzgerät für Prüfpunkt A (`performance-analyst`); Zeitraffer-Spike (GDD AC-45 vorläufig)
- Unlocks: keine
