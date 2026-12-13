# Story 038: Hauptwert sichern und Marke `zwischenstand_hier`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 17: Reihenfolge beim ersten Eingriff, Marke, Wiedergabe)
**Requirement**: `TR-kern-006`, `TR-kern-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Am Ende eines Fensters sichert der Nachweis den Hauptwert; der Kern ruft dafür `fensterende_erreicht` an der richtigen Stelle. Der Journal-Eintrag des ersten Eingriffs trägt die Marke `zwischenstand_hier`. Fehlt der Zwischenstand beim Laden, entsteht er bei der Wiedergabe neu, unmittelbar bevor der markierte Eintrag wirkt, mit dem festgeschriebenen Wert von `fenster_max_s` aus der Marke.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3, Reihenfolge der Schritte 1 bis 6); ADR-0006: Prognose- und Nachweis-Pipeline (§3)
**ADR Decision Summary**: Beim ersten Eingriff eines Besuchs: Ereignisse und frühere Kommandos der Sekunde, `fensterende_erreicht`, `zwischenstand_angelegt` samt Serialisierung, Wirkung, `kommando_angenommen`, Grenze neu fragen. Weitere Eingriffe desselben Besuchs lassen 2 und 3 aus.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Die Marke und das Kommando im Journal-Eintrag tragen die Art als Namen. Packed-Array-Schreiben ohne Setter (4.7) darf bei der Serialisierung des Zwischenstands keine Änderung verlieren.

**Control Manifest Rules (this layer)**:
- Required: Reihenfolge beim ersten Eingriff eines Besuchs: Schritte 1 bis 6 (Manifest, Nachweis-Port)
- Required: Journal und Log kodieren die Kommandoart als Namen (Text)
- Forbidden: ein Aufruf des `NachweisPort`, der Zustand oder Prüfsumme ändert

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-68** GIVEN ein offenes Fenster und ein neuer Eingriff X in einem späteren Besuch, WHEN X wirkt, THEN enthält der gesicherte Hauptwert X nicht und stimmt mit dem Wert des neuen Zwischenstands überein.
- [x] **AC-72** GIVEN ein Platz älter als der Besuch, zwei Eingriffe im Journal, deren erster die Marke `zwischenstand_hier` trägt, und ein Neuladen ohne neuen Platz, WHEN geladen wird, THEN entspricht der neu angelegte Zwischenstand dem Stand unmittelbar vor dem ersten Eingriff, und der Kontrollverlauf liefert dasselbe Ergebnis wie ohne Neuladen.
- [x] **AC-76** GIVEN ein Zwischenstand, der nach einem Neuladen aus der Marke `zwischenstand_hier` neu entsteht, und eine danach geänderte Klasse-B-Datei, WHEN nachgeholt wird, THEN endet das Fenster an t0 plus dem Wert von `fenster_max_s` aus der Marke, und der gesicherte Hauptwert gleicht dem Lauf ohne Neuladen.

---

## Implementation Notes

- Der Test hängt einen `TestNachweis` an, der Aufrufe mit ihren Argumenten aufzeichnet; er prüft die Reihenfolge der Schritte 1 bis 6.
- Bei geänderten Regeldaten entfällt die Neuanlage (Story 041).

---

## Out of Scope

- Story 037: wann ein Fenster endet
- Story 040: Fenster bei langer Abwesenheit
- Story 041: Regeldaten-Änderung

---

## Files

- `src/kern/zwischenstand_ablauf.gd` (Klasse `ZwischenstandAblauf`; Name `Zwischenstand` ist durch `KontrollVerwaltung.Zwischenstand` belegt)
- `tests/integration/simulationskern/simulationskern_hauptwert_marke_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_hauptwert_marke_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün (`bash tools/ci/run-tests.sh`, Exit 0, 1338 Tests)

---

## Dependencies

- Depends on: `story-030-laden-und-journal-wiedergabe.md`, `story-037-besuch-und-fenster.md`
- Unlocks: `story-040-nachweis-vorlauf-und-fensterende.md`, `story-041-regeldaten-aenderung-beim-laden.md`

## Completion Notes (2026-12-13)

**Dateien**: `src/kern/zwischenstand_ablauf.gd` (Klasse `ZwischenstandAblauf`), `tests/integration/simulationskern/simulationskern_hauptwert_marke_test.gd`. **Abweichung von der Dateiliste**: `zwischenstand.gd` heißt anders, weil `KontrollVerwaltung.Zwischenstand` (innere Klasse) den Namen `Zwischenstand` schon belegt ("hides a global script class").
**AC**: AC-68 (`test_ac68_...`: Reihenfolge fensterende, zwischenstand, kommando, Werte 10 und 10, danach 20), AC-72 (`test_ac72_...`: gleicher Abdruck und gleiche Kontrollprüfsumme nach Neuladen), AC-76 (`test_ac76_...`: Marke trägt den alten Wert bei geänderter Klasse-B-Zahl 100, gleicher Hauptwert 11). Dazu Schritte 1 bis 6, Marke nur am ersten Eingriff, abgelehntes Kommando ohne Zwischenstand.
**Review**: nur Selbstprüfung der Kernphasen, kein eigener /code-review-Lauf. story-done: COMPLETE WITH NOTES.
**Eigene Entscheidungen**: Marke als Nutzdaten-Schlüssel `zwischenstand_hier` (Wert `fenster_max_s`). Das Kommando wird vorab mit `kommando_pruefen` geprüft; ein erst danach scheiterndes Journal lässt den Zwischenstand stehen. `EreignisLauf` gibt die `Wirkung` des Systems nicht zurück; `kommando_angenommen` erhält ein leeres `Wirkung`. `rechnen_bis` ist nur das Minimum für AC-76; Nachweis-Vorlauf und `naechste_grenze_s` im Nachholen sind Story 040.
**Offen**: Verdrahtung in `kern.gd` (Story 051); Regeldaten-Änderung beim Laden (Story 041).

## Unabhängiges Review 2026-12-13 (lead-programmer, Sprint 5)

**code-review**: Engine-Prüfung NOT ASSESSED (kein Agent-Werkzeug); eigene Phasen: APPROVED WITH SUGGESTIONS nach Fix. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Suite Exit 0.
- Behoben (Standard) `src/kern/zwischenstand_ablauf.gd` `senden`: zyklomatische Komplexität 11 (Grenze 10); Schritt 5 in `_angenommen_melden` ausgelagert. Neu: `frist_anbinden` und Sperre in `rechnen_bis` (Story 028, AC-77).
- ADVISORY `wiedergeben`: `eingriff_merken` für jeden wiedergegebenen Eingriff ohne Prüfung der Besuchsgrenze.
- ADVISORY `senden`: Scheitert `kommando_senden` nach dem Zwischenstand des ersten Eingriffs, hat der Besuch noch keinen Eingriff; ein Wiederholen legt einen zweiten Zwischenstand an.
- ADVISORY Test AC-76: Die geänderte Klasse-B-Datei ist als Konstruktorwert 100 nachgebildet. AC-72: Der Platz entsteht nach `oeffnen_feststellen(T)`.
- Widerspruch/Abweichung: `Wirkung.new()` an `kommando_angenommen` (ADR-0001 Z. 383 verlangt die Wirkung des Systems); bekannt, Nachtrag fehlt noch.
