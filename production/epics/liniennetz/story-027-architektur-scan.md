# Story 027: Architektur-Scan des Systems

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (AC-59)
**Requirement**: `TR-liniennetz-006`, `TR-liniennetz-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Scan-Test prüft die GDScript-Dateien des Systems unter `src/systeme/liniennetz/` auf verbotene Muster: Fließkomma, nichtdeterministische Quellen, Zufall, eigene Ereignisarten, Zustand auf Skript-Ebene und Verweise auf konkrete Klassen anderer Fachsysteme. Er läuft zuletzt, damit er alle Dateien der Epic sieht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Erzwingung, Implementation Guidelines)
**ADR Decision Summary**: Ein Scan-Test prüft, dass kein Fachsystem eine konkrete Klasse eines anderen nennt (nur `*Api` und `Lesesicht`), und ein Aufrufprotokoll prüft die Matrix; kein Fachsystem nutzt `OS`, `Time`, `Engine` oder einen `Node`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Scan liest Quelltext als Text (kein Parser); er ist ein einfacher Mustertest im Testgerüst und darf keine Datei außerhalb des Systemordners lesen.

**Control Manifest Rules (this layer)**:
- Required: Scan-Test unter `tests/unit/` für Konkretklassen-Verweise (gemeinsam mit dem Scan des Kerns)
- Forbidden: `float`, Zahlenliterale mit Punkt oder Exponent, `Time.`, `OS.get_`, `randi`, `randf`, `RandomNumberGenerator`
- Guardrail: Der Scan muss mit einer absichtlich verletzenden Datei scheitern (Gegenprobe)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-59** GIVEN die GDScript-Dateien des Systems unter `src/systeme/liniennetz/`, WHEN der Architektur-Scan läuft, THEN findet er 0 Treffer für `float`, Zahlenliterale mit Punkt oder Exponent, `Time.`, `OS.get_`, `randi`, `randf` und `RandomNumberGenerator`, 0 eigene Ereignisarten und 0 Variablen auf Skript-Ebene außerhalb der Zustandsklasse dieses Systems.
- [x] GIVEN dieselben Dateien, WHEN der Scan Verweise per `preload`, `load` oder `class_name` prüft, THEN nennt keine Datei eine konkrete Klasse eines anderen Fachsystems, nur `*Api` und `Lesesicht`.
- [x] GIVEN eine Fixture-Datei mit je einem verbotenen Muster, WHEN der Scan läuft, THEN schlägt er für jedes Muster einzeln an (Gegenprobe; die Fixture liegt außerhalb von `src/`).

---

## Implementation Notes

*Aus ADR-0005 §8 und der Control-Manifest-Liste „Forbidden“:*

- Ein Muster, das in einem Kommentar oder Textliteral vorkommt, wird ohne Treffer behandelt; der Scan entfernt Kommentare und Zeichenketten vor dem Vergleich.
- „Zahlenliterale mit Punkt“ erfasst nur Zahlen (`3.5`, `1e3`), nicht Methodenpunkte; das Muster steht im Test dokumentiert.
- Die Regeln gelten auch für `src/systeme/liniennetz/api/`.

---

## Out of Scope

- Der Scan des Kerns unter `tests/unit/kern/` (Epic `simulationskern`)
- Das Aufrufprotokoll-Matrix-Test in `SZ` (Epic `simulationskern`)

---

## Files

- `tests/unit/liniennetz/liniennetz_architektur_scan_test.gd`
- `tests/fixtures/liniennetz-und-takt/scan_verbotene_muster.gd.txt`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_architektur_scan_test.gd` — must exist and pass

**Status**: [x] `tests/unit/liniennetz/liniennetz_architektur_scan_test.gd` (7 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-022-lesesicht-je-linie.md` (letzte Quelldatei des Systems)
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing
**Test Evidence**: Logic: `tests/unit/liniennetz/liniennetz_architektur_scan_test.gd` (7 Tests grün); Fixture `tests/fixtures/liniennetz-und-takt/scan_verbotene_muster.gd.txt`.
**Own calls**:
- "Variablen auf Skript-Ebene außerhalb der Zustandsklasse": Regel `skript_ebene` meldet `static var` überall und Instanzvariablen vom Typ int/bool/String/StringName/Variant/Array/Dictionary/Packed* (oder ohne Typ) auf Spaltenebene 0. Verweise auf Klassen (Api, Lesesicht, Hilfsklassen) zählen nicht (injizierte Mitspieler, kein Zustand). Ausgenommen sind `liniennetz_zustand.gd`, `richtung_zustand.gd`, `linie.gd`, `abfahrt_kennung.gd` sowie die nach dem Bau nur gelesenen Halter `liniennetz_regeldaten.gd` und `lesesicht/liniennetz_lesesicht.gd`. GDD-Text nennt "die Zustandsklasse" im Singular; die Liste ist die Auslegung.
- Eigene Ereignisarten: statisch (`ereignisarten()` darf nur `[]` liefern) und zur Laufzeit (`Liniennetz.new(...).ereignisarten()` leer).
- Ladepfade: `load`/`preload` nur mit Literalpfad unter `res://src/systeme/liniennetz/`; sonst Treffer `ladepfad`.
- Zusatz: Test, dass kein `class_name` des Systems in einem anderen Fachsystem vorkommt.
**Review**: /code-review als Selbstprüfung (kein unabhängiger Agent, Brief); keine Befunde. Review-Gates übersprungen.
**Offen/fremd**: Gesamtsuite Exit 100 durch fremde Tests (`weltdaten_leser_test.gd::test_leser_hat_keine_schreibende_methode`, `ereignisse_beginn_ende_test.gd::test_ac16_im_kern_ende_laeuft_ohne_fracht_und_danach_nichts_mehr`).
