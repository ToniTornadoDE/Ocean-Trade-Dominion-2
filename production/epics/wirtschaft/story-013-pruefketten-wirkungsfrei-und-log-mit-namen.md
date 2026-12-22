# Story 013: Prüfketten wirkungsfrei, Kommando-Log und Journal mit Namen

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Kommandotabelle; AC-17 und AC-18: „Jede Ablehnung lässt Log, P und E unverändert“)
**Requirement**: `TR-wirtschaft-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft am echten Kern, was die Einzelstories 011 und 012 nur am Konto prüfen: `kommando_pruefen` beider Kommandos ist wirkungsfrei (Prüfsumme samt Zählern vor und nach jedem Aufruf gleich), die wiederholte Prüfung in `kommando_anwenden` greift, und die Kommandoart steht in Kommando-Log und Journal als Name, nie als Nummer (Befund K1, Commit 99de8804). Die Wiedergabe aus Journal und Log reproduziert den Zustand.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4); ADR-0002: Spielstand und Speicher-Port (Journal)
**ADR Decision Summary**: Journal und Kommando-Log kodieren die Kommandoart als Namen; die Nummer 65 536 + Nummer gilt nur im Ereignisstrom. Scheitert die wiederholte Prüfung bei der Anwendung, steigt E im Hauptverlauf beim Spieler um 1, bei der KI nicht.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0002 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Prüfsummenvergleich hängt an `testbau`. Der Fake-Speicher des Kerns hält das Journal.

**Control Manifest Rules (this layer)**:
- Required: Testbau-Test vergleicht P samt Zählern vor und nach jedem `kommando_pruefen`; je Prüfkette ein Fall pro Grund und einer mit zwei Verstößen
- Forbidden: Kommandonummer in Journal oder Log
- Guardrail: Eine Ablehnung verbraucht keinen Log-Index

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md` (AC-17, AC-18) und dem Control Manifest, Kommandos. Das GDD hat keine eigene AC-Nummer für Journal und Log; die Befunde K1 und ADR-0002 liefern die Vorgabe:*

- [x] GIVEN alle Fälle aus AC-17 und AC-18 und ein Fall je Kette mit zwei Verstößen (`kredit_aufnehmen`: Betrag 0 ohne Schiffe; `kredit_tilgen`: Betrag 0 ohne Schuld), WHEN `kommando_pruefen` läuft, THEN sind P, E und Zufallsindex vor und nach dem Aufruf gleich, und es wird kein Ereignis geplant; der zuerst genannte Grund gewinnt.
- [x] GIVEN ein angenommenes `kredit_aufnehmen(3 600 000)` im echten Kern, WHEN Kommando-Log und Journal gelesen werden, THEN steht in beiden die Art als Text `kredit_aufnehmen`, nicht als Zahl; eine abgelehnte Prüfung hinterlässt weder Log-Eintrag noch Journal-Zeile und verbraucht keinen Log-Index.
- [x] GIVEN ein Lauf mit `kredit_aufnehmen` und `kredit_tilgen`, WHEN aus Journal und Log wiedergegeben wird, THEN ist P gleich der des Originals.
- [x] GIVEN ein Kommando, dessen Zustand sich zwischen Prüfung und Anwendung geändert hat, WHEN `kommando_anwenden` die Prüfung wiederholt und scheitert, THEN steigt E im Hauptverlauf beim Spieler um 1 und bei der KI nicht; im Kontrollverlauf lehnt der Kern ohne E ab.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus dem Review von wirtschaft/011 und 012) Ein Test belegt für `kredit_aufnehmen` und `kredit_tilgen`, dass die Prüfsumme vor und nach `kommando_pruefen` gleich ist (ADR-0005 §4); `kauf_buchen` zählt E bei Ablehnung nur für den Spieler; ein Kontrollverlauf zählt bei Ablehnung kein E, in Wirtschaft und Liniennetz; die GDD-Kommandotabelle (wirtschaft-und-abrechnung.md, Zeilen zu kredit_aufnehmen und kredit_tilgen) nennt `kein_konto` nach `betrag_ungueltig` (game-designer).

---

## Implementation Notes

- Der Test nutzt den echten Kern des Epics `simulationskern` mit dem Fake-Speicher (Story 010) und der Wiedergabe (Story 030 des Kerns).
- Die Bestimmung der Namen kommt aus `kommandoarten()` (Story 008); der Test liest sie aus dem Journal-Wertbaum, nicht aus einer Konstante des Tests.
- Die Anwendungsregeln für Spieler, KI und Kontrollverlauf gehören dem Kern (Story 019 des Kerns); die Story prüft nur, dass Wirtschaft sie nicht umgeht.

---

## Out of Scope

- Kern-Stories 018, 027 und 030: Log, Journal und Wiedergabe selbst
- Story 022: Kommandos im Kontrollverlauf

---

## Files

- `tests/integration/wirtschaft/wirtschaft_kommando_log_test.gd`
- `src/systeme/wirtschaft/wirtschaft.gd` (nur Anpassungen, falls ein Test sie fordert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_kommando_log_test.gd` OR playtest doc

**Status**: [x] `tests/integration/wirtschaft/wirtschaft_kommando_log_test.gd` (9 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`, `production/epics/wirtschaft/story-012-kredit-tilgen.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`, `production/epics/simulationskern/story-027-journal-vor-wirkung.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`
- Unlocks: `production/epics/wirtschaft/story-022-fork-und-kontrollverlauf.md`

---

## Completion Notes

**Completed**: 2026-12-14. Umgesetzt in `tests/integration/wirtschaft/wirtschaft_kommando_log_test.gd` und `src/systeme/wirtschaft/wirtschaft.gd`.

- `kauf_buchen` meldet die Ablehnung (Betrag, Konto, Klasse) nur noch für den Spieler in E (ADR-0005 §4, Anwendung), über `_ablehnung_melden`. `wirtschaft_kauf_test.gd` angepasst: Besitzer 3 zählt kein E mehr. `wirtschaft_kauf_ungedeckt` (Programmfehler, bucht trotzdem) zählt weiter für jeden Besitzer.
- Liniennetz-Teil von AC-B1: nur als Test (Kontrollverlauf lehnt `takt_setzen` ohne E ab); kein Code in `src/systeme/liniennetz/` nötig.
- Kontrollverlauf-Test belegt die Ablehnung beim Senden im Fork (`kommando_pruefen` vor der Anwendung); eine scheiternde Anwendung im Fork tritt über den Kern nicht auf.
- Offen (game-designer, V5): GDD-Kommandotabelle `design/gdd/wirtschaft-und-abrechnung.md` nennt `kein_konto` nach `betrag_ungueltig` bei `kredit_aufnehmen` und `kredit_tilgen`; der Code folgt dieser Reihenfolge schon.

## Nachtrag 2026-12-22: zweiter Befehl derselben Sekunde

Seit Story simulationskern/077 (c841c909) rechnet der Dienst die laufende Sekunde zu Ende, bevor er ein Spielerkommando prüft. Live wird ein zweites Tilgen oder Aufnehmen derselben Sekunde deshalb beim Senden mit seinem Grund abgelehnt, und E bleibt gleich (GDD Simulationskern Regel 13, AC-21): `test_zweites_tilgen_wird_live_nur_beim_spieler_abgelehnt`, `test_zweites_aufnehmen_wird_live_nur_beim_spieler_abgelehnt`. Die wiederholte Prüfung in Phase 255 mit E+1 für den Spieler und ohne E für die KI belegen die beiden Tests `test_anwenden_…_spieler_zaehlt_e_ki_nicht` jetzt in einem Fork, in dem zwei Annahmen möglich bleiben.
