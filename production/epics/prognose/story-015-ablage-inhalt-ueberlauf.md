# Story 015: Ablage – Inhalt, Überlauf und Größe

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 13; Formel `ablage_groesse`; AC-35, AC-36, AC-37; Fixtures `P0-128`, `ablage_voll_128`)
**Requirement**: `TR-prognose-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Je Eingriffs-ID hält die Ablage Kommandoart, `delta` und `erl(Basis)` je erreichtem Messpunkt, die Stufe des spätesten Messpunkts, „lohnt ab“ und die Flags „eigener Nachweis“, „vollständig“ und „ungültig“. Sie wächst mit jedem Messpunkt. Beim Überlauf von `ablage_max` fällt zuerst der älteste Eintrag ohne eigenen Nachweis weg, danach der älteste überhaupt. Binär ist ein Eintrag 89 Byte groß.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, Ablage `prognose`; Implementation Guidelines); ADR-0005: Fachsystem-Modulvertrag (§7, Nachweis liest die Ablage)
**ADR Decision Summary**: Ergebnisse gehen in die Ablage `prognose` in den Verwaltungsdaten, außerhalb der Prüfsumme; der Nachweis liest sie beim Fertigstellen je Eingriffs-ID ohne eigene Kopie.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Godot-JSON liest Zahlen als Fließkomma; alle Werte liegen unter 2^53, Rundlauf bitgleich prüfen (ADR-0004).

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse in die Ablage `prognose` (Verwaltungsdaten).
- Forbidden: Prognose-Forks werden nie gespeichert.

---

## Acceptance Criteria

- [x] **AC-1 Inhalt (GDD AC-35).** Bei Abschluss 9 enthält Eintrag 9 nach jedem Messpunkt die Kommandoart, `delta` und `erl(Basis)` je erreichtem Messpunkt, die Stufe des spätesten Messpunkts, `lohnt_ab` sowie die Flags „eigener Nachweis“ und „vollständig“; er wächst um genau 1 Messpunkt je Messpunkt.
- [x] **AC-2 Überlauf (GDD AC-36).** Mit `P0-128` und der Ablage `ablage_voll_128` (gemischte Flags) fällt bei Eintrag 129 und allen weiteren zuerst jeweils der älteste Eintrag ohne eigenen Nachweis weg, danach der älteste überhaupt; die Anzahl bleibt 128.
- [x] **AC-3 Größe (GDD AC-37).** Ein vollständiger Eintrag ist binär kodiert 89 Byte groß; 256 Einträge ergeben 22 784 Byte. Alle Zahlen in der JSON-Fassung liegen unter 2^53 und sind nach dem Rundlauf bitgleich.

---

## Implementation Notes

- `eintrag_byte = 4 + 5 · 1 + 5 · 8 + 5 · 8 = 89` (Eingriffs-ID; Art, erreicht, stufe_idx, Index von lohnt_ab, Flags; delta und erl je Messpunkt).
- Fixtures `P0-128` und `ablage_voll_128` unter `tests/fixtures/prognose/`.

---

## Out of Scope

- Story 016: Sichern und Laden über den Spielstand (GDD AC-38)
- Story 018: Flag „ungültig“ (GDD AC-41)

---

## Files

- `src/systeme/prognose/prognose_ablage.gd` (neu)
- `tests/fixtures/prognose/prognose_ablage_voll_128.gd` (neu; `P0-128` liegt als `ABLAGE_MAX_128` in `prognose_p0.gd`)
- `tests/unit/prognose/prognose_ablage_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_ablage_test.gd` — must exist and pass

**Status**: [x] `tests/unit/prognose/prognose_ablage_test.gd`, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-002-stellschrauben-klasse-b.md`, `production/epics/prognose/story-006-lohnt-ab-und-lesesicht.md`
- Unlocks: `production/epics/prognose/story-016-ablage-im-spielstand.md`

---

## Completion Notes

- `PrognoseAblage` (RefCounted, innere Klasse `Eintrag`): `anlegen`, `messpunkt_anfuegen`, `vollstaendig_setzen`, `ungueltig_setzen` (nur Feld und Kodierung, Bedeutung Story 018), `zu_bytes` (89 Byte je Eintrag, feste 5 Messpunkt-Plätze), `zu_liste`/`eintrag_aus_dictionary` (JSON-Rundlauf, Ganzzahlen unter 2^53). Art ist die Kommandoart-Nummer (1 Byte), nicht der Name; der Aufrufer bildet sie über `kommandoart_nummern` ab.
- Anbindung an `Prognose` (Eintrag beim Bestätigen anlegen, Messpunkte anhängen) und Sichern/Laden sind nicht Teil dieser Story (016 und Folge-Stories); `prognose.gd` blieb unberührt (Bahn E).
- Review-Nachtrag: `lohnt_ab_idx` ist an die Zahl erreichter Messpunkte gebunden (GDD `lohnt_ab`: j* < r, also 0-basierter Index < r nach dem Anfügen). `eintrag()` und `eintraege()` liefern Kopien. `ablage_max` wird in `_init` auf die Spanne aus `WeltSchema.PROGNOSE_STELLSCHRAUBEN` (128 bis 512) begrenzt. Die Bytes prüft ein Decoder im Test; einen Produktions-Decoder braucht erst Story 016.
- Offen für Story 016: `eintrag_aus_dictionary` prüft Typen der Felder (Wahrheitswerte, Zahlen) nicht; beim Laden aus fremdem JSON ergänzen.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE mit fünf ADVISORY-Befunden; behoben (lohnt_ab-Index, Kopien, Spanne von ablage_max, Doc-Kommentare, Bytes-Test). prognose_ablage_test 12/12 grün; tests/unit/prognose und tests/integration/prognose grün; volle Suite davor 3962 Fälle, 0 Fehler, 0 Failures.
