# Story 078: Nachholen auf langsamen Geräten braucht weniger Bilder

> **Epic**: Simulationskern
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/simulationskern.md` (Formel `scheiben_budget`, AC-85, Tuning Knobs `nachhol_bild_teiler` und `nachhol_bild_max_us`)
**Requirement**: keine eigene TR-ID; Nachtrag zu ADR-0003 §4

Auf langsamen Geräten rechnete der Kern je Bild nur ein bis zwei Ereignisse, obwohl jedes Bild mehrere hundert Millisekunden dauerte. 48 Stunden nachzuholen dauerte dadurch bei 4-fach gebremster CPU in der ersten Messung 55 s.

**ADR Governing Implementation**: ADR-0003 (§4, Nachtrag „Nachholen auf langsamen Geräten“; Entscheidung des Nutzers 2026-12-22)
**ADR Decision Summary**: Nur im Zustand Nachholen ist das Budget mindestens `min(frame_us / nachhol_bild_teiler, nachhol_bild_max_us)`.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Mit 3 und 150 000 ist das Budget im Zustand Nachholen 8667 bei 16 667 µs je Bild, 106 333 bei 319 000 und 150 000 bei 600 000. In Live und Pausiert gilt die Formel wie zuvor (GDD AC-85).
- [x] **AC-2** Angemeldete Bildkosten und die Überzugsregel mindern diesen Teil nicht.
- [x] **AC-3** Beide Werte stehen nur in `assets/data/host/scheiben_werte.json`. Fehlt einer oder ist er ungültig, sind die Werte nicht lesbar.
- [x] **AC-4** 48 Stunden ergeben mit und ohne die Regel dieselbe Prüfsumme, dieselben Logbuch-Zeilen und dieselben Zeichen auf dem Streifen, auch nach einem Tipp im Lauf.
- [x] **AC-5** Ein teures Ereignis von 250 ms am Ende des Budgets hebt ein Bild mit 300 ms übriger Zeit nicht über `sichtbar_luecke_ms`; das Nachholen beginnt nicht neu, und der Kern sperrt nicht.
- [x] **AC-6** Ein fälliger Vergleich im Nachweis-Vorlauf liefert dasselbe Ergebnis.

---

## Implementation Notes

- `HostScheiben.nachholen_melden(ja)` hält den Zustand; der Host ruft es vor jeder Scheibe. `ScheibenPort` und `RechenPlaner` sind unverändert.
- Die Rechnung steht in `Planung.scheiben_budget_nachholen`.
- `nachhol_bild_max_us` 0 schaltet die Regel ab.
- Bei Bildern ab 30 ms ruht der Nachweis-Vorlauf nach dem ersten Fenster der Drosselung (10 s). Das galt schon vorher. Der Test zu AC-6 schaltet die Drosselung ab, damit der Vorlauf rechnet.

## Test Evidence

| AC | Test |
|---|---|
| AC-1 bis AC-3 | `tests/unit/host/host_scheiben_budget_test.gd` |
| AC-1 (Host meldet den Zustand) | `tests/integration/host/host_hauptschleife_test.gd` |
| AC-4 bis AC-6 | `tests/integration/host/host_nachholen_budget_test.gd` |

Im Test mit nachgestellten Bildern von 300 ms braucht das Nachholen 46 statt 353 Bilder; das längste Bild mit teurem Ereignis dauert 670 ms.

### Messung im Browser

Chromium mit Software-Grafik, 390 × 844, Faktor 1, neue Welt mit der ersten Linie, 48 h weg. „Vorher“ ist derselbe Bau mit `nachhol_bild_max_us` 0. Je zwei Läufe, abwechselnd. Zeit vom Ende des Ladebalkens bis zum Rückkehr-Blatt, auf 0,7 s genau. Bilder: [Lauf bei 4-fach](../../qa/evidence/simulationskern-078-lauf-4x.png), [Blatt bei 8-fach](../../qa/evidence/simulationskern-078-blatt-8x.png); vorher und nachher zeigt das Blatt bitgleich dasselbe Bild.

| CPU gebremst | Dauer vorher | Dauer nachher | Bilder vorher | Bilder nachher | Bild im Median vorher | nachher | längstes Bild vorher | nachher |
|---|---|---|---|---|---|---|---|---|
| 4-fach | 20,5 s und 18,9 s | 9,9 s und 9,8 s | 154 und 149 | 82 und 82 | 142 und 135 ms | 130 und 124 ms | 253 ms | 299 ms |
| 8-fach | 54,9 s und 55,4 s | 18,8 s und 20,3 s | 253 und 250 | 84 und 80 | 221 und 224 ms | 250 und 263 ms | 594 ms | 715 ms |

- In allen Läufen: 48 h nachgeholt, keine Sperre, keine Lücke über 1000 ms.
- Ein Tipp im Lauf bei 4-fach: Das Blatt kam nach 11,3 s einschließlich der Wartezeiten des Skripts.
- Während der ersten Runde lief ein fremder Testlauf auf einem Kern; die zweite Runde war ungestört.

## Files

- `src/host/host_scheiben.gd`, `src/host/host.gd`, `src/kern/planung.gd`
- `assets/data/host/scheiben_werte.json`

## Offen

- Echtes Telefon: nicht gemessen. Beide Werte sind vorläufig.
- Die Lücke bleibt möglich, wenn übrige Bildzeit und letztes Ereignis zusammen über 850 ms liegen; gemessen waren höchstens 715 ms je Bild.
- Der langsame KI-Zug steht als TD-006 im Tech-Debt-Register.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
