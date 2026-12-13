# Story 005: Modulhülle `Liniennetz`, `LiniennetzApi` und Anmeldung beim Kern

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Vertrag mit dem Simulationskern; AC-6)
**Requirement**: `TR-liniennetz-004`, `TR-liniennetz-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern nur als Unterklasse von `Fachsystem` auf. Diese Story baut die Hülle `Liniennetz` mit den Pflichtmethoden aus ADR-0005, die abstrakte `LiniennetzApi` mit den Signaturen für Schiffe, Fracht und Investitionen, die Anmeldung der Kommandoarten `takt_setzen` und `linie_aufloesen` und den Hook `startzustand_anlegen`. Die Fachlogik bleibt in den Folgestories; hier sind die Methoden Rümpfe, die einen leeren Zustand lesen und schreiben.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §4, §8)
**ADR Decision Summary**: Jedes Fachsystem erbt von der `@abstract`-Basisklasse `Fachsystem`, wird über `Kern.modul_registrieren` an der festen Stelle der Systemordnung angemeldet, meldet Kommandoarten nur über `kommandoarten()` an und bietet anderen Systemen nur eine abstrakte `*Api` an.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) steht in eigener Zeile vor `class_name`, abstrakte Methoden haben keinen Rumpf; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7). Das Verhalten ist am Build 4.7.2 zu prüfen (ADR-0005, Verification Required 1 und 2).

**Control Manifest Rules (this layer)**:
- Required: Kommandoarten nur über `kommandoarten()` anmelden; Nummern stehen in den Regeldaten, im Code nur Namen
- Required: Abhängigkeiten per Konstruktor, nur als `*Api`-Objekte und nur in den Richtungen der Matrix (ADR-0005 §8)
- Forbidden: Signale, `call_deferred`, Autoloads, `Node`, `OS`, `Time`, `Engine` in Fachsystemen; keine eigenen Ereignisarten

---

## Acceptance Criteria

- [x] **AC-B1** (aus liniennetz/004 AC-51 verschoben) GIVEN ein Spielstand mit Stufe 3 und Regeldaten `R3` mit nur 3 Stufen, WHEN über den Kern mit eingehängter Modulhülle geladen wird, THEN bleibt der Kern in Laden, und beide Plätze bleiben bytegleich.
- [x] **AC-B2** (aus liniennetz/004 AC-58 verschoben) GIVEN Linien, die in Reihenfolge `quelle` 20971520, 8388609, 8388608 angelegt wurden, und ein Fake-Speicher, WHEN über den Kern mit eingehängter Modulhülle gespeichert, geladen und weitergerechnet wird, THEN sind Abschnitt-Bytes und Prüfsumme gleich dem ununterbrochenen Lauf.

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-6 (Teil Registrierung)** GIVEN die Kommandoregistrierung, WHEN sie gelesen wird, THEN enthält sie für dieses System genau `takt_setzen` und `linie_aufloesen`; `linie_anlegen` ist kein Eintrag.
- [x] GIVEN das Modul in einem Kern des Testgerüsts, WHEN `ereignisarten()` gelesen wird, THEN ist die Liste leer (keine eigenen Ereignisarten, keine Zufallsindizes).
- [x] GIVEN `Liniennetz.new()` im Kern an der Stelle `liniennetz` der Systemordnung, WHEN der Kern startet, THEN gelingt der Start; ein zweites Modul mit demselben Schlüssel oder fehlendes Modul lässt ihn scheitern (Test mit Fake-Kern).
- [x] GIVEN `startzustand_anlegen`, WHEN eine Welt gegründet wird, THEN enthält der Abschnitt `liniennetz` keine Linien.
- [x] `LiniennetzApi` ist abstrakt und enthält die Signaturen `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert`, die Teilprüfung und Teilwirkung `linie_anlegen` sowie `linie_aufloesen`.

---

## Implementation Notes

*Aus ADR-0005 §1 und Key Interfaces:*

- Dateien: `src/systeme/liniennetz/liniennetz.gd` (erbt von `Fachsystem`) und `src/systeme/liniennetz/api/liniennetz_api.gd`.
- Pflichtmethoden: `schluessel()`, `version()`, `abschnitt_schreiben`, `abschnitt_lesen`, `kopieren()`, `ereignisarten()`, `kommandoarten()`, `kommando_pruefen`, `kommando_anwenden`, `ereignis_behandeln`. Prüfen und Anwenden leiten hier an die Ketten der Stories 006 bis 009 weiter und lehnen bis dahin unbekannte Arten ab.
- Der Konstruktor erhält `KernEinstellungen` (nur lesen), die Regeldaten (Story 001), die Weltdaten-API und die Meldungs-APIs von Schiffe und Fracht als Parameter. Die Rückrufe `takt_geaendert`, `linie_aufgeloest` und `linie_angelegt` laufen über diese APIs; in Tests stehen Fakes bereit.
- Fehlaufrufe melden über `Kern.fehler_melden(art, schluessel)`; kein eigener Zähler (ADR-0005 §13).
- **Annahme:** Der Startzustand ist leer; die GDD nennt „Startzustand“ bei den Besitzerbereichen, beschreibt aber keine Startlinien. Siehe offene Punkte des Berichts.

---

## Out of Scope

- Story 006 bis 009: die Prüfketten der Kommandos
- Story 007, 014, 018: die Wirkungen
- Story 011 bis 017: die Rümpfe der Aufrufe an Schiffe und Reisen

---

## Files

- `src/systeme/liniennetz/liniennetz.gd`
- `src/systeme/liniennetz/api/liniennetz_api.gd`
- `tests/integration/liniennetz/liniennetz_modulvertrag_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_modulvertrag_test.gd` — must exist and pass

**Status**: [x] Erstellt, 12 Tests grün

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-003-linie-zustandsklasse-und-kopie.md`, `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` (Basisklasse `Fachsystem`, `modul_registrieren`, Testgerüst)
- Unlocks: `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`, `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md`, `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `Fachsystem` und `modul_registrieren` liefert Kern-Story 008, das Testgerüst Kern-Story 011. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

Abgeschlossen 2026-12-13. Suite: 1329 Tests, Exit 0.

- AC-B1/B2 laufen über den echten Kern (`laden_starten(LadeStand)`, `sichtbarkeit_setzen(false)` schreibt in den FakeSpeicher, neuer Kern liest den Platz zurück).
- Entscheidung: Der Konstruktor ist `Liniennetz.new(KernEinstellungen, LiniennetzRegeldaten, WeltLeser)`. Die Meldungs-APIs von Schiffe und Fracht (`SchiffeApi`, `FrachtApi`) gibt es noch nicht; nach ADR-0005 §1 (Nachtrag 2026-12-12) kommen sie ohnehin im Hook `apis_verdrahten`, nicht per Konstruktor. Das folgt mit den Stories 007, 014, 018.
- Entscheidung: `LiniennetzApi` wird über `Liniennetz.api()` (innere Klasse `Aufrufe`, Rümpfe) angeboten; die Zeit übergibt der Aufrufer (`t_bereit`, `t_jetzt`), vorläufig bis Stories 011 bis 017. `abfahrt_reservieren` liefert `LiniennetzApi.Reservierung` (t_abfahrt, kennung).
- Prüfen lehnt vorerst jede Art mit `nicht_umgesetzt` ab; fremde Arten melden zusätzlich `fehler_melden`.
- Fake-Speicher meldet L1 nur bei gültigem Platz; Tests legen deshalb vorab einen Platz an.

Review 2026-12-13 (lead-programmer, unabhängig): `/code-review` war CHANGES REQUIRED, behoben; danach APPROVED WITH SUGGESTIONS. `/story-done` COMPLETE WITH NOTES.
- Befund (BLOCKING, behoben): `Liniennetz.kommando_pruefen` meldete bei fremder Art `fehler_melden` und änderte damit den Fehlerzähler; ADR-0005 §4 (Wirkungsfreiheit) verbietet das. Die Meldung und die Konstante `FEHLER_KOMMANDOART` entfielen; der Test prüft jetzt `fehler_wert() == 0` und gleiche Prüfsumme. Die Story-Notiz „Fehlaufrufe melden“ gilt für Anwendung und API-Aufrufe, nicht für die Prüfung.
- Behoben (ADVISORY): Doc-Kommentare an den öffentlichen Überschreibungen von `Liniennetz`.
- Offen (ADVISORY): `Aufrufe`-Methoden ohne eigene Doc-Kommentare (erben den Vertrag von `LiniennetzApi`). Der Konstruktor nimmt `WeltLeser` statt einer Weltdaten-API und keine Schiffe-/Fracht-APIs (siehe Entscheidungen oben, ADR-0005 §1).
