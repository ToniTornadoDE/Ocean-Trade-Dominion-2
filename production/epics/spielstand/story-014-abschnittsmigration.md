# Story 014: Ladepipeline Schritt 5 — Abschnitte prüfen und migrieren

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-009`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9 Schritt 5)
**ADR Decision Summary**: Abschnitte werden auf einer Kopie Version für Version migriert (`n → n+1`); eine neuere Version oder ein unbekannter Schlüssel meldet „Bitte aktualisieren“; ein fehlender Systemabschnitt lädt nur mit ausdrücklich vorgesehener Migration. Scheitert ein Abschnitt, scheitert das ganze Laden.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kopieren mit `duplicate(true)`; Migrationen ändern nie den Zustand der Quelle.

**Control Manifest Rules (Foundation)**:
- Required: Migrationen laufen auf einer Kopie; ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern.
- Required: Fehlt der Abschnitt eines Fachsystems, legt das System seinen Startzustand nur an, wenn seine Migration das ausdrücklich vorsieht.
- Forbidden: Nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-23** GIVEN ein Platz mit `alpha` Version 1, mit `alpha` Version 3, ohne `beta` mit beziehungsweise ohne vorgesehene Migration, ohne `messung`, ohne `logbuch`, ohne Eintrag `prognose` in `verwaltung` oder mit dem unbekannten Schlüssel `gamma`, WHEN geladen wird, THEN läuft die Migration 1→2 von `alpha` genau einmal; `alpha` Version 3 und `gamma` ergeben „Bitte aktualisieren“; `beta` fehlt mit vorgesehener Migration: Laden mit dem Startzustand von `beta`; `beta` fehlt ohne Migration: Laden scheitert; `messung`, `logbuch` und `prognose` fehlen: Laden mit leerem Wert beziehungsweise leerer Ablage. In jedem Fall des Scheiterns ist kein System teilweise geladen.

---

## Implementation Notes

- Die Eigenabschnitte `messung` und `logbuch` laufen über `EigenabschnittQuelle.migrieren` und `leer` (Story 009), nicht über den Kern.
- Der Weg zum Kern (`abschnitt_lesen` auf Kopie, ADR-0005 §2) wird erst in Story 030 verdrahtet; hier laufen Stub-Systeme.
- Das Journal wird in diesem Schritt noch nicht angewendet (Schritt 6, Wirkung erst ab Schritt 11).

---

## Out of Scope

- Story 015: Formatmigration (zuerst, vor allen Abschnitten).
- Story 030: Übernahme durch den Kern.

---

## Files

- `src/spielstand/lade_pipeline.gd`
- `src/spielstand/abschnitt_migration.gd`
- `tests/integration/spielstand/spielstand_abschnittsmigration_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_abschnittsmigration_test.gd` — must exist and pass

**Status**: [x] Erstellt, 12 Tests grün; Suite `bash tools/ci/run-tests.sh` Exit 0 (886 Tests)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-009-eigenabschnitte.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`
- Unlocks: Story 015, 030

---

## Completion Notes

**Abgeschlossen**: 2026-12-13. AC-23 durch 12 Tests in `spielstand_abschnittsmigration_test.gd` belegt (alpha v1 einmal, v3, gamma, beta mit/ohne Migration, messung, logbuch, prognose fehlend; zusätzlich messung/prognose zu neu, kein Schreibzugriff, Platz bytegleich).

**Eigene Entscheidungen** (ADR-Lücken):
- `AbschnittMigration.Fachabschnitt` ist der Stub-Port für Fachsysteme (Version, `migrieren`, `startzustand_vorgesehen(schema)`, `startzustand`); Story 030 ersetzt ihn durch den Kern.
- `LadePipeline.abschnitte_setzen(...)` schaltet Schritt 5 ein; ohne Aufruf endet die Pipeline wie in Story 010. Neue Status `BITTE_AKTUALISIEREN`, `MIGRATION_GESCHEITERT` hinten am Enum; `Ergebnis.migration` trägt Werte (nur bei OK) und den scheiternden Schlüssel.
- Eintrag `prognose` in `verwaltung` ist `{"version", "inhalt"}`, Quelle unter dem Schlüssel `prognose`; im Ergebnis steht der migrierte Inhalt. Fehlt `verwaltung` ganz, wird es mit leerer Prognose angelegt.
- `log` wird unverändert durchgereicht (keine Version geprüft).
- `spielstand.gd` nicht angefasst.

**Offen**: Formatmigration (Story 015) fehlt; Zerlegen liest nur Formatversion 1. Kein iPhone-Nachweis nötig.

**Unabhängiges Review 2026-12-13 (lead-programmer)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. AC-23 belegt (12 Tests, Suite 891 grün). Form `{"version","inhalt"}` der Prognose: Eingang wird geprüft (`abschnitt_migration.gd` `_verwaltung`), Ausgang trägt nur den migrierten Inhalt (GDD spielstand Regel 6: „Inhalt der Ablage“), also bewusst ohne Hülle. Nichts wird teilweise geladen: bei jedem Scheitern bleibt `Ergebnis.abschnitte` leer und `LadePipeline` setzt `platz` nicht.
Hinweise (ADVISORY, offen): (1) Die Version des Abschnitts `verwaltung` selbst wird nicht gegen den Build geprüft (ADR-0002 §8: jeder Abschnitt); fehlt ein Versionsgeber bis Story 030. (2) Unbekannte Schlüssel innerhalb von `verwaltung` werden unverändert durchgereicht. (3) `LadePipeline` zählt Auftrags-IDs noch mit eigenem Zähler (siehe Story 013).
