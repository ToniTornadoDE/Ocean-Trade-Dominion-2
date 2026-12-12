# Story 020: Bauwerkzeug, Namensschlüssel und Texttabelle

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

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

- [ ] Ein `name_key`, der in der übergebenen Schlüsselmenge fehlt, bricht den Build ab und nennt Eintrag und Schlüssel.
- [ ] Ein fester Text wie `"Hamburg"` (Großbuchstabe) oder `"hafen-hamburg"` statt eines Schlüssels bricht den Build ab; `"hafen.hamburg"` besteht.
- [ ] Eine Änderung nur an der Texttabelle (anderer Text zu gleichem Schlüssel) ändert Abdruck und `regeldaten_version` nicht.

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

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten_bau/weltdaten_bau_namen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`
