# Story 007: Namensformeln `name_live`, `name_normalisiert`, `name_gueltig`

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Formulas; Regel 3; Edge Cases Einfügen, nur Satzzeichen, Apostroph; AC-2, AC-3, AC-4, AC-22)
**Requirement**: `TR-identitaet-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die drei Formeln laufen nur auf dem Gründungsblatt und berühren den Zustand nicht; nur ihr Ergebnis, der Name, wird einmal geschrieben. Sie sind reine Funktionen über `UnicodeNamen`, mit `name_max` und der Liste der KI-Namen als Eingabe.

**ADR Governing Implementation**: ADR-0011 (Entscheidungen 1, 5, 6)
**ADR Decision Summary**: Länge und Vergleich nur über `UnicodeNamen`; KI-Namen werden beim Laden einmal in `vergleichsform` gebracht, und Daten mit KI-Namen außerhalb NFC werden abgewiesen; `’` und `'` gelten beim Vergleich als gleich, gespeichert wird die Eingabe.
**ADR Version**: 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-APIs.

**Control Manifest Rules (Core)**:
- Required: Namensvergleich und -länge nur über `UnicodeNamen`; KI-Namen beim Laden einmal in `vergleichsform`.
- Forbidden: Nie `TextServer.string_to_lower`; die Vergleichsform landet nie im Zustand.
- Guardrail: je Tastendruck ein Durchlauf über höchstens 32 Codepunkte.

---

## Acceptance Criteria

- [ ] **AC-1 `name_live` (GDD AC-2).** Mit `name_max` 24: "" + Leerzeichen → ""; "Nordlicht" + Leerzeichen → "Nordlicht "; "Nordlicht " + Leerzeichen → "Nordlicht "; "A" + 🚢 → "A"; "A" + Zeilenumbruch → "A"; "A" + „Ж“ → "A"; "A" + „ł“ → "Ał"; 24 Zeichen + „x“ → unverändert; 30 eingefügte „a“ (Zeichen für Zeichen) → 24 „a“.
- [ ] **AC-2 `name_normalisiert` (GDD AC-3).** "Nordlicht " → "Nordlicht" (Länge 9); „e“ + U+0301 → „é“ (Länge 1).
- [ ] **AC-3 `name_gueltig` (GDD AC-4, AC-22 erster Teil).** Mit KI-Namen [„Südkreuz“]: falsch für "", "---", „SÜDKREUZ“, „südkreuz“; wahr für „Müller & Söhne“ und einen Namen mit genau 24 Zeichen; mit `name_max` 16 falsch für 17 Zeichen. Mit KI-Namen [„Nordlicht's“] falsch für „Nordlicht’s“ und „NORDLICHT’S“. Ohne KI-Namen (leere Liste) entfällt nur die Gleichheitsprüfung.
- [ ] **AC-4 Hinweis-Reihenfolge (Regel 4).** Eine Funktion liefert für einen ungültigen Namen genau einen Grund in der Reihenfolge leer → ohne Buchstabe oder Ziffer → gleich KI-Name; für einen gültigen keinen.

---

## Implementation Notes

- Reines Modul `src/systeme/identitaet/namensregeln.gd` (statisch), Eingaben `name_max: int` und `ki_vergleichsformen: PackedStringArray`; keine Daten aus globalem Zustand.
- **`ki_name` existiert noch nicht** (weder in den Regeldaten noch in `src/`; Klasse B laut KI-Reederei-GDD). Diese Story injiziert die Liste; der Datenanschluss mit NFC-Prüfung beim Laden (ADR-0011 §5) folgt, sobald das Epic KI-Reederei `ki_name` liefert. Das GDD nennt die Abhängigkeit weich: ohne `ki_name` entfällt die Gleichheitsprüfung.
- `erlaubt(z)` zählt Buchstaben und Ziffern für „mindestens ein Buchstabe oder eine Ziffer“ im Sinne des Vorrats, Satzzeichen und Akzente allein zählen nicht.

---

## Out of Scope

- Story 008: Anwendung der Formeln im Zustand des Blatts (Zähler, Hinweis nach dem ersten Antippen, Sperre des Knopfs).

---

## Files

- `src/systeme/identitaet/namensregeln.gd` (neu)
- `tests/unit/identitaet/namensregeln_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/namensregeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-006-unicode-namen-modul-und-tabellen.md`, `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`
- Wartet auf (ohne Story, nicht blockierend): `ki_name` als Klasse-B-Wert aus dem Epic KI-Reederei
- Unlocks: Story 008
