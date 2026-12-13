# Story 008: Modulhülle `Wirtschaft`, `WirtschaftApi` und Startzustand

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13 (/dev-story)

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rules 1 und 9; Interactions with Other Systems; AC-8)
**Requirement**: `TR-wirtschaft-001`, `TR-wirtschaft-003`, `TR-wirtschaft-005`, `TR-wirtschaft-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern nur als Unterklasse von `Fachsystem` auf. Diese Story baut die Hülle `Wirtschaft` mit den Pflichtmethoden aus ADR-0005, die abstrakte `WirtschaftApi` mit den Signaturen `kauf_pruefen`, `kauf_buchen`, `erloes_je_teu` und `fracht_abgeliefert`, die Anmeldung der Kommandoarten `kredit_aufnehmen` und `kredit_tilgen` und der Ereignisart `stichtag` (nur als Name) und den Hook `startzustand_anlegen`, der für jeden Besitzer ≥ 1 ein Konto mit `startkapital` anlegt und den ersten Stichtag plant. Die Fachlogik folgt in den Stories 009 bis 018; hier sind die Methoden Rümpfe.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §4, §5, §6, §8)
**ADR Decision Summary**: Jedes Fachsystem erbt von der `@abstract`-Basisklasse `Fachsystem`, wird über `Kern.modul_registrieren` an der festen Stelle der Systemordnung angemeldet, meldet Kommandoarten und Ereignisarten nur über Namen an und bietet anderen Systemen nur eine abstrakte `*Api` an.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) steht in eigener Zeile vor `class_name`; abstrakte Methoden haben keinen Rumpf; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7). Das Verhalten ist am Build 4.7.2 zu prüfen (ADR-0005, Verification Required 1 und 2).

**Control Manifest Rules (this layer)**:
- Required: Kommandoarten über `kommandoarten()`, Ereignisarten über `ereignisarten()` nur mit Namen; Abhängigkeiten per Konstruktor, nur als `*Api`-Objekte
- Forbidden: Signale, `call_deferred`, Autoloads, `Node`, `OS`, `Time`, `Engine`; Ereignisart-IDs und Phasen im Code
- Guardrail: Jede öffentliche Methode hat einen Doc-Kommentar; keine Methode über 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`, AC-8 und dem Vertrag mit dem Kern:*

- [x] **AC-8** GIVEN die Besitzer 1 und 2 im Startzustand bei +0, WHEN der Zustand entsteht, THEN gibt es genau zwei Konten, beide mit `kasse` 10 000 000 und `schuld` 0; Periode und Hauptbuch sind leer, es gibt keine Kaufmarken, der nächste Stichtag ist +21 600, Besitzer 0 hat kein Konto, und die `quelle` von Konto 1 ist kleiner als die von Konto 2.
- [x] GIVEN das Modul in einem Kern des Testgeräts, WHEN `kommandoarten()` gelesen wird, THEN enthält die Liste genau `kredit_aufnehmen` und `kredit_tilgen`; Käufe sind keine Kommandoarten von Wirtschaft. `ereignisarten()` enthält genau `stichtag`.
- [x] GIVEN `Wirtschaft.new()` im Kern an der Stelle `wirtschaft` der Systemordnung, WHEN der Kern startet, THEN gelingt der Start; ein zweites Modul mit demselben Schlüssel oder ein fehlendes Modul lässt ihn scheitern.
- [x] `WirtschaftApi` ist abstrakt und enthält die Signaturen `kauf_pruefen(besitzer, betrag)`, `kauf_buchen(besitzer, betrag, art, klasse)`, `erloes_je_teu(herkunft, ziel)` und `fracht_abgeliefert(besitzer, herkunft, ziel, menge)`; sie enthält keine Signatur mit Tags.

---

## Implementation Notes

*Aus ADR-0005 §1 und Key Interfaces:*

- Dateien: `src/systeme/wirtschaft/wirtschaft.gd` (erbt von `Fachsystem`) und `src/systeme/wirtschaft/api/wirtschaft_api.gd`.
- Pflichtmethoden: `schluessel()`, `version()`, `abschnitt_schreiben`, `abschnitt_lesen`, `kopieren()`, `ereignisarten()`, `kommandoarten()`, `kommando_pruefen`, `kommando_anwenden`, `ereignis_behandeln`. Prüfen und Anwenden leiten an die Ketten der Stories 011 und 012 weiter und lehnen bis dahin unbekannte Arten ab.
- Der Konstruktor erhält `KernEinstellungen` (nur lesen), die Regeldaten (Story 001), die Weltdaten-API (`distanz`, `kaufpreis`, `betriebskosten_tag`) und die Lesesicht-Quelle für die Flotte (Lesesicht von Schiffe über das Register, `production/epics/schiffe/story-030-lesesicht.md`).
- Der Hook `startzustand_anlegen(gruendung, lesesichten)` legt je Besitzer ≥ 1 aus der Gründung ein Konto an; die Besitzerliste kommt aus der Gründung, nicht aus einer Konstante. Der erste `stichtag` wird mit `naechster_stichtag(t)` geplant (Story 017 baut die Ereignisbehandlung).
- Fehlaufrufe melden über `Kern.fehler_melden(art, schluessel)`; Wirtschaft hat keinen eigenen Zähler.
- Reservierte Schlüssel `einstieg`, `logbuch`, `messung` meldet Wirtschaft nie an.

---

## Out of Scope

- Story 009: Buchung der Ablieferung
- Story 010: `kauf_pruefen` und `kauf_buchen`
- Story 011 und 012: Kommandos
- Story 017: Ereignisbehandlung `stichtag`
- Story 019: Abschnitt schreiben und lesen

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd`
- `src/systeme/wirtschaft/api/wirtschaft_api.gd`
- `tests/integration/wirtschaft/wirtschaft_modul_anmeldung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_modul_anmeldung_test.gd` OR playtest doc

**Status**: [x] Created, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-006-datenmodell-konto-und-hauptbuch.md`, `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`
- Unlocks: `production/epics/wirtschaft/story-009-erloes-buchen.md`, `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`, `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`

---

## Completion Notes

**Completed**: 2026-12-13. Suite `tools/ci/run-tests.sh`: Exit 0, 1317 Tests, 0 Fehler.
**Dateien**: `src/systeme/wirtschaft/wirtschaft.gd`, `src/systeme/wirtschaft/api/wirtschaft_api.gd`, `tests/integration/wirtschaft/wirtschaft_modul_anmeldung_test.gd`.

**Entscheidungen / Abweichungen**
- `Gruendung` hat keine Besitzerliste (nur Name, Hausfarbe, Heimathafen, Seed). Der Konstruktor von `Wirtschaft` nimmt deshalb `besitzer: Array[int]` vom Host; keine Konstante in der Hülle. Offen: sobald `Gruendung` Besitzer führt, liest `startzustand_anlegen` sie dort.
- Weltdaten-API und Flotten-Quelle sind als `RefCounted` gespeichert (es gibt noch keine abstrakte Weltdaten-API); noch ungenutzt.
- Ein Objekt kann nicht `Fachsystem` und `WirtschaftApi` zugleich erben: `Wirtschaft.api()` liefert die innere Klasse `Zugang` (Rümpfe: false bzw. 0) für `Kern.api_anmelden`.
- Rückgabetypen der API-Signaturen (bool, bool, int, int) sind gewählt; Stories 009/010 dürfen sie schärfen.
- Der erste Stichtag liegt im Feld `_stichtag_s` und in `geplante_ereignisse()`; der Host reiht ihn ein. Der Kern bietet keinen Planungsweg im Hook.
- `abschnitt_schreiben/lesen` nur vorläufig (Anzahl, je Konto Besitzer, Kasse, Schuld) bis Story 019.
- Fehlaufrufe gehen über `Fachsystem.fehler_melden` (Arten `wirtschaft_unbekannte_kommandoart`, `wirtschaft_unbekannte_ereignisart`); `kommando_pruefen` lehnt mit `unbekannte_art` ab. Kein eigener Zähler, kein `.erhoehen(`; Architektur-Scan grün.
