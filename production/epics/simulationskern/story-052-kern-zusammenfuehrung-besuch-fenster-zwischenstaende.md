# Story 052: Kern-Zusammenführung Besuch, Fenster, Zwischenstände

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln zu Besuch, Fenster und Zwischenständen; States and Transitions, Pausiert mit Grund `sichern_haengt`; Edge Case „Bestätigung eines Journal-Eintrags bleibt aus“)
**Requirement**: `TR-kern-012`, `TR-kern-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`Besuch`, `Fenster` und `ZwischenstandAblauf` (Stories 037, 038) sind gebaut und getestet, aber kein `Kern`-Aufbau verdrahtet sie. Die Rechensperre bei offener Journal-Frist steht heute nur in `ZwischenstandAblauf.rechnen_bis` (Commit 42ff4abb), nicht im echten `EreignisLauf` bzw. `Kern`. `ZwischenstandAblauf._angenommen_melden` übergibt `NachweisPort.kommando_angenommen` eine leere `Wirkung.new()`, weil `EreignisLauf._kommando_ausfuehren` die `Wirkung` aus `Fachsystem.kommando_anwenden` verwirft und nur `bool` liefert. Diese Story verdrahtet die drei Bausteine im `Kern` und schließt die Lücke, die die Completion Notes von Story 051 als eigene Story vorschlagen („Verdrahtung Besuch, Fenster, ZwischenstandAblauf: nicht Teil von 051“). Sie wurde bei der Planung von Sprint 11 angelegt.

**ADR Governing Implementation**: ADR-0001 (Nachweis-Schritte 1 bis 6, `NachweisPort.kommando_angenommen` mit Wirkung, Z. 383); ADR-0002 §16; ADR-0003 §6 und ADR-0001 Nachtrag V7 (sichtbare Fristen)
**ADR Decision Summary**: Nach der Wirkung jedes angenommenen Spielerkommandos im Hauptverlauf (Live und Wiedergabe) meldet der Kern dem Nachweis Kommando, Log-Index, Zeit und die Wirkung; der Kern legt die zurückgegebenen Kontrollaufträge in der Verwaltung ab. Wartet die Journal-Frist auf eine Bestätigung oder ist sie abgelaufen, rechnet der Kern nicht weiter.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002, ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein `Time` im Kern. Typisierte Rückgaben: Ändert sich `_kommando_ausfuehren` von `bool` auf `Wirkung`, braucht jeder Pfad ein explizites `return`.

**Control Manifest Rules (this layer)**:
- Required: Frist misst nur der Host; nach Fristablauf verlässt nur Neuladen Pausiert (Ausnahme Gründung, Story 051 AC-6)
- Required: Nachweis nur über `NachweisPort`, nie über eine konkrete Klasse
- Forbidden: Konfigurationswerte als Zahl im Code; freier Zufall im Kern
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus ADR-0001 (Nachweis-Schritte, Z. 383), ADR-0003 §6, den Stories 037, 038, 051 und dem Commit 42ff4abb:*

- [x] **AC-1** GIVEN ein `Kern`, der mit `klasse_b_uebernehmen` aus seinen Regeldaten aufgebaut ist, WHEN er startet, THEN baut er `Besuch`, `Fenster` und `ZwischenstandAblauf` selbst auf; `Fenster.frist_anbinden` und `ZwischenstandAblauf.frist_anbinden` erhalten dieselbe `JournalFrist`-Instanz wie der Kern (Identitätsvergleich im Test, kein zweiter Fristwert). Gegenprobe: Ohne `klasse_b_uebernehmen` gibt es keine Frist und keine Sperre, und die bestehenden Kern-Tests laufen unverändert.
- [x] **AC-2** GIVEN ein über den `Kern` aufgebauter Kern mit Fake-Speicher und Fake-Nachweis, WHEN der Kern ein Fenster öffnet, THEN zählt der Fake-Speicher genau einen Aufruf `klein_schreiben` mit Schlüssel `&"zielzeit"` (`Fenster.SCHLUESSEL_ZIELZEIT`) und dem Fensterende als Wert, gerufen über `JournalFrist.klein_schreiben` (nicht direkt über `SpeicherPort`), und `JournalFrist.offen()` ist true, bis der Fake-Speicher ihn bestätigt (Review-Befund aus Story 028, „`klein_schreiben` beim Öffnen“).
- [x] **AC-3** GIVEN ein über den `Kern` aufgebauter Kern, dessen `JournalFrist` auf eine Bestätigung wartet (`offen()` = true), WHEN `auf_zielzeit_vorruecken` und `nachholen_scheibe` gerufen werden, THEN bleibt `spielzeit_s()` gleich, kein Ereignis und kein Kommando des `EreignisLauf` wird ausgeführt, und der Fake-Nachweis erhält keinen Aufruf. Nach der Bestätigung durch den Fake-Speicher rechnet der Kern beim nächsten Aufruf bis zur Zielzeit weiter.
- [x] **AC-4** GIVEN ein über den `Kern` aufgebauter Kern in Pausiert mit Grund `sichern_haengt` (Fake-Fristgeber meldet `journal_frist_ms` + 1 sichtbare ms), WHEN `auf_zielzeit_vorruecken` und `nachholen_scheibe` gerufen werden, THEN bleibt `spielzeit_s()` gleich; eine späte Bestätigung hebt die Sperre nicht auf (nur Neuladen oder Gründung, Story 051 AC-6). Die Sperre prüft der Kern-Weg (`EreignisLauf` bzw. `Kern`); `ZwischenstandAblauf.rechnen_bis` rechnet bei offener oder hängender Frist weiterhin nichts und prüft dieselbe Instanz wie in AC-1. Test: Beide Wege werden bei hängender Frist gerufen, `spielzeit_s()` bleibt in beiden gleich.
- [x] **AC-5** GIVEN ein Testsystem, dessen `kommando_anwenden` eine bekannte `Wirkung` liefert, und ein Spion-`NachweisPort`, WHEN ein angenommenes Spielerkommando im Hauptverlauf des Kerns wirkt (Live und Journal-Wiedergabe), THEN erhält `NachweisPort.kommando_angenommen` genau diese `Wirkung` (gleiche Felder, nicht `Wirkung.new()`), mit Kommando-Kopie, Log-Index und Zeit; `EreignisLauf._kommando_ausfuehren` gibt die `Wirkung` zurück, bei fehlendem Kommando `null` und E steigt um 1 wie bisher. Gegenprobe: Der Platzhalter `Wirkung.new()` in `src/kern/zwischenstand_ablauf.gd` (`_angenommen_melden`) ist entfernt.
- [x] **AC-6** GIVEN zwei über den `Kern` aufgebaute Kerne mit demselben Seed und derselben Kommandofolge, einer mit verdrahtetem Nachweis und einer ohne, WHEN beide bis zur selben Zielzeit rechnen, THEN ist die Prüfsumme des Hauptverlaufs gleich (Nachweis und Fenster ändern den Hauptverlauf nicht), und die vom Nachweis zurückgegebenen Kontrollaufträge liegen in der Verwaltung des Kerns.

---

## Implementation Notes

- Reihenfolge der Verdrahtung wie in Story 051: Ohne `klasse_b_uebernehmen` bleibt der Kern ohne Journal-Verdrahtung; dann hat er auch keine Frist für `Fenster` und `ZwischenstandAblauf`.
- `_kommando_ausfuehren` liefert heute `bool`. Die Umstellung auf `Wirkung` schlägt auf `_ereignis_ausfuehren` und `_eintrag_abarbeiten` durch; deren Rückgabe (`bool`) bleibt, sie prüfen `!= null`.
- Die Sperre gehört an die Stelle, an der der Kern Zeit vorrückt (`auf_zielzeit_vorruecken`, `nachholen_scheibe` bzw. `EreignisLauf.bis`), damit kein Weg an ihr vorbeiführt.

---

## Out of Scope

- Story 050: Fork, Ereignisstrom und Kostensonde im Kern
- Story 024: Logbuch-Zusammenfassungen (Lücke L4)
- `spielstand/story-030`: Übernahme des Kern-Ladens im Spielstand
- Host-Epic: Zähler sichtbarer Zeit, Weg zur Klasse-B-Datei

---

## Files

- `src/kern/kern.gd` (Aufbau und Verdrahtung, Sperre beim Vorrücken)
- `src/kern/ereignis_lauf.gd` (`_kommando_ausfuehren` gibt `Wirkung` zurück; Aufrufer `_ereignis_ausfuehren`, `_eintrag_abarbeiten`)
- `src/kern/zwischenstand_ablauf.gd` (`_angenommen_melden` mit echter Wirkung, Sperre über den Kern-Weg)
- `src/kern/fenster.gd`, `src/kern/besuch.gd`, `src/kern/journal_frist.gd` (nur falls die Verdrahtung Anpassungen braucht)
- `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-037-besuch-und-fenster.md`, `production/epics/simulationskern/story-038-hauptwert-sichern-und-marke.md`, `production/epics/simulationskern/story-051-kern-zusammenfuehrung-gruendung-journal.md`
- Unlocks: None
- Vermerk 2026-12-13 (producer, Planung Sprint 11): Keine Kante auf Story 050, obwohl die Completion Notes von 051 „nach 050“ vorschlagen. 050 hängt an Story 024 (Lücke L4) und ist nicht frei; eine Kante würde diese Story ohne fachlichen Grund sperren. Die Stories teilen `src/kern/kern.gd` und `src/kern/ereignis_lauf.gd` und laufen nur nacheinander.

---

## Completion Notes

**Completed**: 2026-12-13. Tests: `tests/integration/simulationskern/simulationskern_kern_besuch_fenster_test.gd` (11, grün).

- `EreignisLauf.kommando_haken_setzen`: Lauf ruft nach der Wirkung jedes Kommandos den Haken (Kommando, Log-Index, Zeit, Wirkung); `_kommando_ausfuehren` gibt `Wirkung` zurück (null ohne Kommando, E+1). `ZwischenstandAblauf` bindet `_angenommen_melden` als Haken; der Platzhalter `Wirkung.new()` ist weg. Gilt für Live und Wiedergabe; Forks erben den Haken nicht.
- `Kern.klasse_b_uebernehmen` liest jetzt fünf Werte (`journal_frist_ms`, `besuch_pause_s`, `fenster_min_s`, `fenster_max_s`, `zuletzt_aktiv_takt_s`), alle Pflicht. Neu: `kontroll_grenzen_setzen` (VORLÄUFIG, Klasse A), Zugriffe `zwischenstand_ablauf()`, `besuch()`, `fenster()`, `kontroll_verwaltung()`.
- Sperre: `Kern._frist_sperrt()` in `auf_zielzeit_vorruecken` und `nachholen_scheibe`; nicht in `EreignisLauf.bis`, weil `KommandoDienst` dort nach der Journal-Bestätigung rechnet.
- Öffnen: `Kern.sichtbarkeit_setzen(true)` ruft `Besuch.oeffnen_feststellen` und `Fenster.oeffnen`. Das Laden (Besuch.laden mit `zuletzt_aktiv`) fehlt noch: spielstand/story-030.
- Fehlerbehebung: `_uhr_lesen` löschte den Grund `sichern_haengt`; jetzt nicht mehr im Zustand „hängt“.
- Offen: `Verlauf` des Kerns ohne Welt-Seed (Story 050); alte `Besuch`/`Fenster` bleiben nach Neuaufbau am Speicher-Signal hängen (harmlos, kein `loesen`); späteres `journal_frist_anbinden` bindet den Ablauf nicht um.
- Suite: 1418 Tests, nur `tests/unit/schiffe/schiffe_umlauf_quelle_test.gd` rot (fremd, nicht angefasst), daher Exit 100.
