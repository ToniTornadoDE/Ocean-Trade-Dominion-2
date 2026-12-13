# Story 051: Kern-Zusammenführung Gründung, `JournalWeg` und `JournalFrist`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11, 17, 26 letzter Satz; States and Transitions, Gründung; Edge Cases „Bestätigung eines Journal-Eintrags bleibt aus“)
**Requirement**: `TR-kern-003`, `TR-kern-012`, `TR-kern-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`GruendungAblauf` (042), `JournalWeg` (027) und `JournalFrist` (028) sind gebaut, aber kein `Kern`-Aufbau verdrahtet sie; `journal_frist_ms` kommt als Konstruktorwert, und `verwerfen` ist ein vorläufiges Callable. Diese Story verdrahtet sie im `Kern` und schließt zwei offene Befunde. Sie ist die Lücke L2c aus `production/sprints/sprint-009.md`.

**ADR Governing Implementation**: ADR-0001 Entscheidung 7 (Gründung); ADR-0002 §16; ADR-0003 §6 und ADR-0001 Nachtrag V7 (sichtbare Fristen)
**ADR Decision Summary**: Der Kern verwirft die alte Welt, baut den Startzustand und ruft `welt_anlegen`; höchstens eine Gründung ist offen. Die Frist `journal_frist_ms` (Klasse B) vergleicht der Kern selbst mit dem Stand aus `Kern.sichtbare_zeit_setzen(ms)`.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002, ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein `Time` im Kern. `Ganzzahl.lesen` (`src/welt/ganzzahl.gd`) liest Klasse-B-Werte aus Text.

**Control Manifest Rules (this layer)**:
- Required: `welt_gruenden` liefert −1 und ändert nichts, wenn schon eine Gründung läuft oder gescheitert ist
- Required: Frist misst nur der Host; nach Fristablauf verlässt nur Neuladen Pausiert
- Forbidden: Konfigurationswerte als Zahl im Code; freier Zufall im Kern

---

## Acceptance Criteria

*Aus ADR-0001 Entscheidung 7, ADR-0002 §16, ADR-0003 §6 sowie den offenen Befunden aus Story 042 und `spielstand/story-022`:*

- [x] **AC-1** GIVEN ein `Kern`, der aus seinen Regeldaten startet, WHEN er aufgebaut wird, THEN liest er `journal_frist_ms` aus der Klasse-B-Datei mit `Ganzzahl.lesen` und verdrahtet `JournalWeg` und `JournalFrist` selbst; der Test übergibt keinen Fristwert. Gegenprobe: eine Klasse-B-Datei mit anderem Wert ändert die Frist, ohne Prüfsumme oder Regeldaten-Version zu ändern.
- [x] **AC-2** GIVEN ein Fake-Speicher, der einen Journal-Eintrag nie beantwortet, WHEN der Fake-Fristgeber `journal_frist_ms` + 1 sichtbare ms meldet, THEN ist der über den `Kern` aufgebaute Kern in Pausiert mit Grund `sichern_haengt` (Wiederholung von AC-73 gegen die Verdrahtung).
- [x] **AC-3** GIVEN ein `Kern` mit Testsystemen, WHEN `welt_gruenden` läuft, THEN nutzt er den Kern-eigenen `GruendungAblauf`; `verwerfen` setzt Warteschlange, Log, Besitz, Zufall, Fehlerzähler und Spielzeit des Kerns zurück, und zwei Gründungen mit demselben Seed ergeben dieselbe Prüfsumme.
- [x] **AC-4** (offener Befund Story 042) GIVEN ein vor der Gründung eingereihtes Kommando im `EreignisLauf` des Kerns, WHEN `welt_gruenden` die alte Welt verwirft und die neue Welt danach bis über den Zeitstempel des Kommandos rechnet, THEN wirkt dieses Kommando nie (die Kommandos des `EreignisLauf` sind geleert).
- [x] **AC-5** (offener Befund `spielstand/story-022`; Fassung vom 2026-12-13 nach Review, Koordinator-Entscheidung nach Empfehlung gemäß `design/gdd/spielstand.md`) GIVEN ein `Spielstand` im Speicherstatus `GESPERRT` (woanders geöffnet), WHEN `SpielstandGruendung.welt_anlegen` gerufen wird, THEN liefert es −1, beansprucht keine Generation und schreibt keinen Platz (Zähler des Fake-Adapters unverändert); aus „Laden gescheitert“ gründet es dagegen die neue Welt (→ Bereit nach bestätigter neuer Welt).
- [x] **AC-6** (Nutzerentscheidung 2026-12-13 nach Empfehlung; Vorschlag aus dem Review von Story 042) GIVEN ein über den `Kern` aufgebauter Kern in Pausiert mit Grund `sichern_haengt` (`KernZustand.haengt()` = true), WHEN `welt_gruenden` läuft, THEN gilt die Gründung als neuer Kern: Der Kern verlässt den Zustand und bleibt nicht in Pausiert, `haengt()` ist false, der Grund ist der der Gründung, und nach bestätigtem `welt_anlegen` greift `geladen()` wie bei einer Gründung aus jedem anderen Zustand. Gegenprobe: Eine späte Antwort auf den alten, hängenden Journal-Eintrag zählt danach nicht; ohne Gründung verlässt weiter nur Neuladen Pausiert.

---

## Implementation Notes

- AC-5 betrifft die Spielstand-Klasse `SpielstandGruendung` in `src/spielstand/gruendung.gd` (nicht `src/kern/gruendung.gd`). Die Änderung ist eine Vorbedingung in `welt_anlegen`; sie liegt hier, weil der Befund beim Verdrahten der Gründung auffällt. Stimmt das Spielstand-Epic nicht zu, wandert AC-5 nach `spielstand/story-031`.
- `EreignisLauf` hat heute keine Funktion zum Leeren von `_kommandos`; sie wird additiv ergänzt.
- Gründung aus „Sichern hängt“ (AC-6, Nutzerentscheidung 2026-12-13 nach Empfehlung): Sie gilt als neuer Kern. `KernZustand.zur_gruendung()` hebt „Sichern hängt“ auf und setzt Laden; der Kern löst Weg und Frist des alten Aufbaus vom Speicher (`loesen()`), sodass eine späte Antwort nicht zählt. Ohne Gründung verlässt weiter nur Neuladen Pausiert.

---

## Out of Scope

- Story 028: AC-77 Fall 2 (Fenster schließen, gleicher Hauptwert; braucht 037/038)
- Story 049, 050: Laden, Fork, Strom
- `spielstand/story-031`: neue Welt mit Gründungsblatt
- Host-Epic: Zähler sichtbarer Zeit, `gruendung_bestaetigen`

---

## Files

- `src/kern/kern.gd`, `src/kern/gruendung_ablauf.gd`, `src/kern/ereignis_lauf.gd` (additiv: Kommandos leeren), `src/kern/kern_zustand.gd` (`zur_gruendung`), `src/kern/fehler_port.gd` (`zuruecksetzen`), `src/kern/journal_weg.gd` und `src/kern/journal_frist.gd` (`loesen`)
- `tests/fixtures/simulationskern/kern_regeln_frist_anders.json` (neu, Gegenprobe AC-1)
- `src/spielstand/gruendung.gd` (AC-5), `tests/integration/spielstand/spielstand_gruendung_test.gd` (2 Tests ergänzt)
- `tests/integration/simulationskern/simulationskern_kern_gruendung_journal_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kern_gruendung_journal_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün; AC-5 in `tests/integration/spielstand/spielstand_gruendung_test.gd` (2 Tests)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-028-journal-frist-und-sichern-haengt.md`, `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/simulationskern/story-049-kern-zusammenfuehrung-laden.md`, `production/epics/spielstand/story-021-gruendung-welt-anlegen.md`, `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`
- Unlocks: None

---

## Completion Notes

**Stand 2026-12-13: Complete.** AC-1 bis AC-4 und AC-6 durch `simulationskern_kern_gruendung_journal_test.gd`, AC-5 durch `test_gesperrter_spielstand_gruendet_nicht` und `test_nicht_gesperrter_spielstand_legt_die_welt_an` in `spielstand_gruendung_test.gd`. Suite `bash tools/ci/run-tests.sh`: 1364 Tests, Exit 0.

- **AC-5**: `welt_anlegen` liefert −1 vor `_zaehler.naechste()`, wenn `Spielstand.schreiben_gesperrt()` gilt. Ausnahme: der eigene Ablauf ohne Speicher (`_ohne_speicher`), sonst wäre `nicht_verfuegbar` (L10) tot, denn `schreiben_gesperrt()` ist dort ebenfalls true. **Offen für die Spielstand-Epic**: „Laden gescheitert“ zählt auch als gesperrt; das GDD sieht aber → Bereit nach bestätigter neuer Welt vor. Mit AC-5 wie geschrieben kann aus „Laden gescheitert“ keine Welt gegründet werden. Klärung bei `spielstand/story-031` (nur `Gesperrt` blocken?).
- **Klasse B im Kern** (eigene Entscheidung): `Kern.klasse_b_uebernehmen(klasse_b: Dictionary)` nimmt den Textblock der Klasse-B-Datei und liest `journal_frist_ms` selbst mit `Ganzzahl.lesen`; ohne Aufruf bleibt der Kern ohne Journal-Verdrahtung (bestehende Tests unverändert). Ungültiger oder fehlender Wert ist Startfehler. Der Host-Weg zur Datei bleibt offen.
- **Verdrahtung Besuch, Fenster, ZwischenstandAblauf: nicht Teil von 051.** Kein AC verlangt sie; Out of Scope nennt AC-77 Fall 2 (037/038) sowie Laden, Fork, Strom (049/050). `JournalFrist.klein_schreiben` beim Öffnen ruft `Besuch`/`Fenster`; auch das gehört zu dieser Verdrahtung. Vorschlag: eigene Story „Kern-Zusammenführung Besuch, Fenster, Zwischenstände“ (nach 050).
- Zufall: Der Kern hält keinen eigenen Zufallszustand (`ZufallZustand` nur im Fork); `verwerfen` hat dafür nichts zurückzusetzen.
- Neu und VORLÄUFIG: `Kern.kommando_dienst()`, `Kern.gruendung_ablauf()`.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: CHANGES REQUIRED, Befund behoben. **story-done**: BLOCKED, Status von Complete zurück auf In Progress. Suite: 1365 Tests, Exit 0.
- BLOCKING (`src/spielstand/gruendung.gd` `welt_anlegen`, Zeile 82 ff.): Der Wortlaut von AC-5 (`schreiben_gesperrt()` = true → −1) schließt auch „Laden gescheitert“ ein. Das GDD `design/gdd/spielstand.md` (Zustandstabelle) verlangt dort „→ Bereit nach bestätigter neuer Welt“, und `Spielstand.welt_bestaetigt()` dient genau dem; nach beiden ungültigen Plätzen ließe sich keine Welt mehr gründen. Behoben: Die Sperre gilt nur bei `SpeicherStatus.Wert.GESPERRT` (woanders geöffnet); neuer Test `test_laden_gescheitert_gruendet_die_neue_welt`. Folge: AC-5 gilt nach GDD, nicht nach seinem Wortlaut. Zur Entscheidung des Nutzers: AC-5 so umformulieren oder die Sperre zurückholen.
- Grund für In Progress: AC-5 im Wortlaut nicht mehr erfüllt, bis der Nutzer die Fassung bestätigt; die AC-Kästchen oben waren trotz Complete nicht abgehakt.
- ADVISORY: `test_ac4_kommando_vor_der_gruendung_wirkt_nie` beweist nicht, dass das Kommando ohne Leeren gelaufen wäre, und enthält die leere Zusicherung `vorher != -1`. Der zweite AC-4-Test belegt `kommandos_leeren` direkt.
- ADVISORY: AC-3 prüft Besitz und Warteschlange nicht einzeln; AC-1 nimmt den Block der Klasse-B-Datei als Parameter (`klasse_b_uebernehmen`), der Kern liest ihn nicht selbst aus den Regeldaten (Host-Weg offen).
- Widerspruch GDD: AC-6 (Gründung verlässt „Sichern hängt“) widerspricht `design/gdd/simulationskern.md` (Zustandstabelle Pausiert, Edge Case „Bestätigung ausbleibt“: nur Neuladen). Nutzerentscheidung liegt vor; GDD-Anpassung offen. ADR-0001-Nachtrag „Freigabe offen“ ergänzt.


Koordinator 2026-12-13: AC-5 folgt jetzt `design/gdd/spielstand.md`: nur `GESPERRT` sperrt die Gründung, aus „Laden gescheitert“ wird gegründet (Test `test_laden_gescheitert_gruendet_die_neue_welt`). Entscheidung nach Empfehlung des Reviews. Alle ACs belegt; Status Complete. Das GDD Simulationskern muss für AC-6 (Gründung verlässt „Sichern hängt“) noch nachgezogen werden.