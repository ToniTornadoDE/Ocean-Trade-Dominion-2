# Story 007: WeltLeser, Regeldaten-Objekt und `hat_kennung`

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-002`, `TR-weltdaten-003`, `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (mit ADR-0005 für den Modulvertrag der Leser)
**ADR Decision Summary**: Der Lader liefert ein unveränderliches `Regeldaten`-Objekt (RefCounted) mit einem Leser je Abschnitt. Leser geben nur Ganzzahlen, `StringName` oder Kopien zurück, haben keinen Setter und durchlaufen aufsteigend nach Kennung beziehungsweise (`hafen_a`, `hafen_b`). `hat_kennung(art, id)` beantwortet, ob ein Eintrag existiert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `@abstract` (4.5) für die Leser-Schnittstelle `RegelLeser`; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7). Beides mit `docs/engine-reference/godot/` abgleichen, bevor es benutzt wird.

**Control Manifest Rules (this layer)**:
- Required: Listen als `PackedInt64Array` oder neue Arrays; Durchläufe aufsteigend nach Kennung; `hat_kennung` für `&"region"`, `&"hafen"`, `&"klasse"`.
- Forbidden: Setter oder Referenz auf interne Container; `Dictionary`-Iteration über Regeldaten im Kern; Wiederverwendung einer Kennung.
- Guardrail: Alle Zahlen als Ganzzahl, keine Float-Rückgabe.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 2, 4, 5, AC-13, AC-19):*

- [x] Aus `M` in verwürfelter Reihenfolge liefert der Leser die Kennungen aufsteigend und die Distanzpaare als (1,2), (1,3), (1,4), (2,3), (2,4), (3,4).
- [x] Ändert der Test eine Rückgabe des Lesers (Array oder Packed-Array) und liest denselben Wert neu, liefert der Leser den ursprünglichen Wert; der Leser hat keine schreibende Methode.
- [x] `hat_kennung(&"hafen", 4)` ist wahr, `hat_kennung(&"hafen", 5)`, `hat_kennung(&"hafen", 0)` und eine unbekannte Art sind falsch; `distanz(hafen_a, hafen_b)` und `feld(art, id, feld)` liefern Ganzzahlen.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und Key Interfaces:*

`Regeldaten` (`version()`, `abschnitt(schluessel)`, Feld `welt`), `WeltLeser extends RegelLeser` mit `hat_kennung`, `haefen()`, `distanz`, `feld`. Der Leser wird aus bereits geprüften, sortierten Daten gebaut (Konstruktor nimmt das Ergebnis des Laders); in dieser Story baut ihn der Test direkt aus `M`. Sortierung geschieht beim Bau, nicht beim Lesen. Der Architektur-Scan zu „Fachsysteme schreiben nie hinein“ gehört zur Test-Infrastruktur (ADR-0008, Architektur-Scans) und steht nicht in dieser Story.

---

## Out of Scope

- Story 008 bis 010: Lader und Prüfungen.
- Story 025: Verwendung von `hat_kennung` in Migrationen der Fachsysteme.

---

## Files

- `src/welt/regeldaten.gd` (ersetzt den Platzhalter)
- `src/welt/regel_leser.gd`
- `src/welt/welt_leser.gd`
- `tests/unit/weltdaten/weltdaten_leser_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_leser_test.gd` — must exist and pass

**Status**: [x] `tests/unit/weltdaten/weltdaten_leser_test.gd` (12 Fälle grün)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-006-regeldaten-schema.md`
- Unlocks: `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-025-integration-entfernte-kennung.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Files**: `src/welt/regel_leser.gd`, `src/welt/regeldaten.gd`, `src/welt/welt_leser.gd`, `tests/unit/weltdaten/weltdaten_leser_test.gd`
**Tests**: 12 Fälle grün; gesamte Suite Exit 0 (510 Fälle, 37 Suiten).
**AC-Belege**: AC 1: `test_kennungen_aus_verwuerfelter_eingabe_aufsteigend`, `test_distanzpaare_aufsteigend_aus_verwuerfelter_eingabe`, `test_aufsteigende_fixture_und_verwuerfelte_geben_dasselbe`. AC 2: `test_aenderung_einer_packed_rueckgabe_aendert_den_leser_nicht`, `test_aenderung_der_paarliste_aendert_den_leser_nicht`, `test_leser_hat_keine_schreibende_methode`, `test_eingabe_und_leser_teilen_keinen_container`. AC 3: `test_hat_kennung`, `test_distanz_und_feld_liefern_ganzzahlen`.

**Entscheidungen (ADR-0004 lässt sie offen; ADR-Nachtrag V2-V7 ausstehend)**:
1. Bau: `WeltLeser.aus_abschnitt(abschnitt: Dictionary)` nimmt den Abschnitt `welt` im Aufbau von `M` (flach, Zahlen als Strings, Listen `regionen`, `haefen`, `distanzen`, `schiffsklassen`). Der Lader (Story 008) reicht den Abschnitt aus dem Mantel `{regeldaten_version, welt: {...}}` durch, der Abdruck steht im Abschnitt (Story 003). Parst per `Ganzzahl.lesen`; ein Nicht-Ganzzahlwert wird 0 (Lader hat vorher geprüft).
2. `RegelLeser` ist `@abstract` mit einer abstrakten Methode `schluessel() -> StringName`; `WeltLeser.schluessel()` liefert `&"welt"`.
3. `Regeldaten._init(version = 0, welt = null)`: ohne Argumente bleibt `Regeldaten.new()` für die Kern-Tests gültig. `welt` ist Property nur mit Getter. `abschnitt(&"welt")` liefert den Leser, sonst `null`.
4. Zusatzleser: `regionen()`, `klassen()` (aufsteigend, Kopie) und `distanz_paare() -> Array[Vector2i]` (Kopie); AC 1 braucht einen Paar-Durchlauf.
5. `distanz(a, b)` ist symmetrisch (Umkehrung liefert denselben Wert); unbekanntes Paar gibt 0.
6. `feld(art, id, feld)` liest Kennung-, Verweis-, Zahl- und Geldfelder; Textfelder (`name_key`), unbekannte Art, Kennung oder Feld geben 0. Arten wie bei `hat_kennung`: `&"region"`, `&"hafen"`, `&"klasse"`.
7. Packed-Rückgaben werden mit `duplicate()` kopiert (ADR-0005 Verifikation 3: Referenz oder Kopie ist nicht belegt; der Test belegt die Kopie).

**Widersprüche**: keiner zur ADR. `Script.can_instantiate()` ist für ein `@abstract`-Skript wahr, daher kein Test darauf (Verhalten der Engine, nicht dieser Story).
**Offen**: kein Gerätenachweis. Mantel-Auspacken und Abdruck-Prüfung folgen in Story 008.
**Reviewed by**: lead-programmer, unabhängiges Review nach SKILL.md (APPROVED WITH SUGGESTIONS); kein Engine-Helfer. Nachprüfung gegen ADR-0004: Mantel `{regeldaten_version, welt}` und Abdruck im Abschnitt sind vom ADR nicht festgelegt (Lücke, keine Abweichung), Sortierung beim Bau und Durchlauf aufsteigend entsprechen §4. Offen (ADVISORY): `WeltLeser.schluessel()` ohne Doc-Kommentar; `aus_abschnitt` liest ungeprüfte Eingabe nur über den Lader sicher (`as Dictionary` auf Nicht-Tabelle) und gehört in Story 008 nur nach geprüftem Aufbau aufgerufen.
