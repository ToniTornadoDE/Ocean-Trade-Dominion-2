# Story 001: Ganzzahl-Parser und Zahlen-Grammatik

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Jeder Zahlenwert steht als JSON-String nach der Grammatik `zahl := ["-"] ziffern ["." nullen]`. Ein eigener Parser liest ihn ohne Fließkomma und akkumuliert in int64 mit Überlaufprüfung vor jedem Ziffernschritt. Bruchwerte stehen als Tausendstel in Feldern mit der Endung `_milli`.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten; der Parser selbst ist engine-unabhängig)
**Engine Notes**: `JSON.parse` liefert Zahlen als Float; deshalb stehen Zahlen als Strings in der Datei. Die Prüfung, dass JSON-Strings unverändert als `String` ankommen, gehört zu Story 004.

**Control Manifest Rules (this layer)**:
- Required: Jeder Zahlenwert läuft durch `Ganzzahl.lesen`; Überlauf wird vor jedem Ziffernschritt geprüft; Bruchwerte als Ganzzahl in Tausendsteln mit Schlüsselendung `_milli`.
- Forbidden: `to_float`, `to_int`, `float()`, `int()` auf dem Rohtext; Float-Zwischenwerte; rohe JSON-Zahlen als Datenwerte.
- Guardrail: Der Parser hat keine Engine-Abhängigkeit und ist vollständig einheitentestbar.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 6, AC-14) und ADR-0004 (AC-RD-06), auf diese Story zugeschnitten:*

- [x] `"65"`, `"65.0"` und `"65.000"` ergeben 65, `"-0"` ergibt 0; `"65.5"`, `"6.5e1"`, `"+65"`, `"065"`, `" 65"`, `"65."`, `""` und die rohe JSON-Zahl 65 (auch Wahrheitswert und `null`) ergeben die Art `nicht_ganzzahlig`; der Wert wird nie gerundet.
- [x] `"9223372036854775807"` ergibt 2^63−1 bitgleich, `"9223372036854775808"` ergibt die Art `bereich`; `"-9223372036854775808"` ergibt −2^63.
- [x] Ein Feld mit der Endung `_milli` (etwa `"rumpf_fps_milli": "1000"`) liest als Ganzzahl 1000; ein Bruchwert wie `"1.5"` ergibt `nicht_ganzzahlig`.
- [x] Ein Architektur-Scan der Datei `src/welt/ganzzahl.gd` findet 0 Aufrufe von `to_float`, `to_int`, `float(` und `int(`.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 2 und Key Interfaces:*

`class_name Ganzzahl extends RefCounted` mit `static func lesen(roh: Variant) -> GanzzahlErgebnis`. Das Ergebnis trägt `ok`, `wert` und `art` (`&""`, `&"nicht_ganzzahlig"`, `&"bereich"`). Zuerst per `typeof` auf `String` prüfen, dann Zeichen für Zeichen nach der Grammatik lesen. Vor jedem Schritt `wert · 10 + ziffer` gegen den int64-Bereich prüfen, ohne den Überlauf auszulösen (Vergleich über `(MAX - ziffer) / 10`). Die Endung `_milli` löst im Parser nichts aus; sie ist eine Schlüssel-Konvention, die der Lader prüft.

---

## Out of Scope

- Story 008 bis 010: Der Lader ruft den Parser je Feld auf und ordnet die Art in die Prüfreihenfolge ein.
- Story 003: Normalisierung im Abdruck nutzt den Parser, definiert aber die Kodierung.

---

## Files

- `src/welt/ganzzahl.gd`
- `src/welt/ganzzahl_ergebnis.gd`
- `tests/unit/weltdaten/weltdaten_ganzzahl_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_ganzzahl_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests, bestanden

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-003-abdruck-kodierung.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: alle Kriterien bestanden, keine zurückgestellt
**Deviations**: Review-Befund behoben: `Ganzzahl.lesen` hatte rund 40 Zeilen und zu viele Verzweigungen; die Grammatikprüfung nach den Ziffern steht jetzt in `_grammatik_ok`. Die Konstante `INT64_MIN` hat einen Doc-Kommentar.
**Test Evidence**: `tests/unit/weltdaten/weltdaten_ganzzahl_test.gd` (9 Tests, bestanden); Suite `bash tools/ci/run-tests.sh` Exit 0, 297 Tests
**Reviewed by**: self, no independent review (/code-review manuell durchgeführt: APPROVED WITH SUGGESTIONS)

## Calls beyond the design
- `Ganzzahl.lesen` liest `"-0"` als 0 und `"-0.0"` ebenso; die Grammatik erlaubt es, die Story nennt nur `"-0"`. · kept 2026-12-13
