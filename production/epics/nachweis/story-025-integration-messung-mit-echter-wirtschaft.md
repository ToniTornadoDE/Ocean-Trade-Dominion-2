# Story 025: Integration: Messung mit echter Wirtschaft, Stichtag und KI-Reaktion

> **Epic**: Nachweis
> **Status**: Blocked
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 3 bis 5; Edge Cases „Stichtag“, „KI-Reederei reagiert“; AC-50, AC-51, AC-58)
**Requirement**: `TR-nachweis-003` (Messwerte je Verlauf sekundengenau aus Haupt- und Kontrollverlauf)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Mit echtem Kern und echter Wirtschaft muss `ergebnis_BE` genau der Hauptbuchdifferenz von Haupt- und Kontrollverlauf über dasselbe Fenster entsprechen, ein Stichtag darf keinen Sprung erzeugen, und eine KI-Reaktion im Kontrollverlauf steckt im Ergebnis. Die Wirtschaft liefert dafür `wert_kumuliert` (wirtschaft/030, deren AC-4 den Stichtag schon für die Lesesicht prüft); hier geht es um den Weg durch den Nachweis.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 Messen, Halt auf der Sekundengrenze); ADR-0001: Simulationskern (Entscheidung 3 und 4, Kontrollverlauf mit Welt-Seed und KI-Kommandos)
**ADR Decision Summary**: Haupt- und Kontrollverlauf werden mit derselben Funktion gemessen, an derselben übergebenen Sekunde; der Kontrollverlauf rechnet KI-Kommandos neu und zieht mit dem Welt-Seed. Ein Ereignisrand mitten in der Sekunde `t_ende` ist kein Messpunkt.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit echtem Kern und Fake-Scheibe; bitgleiche Ergebnisse Chrome/Safari prüft der Golden-Run des Kerns.

**Control Manifest Rules (Feature)**:
- Required: Messen mit einer einzigen Funktion `messwerte_lesen` für Haupt- und Kontrollverlauf mit übergebener Sekunde.
- Forbidden: Ein Kontrollrechner rechnet nie über seine `HaltMarke` hinaus.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-50, AC-51, AC-58), auf diese Story zugeschnitten:*

- [ ] **AC-1 Hauptbuchdifferenz (GDD AC-50).** GIVEN NW-1 mit echtem Kern und echter Wirtschaft und E1 `schiffszahl_setzen(A, 3)`, WHEN das Fenster nach 28 800 s endet und der Kontrollverlauf fertig ist, THEN ist `ergebnis_BE` gleich (Erlöse − Betrieb) aus dem Hauptbuch des Hauptverlaufs minus demselben aus dem Kontrollverlauf über dasselbe Fenster.
- [ ] **AC-2 Stichtag (GDD AC-51).** GIVEN ein Stichtag in Sekunde t_s, WHEN `betriebskosten` über den Nachweis bei t_s − 1, t_s vor und nach der Stichtagsbuchung und t_s + 1 gelesen wird, THEN sind die Werte in t_s gleich, und der Abstand zweier aufeinanderfolgender Sekunden ist bei einem K höchstens 10. Dieselbe Maßnahme 1 s vor und 1 s nach dem Stichtag liefert bei gleicher Fensterlänge und unveränderter Lage dasselbe `ergebnis_BE`.
- [ ] **AC-3 KI-Reaktion (GDD AC-58).** GIVEN E1 und eine KI-Reederei, die im Kontrollverlauf anders handelt (Kern AC-35), und kein Erklärwert erreicht `ursache_min_pm`, WHEN das Fenster fertig wird, THEN ist `ursache` = 0, und der Satz nennt nur das Was.

---

## Implementation Notes

- Testaufbau wie Story 024. Für AC-2 eignen sich die Testvektoren aus wirtschaft/030 (Stichtag 21 600: 199 991, 200 000, 200 000, 200 009).
- AC-3 hängt am Satz (Story 016); bis Story 007 entschieden ist, prüft der Test nur `ursache` = 0 und den Baustein ohne Warum.

---

## Out of Scope

- Story 026: Verdrängung; Story 027: Nachholen.

---

## Files

- `tests/integration/nachweis/nachweis_messung_echt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_messung_echt_test.gd` — must exist and pass

**Status**: [x] Test angelegt; AC-1 grün nach der Fork-Korrektur (Koordinator, 2026-12-20), AC-2 Teil 1 grün, AC-2 Teil 2 und AC-3 offen

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`, `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/wirtschaft/story-030-lesesicht-wert-kumuliert-und-testvektor-anteiliger-betrieb.md`
- Unlocks: None

---

## Completion Notes

**Stand 2026-12-20: Blocked.** Datei: `tests/integration/nachweis/nachweis_messung_echt_test.gd` (2 Tests: AC-2 grün, AC-1 rot).

- **AC-1 rot (Befund A, Kontrollverlauf):** Mit echtem Kern und Wirtschaft (fünf Schiffe, `schiffszahl_setzen` auf 3, `fenster_max_s` 28 800) misst der Nachweis im Kontrollverlauf über das Fenster keinen Erlös (Erlös am Halt = Erlös am Zwischenstand = 1 327 500), im Hauptverlauf +232 500. Ein zweiter, bitgleicher Kern ohne Eingriff bucht im selben Fenster ebenfalls +232 500 (unabhängige Gegenprobe über das Hauptbuch). `ergebnis_BE` ist daher 232 500 statt der Hauptbuchdifferenz 0. Das Betriebskostenfenster stimmt (je 1 600 000). Gleiches Bild bei `takt_setzen` Stufe 2. Ursache nicht eingegrenzt (Fork rechnet Erlöse nicht mit, oder der Aufbau mit direkt angelegten Schiffen fehlt im Fork); Kandidaten: `src/kern/kern_fork.gd`, `src/kern/kontroll_verwaltung.gd` (`versuch_starten`).
- **Befund B (Host):** `Host._nachweis_zieltabellen_binden` (`src/host/host.gd`, um Zeile 580 bis 597) bindet `Nachweis.fenster_max_quelle_setzen` nie. Ohne Quelle ist `max_s` -1, `NachweisFenster.grenze_s()` liefert `KEINE_GRENZE`, und `fensterende_erreicht` Form (a) findet das Fenster nicht: der Hauptwert wird nie gesichert (Fenster bleibt `OFFEN`). Patch-Vorschlag: Kern-Zugriff auf `fenster_max_s` ergänzen und `echt.fenster_max_quelle_setzen(e.kern.fenster_max_s)` setzen. Der Test bindet die Quelle selbst.
- **Befund C (Kern):** Live schließt kein Fenster an der Grenze; nur das Nachholen (`Nachholen.scheibe_rechnen`) und `rechnen_bis` tun es, und nur wenn die Zielzeit hinter der Grenze liegt (`grenze_s < _ziel_s`). Der Test rechnet darum wie nach einer Abwesenheit bis Grenze und dann 1 s weiter.
- **AC-2 grün (Teil 1):** Betriebskosten über `NachweisMessung.messwerte_lesen` in t_s − 1, t_s, t_s + 1: Schritte liegen in 0..Obergrenze (Flotte × Tageskosten / 86 400, aufgerundet; Spieler hat im Aufbau 2 Schiffe, 19 je Sekunde) und unterscheiden sich um höchstens 1. Der Test liest nur den Wert, nicht `gueltig` (bekannte Abweichung: ohne Schiffe-Sicht zur Sekunde ist `gueltig` falsch, hier unberührt). Stichtag „vor und nach der Buchung“ getrennt nicht prüfbar (Buchung im selben Schritt).
- **AC-2 offen (Teil 2):** Gleiches `ergebnis_BE` bei Maßnahme 1 s vor und nach dem Stichtag nicht umgesetzt (wegen AC-1-Befund sinnlos).
- **AC-3 offen:** Die KI-Reederei hat keine Zuglogik (`KiReederei` lehnt jedes Kommando ab), eine Reaktion im Kontrollverlauf lässt sich nicht herstellen. Zudem liefert der Eintrag wegen Befund A `ursache` 1; Satz-Prüfung nicht umgesetzt. Blocker: KI-Epic, Befund A.

### Koordinator, 2026-12-20

- Befund A behoben: `KernFork.als_verlauf()` gab das Angebot nicht weiter, ein Fork aus einem Zwischenstand-Fork blieb auf die APIs der Geschwister-Kopien verdrahtet; der Kontrollverlauf buchte den Erlös dadurch in das Konto des Zwischenstand-Forks. Korrektur in `src/kern/kern_fork.gd` (`_angebot`), AC-1 ist grün.
- Offen und Grund für Blocked: AC-2 Teil 2 (Maßnahme 1 s vor und nach dem Stichtag) und AC-3 (KI-Reaktion, die KI hat noch keine Zuglogik). Befund B (Host bindet `fenster_max_quelle_setzen` nicht) bleibt für den Host bzw. nachweis/026.
