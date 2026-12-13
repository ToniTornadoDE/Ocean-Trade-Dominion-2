# Story 013: HausfarbenLeser (schmale Teilsicht für den Kern)

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-???` (kein Eintrag im Registry; die Anforderung stammt aus ADR-0004 Abschnitt 4, Ausnahme Hausfarben, und aus Reederei-Identität Regel 10)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: `Darstellung.hausfarben()` gibt einen `HausfarbenLeser` mit nur `hex(schluessel) -> String` zurück; unbekannter Schlüssel oder ungültiger Eintrag ergibt den leeren String. Ein Eintrag, der nicht `#` plus sechs Hex-Ziffern ist, wird verworfen und protokolliert. Der Hex-Wert geht nie in Zustand, Prüfsumme oder Abdruck ein.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Der Host übergibt den `HausfarbenLeser` beim Aufbau des Kerns; nur das System `identitaet` nutzt ihn.
- Forbidden: Der Kern hält nie den Leser `Darstellung`; der Hex-Wert gelangt nie in Zustand oder Abdruck; kein Setter, kein Container nach außen.
- Guardrail: Den Rückfall Minze hält `identitaet`, nicht dieser Leser.

---

## Acceptance Criteria

*Aus ADR-0004 Abschnitt 4 und 5 (Stufe 6); das GDD Weltdaten führt die Hausfarben nicht:*

- [x] `hex(&"minze")` liefert den Eintrag, etwa `"#B884F0"`, für einen gültigen Schlüssel; ein unbekannter Schlüssel liefert `""`.
- [x] Ein Eintrag, der nicht `#` plus genau sechs Hex-Ziffern ist (`"B884F0"`, `"#B884F"`, `"#GGGGGG"`), liefert `""` und erzeugt einen Protokolleintrag; die übrigen Einträge bleiben lesbar.
- [x] Fehlt `hausfarben.json` ganz, liefert jeder Schlüssel `""` und die Regeldaten laden.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4, Ausnahme Hausfarben:*

`class_name HausfarbenLeser extends RefCounted` hat nur die Methode `hex`. Die Schlüsselliste bleibt Regeldaten des Systems `identitaet` und gehört nicht in diese Story. Die Anforderung ist im Registry nicht geführt; der `architecture-review` ist zu bitten, einen TR-Eintrag anzulegen (siehe Bericht).

---

## Out of Scope

- Rückfall Minze und `identitaet_lesen()` (System `identitaet`).
- Übergabe durch den Host (Host-Epic).

---

## Files

- `src/welt/hausfarben_leser.gd`
- `tests/unit/weltdaten/weltdaten_hausfarben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_hausfarben_test.gd` — must exist and pass

**Status**: [x] `tests/unit/weltdaten/weltdaten_hausfarben_test.gd` besteht (5 Tests)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 belegt durch `weltdaten_hausfarben_test.gd` (AC-1 `test_hex_gueltiger_und_unbekannter_schluessel`, AC-2 `test_ungueltige_eintraege_werden_verworfen_und_protokolliert`, AC-3 `test_fehlende_datei_liefert_leere_strings`, `test_kaputter_text_und_falsche_form`).
**Files**: `src/welt/hausfarben_leser.gd` (neu), `src/welt/darstellung.gd` (dritter Parameter `hausfarben_roh`, `hausfarben()`, `hausfarben_protokoll()`), Test.
**Entscheidungen (ADR-Lücke, Empfehlung genommen)**:
- Format `hausfarben.json`: `{"hausfarben": {"<schluessel>": "#RRGGBB"}}`; Hex groß oder klein erlaubt. ADR-0004 braucht dafür einen Nachtrag.
- Protokoll der Hausfarben getrennt in `Darstellung.hausfarben_protokoll()`, damit `protokoll()` der Karte (Story 012) gleich bleibt und der Leser nur `hex` zeigt. Einträge: Stufe 6, Abschnitt `darstellung`, Feld `hausfarben`, Art `darstellung_fehlerhaft` (Kennung = Schlüssel) oder `darstellung_fehlt` (Kennung `hausfarben`).
- Leerer Text, kein Objekt oder fehlendes `hausfarben` zählt als fehlende Datei.
**Offen**: kein TR-Eintrag im Registry (architecture-review bitten). Anschluss von `hausfarben.json` an `RegeldatenLader` folgt mit dem Host.
- Unabhängiges Review 2026-12-13: APPROVED, kein BLOCKING-Befund, Status bleibt Complete. Format `hausfarben.json` passt zu ADR-0004 Abschnitt 1, 4 und 5 (Stufe 6); der ADR-Nachtrag dazu ist eingetragen, Freigabe durch den Nutzer offen (docs/ ist nach Brief gesperrt, Eintrag auf ausdrückliche Anweisung des Auftrags). `Darstellung.hausfarben_protokoll()` stand nicht im ADR und steht jetzt in Key Interfaces. ADVISORY offen: kein Test für doppelte Schlüssel im JSON (Godot nimmt den letzten Wert).
