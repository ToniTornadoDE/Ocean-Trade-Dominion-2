# Story 008: Besuchsgrenze `gesehen_bis_s`, `neu_ab_s` und Kassenstände

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 18a, Formulas F7 Variablen der Besuchsgrenze)
**Requirement**: `TR-zeitraffer-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

„Seit dem letzten Besuch“ heißt immer: nach `neu_ab_s`. Die Story schreibt die vier Werte der Besuchsgrenze im Abschnitt `logbuch` fort und bietet `neu_ab_s` und `kasse_neu_ab` als Lesung für die Entscheidungs-Oberfläche an (Saldo seit letztem Besuch = `kasse` − `kasse_neu_ab`). `kasse` von Besitzer 1 kommt aus der Lesesicht von Wirtschaft und Abrechnung.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15); ADR-0005: Fachsystem-Modulvertrag (§7, Zeile Zeitraffer: Lesesicht Wirtschaft `kasse_neu_ab`)
**ADR Decision Summary**: `logbuch` ist Darstellung, kein Simulationszustand; die Quelle setzt ihre Werte sofort im eigenen Speicher, gesichert mit dem nächsten Platz. Der Zeitraffer liest die Lesesicht von Wirtschaft über `LesesichtPort`, nie über das Register.
**ADR Version**: ADR-0002 2026-12-20; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff API; reine Logik gegen Doubles.

**Control Manifest Rules (this layer)**:
- Required: Die Darstellung liest nur über `LesesichtPort`, nie über das `LesesichtRegister`.
- Required: Eigenabschnitte setzen ihre Werte sofort im eigenen Speicher.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-38** (Regel 18a, Blocker 3 des Reviews) GIVEN `gesehen_bis_s` = G und ein Besuch mit Rückkehr-Ansicht bis Zielzeit Z, THEN gilt nach dem Öffnen `neu_ab_s` = G, beim Erscheinen der Rückkehr-Ansicht `gesehen_bis_s` = Z, und nach jedem Sichern in Ruhe ist `gesehen_bis_s` die aktuelle Spielzeit. Bei jedem Setzen von `gesehen_bis_s` ist `kasse_gesehen` die `kasse` von Besitzer 1 in diesem Moment, und nach dem Öffnen gilt `kasse_neu_ab` = `kasse_gesehen` vor dem Öffnen. GIVEN ein Lauf, THEN ändert sich `gesehen_bis_s` bis zur Rückkehr-Ansicht nicht. GIVEN ein Spielstand ohne Abschnitt `logbuch`, THEN gilt `gesehen_bis_s` = `neu_ab_s` = `t0`, und `kasse_gesehen` und `kasse_neu_ab` fehlen.

---

## Implementation Notes

*Derived from GDD Regel 18a:*

- Bei „Öffnen“, vor dem Lauf: `neu_ab_s` := `gesehen_bis_s`, `kasse_neu_ab` := `kasse_gesehen`. Bis zum nächsten „Öffnen“ unverändert.
- „Rückkehr-Ansicht erscheint“ = Halbblatt sichtbar oder, ohne Halbblatt, Ende der Einsetz-Folge: `gesehen_bis_s` := Zielzeit, `kasse_gesehen` := `kasse` (Besitzer 1).
- In Ruhe und Logbuch bei jedem Sichern des Spielstands: `gesehen_bis_s` := aktuelle Spielzeit, `kasse_gesehen` mit. In Lauf, Warten, Aufholen, Einsetzen still. Den Zeitpunkt „Sichern“ erfährt die Quelle über `wert_lesen()` beim Platzschreiben; dort fortschreiben, wenn der Zustand Ruhe oder Logbuch ist.
- `zuletzt_aktiv` bestimmt nur den Besuchsbeginn, nicht diese Grenze.
- Lesungen `neu_ab_s()` und `kasse_neu_ab()` (fehlend unterscheidbar von 0) als öffentliche, dokumentierte Methoden für die EO.

---

## Out of Scope

- Story 006: Sichtbarkeit und abgebrochener Besuch (AC-28).
- Story 014: Kopf „Seit …“ und Blöcke.

---

## Files

- `src/anzeige/zeitraffer/besuchsgrenze.gd` (neu)
- `src/anzeige/zeitraffer/logbuch_quelle.gd` (geändert)
- `tests/unit/zeitraffer/besuchsgrenze_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/besuchsgrenze_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-004-besuchsbeginn-und-zustaende.md`, `production/epics/zeitraffer/story-007-abschnitt-logbuch-als-eigenabschnitt.md`
- Unlocks: `production/epics/zeitraffer/story-006-sichtbarkeit-im-lauf-und-einmal-je-besuch.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`
