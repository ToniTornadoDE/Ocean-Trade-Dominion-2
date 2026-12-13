# Story 001: Ladung, Kennung und Zustandsobjekt

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 2, 12 und 13)
**Requirement**: `TR-fracht-001`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story legt die Datentypen von Fracht und Nachfrage an: die Ladung mit Kennung, den Zustandsbehälter `FrachtZustand` mit geordneten Ladungslisten, Hafenzählern und Gewichten sowie die Test-Seams, die das GDD verlangt. Sie enthält noch keine Ereignisse und keinen Modulvertrag.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Zustandsabschnitt, §6 Besitzer und `quelle`, §10 keine Tags); daneben ADR-0001 Entscheidung 5
**ADR Decision Summary**: Ein Fachsystem hält seinen Zustand als eigenen Abschnitt mit fester Feldreihenfolge; Listen von Stammobjekten liegen aufsteigend nach `quelle`. Bewegungsobjekte tragen eine Kennung aus `quelle` des Ursprungs und einem Zähler, und es gibt keine Tag-Listen.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand liegt in `RefCounted`-Klassen ohne Knoten. Schreiben eines Packed-Array-Elements ruft seit 4.7 keinen Setter mehr; kein Setter darf Zustand beobachten.

**Control Manifest Rules (this layer)**:
- Required: Listen von Stammobjekten liegen aufsteigend nach `quelle`; Abgeleitetes gehört nicht in den Zustand
- Forbidden: Tags, Fließkomma, `Node`, `OS`, `Time`
- Guardrail: `kopieren()` muss die Größenordnung des Spike-Forks halten (ADR-0005 Performance Implications)

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md` (Regeln 2, 12, 13 und Testvoraussetzungen; das GDD hat für reine Datentypen kein eigenes AC):*

- [x] Eine Ladung trägt genau die Felder Kennung (`quelle` des Ursprungshafens, Zähler), `herkunft`, `ziel`, `menge`, `besitzer`, `hafen`, `warten_seit`, `lade_hafen` und keine Tag-Liste (Regel 2).
- [x] Alle Ladungslisten sind nach Kennung geordnet, auch nach Einfügen in beliebiger Reihenfolge (Regel 12).
- [x] Der Test-Seam `ladung_anlegen(herkunft, ziel, menge, besitzer, hafen, warten_seit)` legt eine Ladung ohne Anwendung von Regel 7 an, und es gibt Lesezugriff auf Index n, Kennungszähler je Hafen und Fehlerzähler F (Testvoraussetzungen, Test-Seams).

---

## Implementation Notes

- Dateien unter `src/systeme/fracht/`; Typen als `RefCounted` mit `class_name`, ganzzahlig, ohne `float`.
- Die Kennung ist ein Paar (Ursprungshafen-`quelle`, Zähler); Ordnung zuerst nach `quelle`, dann nach Zähler.
- Der Seam `ladung_anlegen` gehört nur in den Testbau und steht hinter einer klar benannten Methode, damit die statische Prüfung (Story 024) ihn erkennt.
- Doc-Kommentare an jeder öffentlichen Methode; keine Methode über 40 Zeilen.

---

## Out of Scope

- Story 002: Modulgerüst `Fracht` und `FrachtApi`
- Story 003: Schreiben und Lesen des Abschnitts
- Story 012: Anlegen von Ladung bei `fracht_entsteht`

---

## Files

- `src/systeme/fracht/ladung.gd`
- `src/systeme/fracht/fracht_zustand.gd`
- `tests/unit/fracht/fracht_ladung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ladung_test.gd` — must exist and pass

**Status**: [x] Erstellt, 6 Tests grün (Suite gesamt 679 grün)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-001-wertbaum-kodierer.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (Wertbaum-Kodierer, Festkomma); keine Story dieses Epics
- Unlocks: `production/epics/fracht/story-002-modulgeruest-und-api.md`, `production/epics/fracht/story-003-abschnitt-schreiben-lesen.md`
- Vermerk 2026-12-13 (producer, Planung Sprint 10): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Klammer nannte schon Wertbaum-Kodierer (Kern-Story 001) und Festkomma (Kern-Story 002). Die Epic-Kante schloss einen Zyklus, sobald `simulationskern/story-046` auf `production/epics/fracht/story-030-fehler-ueber-kern-melden.md` wartet, denn Story 030 hängt an dieser Story. Muster: Commit c5a6a5ba.

---

## Completion Notes

**Abgeschlossen**: 2026-12-13 (S5-09). Dateien wie unter Files. Review (Kernphasen): keine BLOCKING-Befunde.

- AC-1: `test_ac1_ladung_traegt_genau_die_felder`, `test_ac1_kennungszaehler_je_hafen`.
- AC-2: `test_ac2_liste_ist_nach_kennung_geordnet`, `test_ac2_ordnung_nach_entfernen_und_kopie`.
- AC-3: `test_ac3_seam_und_lesezugriff`; Kopie: `test_kopie_ist_unabhaengig`.

Entscheidungen:
- Ein geordnetes `Array[Ladung]` (Binärsuche) hält wartende und fahrende Ladung; `wartende()` = `hafen != 0`, `fahrende()` = `hafen == 0`.
- Kennungszähler startet bei 0 je Ursprungshafen.
- Seam `FrachtZustand.ladung_anlegen` trägt den Doc-Hinweis "NUR TESTBAU"; die Sperre im Spielbau prüft Story 024.
- Gewichte (`aufkommen`, `anziehung`), Index n und Fehlerzähler F liegen schon im Zustand; Schreiben und Lesen des Abschnitts folgt in Story 003. Die Besitz-Zähler des Kerns (V10) betrifft diese Story nicht.

**Review 2026-12-13 (unabhängig, lead-programmer)**: APPROVED WITH SUGGESTIONS. Tests belegen die drei ACs. Hinweise: (a) `fracht_zustand.gd` `_suchen` und `_einfuegestelle` nutzen `(lo + hi) / 2` (Ganzzahldivision, GDScript-Warnung INTEGER_DIVISION möglich); harmlos, da nicht negativ. (b) Das Ersetzen bei gleicher Kennung in `ladung_einfuegen` hatte keinen Test; ergänzt (`test_einfuegen_gleicher_kennung_ersetzt`). (c) Der Test-Seam `ladung_anlegen` ist nur durch den Kommentar „NUR TESTBAU“ gekennzeichnet; die Durchsetzung gehört in Story 024 (statische Prüfung).
