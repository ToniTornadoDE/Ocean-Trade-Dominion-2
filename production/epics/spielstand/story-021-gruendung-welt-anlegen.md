# Story 021: Gründung — `welt_anlegen` auf dem Spielstand

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-008`, `TR-spielstand-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15, §16)
**ADR Decision Summary**: Eine Gründung beansprucht eine neue Generation, baut einen Platz mit `journal_basis` = Generation, schreibt Platz A und B nacheinander bestätigt (Sicherungsnummern höchste lokale gültige plus 1 und plus 2), ruft danach `laden(wert)` der Quellen mit `neue_welt_wert()` und meldet `welt_angelegt`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`; der Kern ist hier durch einen Stub ersetzt.

**Control Manifest Rules (Foundation)**:
- Required: Höchstens eine Gründung ist offen; ein zweiter Aufruf von `welt_anlegen` liefert −1; nach `&"gescheitert"` lehnt der Spielstand jeden weiteren Aufruf bis zum Neuladen mit −1 ab.
- Required: Eine Quelle erhält `laden(wert)` bei der Gründung mit `neue_welt_wert()` vor dem Signal `welt_angelegt`, in Anmeldereihenfolge.
- Required: Die Sicherungsnummern sind höchste lokale gültige plus 1 und plus 2.

---

## Acceptance Criteria

*Quelle: ADR-0002 §16 und GDD Regel 1 (Gründung); die Gründung mit echtem Kern und Gründungsblatt prüft Story 031 (AC-14, AC-15).*

- [x] Mit Bestätigung steigt die Generation, beide Plätze tragen den Startzustand mit den Sicherungsnummern höchste lokale gültige plus 1 und plus 2, und alte Journal-Einträge werden nicht wiedergegeben, auch wenn `FS` ihr Löschen unterdrückt (aus AC-14, Teil ohne Kern).
- [x] Ein zweiter Aufruf bei laufender Gründung liefert −1; nach `gescheitert` liefert jeder Aufruf bis zum Neuladen −1.
- [x] Jede angemeldete `EigenabschnittQuelle` erhält `laden(neue_welt_wert())` vor `welt_angelegt`, in Anmeldereihenfolge.
- [x] Ohne Datenbank meldet `welt_anlegen` `&"nicht_verfuegbar"`; bei Fehlern des ersten oder zweiten Platzes `&"gescheitert"`.

---

## Implementation Notes

- Die Sicherungszeit im Kopf liest der Spielstand aus der injizierten Uhr.
- Das Gründungsblatt, der Bestätigungsstreifen und das Abbruchverhalten gehören dem Epic Identität/Einstieg; hier endet es am Port.

---

## Out of Scope

- Story 031: Zusammenspiel mit dem Kern (AC-14, AC-15).
- UI-Stories: Meldung „Speichern nicht möglich“ beim Anlegen.

---

## Files

- `src/spielstand/gruendung.gd`
- `tests/integration/spielstand/spielstand_gruendung_test.gd`
- `src/spielstand/spielstand.gd` (additiv: `neue_welt_abschnitte()`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_gruendung_test.gd` — must exist and pass

**Status**: [x] Created, 15 Tests grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-009-eigenabschnitte.md`
- Unlocks: Story 031

---

## Completion Notes

- Klasse heißt `SpielstandGruendung` (Datei `src/spielstand/gruendung.gd` wie in der Story): `class_name Gruendung` ist schon von `src/kern/gruendung.gd` belegt.
- IDs kommen aus `Spielstand.auftraege()` (AuftragsZaehler, story-013); der `PlatzSchreiber` der Gründung teilt ihn. Der Platz wird über den `PlatzSchreiber` gewählt (Reihenfolge nach Regel 8, nicht fest A dann B; beide Plätze tragen höchste+1 und +2).
- `journal_basis` = Generation wörtlich nach ADR §16 (Bedeutung gegenüber Log-Index offen, bitte klären).
- `woanders_geoeffnet` wird weitergereicht und sperrt wie `gescheitert` (Annahme); nicht getestet, da der Fake es in der Gründung nicht auslösen lässt.
- Fristablauf: `sichtbare_zeit_setzen(ms)` an der Gründung beendet mit `gescheitert`.
- `ohne_speicher` kommt als Konstruktor-Flag (Ergebnis L10 des Ladens).
- Offen: Suite endet Exit 100 wegen fremdem `spielstand_abschnittsmigration_test.gd` (story-014, in Arbeit); deshalb Status bleibt In Progress. Besitz-Zähler (V10): kein `kern`-Abschnitt hier, nur vermerkt. /code-review und /story-done nur als Selbstprüfung, nicht als eigener Lauf.

Koordinator 2026-12-13: Die Gesamtsuite ist nach Abschluss von spielstand/story-014 grün (886 Tests, Exit 0); Status damit Complete. Das unabhängige Review folgt.
