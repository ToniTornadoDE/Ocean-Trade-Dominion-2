# Story 049: Kern-Zusammenführung Laden — Laden, Journal-Wiedergabe und Nachholen in `kern.gd`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11, 20 bis 22, 26; States and Transitions)
**Requirement**: `TR-kern-011`, `TR-kern-003`, `TR-kern-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`Laden` (Story 029, 032), `JournalWiedergabe` (030) und `Nachholen` (023, 048) sind headless gebaut, aber `Kern` ruft keine davon: `kern.zustand()` bleibt `&"laden"`, und `Kern.auf_zielzeit_vorruecken` ist ein Platzhalter. Diese Story verdrahtet die Kern-Seite der Ladereihenfolge, Schritte 7 bis 11, im `Kern`. Sie ist die Lücke L2a aus `production/sprints/sprint-009.md`.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Feste Ladereihenfolge); ADR-0001 Entscheidung 1 und 3
**ADR Decision Summary**: Schritt 7 Kern übernimmt den Zustand, 8 Abgeleitetes neu bauen, 9 `nach_laden` (Kai-Zuweisung), 10 Invarianten (Verstoß: Laden gelingt, E+1), 11 Kern geht nach Nachholen, die Journal-Einträge aus Schritt 6 wirken erst jetzt an Log-Index und Zeitstempel.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Befund K1: Journal-Kommandos tragen die Art als Namen.

**Control Manifest Rules (this layer)**:
- Required: Die Ladereihenfolge muss genau eingehalten werden; kein Journal-Kommando wirkt vor Schritt 11
- Required: Sind beide Plätze ungültig oder scheitert das Laden (L4 bis L9), bleibt der Kern in Laden und überschreibt nichts
- Forbidden: teilweise geladener Zustand

---

## Acceptance Criteria

*Aus ADR-0002 §9 und `design/gdd/simulationskern.md` (Regel 26); Wiederholung von 029, 030 und 032 gegen den echten `Kern`:*

- [x] **AC-1** GIVEN ein `Kern` mit Testsystemen und ein `FakeSpeicher` mit gültigem Platz und zwei Journal-Einträgen, WHEN geladen wird, THEN ruft der Kern in dieser Reihenfolge: Zustand übernehmen, `nach_laden_ableiten` in Systemordnung, `nach_laden` in Systemordnung, Invarianten, Wechsel nach Nachholen; ein Protokoll-Testsystem zeichnet die Reihenfolge auf, und kein Journal-Kommando wirkt vor dem Wechsel.
- [x] **AC-2** GIVEN derselbe Fall, WHEN das Nachholen die Zielzeit erreicht, THEN ist `kern.zustand()` `&"live"`, beide Journal-Kommandos haben an ihrem Log-Index gewirkt, und die Prüfsumme gleicht dem ununterbrochenen Lauf.
- [x] **AC-3** GIVEN ein Ladeergebnis L4 bis L9 beziehungsweise beide Plätze ungültig, WHEN geladen wird, THEN bleibt `kern.zustand()` `&"laden"`, kein Abschnitt eines Systems hat sich geändert, und der `FakeSpeicher` zählt 0 Schreibaufrufe; Gegenprobe: ein gültiger Platz wechselt nach Nachholen (`Laden` hält einen Bezug zum Kern, „Kern bleibt in Laden“ ist echt belegt).
- [x] **AC-4** GIVEN eine verletzte Invariante im geladenen Stand, WHEN geladen wird, THEN gelingt das Laden, E steigt um 1 je Verstoß, und der erste Fehler ist abfragbar (ADR-0005 §9).
- [x] **AC-5** GIVEN Abwesenheit 0, WHEN geladen wird, THEN geht der Kern mit 0 Scheiben nach Live; `Kern.auf_zielzeit_vorruecken` und `scheiben_geplant()` sind keine Platzhalter mehr und liefern die Werte des echten `Nachholen`.
- [x] **AC-6** GIVEN ein Nachholen über mehr als `nachhol_sicherung_s` sichtbare Zeit, WHEN der Kern nachholt, THEN schreibt er über den Seam aus Story 048 einen Platz; der Kern hängt den Seam selbst an, nicht der Test.

---

## Implementation Notes

- Offene Frage aus dem Review von Story 029 (Journal-Kürzen ohne Platzkennung) vor dem Verdrahten mit dem Spielstand-Epic klären.
- Abschnitte als `PlatzFormat.Abschnitt` statt `String`-Schlüssel mit `werte()` angleichen (Completion Notes Story 042), soweit Schritt 7 sie liest.
- Schritte 1 bis 6 bleiben beim Spielstand (`spielstand/story-030`).

---

## Out of Scope

- Story 050: Fork, Ereignisstrom, Kostensonde
- Story 051: Gründung, `JournalWeg`, `JournalFrist`
- Story 041: geänderte Regeldaten beim Laden
- `spielstand/story-030`: Spielstand-Seite der Übernahme

---

## Files

- `src/kern/kern.gd`, `src/kern/laden.gd` (Bezug zum Kern)
- `tests/integration/simulationskern/simulationskern_kern_laden_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kern_laden_test.gd` — must exist and pass

**Status**: [x] Created, 1317 Tests grün (Exit 0)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-029-laden-und-platzwahl.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`, `production/epics/simulationskern/story-032-laden-scheitert-ganz.md`, `production/epics/simulationskern/story-048-sicherungs-seam-in-nachholen.md`
- Unlocks: `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md` (Blocker „Kern-Laden“), `production/epics/spielstand/story-030-kern-laden-uebernahme.md` (fachlich)

---

## Completion Notes (2026-12-13, dev-story, Sprint 10)

**Dateien**: `src/kern/kern.gd` (laden_starten, Übernahme Schritte 7 bis 11, echtes Nachholen, `nachholen_scheibe`, Setter `nachhol_sicherung_setzen` und `ereignisse_je_sekunde_setzen`, `sichtbare_zeit_setzen` gibt an `Nachholen` weiter), `src/kern/laden.gd` (`uebernahme_anbinden`), `src/kern/lade_stand.gd` (neu), `tests/integration/simulationskern/simulationskern_kern_laden_test.gd` (neu).

**ACs**: AC-1 `test_laden_ruft_die_schritte_in_reihenfolge_...`; AC-2 `test_nachholen_bis_zur_zielzeit_...` (Prüfsumme gleich Referenz-Kern, der beide Kommandos schon im Stand trägt); AC-3 `test_scheitern_laesst_den_kern_in_laden_...` (L2, L4 bis L9), Gegenprobe `test_gueltiger_platz_wechselt_nach_nachholen`, `test_unlesbarer_abschnitt_...`; AC-4 `test_verletzte_invariante_...`; AC-5 `test_abwesenheit_null_...`, `test_auf_zielzeit_vorruecken_rechnet_...`; AC-6 `test_nachholen_ueber_die_frist_...` (Kern hängt den Seam selbst an).

**Entscheidungen**: (1) `LadeStand` ist die kerneigene Übergabe (Abschnitte mit Version und Werten, Kopf, Log, Journal-Einträge, Löschweg, Termine); `PlatzFormat.Abschnitt` ist im Kern wegen Architekturscan nicht nutzbar, Angleichung bei spielstand/030. (2) Stand wird vor jeder Änderung auf Kopien geprüft (kein halb geladener Zustand). (3) Log des Platzes kommt als `LadeStand.log` (genau `log_ende` Kommandos). (4) `scheiben_geplant()` ist -1 während des Nachholens (Vorausplanung aus Klasse B offen), danach die Zahl gerechneter Scheiben. (5) `sicherung_kopf` bekommt `_regeln.version()`. (6) Journal-Kürzen ohne Platzkennung: nicht geändert, siehe offen.

**Offen**: Warteschlange, Besitz, Zufall und E sind nicht im `LadeStand` (nur `termine`-Callable, VORLÄUFIG). `_nachhol_sichern`: ein noch nicht gelaufenes Kommando mit Zeitstempel gleich Ereignisrand gilt als gelaufen. `Laden._bestaetigt` kann nach einem gescheiterten Schreibvorgang zu früh kürzen (Platzkennung fehlt weiter). Die Setter für Klasse-B/A-Werte sind VORLÄUFIG. Parametrisierter Test meldet gdUnit-Fallback-Warnung beim Parsen der Parameter, läuft aber.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES. Status bleibt Complete. Suite: 1365 Tests, Exit 0.
- AC-1 bis AC-5 belegt. AC-6 prüfte den Kopf nicht: behoben, `test_nachholen_ueber_die_frist_...` prüft jetzt Regeldaten-Version und Spielzeit im Kopf des Seam-Platzes.
- ADVISORY AC-1: Das Protokollsystem zeichnet nur Ableiten, `nach_laden`, Invariante auf; „Zustand übernehmen zuerst“ und „Wechsel nach Nachholen“ prüft der Test über Zustand und `angewendet_anzahl`, nicht über die Reihenfolge (`simulationskern_kern_laden_test.gd`, Test AC-1).
- ADVISORY offen (nicht behoben, brauchen Spielstand-Epic): Warteschlange, Besitz, Zufall, E fehlen im `LadeStand`; ein geladenes Spiel verliert deshalb Termine, solange `termine` nicht gefüllt ist (`lade_stand.gd`, `kern.gd` `_auf_laden_bereit`). `_nachhol_sichern` (`kern.gd`): Kommando mit Zeitstempel gleich Ereignisrand gilt als gelaufen; `log_ende` kommt nur aus dem Ladestand. `Laden._bestaetigt` (`laden.gd`): ohne Platzkennung nicht belegbar zu früh; ein Fall, der zu früh kürzt, ließ sich nicht herleiten, bleibt offen bis spielstand/030.
- ADVISORY: Wird nach dem Laden `_rechnet` false (ungültige Uhr), bleibt der Stand übernommen, der Kern in Laden und `_wiedergabe_offen` gesetzt; kein Test.
- Abweichung ADR: Schnittstellen `laden_starten`, `LadeStand`, Setter ohne ADR-Text; Nachtrag „Freigabe offen“ in ADR-0001 ergänzt.
