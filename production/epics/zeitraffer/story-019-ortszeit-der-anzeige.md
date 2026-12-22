# Story 019: Alle gezeigten Zeiten in Ortszeit

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (angelegt; umgesetzt, Abschluss mit `/story-done` steht aus)

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (UI Requirements, F3, AC-39); `design/gdd/wirtschaft-und-abrechnung.md` (Regel 9)
**Requirement**: keine eigene TR-ID; TR-messung-002 für den Versatz

Das Spiel zeigte alle Zeiten in UTC. Der Nutzer hat am 2026-12-22 entschieden, dass es die Ortszeit des Geräts zeigt. Nur die Anzeige rechnet um.

**ADR Governing Implementation**: ADR-0003 (§3, Zeitzonenversatz aus `HostEingaenge.zeitzone_versatz_s()`)
**ADR Decision Summary**: Der Versatz kommt nur aus dieser Methode, im Web aus `new Date().getTimezoneOffset()`, sonst 0.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Wochentag und Uhrzeit, Uhrzeit allein und der Stichtag in Kontor und Abrechnungsbogen stimmen bei Versatz 0, +1 h, +2 h, −5 h und +5 h 30 min, auch über den Tageswechsel (GDD AC-39).
- [x] **AC-2** Tagesgruppen im Logbuch wechseln um 00:00 Ortszeit.
- [x] **AC-3** Zeitstriche liegen auf vollen Vielfachen der Ortszeit, der lange Strich auf 00:00 Ortszeit.
- [x] **AC-4** Der Host gibt eine einzige Instanz an Oberfläche und Zeitraffer; jedes Öffnen liest den Versatz neu. Spielzeit und Stichtage bleiben in Weltzeit.
- [x] **AC-5** Kein Test dieser Story hängt von der Zeitzone des Rechners ab.
- [x] **AC-6** Die Sicherungszeit im Menü Spielstand und im Export des Meldebildschirms nutzt denselben Versatz statt `Time.get_time_zone_from_system()`.

---

## Implementation Notes

- `Ortszeit` (`src/anzeige/ortszeit.gd`) ist die einzige Umrechnungsstelle. `ZeitrafferBildWerte` und `Abrechnungsbogen.Werte` halten eine Instanz; ohne Host gilt Versatz 0.
- Texte für andere Oberflächen: `ZeitrafferBildWerte.zeit_text` und `uhr_text`. Im Host steht die Instanz unter `Ergebnis.ortszeit`.
- Tests geben den Versatz über `Host.Eingaben.versatz_quelle` vor.
- Ein Versatz je Zeitpunkt bräuchte eine Änderung an ADR-0003 §3. Es gilt der aktuelle Versatz; nach einer Zeitumstellung stehen ältere Einträge eine Stunde verschoben (im GDD festgehalten).

## Test Evidence

| AC | Test |
|---|---|
| AC-1 bis AC-3 | `tests/unit/zeitraffer/ortszeit_test.gd` |
| AC-4, AC-6 | `tests/integration/host/host_rueckkehr_zeiten_test.gd` (Menü Spielstand: dieselbe Instanz) |
| Bild, Gerät in Berlin | [Rückkehr-Blatt](../../qa/evidence/zeitraffer-019-berlin-blatt.png), [Kontor](../../qa/evidence/zeitraffer-019-berlin-kontor.png), [Export](../../qa/evidence/zeitraffer-019-berlin-export.png) |
| Bild, Gerät in Kolkata (+5 h 30 min) | [Rückkehr-Blatt](../../qa/evidence/zeitraffer-019-kolkata-blatt.png) |

Die Bilder stammen aus Chromium mit nachgestellter Zeitzone. Die Exportzeile des Meldebildschirms hat keinen eigenen Test für die Zeitzone.

## Files

- `src/anzeige/ortszeit.gd` (neu)
- `src/anzeige/zeitraffer/zeitraffer_bild_werte.gd`, `logbuch_blatt.gd`, `streifen_geometrie.gd`, `logstreifen_zeichen.gd`
- `src/anzeige/oberflaeche/abrechnungsbogen.gd`
- `src/anzeige/oberflaeche/oberflaeche.gd`
- `src/host/host.gd`, `host_oberflaeche.gd`, `host_zeitraffer.gd`, `host_meldung.gd`

## Offen

- „heute“ im Hafen-Panel zählt weiter ab 00:00 UTC, weil der Zähler im Kern liegt.
