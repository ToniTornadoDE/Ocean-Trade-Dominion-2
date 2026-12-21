# Story 001: Abschnitt `messung` v1 und `MessungQuelle`

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 983800c3)

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 8 und 13, Formel `messung_groesse`, Edge Case „höhere Version“)
**Requirement**: `TR-messung-004`, `TR-messung-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §15); ADR-0005: Fachsystem-Modulvertrag (§7)
**ADR Decision Summary**: `messung` ist ein Eigenabschnitt außerhalb der Prüfsumme des Simulationszustands, aber in der Datenprüfsumme. Die Test-Messung implementiert `EigenabschnittQuelle`; der Spielstand zieht den Wert am Ereignisrand. Eine höhere Abschnittsversion als im Build heißt „Bitte aktualisieren“, eine kleinere migriert.
**ADR Version**: ADR-0002 2026-12-20; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `EigenabschnittQuelle` ist `@abstract` (4.5); Überschreibungen typisiert und mit explizitem `return` in jedem Pfad (4.7).

**Control Manifest Rules (this layer)**:
- Required: Eigenabschnitte gehen nie über `SpeicherPort` oder Kern; der Spielstand zieht `wert_lesen()` am Ereignisrand (Foundation, Eigenabschnitte).
- Required: `migrieren`, `leer` und `neue_welt_wert` ändern keinen Zustand der Quelle.
- Forbidden: Kein Fachsystem meldet den Schlüssel `messung` an (Core, ADR-0005 §7).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-9** (Regel 8) GIVEN zwei Plätze, die sich nur in `messung` unterscheiden, WHEN beide geschrieben werden, THEN sind ihre Prüfsummen des Simulationszustands gleich und ihre Datenprüfsummen verschieden.
- [ ] **AC-13** (Formel `messung_groesse`, Grenze) GIVEN volle Listen (512 und 512), 16 Build-Kennungen zu je 32 Byte und 16 Weltwechsel, WHEN `messung` kodiert wird, THEN ist er höchstens 14 072 Byte groß.
- [ ] **TR-messung-011** (Edge Case „höhere Version“) Trägt `messung` beim Laden eine höhere Version als der Build, scheitert das Laden mit „Bitte aktualisieren“; bei kleinerer Version laufen die Migrationen der Messung.

---

## Implementation Notes

*Derived from ADR-0002 §8, §15 and ADR-0005 §7:*

- Datenmodell `MessungStand` (Kopf: `start_utc_s`, `start_offset_min`, `person`, `letzte_id`, Build-Liste, Weltwechsel, vier Zähler `*_verworfen`; Listen der Besuchs- und Eingriffssätze) und `MessungQuelle extends EigenabschnittQuelle` mit `schluessel()` = `&"messung"`, `version()` = 1.
- Wertbaum nur aus Ganzzahlen, Texten, Listen und Tabellen: kein `bool`, kein `float` (der Wertbaum lehnt beide ab; vgl. Fix `fe1abca8`). Flags wie `vollstaendig` als 0/1.
- `leer()` liefert die leere Messung; `neue_welt_wert()` liefert den Wert für die neue Welt (Weltwechsel trägt Story 008) und ändert keinen Zustand.
- „Bitte aktualisieren“ entsteht schon in `AbschnittMigration` über die Quellen-Version (Spielstand Regel 12); hier nur belegen, nicht nachbauen.
- Größe aus dem kodierten Wertbaum messen; Grenze 14 072 B aus der Formel, nicht als Testkonstante raten: Listen- und Build-Grenzen kommen aus der Klasse B (Story 002).

---

## Out of Scope

- Story 002: Klasse-B-Schalter und Aus-Zustand.
- Story 003/004/005: Inhalte der Sätze.
- Story 007: Anmeldung der Quelle im Host.

---

## Files

- `src/systeme/messung/messung_stand.gd` (neu)
- `src/systeme/messung/messung_quelle.gd` (neu)
- `tests/unit/messung/messung_abschnitt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_abschnitt_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/messung/story-002-klasse-b-schalter-und-aus-zustand.md`, `production/epics/messung/story-003-besuchssatz-und-teststart.md`, `production/epics/messung/story-010-lwme-text-bauen.md`

## Completion Notes (2026-12-22)

- Gepackter Byte-Block (Little Endian, kein bool, kein float) statt Wertbaum-Felder: Kopf 40 B fest, Kopf höchstens 760 B, Block höchstens genau 14 072 B (AC-13).
- Gemessen wird `wert.size()` des Blocks; der Wertbaum-Rahmen (9 B) zählt nicht mit, wie beim Logbuch-Abschnitt.
- Migration: Es gibt keine Version unter v1; der Weg „kleinere Version“ ist nur über die Ladepipeline mit Version 0 → MIGRATION_GESCHEITERT belegt.
- Innere Klassen heißen `BesuchsSatz` und `EingriffsSatz` (die globale Klasse `Besuch` aus `src/kern/` kollidiert sonst).
- Tests: `tests/unit/messung/messung_abschnitt_test.gd` 14 Fälle grün.
