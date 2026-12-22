# Story 008: Neue Welt, Import, Absturz und alter Stand

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (Integrationstest AC-18, AC-19)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 13; Edge Cases „neue Welt“, „Import“, „Platz älter als der letzte Nachweis“, „gehaltene Fenster nach dem Laden“)
**Requirement**: `TR-messung-004`, `TR-messung-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15, §16 Schritt 4); ADR-0005 §7; ADR-0007 §4
**ADR Decision Summary**: Bei der Gründung erhält die Quelle `laden(neue_welt_wert())` vor `welt_angelegt`; `messung` reist im `LWEX` mit und wird beim Import ersetzt. Gehaltene Fenster liest die Messung nach dem Laden über die Nachweis-Lesesicht.
**ADR Version**: ADR-0002 2026-12-20; ADR-0005 2026-12-11; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff-API; Wertbaum ohne `bool` und `float`.

**Control Manifest Rules (this layer)**:
- Required: `neue_welt_wert` ändert keinen Zustand der Quelle; ein Eigentümer hängt Werte zur Gründung erst nach `laden` an (Foundation, ADR-0002 §15, §16).
- Required: Ein reservierter Abschnitt ohne angemeldete Quelle bleibt unverändert; ein fehlender wird nicht angelegt.

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [x] **AC-18** (Edge Case neue Welt) GIVEN eine Messung mit 20 Besuchs- und 30 Eingriffssätzen, darunter E5, WHEN der Spieler eine neue Welt bestätigt und dort ein Eingriff mit ID 5 ein Fenster abschließt, THEN sind alle 50 Sätze erhalten, im Kopf steht ein Weltwechsel mit den Positionen 20 und 30, der Start ist unverändert, beim Übergang der neuen Welt nach Live kommt genau ein Besuchssatz dazu (Position 20), und der neue E5 wird übernommen.
- [x] **AC-19** (Regel 13, Import) GIVEN Gerät A mit Messung M_A und Gerät B mit Messung M_B, WHEN A exportiert und B den Block importiert und ersetzt, THEN ist `messung` auf B bytegleich M_A.
- [x] **AC-20** (Edge Case Absturz) GIVEN ein Fenster wird Bereit und die Messung übernimmt, WHEN der Tab vor dem nächsten bestätigten Platz abstürzt und neu lädt, THEN steht nach dem erneuten Bereit jeder Eingriff dieses Fensters genau einmal in der Liste.
- [x] **AC-21** (Edge Case alter Stand) GIVEN ein Platz ohne Abschnitt `messung` mit 3 gehaltenen Fenstern in den Zuständen Bereit, Gesehen und Im Logbuch, und `zuletzt_aktiv` liegt mindestens `besuch_pause_s` zurück, WHEN ein Build mit Test-Messung lädt, THEN enthält die Messung die Eingriffe aller 3 Fenster in Log-Reihenfolge und genau einen Besuchssatz.

---

## Implementation Notes

*Derived from ADR-0002 §15/§16 and ADR-0007 §4:*

- Weltwechsel: `neue_welt_wert()` liefert die Messung mit neuem Weltwechsel-Eintrag (`wand_utc_s`, Position Besuche, Position Eingriffe; höchstens `weltwechsel_max`, darüber `weltwechsel_verworfen`) und `letzte_id` = 0; der Besuchssatz der neuen Welt kommt erst nach `laden` (Story 007).
- Nach dem Laden: alle gehaltenen Fenster mit Ergebnis (Bereit, Gesehen, Im Logbuch) übernehmen, deren IDs > `letzte_id` sind; das deckt AC-20 und AC-21.
- Import ersetzt die Messung ganz (Spielstand Regel 16); kein Zusammenführen.

---

## Out of Scope

- Story 011: „Messung teilen“.

---

## Files

- `src/systeme/messung/messung_quelle.gd`, `src/systeme/messung/messung_eingriffe.gd`
- `tests/integration/messung/messung_welt_und_import_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/messung/messung_welt_und_import_test.gd`

**Status**: [x] `tests/integration/messung/messung_welt_und_import_test.gd` (2 Fälle, grün); dazu `tests/unit/messung/messung_weltwechsel_test.gd` (6 Fälle)

---

## Dependencies

- Depends on: `production/epics/messung/story-005-eingriffssaetze-bei-bereit.md`, `production/epics/messung/story-007-besuchsausloeser-und-sicherung.md`
- Unlocks: None

## Completion Notes (2026-12-22)

- Teil Quelle umgesetzt: `neue_welt_wert` hängt einen Weltwechsel an (Wanduhr über `wanduhr_setzen`), setzt `letzte_id` 0, Zustand Aus bytegleich. Tests `tests/unit/messung/messung_weltwechsel_test.gd` 6 Fälle grün (AC-18 Teil Quelle, AC-20, AC-21 über die Lesesicht).
- Integrationstest `tests/integration/messung/messung_welt_und_import_test.gd` (2 Fälle, grün):
  - AC-18: `HostMessung.fuer_host` am echten Kern, Quelle mit 20 Besuchen und 30 Eingriffen; nach `laden(neue_welt_wert())` und `welt_angelegt` steht beim Live genau ein Satz an Position 20, Weltwechsel (Wanduhr, 20, 30), Start unverändert, `letzte_id` 0. Die Übernahme des neuen E5 belegt der Unit-Test.
  - AC-19: Platz A mit M_A über `SpielstandExport` exportiert; Host-Szene auf Gerät B lädt M_B, Import geprüft mit Modulen und Messungsquelle, `SpielstandErsetzen`, zweiter Start über demselben `FakeAdapter`: `messung` bytegleich M_A (gelesen vor dem ersten Bild).
- Gegenproben rot: `MessungQuelle.laden` verwirft den Wert (AC-18 rot); Host meldet die Messungsquelle nicht beim Lader an (AC-19 rot). Beide Mutationen zurückgenommen.
- Kein Produktionscode geändert; die Tests belegen 14a1b237 und dfae7100. Das Neuladen nach dem Import verdrahtet der Host weiter nicht (`neu_laden_angefordert`); der Test startet die Szene selbst neu.
