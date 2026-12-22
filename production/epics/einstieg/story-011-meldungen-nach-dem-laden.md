# Story 011: Meldungen nach dem Laden

> **Epic**: Einstieg
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1,5 Tage)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-22 (Teil 1, L4 bis L7)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 2, UI Requirements); `design/gdd/spielstand.md` (Regeln 11 und 15, Meldungen); `design/gdd/weltdaten.md` (AC-22)
**UX**: `design/ux/einstieg.md` (Wireframes 7 und 8, EI-UX-AC-23 bis -27, -29); `design/ux/spielstand.md` (SP4)
**Requirement**: `TR-einstieg-002`, `TR-einstieg-005`

Scheitert das Laden, wählt der Einstieg seit Story 004 den richtigen Bildschirm, aber kein Knoten zeichnet ihn: Der Spieler sieht eine leere Karte (Beleg: `production/qa/evidence/eo-sperre-2026-12-22.md`). Diese Story zeichnet die Meldungen in drei Teilen.

**ADR Governing Implementation**: ADR-0002 (Ladeergebnis, Speicher-Port), ADR-0005 §7 und ADR-0007 §2 (Einstieg liest nur), ADR-0009 (Safe Area, Tippflächen)

**Engine**: Godot 4.7.2 | **Risk**: HIGH

---

## Acceptance Criteria

**Teil 1: Meldebildschirm L4 bis L7**

- [x] **AC-1 Meldung.** Zu L4, L5, L6 und L7 steht der Meldebildschirm mit Titel, Grund, Satz und genau den Knöpfen aus UX Wireframe 7, bei L7 ohne „Neue Welt“. Er passt auf 390 × 844, 375 × 568 und 320 × 568 samt Safe Area; bei Platzmangel scrollt nur der Kopf.
- [x] **AC-2 Export.** „Exportieren“ und „Rohexport“ öffnen den Export mit „‹ Zurück“ zur Meldung. Beide Plätze sind danach byte-gleich, geschrieben wird nichts. Bei L7 wird keine Generation beansprucht.
- [x] **AC-3 Neue Welt.** „Neue Welt“ führt in das Gründungsblatt; „Abbrechen“ in Blatt und Streifen führt zur Meldung zurück, beide Plätze bleiben byte-gleich. Ersetzt wird erst nach der Bestätigung der Gründung.
- [x] **AC-4 Neu laden.** „Neu laden“ lädt die Seite neu, auch ohne Kern (beschädigte Regeldaten).
- [x] **AC-5 Band.** „Probe im Browser“ steht im Tab auch über der Meldung; ein Tipp bewirkt dort nichts.

**Teil 2: Uhr-Rückfrage L8 und L9**

- [ ] **AC-6 Rückfrage.** L8 zeigt Datum und Uhrzeit des Geräts mit „Nein“ und „Ja, stimmt“; nach „Nein“ und bei L9 steht „Geräteuhr prüfen“ ohne Knopf (EI-UX-AC-25). Mitten im Besuch deckt die Rückfrage Karte und Sheets (EI-UX-AC-26).

**Teil 3: Sheets nach dem Laden**

- [ ] **AC-7 Speichern nicht möglich.** L10 zeigt das Sheet nach UX SP4 mit „Verstanden“.
- [ ] **AC-8 Einträge fehlen.** Nach einem Laden mit `eintraege_fehlen` steht das Sheet über der Karte.

**Belege**

- [ ] **AC-9 Bilder.** Retained Screenshots je Meldung in `production/qa/evidence/`, aus dem Web-Export im Browser.

---

## Implementation Notes

- `Meldebildschirm` und `MeldebildschirmWerte` in `src/anzeige/einstieg/` zeichnen nur und melden Tipps. Export, Lesen der Plätze und Neuladen gehören in `HostMeldung` (`src/host/`), weil der Einstieg weder Spielstand noch Host kennt (Architektur-Scan).
- Die Meldung liegt über Karte und Oberfläche und unter dem Gründungsblatt.
- Bei beschädigten Regeldaten gibt es weder Kern noch Einstieg. Der Host zeigt L7 selbst; ihr Export liest die Plätze, ohne eine Generation zu beanspruchen.
- Bei L7 steht der Export nur, wenn es Plätze gibt (GDD Spielstand, Meldungen: „Export überall, wo Plätze vorhanden sind“).

---

## Out of Scope

- L12 (Lesen gescheitert): In GDD und UX fehlen Zeile und Wortlaut.
- L11 (woanders geöffnet): Sperre über der Karte (`bc4d09a7`).

---

## Files

- `src/anzeige/einstieg/meldebildschirm.gd`, `src/anzeige/einstieg/meldebildschirm_werte.gd`, `assets/data/darstellung/meldebildschirm.json` (neu)
- `src/host/host_meldung.gd` (neu), `src/host/host.gd`, `src/host/host_spielstand_ablauf.gd`, `src/host/host_spielstand_anschluss.gd`
- Tests: `tests/unit/einstieg/meldebildschirm_test.gd`, `tests/integration/host/host_meldung_test.gd`

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `production/qa/evidence/ei-meldung-*.png`, Protokoll `production/qa/evidence/einstieg-011-evidence.md`

**Status**: Teil 1 belegt (`einstieg-011-evidence.md`); Teile 2 und 3 offen

---

## Dependencies

- Depends on: story-004 (Verteilung), story-005 (Ohne-Speicher-Weg)
- Unlocks: öffentlicher Bau

---

## Completion Notes

*(folgt)*
