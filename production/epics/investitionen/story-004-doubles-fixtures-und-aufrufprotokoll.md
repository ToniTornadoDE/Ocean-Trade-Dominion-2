# Story 004: Ziel-Doubles, Aufrufprotokoll und Fixtures für Investitionen

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Acceptance Criteria, Abschnitt „Testvoraussetzungen“)
**Requirement**: `TR-investitionen-012` (Testvoraussetzung für den Determinismus und alle Logic-ACs)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Logic-ACs dieses Epics prüfen die Reihenfolge von Ziel-Prüfung, `kauf_pruefen`, `kauf_buchen` und Ziel-Wirkung. Dafür braucht es Doubles der drei Zielsysteme, ein gemeinsames Aufrufprotokoll und die Fixtures aus dem GDD. Die Story baut nur Testgerüst, keinen Spielcode. Vorhandene Doubles werden wiederverwendet, wo sie passen (liniennetz/024, schiffe/006, wirtschaft/007).

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fakes, Test-Seams); ADR-0005 (§8 Matrix, Aufrufprotokoll-Test)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4 gegen den echten Kern mit Fakes an den Ports; Test-Seams sind nur in Testbauten erreichbar, und ein Aufrufprotokoll prüft die erlaubten Fachaufrufe.
**ADR Version**: ADR-0008 2026-12-07; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Doubles erben von den abstrakten `*Api`-Klassen (`@abstract`, 4.5) und überschreiben jede abstrakte Methode mit explizitem `return` in allen Pfaden (4.7).

**Control Manifest Rules (this layer)**:
- Required: Eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen.
- Forbidden: Kein Fachsystem nennt eine konkrete Klasse eines anderen; die Doubles sind nur über `WirtschaftApi`, `SchiffeApi`, `LiniennetzApi` und `EngpassApi` sichtbar.
- Guardrail: Testdaten stehen in Fixtures oder Fabrikfunktionen, nie als geteilter veränderlicher Zustand.

---

## Acceptance Criteria

*Aus dem Abschnitt „Testvoraussetzungen“ des GDD abgeleitet; diese Story liefert das Gerüst, das die ACs der Folgestories voraussetzen:*

- [x] **T-1** Die Fixtures `IN-Welt` (Region r mit den Häfen 2r − 1 und 2r, alle Distanzen 100 sm außer d(1, 2) = 65, Klassen K 7 200 000 und H 24 000 000, Kennung 99 unbekannt), `IN-Gleich`, `IN-Gleich-90`, `IN-Solo` und die Regeldaten `IN0` (mit `start_kais` 1, `R1`, `S1`, `WA0`) liegen als Dateien vor und laden über den echten Lader ohne Verstoß. Die Regeldatei `IN0` legt Story 002 an; diese Story verwendet sie wieder.
- [x] **T-2** `SR-Double`, `LT-Double` und `EG-Double` ersetzen die Teilprüfung und Teilwirkung von `schiff_anlegen`, `linie_anlegen` (samt Kommando `linie_aufloesen`) und `kais_setzen`; jedes hat einen einstellbaren Prüfgrund (Standard `ok`) und eine leere Wirkung. Zusammen mit einer protokollierenden Wirtschaft schreiben sie in ein gemeinsames Aufrufprotokoll (Ziel-Prüfung, `kauf_pruefen`, `kauf_buchen`, Ziel-Wirkung, je mit Argumenten).
- [x] **T-3** `KI-Double` gibt Kommandos als Besitzer 2 zu vorgegebenen Sekunden, `MA-Double` ist eine Testmaßnahme mit Eingriffs-ID ohne Kosten, `FA-Double` (aus Wirtschaft) ruft `fracht_abgeliefert` in Phase 30. Das Szenario `IN` (7 Tage, Kaufkommandos von Besitzer 1 bei +3600, +7200, +10 800 und Tag 2, KI-Kauf an Tag 3) ist als Fabrikfunktion abrufbar.

---

## Implementation Notes

*Aus ADR-0008 und ADR-0005 §8:*

- Die Doubles werden über das `ApiRegister` des Testgerüsts verdrahtet, so wie die echten APIs (`apis_verdrahten`), damit Hauptverlauf und Fork-Kopie gleich gebaut sind.
- Seams aus Wirtschaft (`kasse` direkt setzen, Bestätigung des Journals verzögern) kommen aus wirtschaft/007 und werden nicht neu gebaut.
- Fixture-Ordner: `tests/fixtures/investitionen-und-netzstile/` wie im GDD (Ablage); die offene Frage G-18 zur Schreibweise bleibt bei `qa-lead`. Testdateien liegen nach ADR-0005 (Nachtrag 4) unter `tests/unit/investitionen/` und `tests/integration/investitionen/`.
- Vor dem Neubau prüfen, ob `SR-Double` aus liniennetz/024 und die Fakes in `tests/fixtures/liniennetz-und-takt/` und `tests/support/fakes/` die Schnittstelle schon tragen; dann erweitern statt verdoppeln.

---

## Out of Scope

- Alle Stories ab 005: die eigentlichen Kaufkommandos und ihre Tests.

---

## Files

- `tests/fixtures/investitionen-und-netzstile/` (neu: Welt-Fixtures, Regeldaten `IN0`, Szenario `IN`)
- `tests/support/investitionen/` (neu: Doubles, Aufrufprotokoll, Szenario-Fabrik)
- `tests/unit/investitionen/investitionen_testgeruest_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_testgeruest_test.gd` — must exist and pass

**Status**: [x] Unit: `tests/unit/investitionen/investitionen_testgeruest_test.gd` (16 Tests, grün); Integration: `tests/integration/investitionen/investitionen_fixtures_test.gd` (5 Tests, grün)
- T-1 (Testort ist die Integration, weil die Tests Dateien lesen und Unit-Tests keine Datei-I/O haben): `investitionen_fixtures_test.gd` (Fixtures laden ohne Verstoß, `IN-Welt` mit Regionen, Häfen, Distanzen, Klassen und Kennung 99, `IN-Gleich`, `IN-Gleich-90`, `IN-Solo`, `IN0`, Szenario `IN` nennt ladbare Regeldaten)
- T-2: `test_t2_*` im Unit-Test (Prüfgrund, leere Wirkung, gemeinsames Protokoll, Register, `linie_aufloesen` als Kommando, Kopien)
- T-3: `test_t3_*` im Unit-Test (KI-Double, MA-Double, FA-Double Phase 30, Szenario `IN`)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/schiffe/story-006-doubles-und-fixtures-fuer-integration.md`, `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md`
- Unlocks: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`

---

## Completion Notes

**Dateien**: `tests/support/investitionen/` (`in_aufrufprotokoll.gd`, `in_wirtschaft_protokoll.gd`, `in_sr_double.gd`, `in_lt_double.gd`, `in_eg_double.gd`, `in_ki_double.gd`, `in_ma_double.gd`, `in_szenario.gd`), Fixtures `regeldaten_in_welt.json`, `regeldaten_in_gleich.json`, `regeldaten_in_gleich_90.json`, `regeldaten_in_solo.json` (neben dem unveränderten `regeldaten_in0.json`), Test `investitionen_testgeruest_test.gd`.
**Entscheidungen**:
- Die Doubles tragen keinen `class_name` (Test lädt per `preload`); `FaDouble` und `WirtschaftSeams` aus Wirtschaft werden wiederverwendet, die Doubles aus liniennetz/024 und schiffe/006 passen nicht (anderes Protokoll) und bleiben unberührt.
- `IN-Gleich`, `IN-Gleich-90` und `IN-Solo` sind vollständige Bündel mit allen 12 Häfen: Der Lader verlangt eine nichtleere Distanztabelle und den Abschnitt `fracht` für alle Häfen; eine Welt nur aus Region 1 mit 1 Hafen (Solo) ist nicht ladbar. Region 1 hat dort 3 beziehungsweise 1 Hafen, die übrigen Häfen verteilen sich auf Regionen 2 bis 6. Alle Distanzen 100 (nur d(1,3) = 90 in der Variante, d(1,2) = 65 in `IN-Welt`).
- "Tag n" im Szenario `IN` ist +(n-1)·86 400 (GDD nennt keine Sekunde). Nutzdaten-Schlüssel der Kaufkommandos (`region`, `haefen`, `stufe`, `hafen`, `zahl`, `klasse`) sind vorläufig, bis Story 005 sie festlegt.
- Die T-1-Tests liegen in der Integration (`investitionen_fixtures_test.gd`), nicht im Unit-Test: Sie lesen Dateien.
- Die Welt-Fixtures tragen generische Namensschlüssel (`hafen.in_1`, `region.in_1`) statt der Namen der Weltdaten: bewusste Abweichung, die Logic-ACs lesen keine Namen.
- Eigene Doubles statt Erweiterung der vorhandenen (liniennetz/024, schiffe/006, `tests/support/fakes/`): Deren Fakes protokollieren nur ihre eigene Richtung und kennen kein gemeinsames Protokoll mit `kauf_pruefen` und `kauf_buchen`; eine Erweiterung hätte fremde Tests berührt.
- Das Aufrufprotokoll ist nur ein Recorder. Die Prüfung der erlaubten Aufrufe nach ADR-0005 §8 (Aufrufprotokoll-Test) bleibt Rest für Story 005.
**Offen**: Anmeldung der Doubles beim Kern (`api_anmelden`) ist nicht gebaut; das Gerüst liefert nur ein `ApiRegister` (`Geruest.register()`). Keine Änderung unter `src/` nötig.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Datei-I/O im Unit-Test); behoben: Fixture-Tests in tests/integration/investitionen/investitionen_fixtures_test.gd, Region und Klasse 99, alle Distanzen der Region 1, typisierte Doubles, Kopie-Tests. Rest für Story 005: Prüfung erlaubter Aufrufe (ADR-0005 §8), Nutzdaten-Schlüssel, api_anmelden. Eigene Läufe grün: unit und integration investitionen, unit simulationskern.
