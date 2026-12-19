# Story 002: Ladeprüfung des Abschnitts `identitaet`

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Edge Cases „Laden und Versionen“; AC-11)
**Requirement**: `TR-identitaet-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein geladener Platz ohne Abschnitt `identitaet` lässt das Laden scheitern; für `identitaet` gibt es keine Migration und keinen Startzustand beim Laden. Ein leerer Name oder ein Name mit mehr als 32 Codepunkten (Obergrenze der Spanne von `name_max`) gilt als beschädigt. Die Prüfung ist bewusst lockerer als beim Gründen: Ein Name über einem später gesenkten `name_max` oder gleich einem später geänderten `ki_name` lädt.

**ADR Governing Implementation**: ADR-0005 §2 (`abschnitt_lesen` auf einer Kopie, `false` lässt das ganze Laden scheitern); ADR-0002 §8, §9 Schritt 5 (Abschnitt fehlt ohne vorgesehenen Startzustand: `MIGRATION_GESCHEITERT`)
**ADR Decision Summary**: Jeder Abschnitt liest auf einer Kopie und liefert bei Scheitern `false`; die Ladefolge bricht dann ab. Ein fehlender Abschnitt ohne vorgesehenen Startzustand endet in Schritt 5 als „Migration gescheitert“.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-16 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `String.length()` zählt Codepunkte (UTF-32), keine Grapheme. Der gespeicherte Name ist schon NFC (Gründung über `name_normalisiert`), deshalb braucht die Ladeprüfung kein `UnicodeNamen`. Jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

**Control Manifest Rules (Core)**:
- Required: `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück; ein scheiternder Abschnitt lässt das ganze Laden scheitern.
- Forbidden: keine stille Reparatur eines beschädigten Abschnitts (kein Vorgabename).
- Guardrail: keiner über die Ladefolge hinaus.

---

## Acceptance Criteria

*Aus GDD AC-11 und Edge Cases „Laden und Versionen“:*

- [ ] **AC-1 Abschnitt fehlt.** Ein Platz im Fake-Speicher ohne Abschnitt `identitaet` endet beim Laden mit `MIGRATION_GESCHEITERT` (Schritt 5); `identitaet` meldet keinen vorgesehenen Startzustand für das Laden.
- [ ] **AC-2 Name beschädigt.** `abschnitt_lesen` liefert `false` für einen leeren Namen und für einen Namen mit 33 Codepunkten; der Zustand des Systems bleibt unverändert, und das Laden scheitert.
- [ ] **AC-3 Locker beim Laden.** Ein Name mit 30 Codepunkten (über `name_max` 24) lädt; ebenso ein Name, der einem `ki_name` gleicht. Die Lesesicht liefert ihn danach unverändert.

---

## Implementation Notes

- Prüfung in `Identitaet.abschnitt_lesen` nach dem Lesen der drei Felder, vor dem Übernehmen: `name.is_empty()` oder `name.length() > 32` liefert `false`. Die 32 ist die Obergrenze der Spanne von `name_max` (GDD Formulas), keine Stellschraube; als benannte Konstante im System führen.
- Für AC-1 prüfen, dass der allgemeine Weg in `src/spielstand/abschnitt_migration.gd` (`startzustand_vorgesehen`) für `identitaet` `false` liefert; ein eigener Code ist nur nötig, wenn das nicht schon so ist.
- Keine Migration für `identitaet` (Entscheidung des Nutzers laut GDD).

---

## Out of Scope

- Story 003: Ladeprüfung von `hausfarben` und `name_max` in den Daten.
- Story 005: Heimathafen über Regeldaten-Versionen (GDD AC-8).

---

## Files

- `src/systeme/identitaet/identitaet.gd` (Prüfung in `abschnitt_lesen`)
- `tests/unit/identitaet/identitaet_ladepruefung_test.gd` (neu)

Hinweis: Das GDD nennt `tests/unit/reederei_identitaet/`; der Code nutzt seit story-001 `tests/unit/identitaet/`. Dieser Pfad gilt.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/identitaet_ladepruefung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: None
