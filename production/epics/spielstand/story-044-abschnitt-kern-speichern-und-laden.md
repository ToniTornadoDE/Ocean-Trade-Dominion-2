# Story 044: Abschnitt `kern` speichern und laden

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md`, `design/gdd/simulationskern.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern (Nachtrag 2026-12-13 zu `LadeStand`)
**ADR Decision Summary**: Der Kern ist Eigentümer seines Abschnitts `kern`; gespeicherter Stand plus Journal-Wiedergabe muss denselben Zustand ergeben wie der Live-Lauf.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik im Kern und im Spielstand; Wörter-Sperre in `src/kern/` gilt.

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung, aus dem Review von simulationskern/052, spielstand/030 und spielstand/031. Bis diese Story erledigt ist, ist Live blockiert.

---

## Acceptance Criteria

- [x] **AC-1** GIVEN ein laufender Kern mit Fehlerzähler E > 0, belegten Besitz-Zählern und geplanten Ereignissen in der Warteschlange, WHEN `Kern.abschnitte_schreiben` läuft, THEN enthält das Ergebnis einen Abschnitt `kern` mit E, Besitz und Warteschlange in ganzzahliger, deterministischer Form.
- [x] **AC-2** GIVEN ein Platz mit Abschnitt `kern`, WHEN `Spielstand.lade_stand_bauen` läuft, THEN sind `fehler_wert`, `besitz` und `schlange` im `LadeStand` gefüllt; `AbschnittMigration` kennt den Schlüssel `kern`, und ein beschädigter Abschnitt `kern` führt zu einem gemeldeten Ladefehler statt still zu leeren Werten.
- [x] **AC-3** GIVEN zwei Läufe mit derselben Kommando- und Ereignisfolge (mit geplanten Ereignissen und E > 0), WHEN einer davon mittendrin sichert und neu lädt, THEN sind Zustand, Prüfsumme, E, Besitz und Warteschlange am Ende beider Läufe gleich.
- [x] **AC-4** (aus dem Review von simulationskern/052, AC-6) GIVEN ein Kern ganz ohne Nachweis und Fenster und ein Kern mit beiden, WHEN dieselbe Folge aus Kommandos, Ereignissen und Fehlaufrufen läuft, THEN ist der Hauptverlauf (Zustand, Prüfsumme, E) gleich.

---

## Implementation Notes

- `Kern.abschnitte_schreiben` und `_maschine_bauen` in `src/kern/kern.gd`; `LadeStand` hat die Felder seit spielstand/030.
- Zufall bleibt außen vor: Der Kern hält keinen eigenen Zufallszustand (spielstand/030).
- Vorbedingung für spielstand/032, damit der erste echte Platz den Abschnitt schon enthält.

## Out of Scope

- Echter `SpeicherPort` im Spielstand.
- Ladecodes L11/L12 (Story 045).

## Files

- `src/kern/kern.gd`
- `src/spielstand/spielstand.gd`
- `src/spielstand/abschnitt_migration.gd`
- `tests/integration/spielstand/spielstand_abschnitt_kern_test.gd`
- neu: `src/kern/kern_abschnitt.gd` (Form des Abschnitts), kleine Zugriffe in `src/kern/ereignis_warteschlange.gd`, Kommentar in `src/kern/lade_stand.gd`
- Tests angepasst (Abschnittszahl 9 auf 10, E steckt nun in der Prüfsumme): `simulationskern_sz_fabrik_test.gd`, `simulationskern_testsysteme_test.gd`, `simulationskern_modul_registrieren_test.gd`, `liniennetz_modulvertrag_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_abschnitt_kern_test.gd` — must exist and pass

**Status**: [x] `tests/integration/spielstand/spielstand_abschnitt_kern_test.gd` besteht (6 Fälle); Gesamtsuite 1525 Fälle, Exit 0 (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/spielstand/story-031-kern-neue-welt.md`
- Unlocks: `production/epics/spielstand/story-032-kern-sicherungspunkte.md`, Live-Freigabe

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Review und story-done als gekürzte Selbstprüfung (Kernphasen), kein getrennter Prüfer.

- Abschnitt `kern`: `Kern.abschnitte_schreiben` stellt ihn vorn an (Systemordnung, Prüfsumme zählt ihn schon). Werte: `[E, besitz (Liste), schlange (Liste je Ereignis [phase, zeit, art, quelle, nummer, werte]), laufend ([] oder [hoch, tief])]`. Besitz liegt als Eintrag im Wertbaum von `kern` (V10).
- `AbschnittMigration` kennt `kern` selbst: neuere Version gibt BITTE_AKTUALISIEREN, ein beschädigter Abschnitt MIGRATION_GESCHEITERT (Code L5). Fehlt `kern` in einem älteren Platz, bleibt `LadeStand` unberührt und der Kern beginnt frisch (Entscheidung nach Empfehlung; Live-Freigabe sollte klären, ob das so bleibt).
- Auswirkung: E steckt jetzt in der Prüfsumme. `liniennetz_modulvertrag_test` rechnete die Summe über alle Abschnitte und erwartete nach einem Fehlaufruf Gleichheit; seine Hilfe `_summe` lässt `kern` jetzt weg, E prüft der Test selbst.
- Offen: Abschnitt `kern` hat noch keinen Migrationsschritt (Version 1).

**Unabhängiges Review 2026-12-14 (lead-programmer)**: Code-Review APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES.
- E in der Prüfsumme widerspricht weder GDD (Simulationskern, Edge Case Fehlerzähler: „gehört zur Prüfsumme“) noch Formel `pruefsumme` („zuerst `kern`“) noch `Pruefsumme.ZAEHLENDE_ABSCHNITTE`. Der Besitz-Zähler im Abschnitt `kern` beantwortet auch die offene Frage im Kopf von ADR-0001 (Besitz, Zeile ~465); der ADR-Text ist veraltet (Nachtrag steht aus, Freigabe offen).
- Fehlt `kern` in einem älteren Platz, beginnt der Kern frisch: vertretbar, solange kein Live-Platz ohne `kern` existiert (der Kern schreibt ihn seit dieser Story immer). Gefahr: E, Besitz und Warteschlange gehen dann still verloren und die Prüfsumme weicht vom Lauf ab. Empfehlung für die Live-Freigabe: ein Platz mit Zustandsabschnitten, aber ohne `kern`, ist L5 (beschädigt), kein Frischstart.
- Vorschlag: Der Fall „`kern` fehlt“ hat keinen eigenen Test; ein Fall in `spielstand_abschnitt_kern_test.gd` würde das Verhalten festschreiben.
