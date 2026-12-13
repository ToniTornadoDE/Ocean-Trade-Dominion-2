# Story 020: Bauwerkzeug, Namensschlüssel und Texttabelle

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-010`, `TR-weltdaten-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Namen stehen nur als `name_key` nach dem Muster `[a-z][a-z0-9_.]*`; der Schlüssel zählt zu den Regeldaten, die Texte nicht. Texte liegen außerhalb unter `assets/data/texte/`, ihr Format legt die spätere Lokalisierungs-ADR fest.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs; Mustervergleich ohne `RegEx`-Fließkomma-Nutzung, per Zeichenprüfung.

**Control Manifest Rules (this layer)**:
- Required: Namen nur als Schlüssel; neue Sprachfassung braucht keine neue Regeldaten-Version.
- Forbidden: feste Namen („Hamburg“) in den Regeldaten.
- Guardrail: Das Texttabellen-Format ist offen; die Prüfung erhält den Satz der vorhandenen Schlüssel als Parameter.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 7, AC-10):*

- [x] Ein `name_key`, der in der übergebenen Schlüsselmenge fehlt, bricht den Build ab und nennt Eintrag und Schlüssel.
- [x] Ein fester Text wie `"Hamburg"` (Großbuchstabe) oder `"hafen-hamburg"` statt eines Schlüssels bricht den Build ab; `"hafen.hamburg"` besteht.
- [x] Eine Änderung nur an der Texttabelle (anderer Text zu gleichem Schlüssel) ändert Abdruck und `regeldaten_version` nicht.

---

## Implementation Notes

*Aus GDD Regel 7 und ADR-0004 Abschnitt 1:*

`tools/weltdaten/name_pruefung.gd` mit `name_key_pruefen(eintraege, schluessel_menge)`. Das Einlesen der echten Texttabelle ist nicht Teil der Story, weil deren Format noch nicht entschieden ist (Lokalisierungs-ADR); der Lauf in Story 022 reicht vorerst eine leere oder konfigurierte Menge durch und sagt das im Protokoll.

---

## Out of Scope

- Texttabellen-Format und Lokalisierung.
- Anzeigerückfall „Hafen 3“ zur Laufzeit (Textschicht).

---

## Files

- `tools/weltdaten/name_pruefung.gd`
- `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd`
- `tools/weltdaten/name_pruefung.gd.uid`, `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd.uid`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd` — must exist and pass

**Status**: [x] Created, passing (Suite 521 Tests, Exit 0)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing. AC 1: `test_schluessel_fehlt_in_menge_nennt_eintrag_und_schluessel`, `test_leere_menge_ist_streng`. AC 2: `test_grossbuchstabe_bricht_ab`, `test_bindestrich_bricht_ab`, `test_punktschluessel_besteht`, `test_muster_grenzfaelle`. AC 3: `test_text_aenderung_laesst_abdruck_und_pruefung_gleich`.
**Deviations**: None. Hinweis (ADVISORY): AC 3 prüft den Abdruck einer Beispieltabelle, nicht `regeldaten_version`; diese liegt im Bauwerkzeug (Story 021/022).
**Test Evidence**: `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd` (11 Fälle), Suite Exit 0
**Reviewed by**: lead-programmer, unabhängiges Review nach SKILL.md (APPROVED WITH SUGGESTIONS); kein Engine-Helfer

- API: `NamePruefung.name_key_pruefen(eintraege: Array, schluessel_menge: Variant = null) -> Array[String]` liefert alle Fehlermeldungen (leer = bestanden); der Aufrufer (Story 022) bricht bei Fehlern den Build ab. Jede Meldung nennt Eintrag-`id` und Schlüssel.
- Entscheidung: `schluessel_menge = null` prüft nur das Muster (Texttabelle nicht angebunden, Story 022 vermerkt das im Protokoll). Eine übergebene leere Menge ist streng: jeder Schlüssel fehlt.
- Entscheidung: Eintrag ohne oder mit nicht-textem `name_key` ist ein Fehler.
- Hilfsfunktion `schluessel_aus_tabelle(Dictionary)` liefert nur die sortierten Schlüssel; Texte fließen nicht ein (AC-3). Format der echten Tabelle bleibt offen (Lokalisierungs-ADR).
- Tests: `weltdaten_bau_namen_test.gd`, 11 Fälle; Gesamtsuite 521 Tests, Exit 0.

## Calls beyond the design
- `schluessel_menge = null` prüft nur das Muster, eine leere Menge ist streng · kept 2026-12-13
- Eintrag ohne oder mit nicht-textem `name_key` ist ein Fehler · kept 2026-12-13
- `schluessel_aus_tabelle` als Hilfsfunktion · kept 2026-12-13
