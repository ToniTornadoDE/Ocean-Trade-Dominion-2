# Story 077: Offene Ereignisse der Sekunde laufen vor der Vergabe des Log-Index

> **Epic**: Simulationskern
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11, 13, 14 und 26, Edge Case „Live, Spielzeit nicht Uhr“)
**Requirement**: keine eigene TR-ID; Fehler aus Story 074 (Commit b4c7a06f)

Der erste Eingriff eines Besuchs legt vor der Annahme einen Zwischenstand an und rechnet dafür die laufende Sekunde zu Ende. Sein Log-Index stand da schon fest und war im Journal bestätigt. War in dieser Sekunde noch ein KI-Zug offen, bekam ein KI-Kommando denselben Index. Beim Laden stand die KI auf dem Platz des Spielers: Die Wiedergabe brach dort ab, und dieser und alle späteren Eingriffe seit dem letzten Platz fehlten ohne Meldung.

**ADR Governing Implementation**: ADR-0001 (Entscheidung 2), ADR-0002 (§9 Schritte 6 und 11)
**ADR Decision Summary**: Jedes angenommene Kommando hat genau einen Log-Index; Journal und Log nennen denselben. Einträge ab dem Log-Ende des Platzes wirken beim Laden in dieser Reihenfolge.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Sind in der laufenden Sekunde ein oder mehrere KI-Züge offen, nennen Antwort, Journal und Log eines Spielerkommandos denselben Index, mit und ohne Eingriff, mit und ohne Rückstand der Uhr.
- [x] **AC-2** Nach dem Laden vor dem nächsten Platz wirken alle bestätigten Kommandos, auch auf dem Produktweg über den Host.
- [x] **AC-3** Ein abgelehntes Kommando verbraucht keinen Index und schreibt nichts ins Journal. Lehnt der Kern wegen seines Zustands ab, rechnet das Kommando nichts voraus.
- [x] **AC-4** Bricht die Wiedergabe an einer Lücke oder einem nicht planbaren Kommando ab, nennt der Kern den Log-Index und schreibt eine Warnung. Der Fehlerzähler bleibt davon unberührt.

---

## Implementation Notes

- `KommandoDienst._live_nachfuehren` rechnet vor Prüfung und Vergabe immer bis zum Ende der laufenden Sekunde, auch bei Rückstand 0 und bei einer Uhr hinter der Spielzeit. Danach steht der Kern bis zur Antwort des Journals still; es kann kein KI-Kommando dazwischenkommen.
- Das gilt nur für den Dienst des Hauptverlaufs (mit Zustandsmaschine und Uhr). Kontrollverlauf und Prognose senden in einem Fork ohne beides und rechnen wie bisher.
- Die Prüfung sieht damit den Stand nach dem KI-Zug, also den, auf den das Kommando wirkt.
- Bei einem abgelehnten Kommando laufen die offenen Ereignisse nur ein Bild früher; Reihenfolge und Spielzeit bleiben gleich.
- `Kern.wiedergabe_abbruch()` ist ein Verwaltungsdatum außerhalb der Prüfsumme.

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-2, AC-3, AC-4 | `tests/integration/simulationskern/simulationskern_log_index_offene_ereignisse_test.gd` |
| AC-2, AC-4 | `tests/integration/host/host_journal_laden_test.gd` |

Regression: `simulationskern`, `spielstand` und `host` (unit und integration), dazu `investitionen`, `nachweis` und `ki` (integration) und `wirtschaft` (unit): 2650 Fälle, 0 Fehler, 0 nicht bestanden. Keine volle Suite.

Häufigkeit: In einem Lauf über 30 000 s Spielzeit nach der Gründung mit nur einem Ereignis je Bild blieben 2 von 8 KI-Zügen in der laufenden Sekunde offen. Beide sandten kein Kommando. Der Test auf dem Produktweg stellt deshalb das vorausgehende Ereignis derselben Sekunde nach. Wie oft der Fall im normalen Spiel eintritt, ist nicht gemessen.

## Files

- `src/kern/kommando_dienst.gd`, `src/kern/zwischenstand_ablauf.gd`, `src/kern/kern.gd`
- `src/kern/journal_wiedergabe.gd`, `src/kern/regel_wechsel.gd`

## Offen

- Ein Spielstand mit schon doppelt vergebenem Index verliert die Kommandos ab dieser Stelle weiterhin; es gibt jetzt nur die Warnung. Ob das Laden sie retten oder dem Spieler melden soll, braucht eine Regel.
- Die Warnung steht nur in der Konsole und in `Kern.wiedergabe_abbruch()`; der Host liest sie nicht, der Spieler sieht nichts.
- Bricht die Wiedergabe an einem Eintrag mit Marke ab, sind Zwischenstand und Fenster dieses Eingriffs schon angelegt, obwohl er nicht wirkt. Das war schon vorher so.
- Beschädigte Einträge werden nach AC-61 ohne Meldung an den Spieler gelöscht.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
