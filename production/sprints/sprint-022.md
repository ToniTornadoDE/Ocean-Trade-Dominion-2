# Sprint 22 — 2026-12-23 to 2026-12-29

> **Daten:** echte Kalenderdaten, Folgesprint höchstens eine Woche (Nutzerentscheidung 2026-12-19).
> **PR-SPRINT:** übersprungen, Lean mode (`review_mode: lean`).
> **Planungsmodus:** Eigenständig durch den Koordinator nach Nutzervorgabe; jede Frage mit der Empfehlung beantwortet. Vorlage `sprint-021.md`. Angelegt 2026-12-19; die Arbeit an den ersten vier Stories begann am selben Tag, weil alle Bahnen frei waren.
> **Auswahl:** `python3 -I tools/produktion/story_graph.py . --frei` nach Commit `61007c18` (Stories für Identität und Prognose): frei sind identitaet/002, 003, 005, 006, 013 und prognose/001 bis 005; einstieg/009 ist Blocked auf ADR-0013 (Proposed).
> **Gerätevorgabe:** Keine Gerätetests in der Kapazität. Geräteprüfungen werden als „nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen“ vermerkt. Chromium-Läufe über das Playwright-Plugin.

## Sprint Goal

Sprint 22 legt das Fundament für das Gründungsblatt und die Prognose: Identität mit Ladeprüfung, Hausfarben, Unicode-Namen und Namensformeln (`identitaet/002` bis `008`), dazu die Modulhülle der Prognose mit Fork-Leser und die reinen Formeln (`prognose/001` bis `005`).

## Offene Entscheidungen

| ID | Frage | Wer |
|----|-------|-----|
| V1 | ADR-0013 (Schließzeiten des Nachweises für die Darstellung) annehmen; entsperrt einstieg/009 | Nutzer |
| V2 | Leseweg für die Daten des Gründungsblatts vor der Gründung (Entwurf in Arbeit, technical-director); entsperrt identitaet/010 | Nutzer nach Entwurf |
| V3 | `name_max` als Klasse-B-Wert (16 bis 32) statt Klasse A (identitaet/003, eigene Entscheidung der Story-Bahn) | Koordinator nach Empfehlung |

## Capacity

16 h, 20 % Puffer, 12,8 h verfügbar, vier Code-Bahnen. Geplant sind 10 Stories (S mit 1 h, M mit 2 h): 3 S und 7 M, zusammen 17 h. Damit liegt der Plan über der Kapazität; Stories ab `identitaet/007` rücken nur nach, wenn die ersten fertig sind.

## Bahnen

| Bahn | Story |
|------|-------|
| K | identitaet/002 Ladeprüfung des Abschnitts (S) |
| E | identitaet/006 Modul `UnicodeNamen` (M) |
| U | identitaet/003 Hausfarben-Daten und `name_max` (S) |
| S | prognose/001 Modulhülle, Port und Fork-Leser (M) |

## Tasks

| ID | Story | Größe | Abhängigkeit |
|----|-------|-------|--------------|
| S22-01 | identitaet/002 | S | – |
| S22-02 | identitaet/006 | M | – |
| S22-03 | identitaet/003 | S | – |
| S22-04 | prognose/001 | M | – |
| S22-05 | identitaet/005 | M | 001; nach S22-01 (gleiche Dateien) |
| S22-06 | identitaet/004 | M | 003 |
| S22-07 | identitaet/007 | M | 006, 003 |
| S22-08 | prognose/003 | S | – |
| S22-09 | prognose/004 | M | – |
| S22-10 | prognose/002 | M | – |
| S22-A1 | ADR-0013 Annahme durch den Nutzer, danach Daten- und Lader-Story für einstieg/009 | – | V1 |
| S22-A2 | ADR-Entwurf Leseweg des Gründungsblatts | – | – |

## Carryover from Previous Sprint

- einstieg/009 (Blocked auf ADR-0013).
- Folgearbeit aus Sprint 21: Prüfschritte 5.5 und 5.6 für ADR-0009, 0010, 0012; Ort der öffentlichen Auslieferung (ADR-0012); Gerätewerte für `kodier_anteil`; gemeinsame Vergabe der Auftrags-IDs (einstieg/010); `PlattformPort` und Schriftskalierung (ADR-0009 §2, §11) ohne Epic.

## Risks

- `prognose/001` berührt den Kern und den Host; Überschneidung mit späteren Identität-Stories in `host.gd` möglich. Gegenmaßnahme: Bahnen melden gemeinsame Dateien, der Koordinator ordnet nach.
- `identitaet/003` hebt die Regeldaten-Version; Golden- und Prüfsummen-Tests können sich ändern.

## Definition of Done

- Jede Story mit unabhängigem Review (`caveman:cavecrew-reviewer`), Befunde behoben, Tests grün, volle Suite vor dem Commit grün.
- Sichtbare Stories mit Screenshot aus Chromium in `production/qa/evidence/`.
