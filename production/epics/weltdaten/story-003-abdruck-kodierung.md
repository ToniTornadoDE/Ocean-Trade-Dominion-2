# Story 003: Abdruck mit Normalisierung und SHA-256

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: SHA-256 über `HashingContext`, 64 Hex-Zeichen klein, je Abschnitt über die kanonische Kodierung aus `src/gemeinsam/wertbaum/` nach Normalisierung. Gültige Zahlen-Strings werden zu Ganzzahlen, alles andere bleibt Text, Eintragslisten werden nach der Kodierung jedes Eintrags sortiert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (`HashingContext` im Web; Abgleich in Story 004 und 005)
**Engine Notes**: `HashingContext` ist älter als der Wissensstand der Engine-Referenz; Verifikation steht in der ADR unter Verification Required (2).

**Control Manifest Rules (this layer)**:
- Required: Lader und Bauwerkzeug nutzen denselben Parser, Kodierer und Abdruck-Code; `regeldaten_version` und die Abdrücke selbst zählen nicht zum Abdruck.
- Forbidden: Darstellungsdaten im Abdruck; ungeordnete Container im Kern.
- Guardrail: `Abdruck.rechnen` nimmt auch ungültigen Inhalt an (Fixture-Helfer `mit_abdruck`).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 14, AC-11, AC-21) und ADR-0004 Abschnitt 3:*

- [x] `Abdruck.rechnen` liefert 64 Hex-Zeichen in Kleinbuchstaben; ein Abschnitt mit `"65"` und derselbe mit `"65.0"` haben denselben Abdruck, ein Abschnitt mit `"65.5"` bleibt Text und hat einen anderen.
- [x] Die Reihenfolge von Einträgen in einer Liste ändert den Abdruck nicht; eine Änderung eines Werts ändert ihn.
- [x] `regeldaten_version` und der Abdruck-Eintrag selbst gehen nicht in den Abdruck ein.
- [x] Der Helfer `mit_abdruck(roh)` in `tests/fixtures/weltdaten/` versieht auch ungültigen Inhalt (etwa `"65.5"`) mit einem gültigen Abdruck, ohne dass der Build beteiligt ist.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 3 und Key Interfaces:*

`class_name Abdruck extends RefCounted`, `static func rechnen(abschnitt_roh: Dictionary) -> String`. Ablauf: normalisieren (Zahlen-String über `Ganzzahl.lesen`, bei `ok` zur Ganzzahl), Einträge je Liste nach ihrer kanonischen Kodierung sortieren, mit dem Kodierer aus `src/gemeinsam/wertbaum/` kodieren, per `HashingContext` SHA-256 bilden, als Hex ausgeben. Der Kodierer gehört dem Epic simulationskern; diese Story nutzt ihn nur über dessen öffentliche Schnittstelle. Bis er vorliegt, bleibt die Story Ready, aber nicht startbar (siehe Dependencies).

---

## Out of Scope

- Story 004 und 005: Abgleich des Abdrucks über Plattformen.
- Story 008: Vergleich im Lader. Story 021: Vergleich im Bauwerkzeug.

---

## Files

- `src/welt/abdruck.gd`
- `tests/fixtures/weltdaten/abdruck_helfer.gd`
- `tests/unit/weltdaten/weltdaten_abdruck_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_abdruck_test.gd` — must exist and pass

**Status**: [x] Created: `tests/unit/weltdaten/weltdaten_abdruck_test.gd` (16 Tests, im Unit-Lauf)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`; `production/epics/simulationskern/story-001-wertbaum-kodierer.md` (Wertbaum-Kodierer `src/gemeinsam/wertbaum/`; Kantenverengung TD 2026-12-14, Sprint 17 V5)
- Unlocks: `production/epics/weltdaten/story-004-verifikation-json-und-hash-headless.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-021-bau-abdruecke-kennungen.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Files**: `src/welt/abdruck.gd` (`class_name Abdruck`), `tests/fixtures/weltdaten/abdruck_helfer.gd` (`class_name AbdruckHelfer`), `tests/unit/weltdaten/weltdaten_abdruck_test.gd`
**Tests**: 17 Fälle grün; gesamte Suite Exit 0 (455 Fälle, 34 Suiten).
**AC-Belege**: AC 1: `test_abdruck_ist_64_hex_zeichen_klein`, `test_abdruck_der_leeren_tabelle_ist_sha256_der_kodierung`, `test_65_und_65_punkt_0_haben_denselben_abdruck`, `test_65_punkt_5_bleibt_text_und_hat_anderen_abdruck`. AC 2: `test_reihenfolge_der_eintraege_aendert_den_abdruck_nicht`, `test_aenderung_eines_werts_aendert_den_abdruck`, `test_fehlender_eintrag_aendert_den_abdruck`. AC 3: `test_version_und_abdruck_zaehlen_nicht`, `test_abschnitt_aus_buendel_ergibt_denselben_abdruck`. AC 4: `test_mit_abdruck_versieht_ungueltigen_inhalt_mit_gueltigem_abdruck`, `test_mit_abdruck_veraendert_die_eingabe_nicht`, `test_mit_abdruck_text_liefert_json_mit_abdruck`.

**Entscheidungen (ADR-0004 §1/§3 lassen sie offen; Story 007/008/021 übernehmen sie; ADR-Nachtrag ausstehend, V2–V7 in Sprint 4)**:
1. **Mantel von `regeldaten.json`**: `{"regeldaten_version": "1", "welt": {"abdruck": "<hex>", "regionen": [...], ...}, "kern": {...}, ...}`. Die Version steht einmal im Bündel (ADR §1: "eine `regeldaten_version` für das Bündel"), jeder Abschnitt trägt seinen eigenen Eintrag `abdruck` als Text auf oberster Ebene des Abschnitts.
2. **Ort des Abdrucks**: im Abschnitt selbst, Schlüssel `abdruck`. `Abdruck.rechnen(abschnitt)` nimmt den Abschnitt als Dictionary und lässt dessen Schlüssel `abdruck` und `regeldaten_version` auf oberster Ebene weg. Dadurch gibt `rechnen` für den Abschnitt aus dem Mantel und für die flache Fixture `M` (Story 002: `regeldaten_version` und `abdruck` neben den Listen) denselben Wert. Die Fixture bleibt unverändert; sie ist kein `welt`-Mantel, sondern der Inhalt des Abschnitts samt Kopf. Story 007/008 lesen den Abschnitt aus dem Mantel und müssen die Fixture bei Bedarf in `{"regeldaten_version", "welt": ...}` verpacken (Mantelhelfer ist nicht Teil dieser Story).
3. **Listenschlüssel im Abschnitt `welt`**: `regionen`, `haefen`, `distanzen`, `schiffsklassen` (wie Fixture `M`), Eintragsfelder nach `WeltSchema.EINTRAEGE` (`region`, `hafen`, `distanz`, `schiffsklasse`).
4. **Sortierung** (im Review korrigiert): nur Listen, die ausschließlich aus Tabellen bestehen (Listen von Einträgen), werden nach der Byte-Kodierung ihrer normalisierten Einträge sortiert, in beliebiger Tiefe. Listen aus Werten behalten ihre Reihenfolge. Die erste Fassung sortierte alle Listen; das hätte Listen mit Bedeutung der Reihenfolge blind gemacht, etwa `takt_stufen_s` (`design/gdd/brennpunkte-und-massnahmen.md` Z. 222: „eine Stufe länger“ ist der vorige Eintrag). Test `test_reihenfolge_einer_liste_aus_werten_aendert_den_abdruck`.
5. **Ungültiger Inhalt**: Fließkomma, Wahrheitswert und `null` werden zu Text `"<Art>Wert"`; Inhalt tiefer als `WertbaumKodierer.MAX_TIEFE` wird zu `"<zu_tief>"`. So wirft `rechnen` nie und liefert für jeden Input einen Abdruck (Guardrail "nimmt auch ungültigen Inhalt an"). `""` kommt nur bei einem Kodierfehler zurück, der mit diesen Regeln nicht eintritt.
6. Helfer `AbdruckHelfer.mit_abdruck(roh: Dictionary)` liefert eine tiefe Kopie mit gesetztem `abdruck`; `mit_abdruck_text(json)` ist die Textvariante für Lader-Tests.

**Widersprüche**: keiner zur ADR; Entscheidung 4 folgt nach der Korrektur dem ADR-Wortlaut „Listen von Einträgen“. `HashingContext` ist nur headless belegt; der Web-Abgleich bleibt Story 004/005.
**Offen**: kein Gerätenachweis nötig; Web-Verifikation in Story 004/005. ADR-0004-Nachtrag für Mantel, Abdruck-Ort und Listenschlüssel.
**Reviewed by**: lead-programmer-Rolle selbst nach SKILL.md (Phasen 3 bis 8 von /code-review, Phasen 1 bis 4 und 7 von /story-done); review_gate nicht gestartet, kein Engine-Helfer. Befund CODE-REVIEW: APPROVED WITH SUGGESTIONS (Suggestion: Entscheidung 4 mit in den ADR-Nachtrag).
**Nachprüfung (unabhängiges Review, 2026-12-13)**: CHANGES REQUIRED, behoben (Sortierung nur für Listen von Tabellen, siehe Entscheidung 4), danach APPROVED WITH SUGGESTIONS. `test_zu_tief_verschachtelt_werfen_nicht` ist deterministisch (kein Zufall, keine Zeit, keine Datei; 3 Einzelläufe grün). Die frühere rote Phase kam aus parallelen Läufen (geteilter `.godot`-Cache beim `--import`), nicht aus dem Test. ADR-Nachtrag ausstehend: Mantel, Ort des Abdrucks (Abschnitt, Schlüssel `abdruck`), Listenschlüssel, Sortierregel.
**Reviewed by**: lead-programmer, unabhängiges Review nach SKILL.md; kein Engine-Helfer.
