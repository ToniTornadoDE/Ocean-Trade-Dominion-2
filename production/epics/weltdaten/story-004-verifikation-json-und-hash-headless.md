# Story 004: Verifikation JSON-Strings und SHA-256 (headless)

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-005`, `TR-weltdaten-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Die ADR verlangt drei Prüfungen am Build, bevor die Datenschicht als belegt gilt: (1) `JSON.parse` liefert JSON-Strings unverändert als `String`, (2) `HashingContext` liefert überall denselben Abdruck, (3) die Dateien unter `assets/data/` landen ohne Import-Umwandlung im Export. Diese Story deckt (1) und den headless-Teil von (2).
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Das JSON-Verhalten ist in Spike 1 belegt, steht aber nicht in der Engine-Referenz. Bei Abweichung wird ADR-0004 Superseded; die Story meldet das als Befund und ändert den Lader nicht selbst.

**Control Manifest Rules (this layer)**:
- Required: Jeder Zahlenwert in Daten steht als JSON-String; SHA-256 über `HashingContext`.
- Forbidden: rohe JSON-Zahlen als Datenwerte.
- Guardrail: Bei einem Engine-Upgrade ist das JSON-Verhalten neu zu prüfen; diese Tests sind dafür der Wächter.

---

## Acceptance Criteria

*Aus ADR-0004 Engine Compatibility, Verification Required (1) und (2):*

- [x] `JSON.parse_string` liefert für `{"d": "65", "e": 65}` den Wert `"65"` mit `typeof == TYPE_STRING` und `65` mit einem Zahlentyp; die beiden sind unterscheidbar.
- [x] `HashingContext` SHA-256 liefert für drei feste Bytefolgen (leer, `abc`, 1 MiB Nullbytes) die bekannten Vergleichswerte in Kleinbuchstaben-Hex.
- [x] `Abdruck.rechnen` über eine feste Eingabe liefert in diesem Lauf einen Abdruck, den der Test als Konstante fest einträgt (Referenzwert für Story 005).

---

## Implementation Notes

*Aus ADR-0004 Engine Compatibility:*

Der Test läuft headless mit dem Befehl aus `project.yaml` / `tests/README.md`. Den Referenzwert zu (3) legt der Test als Konstante unter `tests/fixtures/weltdaten/` ab, damit Story 005 ihn im Browser vergleichen kann. Der Spike-Hinweis (SPIKE-NOTE L32 und L34) bleibt Quelle, ersetzt den Test aber nicht.

---

## Out of Scope

- Story 005: Browser (Chromium), Web-Export und Import-Umwandlung.

---

## Files

- `tests/unit/weltdaten/weltdaten_engine_verifikation_test.gd`
- `tests/fixtures/weltdaten/abdruck_referenz.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_engine_verifikation_test.gd` — must exist and pass

**Status**: [x] Erstellt und grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-003-abdruck-kodierung.md`
- Unlocks: `production/epics/weltdaten/story-005-verifikation-web-export.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Kriterien**: 3/3 belegt (headless), Test `tests/unit/weltdaten/weltdaten_engine_verifikation_test.gd`
- AC 1: `test_json_string_bleibt_string_und_zahl_bleibt_zahl`. Kein Befund: JSON-Strings bleiben `String`.
- AC 2: `test_sha256_leere_bytefolge`, `test_sha256_abc`, `test_sha256_eine_mebibyte_nullbytes`.
- AC 3: `test_abdruck_der_festen_eingabe_gleicht_der_referenz`. Referenz `AbdruckReferenz.ABDRUCK` = `add818d2dc6ebd1c2748ab388277481550604b01ba360fbbebb597f8deafeb1b` (Godot 4.7.2 headless, Linux); Story 005 vergleicht sie im Browser.
- Entscheidung: Bei leerer Bytefolge wird `update` nicht aufgerufen (die Engine meldet sonst `len == 0`-Fehler, das Ergebnis bliebe gleich).
- Der Referenzwert ist Ausgabe des Codes selbst; er sichert Plattformgleichheit und Stabilität, nicht die Richtigkeit der Kodierung (die belegt Story 003).

**Review 2026-12-13 (unabhängig, lead-programmer)**: APPROVED WITH SUGGESTIONS. Die Vergleichswerte für leer, `abc` und 1 MiB Nullbytes sind mit `sha256sum` gegengerechnet und stimmen. Kein Befund am Test. Hinweis: Test AC 1 prüft nur den Typ-Unterschied, nicht den Zahlentyp (`TYPE_FLOAT` oder `TYPE_INT` beide erlaubt); das ist gewollt, weil nur die Unterscheidbarkeit zählt. AC-Häkchen in der Story waren nicht gesetzt und sind nachgetragen.
