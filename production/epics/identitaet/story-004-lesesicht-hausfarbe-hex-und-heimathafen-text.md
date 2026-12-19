# Story 004: Lesesicht mit `hausfarbe_hex`, Rückfall Minze und entferntem Heimathafen

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regel 10; Edge Cases „Schlüssel unbekannt“, „Hafen entfernt“, „Lesesicht vor der Anlage“; AC-9, AC-10, AC-12)
**Requirement**: `TR-identitaet-002`, `TR-identitaet-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

story-001 hat die Lesesicht ohne `hausfarbe_hex` gebaut. Der Kern hält den `HausfarbenLeser` schon (`Kern._hausfarben`, typisiert als `RefCounted`), reicht ihn aber nicht an `identitaet` weiter; `Identitaet.new(regeldaten, weltdaten)` kennt ihn nicht. Diese Story schließt den Weg und macht die Lesesicht nach Regel 10 vollständig.

**ADR Governing Implementation**: ADR-0004 §4 „Ausnahme Hausfarben“; ADR-0005 §3 (Lesesicht nur Werte), §7 (`HausfarbenLeser` nur in `identitaet`, Lesewege); ADR-0001 Entscheidung 4 (unveränderliche Objekte im Fork geteilt)
**ADR Decision Summary**: Nur `identitaet` hält den `HausfarbenLeser`, den es vom Kern erhält; Fork und Kontrollverlauf teilen dieselbe Referenz. Der Hex-Wert entsteht nur beim Lesen; den Rückfall Minze `#40D0B0` hält `identitaet` als eigene Konstante (fehlender Schlüssel, ungültiger Eintrag, fehlende Datei).
**ADR Version**: 2026-11-23 (ADR-0004); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesicht enthält nur Werte; bei Containern `duplicate(true)`, nie flaches `duplicate()`.

**Control Manifest Rules (Core)**:
- Required: Nur `identitaet` hält den `HausfarbenLeser`; es erhält ihn vom Kern. Den Rückfall Minze hält `identitaet` als eigene Konstante.
- Required: Eine Lesesicht enthält nur Werte oder tiefe Kopien; ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
- Forbidden: Kein anderes Fachsystem als `identitaet` hält den `HausfarbenLeser`; ein Hex-Wert gelangt nie in Zustand, Prüfsumme oder Zwischenstand.

---

## Acceptance Criteria

- [ ] **AC-1 Felder (GDD AC-9).** Eine Welt mit `violett` liefert über `identitaet_lesen()` `hausfarbe_schluessel` `violett`, `hausfarbe_hex` `#B884F0`, `heimathafen` 1, `heimatregion` 1. Ein Schreibversuch auf das Ergebnis lässt die Prüfsumme des Zustands unverändert.
- [ ] **AC-2 Unbekannter Schlüssel (GDD AC-10).** Ein geladener Abschnitt mit `hausfarbe` „gold“ liefert `hausfarbe_hex` `#40D0B0`; im Zustand bleibt „gold“ stehen, und die Prüfsumme gleicht der vor dem Laden. Dasselbe gilt ohne `hausfarben.json` (leerer Leser).
- [ ] **AC-3 Hafen entfernt (GDD AC-12).** Mit Weltdaten ohne Hafen 1 liefert die Lesesicht `heimatregion` leer (0) und `heimathafen` 1; der Zustand bleibt 1. Der Text des Heimathafens für Leser ist „—“; mit Hafen 1 ist er der Name über dessen `name_key` („Hamburg“).
- [ ] **AC-4 Verdrahtung.** Der Kern übergibt seinen `HausfarbenLeser` nur an `identitaet` (Host über `host_systeme.gd`, Testgerüst ebenso); `kopieren()` teilt die Referenz. Der Architektur-Scan (simulationskern/059) bleibt grün.

---

## Implementation Notes

- `Identitaet._init` erhält den Leser zusätzlich (oder über einen Setter vor dem Start); `kopieren()` gibt dieselbe Referenz weiter. Den Typ in `Kern` auf `HausfarbenLeser` schärfen, wenn der Scan das zulässt (Kommentar in `kern.gd` Zeile 205 f.).
- `IdentitaetLesesicht` bekommt `hausfarbe_hex: String`. Leere Lesesicht (Ohne Welt): `hausfarbe_hex` ist Minze, Name leer (GDD Edge Case „vor der Anlage“).
- Heimathafen-Text: das GDD legt ihn nicht in die Felder der Regel 10. Vorschlag: eine reine Funktion neben der Lesesicht, die aus `heimathafen` und den Weltdaten den `name_key` liefert oder „—“; der Text selbst kommt über die Textschlüssel (Weltdaten Regel 7). Das ist eine Ableitung aus AC-12, kein neues Feld im Abschnitt.
- Der Hex-Wert entsteht nur in `_lesesicht()`; nichts davon in `abschnitt_schreiben`.

---

## Out of Scope

- Story 003: Inhalt von `hausfarben.json` und der Schlüsselliste.
- Karte: Mittelpixel der Startlinie in Hausfarbe (GDD AC-16) ist ein Übertrag an das noch nicht angelegte Epic Karte und Netzdarstellung.

---

## Files

- `src/systeme/identitaet/identitaet.gd`, `identitaet_lesesicht.gd`, `api/identitaet_api.gd`
- `src/kern/kern.gd` (Weitergabe an `identitaet`), `src/host/host_systeme.gd`
- `tests/support/` (Testgerüst, falls es `Identitaet` baut)
- `tests/unit/identitaet/identitaet_lesesicht_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/identitaet_lesesicht_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`
- Unlocks: Story 012
