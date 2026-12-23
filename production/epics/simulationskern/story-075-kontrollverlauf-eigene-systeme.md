# Story 075: Der Kontrollverlauf aus dem geladenen Datensatz rechnet mit eigenen Systemen

> **Epic**: Simulationskern
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 16 bis 18), `design/gdd/nachweis.md` (Regeln 3 und 5)
**Requirement**: keine eigene TR-ID; Fehler in der Umsetzung von ADR-0015 Lücke 4, Regel 4

Im Tipplauf vom 2026-12-22 (`production/qa/evidence/eo-tippen-2026-12-22.md`, zweiter Tipplauf, Befund 3) ergab derselbe Eingriff einmal „190 TEU weniger, −9 975,00 Geld“ und einmal „0,00 Geld“. Ursache ist das Neuladen. `KernFork.aus_stand` liest die Systeme aus dem Datensatz, übernahm aber das API-Angebot des Hauptverlaufs. `erzeugen` ersetzt darin nur APIs, die zu den übergebenen Systemen gehören, und fand keine. Die Systeme des Kontrollverlaufs riefen deshalb die des Hauptverlaufs auf: Der Vergleich war falsch, und die Rechnung veränderte die laufende Welt.

**ADR Governing Implementation**: ADR-0015 (Lücke 4, Regel 4); ADR-0005 (§3); ADR-0001 (Entscheidung 4)
**ADR Decision Summary**: Ein Fork teilt keinen Zustand mit dem Hauptverlauf. Jede Kopie holt ihre APIs aus dem Angebot des Forks.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Eingriff, Verstecken, Schließen, 48 Stunden Abwesenheit, Laden: Ergebnis, Erklärwert und Ursache gleichen dem Lauf ohne Verstecken und Neuladen.
- [x] **AC-2** In demselben Vergleich gleichen sich alle Abschnitte des Kerns und der Fachsysteme.
- [x] **AC-3** Nach dem Neuladen führt von keiner Kopie (Prognose, geladener Zwischenstand, Kontrollverlauf daraus) ein Verweis zu einem System oder einer API des Hauptverlaufs.
- [x] **AC-4** Nach dem Neuladen ändert keine Kommandoart in einer Prognose oder einem Kontrollverlauf, samt 48 Stunden Rechnung, einen Abschnitt oder den Fehlerzähler des Hauptverlaufs.

---

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-2 | `tests/integration/host/host_eingriff_zwischenstand_test.gd` (`test_neuladen_aendert_weder_ergebnis_noch_welt`) |
| AC-3, AC-4 | `tests/integration/host/host_fork_trennung_test.gd` |

Ohne die Änderung weichen bei AC-1 und AC-2 das Ergebnis sowie `kern`, `liniennetz` und `engpass` ab. Bei AC-4 ändert dann jede Kommandoart im Kontrollverlauf auch `wirtschaft` und den Fehlerzähler der echten Welt. Prognosen bestehen AC-3 und AC-4 auch ohne die Änderung.

AC-3 und AC-4 lesen Systeme und Kommandoarten aus dem Kern. Ein neues System ist damit erfasst. Eine neue Kommandoart ohne Nutzdaten im Test lässt ihn scheitern.

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite.

---

## Files

- `src/kern/kern_fork.gd`
- `tests/integration/host/host_eingriff_zwischenstand_test.gd`
- `tests/integration/host/host_fork_trennung_test.gd`

---

## Offen

- Bereits festgeschriebene falsche Ergebnisse und veränderte Welten in vorhandenen Spielständen bleiben, wie sie sind.
- Im Browser und auf dem iPhone nicht geprüft.
