# Story 005: Datenmodell: Kai-Paar, Anfrage und Grundsätze

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 1, 2, 7, 17; AC-16 Schlusssatz, AC-32 Teil Kopie)
**Requirement**: `TR-engpass-001`, `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Zustandsklassen: je (Besitzer, Hafen) ein Eintrag mit `kais` (nur bei Abweichung von `start_kais`), `belegt`, Warteschlange (Anfrage mit `schiff`, `quelle`, `anfrage_t`) und `stau_seit` (`KEINE` oder Sekunde); je Besitzer die drei Grundsätze `am_kai`, `beim_laden`, `bei_stau`. Dazu die Kopie für den Fork. Die Klassen halten Werte, keine Regeln.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2)
**ADR Decision Summary**: Jedes System hält seinen Zustand im eigenen Abschnitt, kopiert ihn tief für den Fork und hält Abgeleitetes nie darin.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Seit 4.7 läuft der Setter eines Packed-Arrays beim Schreiben eines Elements nicht mehr; Zustand wird nie über einen Setter beobachtet. `duplicate(true)` bei Array und Dictionary.

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` liefert eine tiefe Kopie; Listen von Stammobjekten liegen nach `quelle`
- Forbidden: Zustand in Packed-Arrays über einen Setter beobachten; Fließkomma
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-16 (Teil Standard)** GIVEN ein neuer Besitzer, WHEN seine Grundsätze gelesen werden, THEN sind sie `zuerst_da`, `aelteste` und `voll_laden`.
- [x] GIVEN ein Zustand mit einer Abweichung `kais`, `belegt` 2, zwei Wartenden und `stau_seit`, WHEN `kopieren()` ruft und danach das Original verändert wird, THEN bleibt die Kopie unverändert, und eine Änderung der Kopie lässt das Original unverändert.
- [x] GIVEN eine Anfrage, WHEN sie angelegt wird, THEN trägt sie `anfrage_t`, `quelle` und die Kennung des Schiffs als `int`; Warteschlange und Zähler sind ohne Fließkomma.

---

## Implementation Notes

- Klassen: `EngpassPaar`, `EngpassAnfrage`, `EngpassGrundsaetze` (je `RefCounted`). Der Wertebereich einer Wahl steht als benannte Konstanten (`zuerst_da`, `dichter_takt`, `wenig_arbeit`; `aelteste`, `direkt`, `wertvoll`; `voll_laden`, `kurz_laden`); gespeichert wird der Name, nie eine Nummer.
- Die Warteschlange speichert keine Reihenfolge der Zuweisung (Regel 8); sie ist eine Menge, aufsteigend nach `quelle` gehalten (Story 006).
- Besitzer 0 (Welt) hat keinen Eintrag und keine Grundsätze. Besitzer 1 bis 255 sind gültig.
- Ein Paar ohne Schiffe hat keinen Eintrag im Zustand (Story 007).

---

## Out of Scope

- Story 006: Schreiben und Lesen
- Story 007 bis 010: Lesen der Kaikapazität und die Aufrufe

---

## Files

- `src/systeme/engpass/engpass_zustand.gd`
- `tests/unit/engpass/engpass_zustand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_zustand_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_zustand_test.gd`, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/engpass/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`

---

## Completion Notes

**Completed**: 2026-12-14 (Sprint 14, S14-08)

- Die drei Klassen liegen als innere Klassen `EngpassZustand.EngpassPaar`, `EngpassAnfrage`, `EngpassGrundsaetze` in `engpass_zustand.gd` (nur diese Datei ist in Files vorgesehen). Äußere Klasse `EngpassZustand` hält Paare und Grundsätze, `kopieren()` ist tief.
- `KEINE = -1` für `stau_seit` und für `kais` ohne Abweichung (wie `LadeRegeln.KEINE`). Wertebereich als `AM_KAI_WAHLEN`, `BEIM_LADEN_WAHLEN`, `BEI_STAU_WAHLEN` (StringName, erste Wahl ist Standard).
- `grundsaetze(besitzer)` legt bei Bedarf Standardwerte an; Besitzer 0 und über 255 liefern `null`; `paar_setzen` ignoriert ungültige Besitzer.
- AC-16 Standard: `test_ac16_standard_grundsaetze`; Kopie: `test_kopie_original_aendern`, `test_kopie_kopie_aendern`; Ganzzahl: `test_anfrage_felder_ganzzahlig`.
- Offen: Gesamtsuite wegen fremder Bahnen rot (liniennetz abfahrt_erfolgt, Architektur-Scan wegen `tags` in fracht `nachfrage_wandel.gd`).
