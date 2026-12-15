# Story 062: Log-Lesesicht mit Nutzdaten und Besuchsgrenze

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 17, Zeile Brennpunkte und Maßnahmen in der Schnittstellentabelle); `design/gdd/brennpunkte-und-massnahmen.md` (Regel 11)
**Requirement**: `TR-brennpunkte-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund brennpunkte/011: Die Log-Lesesicht reicht für Brennpunkte Regel 11 nicht aus.
- `LogEintrag` sagt nicht, worauf ein Kommando wirkt.
- Die Besuchsgrenze gibt es nicht als Log-Index.
- `log_lesen` gibt es nur in `KernFork.ForkLesesicht`.
- Ein Fachsystem erreicht den `LesesichtPort` nicht.

**ADR Governing Implementation**: ADR-0005 §7 (Nachtrag 2026-12-15 „Log-Lesesicht“, vom Nutzer freigegeben am 2026-12-15); ADR-0005 §3 (`LesesichtRegister`)
**ADR Decision Summary**: `LogEintrag` trägt eine tiefe Kopie der Nutzdaten ohne `neue_quellen`. `besuch_log_beginn()` ist abgeleitet: Beim Öffnen gilt die Länge des Logs. Setzt nach dem Laden derselbe Besuch fort, gilt die längste Folge am Ende des Logs mit Abständen unter `besuch_pause_s`, auch bis zu `zuletzt_aktiv`; ohne Öffnen und ohne Log gilt 0. `LesesichtRegister` erhält `log_lesen(ab_index, max_n)` und `besuch_log_beginn()`. Im Fork liest es das Log des Forks und den Grenzwert des Hauptverlaufs beim Erzeugen.
**ADR Version**: 2026-12-15 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; `Dictionary.duplicate(true)` für die Kopie.

---

## Acceptance Criteria

- [x] **AC-1** Ein angenommenes Spielerkommando mit Nutzdaten erscheint in `log_lesen` mit gleichen Nutzdaten. Der Schlüssel `neue_quellen` fehlt. Eine Änderung an der gelesenen Kopie ändert weder das Log noch einen zweiten Lesevorgang.
- [x] **AC-2** `besuch_log_beginn()` ist nach einem festgestellten Öffnen gleich der Länge des Logs zu diesem Zeitpunkt. Kommandos danach liegen bei Index ≥ Grenze, Kommandos davor bei Index < Grenze.
- [x] **AC-3** Kein Öffnen seit dem Start und leeres Log: `besuch_log_beginn()` ist 0.
- [x] **AC-4** Laden mit fortgesetztem Besuch, Log [t=100, t=5000, t=5100], `zuletzt_aktiv` 5200 und `besuch_pause_s` 1800: Die Grenze ist 1, weil der Abstand von 100 zu 5000 die Pause überschreitet. Laden mit Öffnen setzt die Grenze auf die Länge des Logs.
- [x] **AC-5** `LesesichtRegister.log_lesen` und `besuch_log_beginn` liefern im Hauptverlauf dasselbe wie der `LesesichtPort` des Kerns. Im Fork liest das Register das Log des Forks, und die Grenze ist der Wert des Hauptverlaufs beim Erzeugen. Ein Kommando im Fork erscheint nicht im Log des Hauptverlaufs.
- [x] **AC-6** `log_lesen(ab, max_n)` liefert höchstens `max_n` Einträge ab `ab`. Ein Index außerhalb des Logs liefert ein leeres Array, ohne E.
- [x] **AC-7** Prüfsumme, Golden Run und Journal-Wiedergabe sind unverändert, weil die Grenze nicht im Zustand liegt. Die Gesamtsuite ist grün.

---

## Implementation Notes

- Die Grenze gehört zum Kern, nicht zu `Besuch`: Nur der Kern kennt das Log. `Besuch.oeffnen_feststellen` liefert schon true bei einem Öffnen.
- Der Ladepfad steht in `kern.gd` um `_besuch.laden(...)` (dort wird `letzter_eingriff_s` aus dem Log bestimmt).
- Der `LesesichtPort` des Hauptverlaufs ist bisher nur im Fork umgesetzt. Prüf, ob der Kern eine eigene Umsetzung braucht. Wenn ja, halt sie knapp.
- Die KI liest das Log weiterhin nicht (ADR-0005 §7, Tabelle Lesewege).

---

## Out of Scope

- Brennpunkte „Bearbeitet“: brennpunkte/011
- Speichern der Grenze (bewusst abgeleitet)

---

## Files

- `src/kern/log_eintrag.gd`, `src/kern/kommando_log.gd`, `src/kern/kern.gd` (knapp), `src/kern/kern_fork.gd`, `src/kern/modul/lesesicht_register.gd`, `src/kern/ports/lesesicht_port.gd`
- `src/kern/kern_lesesicht_port.gd` (neu, Port des Hauptverlaufs), `src/kern/kern_lesesicht_port.gd.uid` (vom Import)
- `tests/unit/simulationskern/simulationskern_log_lesesicht_test.gd`

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_log_lesesicht_test.gd` — must exist and pass

**Status**: [x] Test liegt vor, 9 Tests grün; Gesamtsuite Exit 0 (2026-12-15)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/simulationskern/story-037-besuch-und-fenster.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`
- Unlocks: `production/epics/brennpunkte/story-011-bearbeitet-aus-dem-besuchslog.md`

---

## Completion Notes

- Umsetzung: `LogEintrag.aus_kommando` (tiefe Kopie ohne `neue_quellen`), `KommandoLog.lesen` und `besuch_beginn_ableiten`, `LesesichtRegister.log_binden/log_lesen/besuch_log_beginn`, `KernLesesichtPort` mit `Kern.lesesicht_port()`, Grenze in `kern.gd` (Öffnen, Laden, Neubau) und in `KernFork.Verlauf`.
- Entscheidung: `LesesichtPort.besuch_log_beginn()` ist nicht abstrakt (Standard 0), damit bestehende Fakes (auch `tests/unit/brennpunkte/doubles/kern_double.gd`) nicht brechen. Brennpunkte/011 sollte im Double überschreiben.
- Entscheidung: Die Ableitung beim fortgesetzten Besuch zählt nur Spielerkommandos; KI-Kommandos würden den Besuch fälschlich verlängern. Journal-Einträge, die nach dem Laden wiedergegeben werden, fließen nicht in die Ableitung ein (Grenze eher zu spät, nie fälschlich „bearbeitet“).
- Entscheidung: Der Kern prüft beim Laden mit `Besuch.ist_oeffnen` (ändert nichts) gegen `UhrPort.jetzt_s()`; `oeffnen_feststellen` wird beim Laden weiterhin nicht gerufen.
- Review (2026-12-15, `/code-review` als Phasen, ohne Hilfsagent): keine Required Changes. Suggestions: (1) AC-7 hat keinen eigenen Test; belegt durch Gesamtsuite, Golden Run und Journal-Wiedergabe (Grenze liegt nicht im Zustand). (2) `Kern._besuch_log_beginn` und `LesesichtRegister._besuch_log_beginn` halten denselben Wert doppelt; einer reichte. (3) Die Standardantwort 0 in `LesesichtPort.besuch_log_beginn()` kann in einem Fake still falsch lesen; brennpunkte/011 muss im Double überschreiben. Engine-Review durch einen unabhängigen Spezialisten lief nicht (kein Hilfsagent); eigene Prüfung ohne Befund (typisiert, keine Post-Cutoff-API, kein Node/Time/OS/Engine im Kern).
- Abweichung zur ADR (ADVISORY): ADR §7 spricht bei der Ableitung von „Einträgen“, der Kern zählt nur Spielerkommandos; `log_lesen` liefert weiterhin alle angenommenen Kommandos. Wirkung nur in Richtung „eher später“.
- story-done: COMPLETE WITH NOTES, geschlossen 2026-12-15. Reviewed by: self, no independent review. Eigene Entscheidungen (oben) übernommen. `production/sprint-status.yaml` und EPIC.md nicht angefasst.
