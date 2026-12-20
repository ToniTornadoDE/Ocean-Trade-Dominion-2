# Story 017: Speichern, Laden und Migration des Abschnitts `ki`

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 11; Edge Case „Spielstand ohne Schlüssel `ki`“; AC-43 Z.530)
**Requirement**: `TR-ki-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Abschnitt `ki` v1 hält nur `grundsatz_seit` je Besitzer und gehört zur Prüfsumme. Fehlt der Schlüssel, setzt die Migration den Startzustand (0); fehlt der Welt auch das KI-Konto, bleibt sie ohne KI. Eine KI wird nie nachträglich angelegt. Format und Rundlauf stehen seit story-001; hier geht es um den Lauf über Speichern und Laden hinweg und um die Migration.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 fehlender Abschnitt mit vorgesehener Migration)
**ADR Decision Summary**: Ein fehlender Abschnitt mit vorgesehener Migration wird beim Laden auf den Startzustand gesetzt; Abschnitte gehören zur Prüfsumme.
**ADR Version**: ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Speichern über den Fake-Speicher (ADR-0008); Format `LWSS`; keine Engine-Serialisierung (`var_to_bytes`) für Abschnitte.

**Control Manifest Rules (Core Layer)**:
- Forbidden: nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt — Z.414.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-43 (a)** (Z.530) GIVEN den Lauf aus AC-20, WHEN er bei +60 000 gespeichert, geladen und fortgesetzt wird, THEN enthält der Schlüssel `ki` v1 `grundsatz_seit` (Bei Stau 1 794 121 200, Beim Laden 0), die Rücknahme kommt genau bei +111 600 und P ist gleich wie im ungeteilten Lauf.
- [ ] **AC-43 (b)** (Z.530) GIVEN denselben Spielstand ohne Schlüssel `ki`, WHEN er geladen wird, THEN setzt die Migration 0, und schon der erste Zug nach dem Laden nimmt `kurz_laden` zurück.
- [ ] **AC-43 (c)** (Z.530) GIVEN eine Welt ohne KI-Konto, WHEN der Kern 24 h rechnet, THEN wird kein `ki_zug` geplant und kein Besitzer 2 entsteht.

---

## Implementation Notes

- Migrationseintrag „fehlender Abschnitt `ki` → Startzustand“ im Spielstand-Lader (`src/spielstand/abschnitt_migration.gd`).
- „Ohne KI-Konto“: die Hülle aus story-001 nimmt die Besitzerliste der Gründung; leere Liste → kein Ereignis.

---

## Out of Scope

- Rundlauf und Format v1 (story-001, erledigt).

---

## Files

- `src/spielstand/abschnitt_migration.gd` (ändern: Migration `ki`)
- `src/systeme/ki/ki_reederei.gd` (ändern, falls nötig: keine Planung ohne KI-Besitzer)
- `tests/integration/ki/ki_speichern_laden_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/ki/ki_speichern_laden_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-010-s5-takt-s2-grundsaetze-s3-kai.md`, `production/epics/ki/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`
- Unlocks: `production/epics/ki/story-018-budget-ki-zug-us-und-aufrufgrenzen.md`
