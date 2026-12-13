# Story 042: Gründung einer neuen Welt (`welt_gruenden`)

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26, letzter Satz; States and Transitions, Absatz zur Gründung, Nachzug 2026-12-11)
**Requirement**: `TR-kern-012`, `TR-kern-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Host orchestriert die Gründung; der Kern baut den Startzustand, der Spielstand schreibt ihn. `welt_gruenden(gruendung)` liefert −1, wenn schon eine Gründung läuft oder gescheitert ist. Sonst verwirft der Kern die alte Welt, geht nach Laden, lehnt Spielerkommandos mit `nicht_live` ab, ruft `startzustand_anlegen` in Systemordnung und danach die Ableitungen, schreibt über `SpeicherPort.welt_anlegen` und geht je nach Antwort nach Live, bleibt in Laden oder meldet „woanders geöffnet“.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 7); ADR-0002 §16
**ADR Decision Summary**: Der Welt-Seed kommt vom Host (`Crypto.generate_random_bytes`, 4 Byte, 0 bis 2^32−1); der Kern nutzt keinen freien Zufall; in Tests kommt der Seed aus der Fixture. Der Startzustand entsteht ohne Kommando-Log.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. `Crypto` ist Host-Sache; der Kern bekommt den Seed als Feld von `Gruendung`.

**Control Manifest Rules (this layer)**:
- Required: `welt_gruenden` liefert −1 und ändert nichts, wenn schon eine Gründung läuft oder eine gescheitert ist
- Required: Der Kern-Status meldet Laden mit Grund `&"gruendung"` beziehungsweise `&"gruendung_gescheitert"`
- Forbidden: freier Zufall im Kern; Kommando-Log für den Startzustand

---

## Acceptance Criteria

*Das GDD hat zur Gründung kein eigenes AC (Nachzug 2026-12-11 steht nur in States and Transitions und in TR-kern-012 und TR-kern-015). Die Kriterien stammen aus ADR-0001 Entscheidung 7; ein ergänzendes GDD-AC ist im Abschlussbericht als offener Punkt genannt:*

- [x] GIVEN eine laufende Gründung, WHEN `welt_gruenden` erneut gerufen wird, THEN liefert es −1 und ändert nichts.
- [x] GIVEN eine Gründung mit Seed aus der Fixture, WHEN sie läuft, THEN steht der Kern in Laden mit Grund `&"gruendung"`, lehnt Spielerkommandos mit `nicht_live` ab, ruft `startzustand_anlegen` in Systemordnung (`identitaet` zuerst), danach die Ableitungen, ohne Eintrag im Kommando-Log.
- [x] GIVEN die Antwort des Speichers `&"ok"`, `&"nicht_verfuegbar"`, `&"gescheitert"` oder `&"woanders_geoeffnet"`, WHEN `welt_angelegt` eintrifft, THEN geht der Kern über Nachholen mit 0 Scheiben nach Live, ohne Platzbestätigung nach Live (Spielerkommandos `nicht_gesichert`), bleibt mit leeren Lesesichten in Laden (`&"gruendung_gescheitert"`) beziehungsweise in Laden mit Grund „woanders geöffnet“.
- [x] Zwei Läufe mit demselben Seed und denselben Gründungsdaten ergeben dieselbe Prüfsumme.

---

## Implementation Notes

- Die Gründung ruft `NachweisPort.zuruecksetzen(null)`, bevor die Grenze neu gefragt wird.
- Der Grund „Gründung läuft“ gehört in `kern_status()`; die UI gehört dem Einstieg-Epic.
- Der Fake-Speicher liefert alle vier Antworten (Story 010); eine Gegenprobe prüft den Normalfall.

---

## Out of Scope

- Host-Epic: `gruendung_bestaetigen` und Seed-Erzeugung
- Spielstand-Epic: `welt_anlegen` mit zwei Plätzen
- Identitäts-Epic: Inhalt des Abschnitts `identitaet`

---

## Files

- `src/kern/gruendung_ablauf.gd` (Klasse `GruendungAblauf`)
- `src/kern/spielzeit.gd` (additiv: `zuruecksetzen`)
- `tests/integration/simulationskern/simulationskern_welt_gruenden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_welt_gruenden_test.gd` — must exist and pass

**Status**: [x] `tests/integration/simulationskern/simulationskern_welt_gruenden_test.gd`, 8 Tests grün

---

## Dependencies

- Depends on: `story-008-fachsystem-basis-und-modul-registrieren.md`, `story-011-testsysteme-und-ki-stub.md`, `story-013-spielzeit-und-zielzeit.md`, `story-029-laden-und-platzwahl.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-13
- AC-1 bis AC-4 durch 8 Tests belegt. Suite: nur `simulationskern_journal_frist_test.gd > test_versteckter_tab_verbraucht_keine_frist` (Story 028, parallel) schlägt fehl; fremd, nicht angefasst.
- Entscheidungen: `GruendungAblauf` nimmt die Teile über den Konstruktor, `verwerfen: Callable(start_s)` setzt Warteschlange, Log, Besitz, Zufall, Fehlerzähler und Spielzeit zurück (VORLÄUFIG bis zur Zusammenführung in `Kern`); neue Spielzeit startet bei der gültigen Uhr, sonst 0, damit Nachholen 0 Scheiben hat; `woanders_geoeffnet` sperrt wie `gescheitert` bis `neu_geladen()`; Lesesichten bei Scheitern = neues leeres `LesesichtRegister` (Register ist Platzhalter).
- Offen: Abschnitte gehen wie in `Kern._sichern` als `String`-Schlüssel mit `werte()` an `welt_anlegen`; `SpielstandGruendung.welt_anlegen` liest `PlatzFormat.Abschnitt` mit `.inhalt`. Zusammenführung (Kern/Story 030 oder 032) muss das angleichen. Kein ergänzendes GDD-AC; Abschnitt `kern`/`besitz` (V10) nicht geschrieben.

### Unabhängiges Review und story-done (2026-12-13, Sprint 8)
**Review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE. Die vier Kriterien sind durch 8 Tests belegt (auch `nicht_live`, `nicht_gesichert`, Systemordnung), Suite 1167 Tests, Exit 0.
- Vorschlag: `KernZustand.zur_rueckfrage()` (`gruendung_ablauf.gd` Z. 80) ist bei „Sichern hängt“ ohne Wirkung; eine Gründung aus diesem Zustand bliebe in Pausiert, und `geladen()` griffe nicht. GDD und ADR sagen dazu nichts; Entscheidung des Nutzers nötig.
- Vorschlag: `welt_gruenden` liefert −1 sowohl für „läuft/gescheitert“ als auch bei `id < 0` des Speichers (Z. 102 bis 104); der Aufrufer unterscheidet sie über `gesperrt`/`laeuft` nur indirekt.
- Information: `verwerfen` muss auch `EreignisLauf._kommandos` leeren; `EreignisLauf` bietet dafür noch keine Funktion (bei der Zusammenführung ergänzen).
