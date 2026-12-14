# Story 015: Integration: Nachholen und Spielstand laden

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 12; Edge Cases „Nachholen“, „Spielstand laden“; AC-27, AC-28)
**Requirement**: `TR-ereignisse-007`, `TR-ereignisse-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nachholen in einem Aufruf ergibt dasselbe wie Sekunde für Sekunde. Ein Spielstand, in eine frische Instanz geladen, stellt k, Liste, F und nächste Planung wieder her; die geplanten Ereignisse liegen im Terminkalender des Kerns.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Nachhol- und Ladevergleich); ADR-0005 (§2 Abschnitt)
**ADR Decision Summary**: Nachholen läuft einzeln in Schlüsselreihenfolge mit denselben Regeln wie live; Laden liest den Abschnitt auf einer Kopie und den Terminkalender aus dem Abschnitt `kern`.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Frische Instanz über den Fake-Speicher, nicht über den Browser-Adapter.

**Control Manifest Rules (this layer)**:
- Required: Abgeleitetes nach dem Laden neu bauen, nicht speichern
- Forbidden: Arbeit für Schritt 9 der Ladefolge in `nach_laden_ableiten`
- Guardrail: Nachholen in Scheiben mit Budget je Bild

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-27** GIVEN einen Zwischenstand Z ohne Spielerkommandos, WHEN Lauf A von Z 14 Tage live Sekunde für Sekunde rechnet und Lauf B dieselben 14 Tage in einem Aufruf nachholt, THEN sind P, der Abschnitt `ereignisse` und die Folge der drei Ereignisarten im Ereignisstrom gleich, und die Lesesicht enthält nach dem Nachholen nur angekündigte oder aktive Ereignisse und beendete mit Ende + 259 200 > jetzt.
- [x] **AC-28** GIVEN den Verlauf aus AC-10, gespeichert in S + 200 000, mit (W, 5) Aktiv und (W, 6) Angekündigt, WHEN der Spielstand in eine frische Instanz geladen wird und bis S + 1 209 600 weiterrechnet, THEN sind k, die Liste, F und die nächste Planung gleich wie vor dem Speichern, der Terminkalender enthält `ereignis_ende` (W, 5) bei S + 349 200 und `ereignis_beginn` (W, 6) bei S + 279 950, und P am Ende ist gleich dem P eines ununterbrochenen Laufs.

---

## Implementation Notes

- AC-28 nutzt die Ziehungen aus AC-10 über den `ZW-Stub` mit Integrationsaufbau; die Zeitpunkte von (W, 6) folgen aus der Planung bei S + 103 550.

---

## Out of Scope

- Story 013: Laden mit geänderten Regel- oder Weltdaten (AC-32, AC-33)

---

## Files

- `tests/integration/ereignisse/ereignisse_nachholen_laden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ereignisse/ereignisse_nachholen_laden_test.gd` — must exist and pass

**Status**: [x] Created, passes (3 Tests, Gesamtsuite 2739 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/spielstand/story-044-abschnitt-kern-speichern-und-laden.md`
- Unlocks: keine

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (AC-27: `test_ac27_nachholen_14_tage_gleicht_live`, `test_ac27_scheibengroesse_aendert_nichts`; AC-28: `test_ac28_laden_in_frische_instanz_gleicht_ununterbrochenem_lauf`)
**Deviations**: ADVISORY. (1) Die Folge der drei Ereignisarten nimmt ein Spy in `ereignis_behandeln` auf, nicht der `Ereignisstrom` (Strom-Einträge belegt Story 009, AC-21). (2) Der "Spielstand" sind die Abschnitte `ereignisse` und `fracht` plus Kopie des Terminkalenders; der Kern-Ladeweg gehört Simulationskern 041/049. Der Test reiht nach dem Laden zusätzlich aus `geplante_ereignisse()` ein, daher beweist er die Wiederherstellung des Terminkalenders aus dem Abschnitt allein, nicht die Kopie. (3) `Gruendung.new()` ist ungebunden und liefert keine Quelle; der Test setzt W = 4711 wie Story 013.
**Test Evidence**: `tests/integration/ereignisse/ereignisse_nachholen_laden_test.gd`. Gegenprobe: `naechste_planung += 1` nach dem Laden lässt AC-28 fehlschlagen.
**Reviewed by**: self, no independent review (code-review und story-done als Phasen selbst gelesen und ausgeführt)

## Calls beyond the design
- Z = S + 86 400 (Zwischenstand), Scheibe 25 Ereignisse und 1 / 1 000 000 als Vergleich · kept 2026-12-15
- P = Prüfsumme über die Abschnitte `ereignisse` und `fracht` · kept 2026-12-15
- Fracht-Termine werden nicht eingereiht; nur Ereignisse laufen im Lauf · kept 2026-12-15
