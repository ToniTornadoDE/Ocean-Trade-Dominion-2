# Story 003: Ladebildschirm bis zum Ladeergebnis

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (Abschluss durch Koordinator nach Chromium-Screenshots); 2026-12-19 (Umsetzung durch Bahn E); 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`; holt host/026 AC-5 nach)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 1; Visual/Audio Requirements; AC-1)
**Requirement**: `TR-einstieg-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim Öffnen zeigt der Einstieg den Ladebildschirm, bis der Spielstand ein Ergebnis aus Regel 2 meldet: Petrol-Grund mit dem Schriftzug „Ocean Trade Dominion“, ohne Bewegung und ohne Bedienelement. host/026 AC-5 (Retained Screenshot des Spielstarts) entfiel, weil der Start nichts Sichtbares änderte und `Host.starten` keinen Produktionsaufrufer hatte; nach Story 001 ist er nachholbar.

**ADR Governing Implementation**: ADR-0007 §1 (Darstellungszustand, Lesen über `LesesichtPort`); ADR-0003 §2 (`process_priority`, Darstellung nach der Kern-Scheibe)
**ADR Decision Summary**: Die Darstellung hält nur Darstellungszustand und liest je Bild höchstens einen Snapshot. Der Ladebildschirm liest nichts aus dem Kern; er wartet nur auf das Ladeergebnis, das der Host weiterreicht.
**ADR Version**: 2026-12-11 (ADR-0007, Last Verified); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `Control` und Theme; Web-Export mit Renderer Compatibility. Screenshot im Chromium-Lauf über das Playwright-Plugin.

---

## Acceptance Criteria

- [x] **AC-1 Statisch (GDD AC-1).** Meldet ein Fake-Spielstand sein Ergebnis erst nach 2 s, steht beim Start der Ladebildschirm mit „Ocean Trade Dominion“ ohne Bedienelement, und Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- [x] **AC-2 Ende.** Sobald `geladen` kommt, endet der Ladebildschirm im selben oder nächsten Bild; der Platzhalter-Bildschirm aus Story 004 übernimmt. Hinweisbänder dürfen darüber stehen (EO Regel 21), der Ladebildschirm selbst hat keine.
- [x] **AC-3 Beleg im Web-Build (host/026 AC-5).** Der Web-Export startet in Chromium über die Hauptszene; ein Retained Screenshot `einstieg-ladebildschirm.png` in `production/qa/evidence/` zeigt den Ladebildschirm, und die Konsole meldet keinen Startfehler.

---

## Implementation Notes

- Szene unter `src/anzeige/einstieg/`; der Host hängt sie als Kind an, die Darstellung läuft mit höherer `process_priority` als der Host.
- Farben und Schrift aus dem Theme bzw. den Darstellungsdaten, keine fest verdrahteten Werte (Coding Standards).
- Eine Ladezeit-Vorgabe gibt es nicht (O12 im GDD); die Story misst keine.

---

## Out of Scope

- Verteilung auf die Bildschirme (Story 004)
- Ladezeit-Budget (O12, offen)

---

## Files

- `src/anzeige/einstieg/ladebildschirm.tscn`, `src/anzeige/einstieg/ladebildschirm.gd`, `src/anzeige/einstieg/ladebildschirm_werte.gd` (neu)
- `assets/data/darstellung/ladebildschirm.json` (neu; Text, Farben, Größe, Laufweite)
- `src/host/host.gd` (Einhängen der Einstieg-Szene, `Eingaben.ladebildschirm_roh`, `Ergebnis.ladebildschirm`, `FEHLER_LADEBILDSCHIRM`)
- `tests/unit/einstieg/ladebildschirm_test.gd`, `tests/integration/einstieg/einstieg_ladebildschirm_test.gd` (neu)
- `production/qa/evidence/einstieg-ladebildschirm.png`, `production/qa/evidence/einstieg-003-evidence.md` (neu)

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- Retained screenshots `production/qa/evidence/einstieg-ladebildschirm.png` (Chromium) und die beiden pixelgleichen Aufnahmen aus AC-1

**Status**: Tests grün (12 neue Fälle); Retained Screenshots vorhanden: `einstieg-ladebildschirm.png` (0,5 s) und `einstieg-ladebildschirm-1500ms.png` (1,5 s), byte-identisch, Konsole ohne Startfehler (`production/qa/evidence/einstieg-003-evidence.md`). iPhone-Safari: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

| AC | Beleg |
|---|---|
| AC-1 (Screenshots 0,5 s und 1,5 s byte-identisch, `einstieg-003-evidence.md`) | `tests/unit/einstieg/ladebildschirm_test.gd` (Schriftzug und Grund aus den Daten, ohne Bedienelement, Zustand nach 0,5 s und 1,5 s gleich, kein Prozess/Tween); `tests/integration/einstieg/einstieg_ladebildschirm_test.gd::test_ac1_...` (Host, Ergebnis steht aus, Bild bleibt) |
| AC-2 | `ladebildschirm_test.gd::test_ac2_*`, `einstieg_ladebildschirm_test.gd::test_ac2_*` (endet im selben Bild, ein Mal) |
| AC-3 | `production/qa/evidence/einstieg-ladebildschirm.png`, `einstieg-003-evidence.md` (Chromium, Konsole ohne Startfehler) |

Testzahlen: unit 7 Fälle, Integration 5 Fälle, alle grün; Nachbartests (einstieg, host-Hauptszene, weltdaten-Ladefehler) grün.

---

## Completion Notes (Bahn E)

- **Entscheidungen**: Darstellungswerte (Text, `#0C3440`, `#ECE4D4`, 28, Laufweite 0,15, Halbfett-Stärke 0,5) in `ladebildschirm.json`, gelesen vom Host (Dateizugriff nur im Host, ADR-0003 §2) und geprüft von `LadebildschirmWerte`. Halbfett 0,5 ist eine Darstellungs-Stellgröße (FontVariation, es gibt noch keine Schriftdatei); die UX nennt nur „halbfett“. Fehlt die Datei, ist das ein Startfehler `FEHLER_DATEI_FEHLT`; ist sie ungültig (auch Schriftgröße nicht ganzzahlig), `FEHLER_LADEBILDSCHIRM`. Beides ist ein Startfehler (`FEHLER_DATEI_FEHLT` bzw. `FEHLER_LADEBILDSCHIRM`), kein stiller Ersatzwert.
- Der Host hängt den Ladebildschirm nur bei `systeme_starten` an, vor `laden_beginnen`, weil `geladen` schon im Aufruf kommen kann (FakeAdapter). Er hört auf `Eingaben.speicher.geladen`, blendet sich im selben Bild aus und gibt sich frei; Signal `beendet(code)` für Story 004.
- Prozess-Priorität: kein eigener Prozess; Standard 0 liegt über dem Host (-1000).
- O12 (keine Ladezeit-Vorgabe): nichts gemessen, nichts begrenzt.
- **Offen**: Pixelgleichheit nach 0,5 s und 1,5 s lässt sich headless nicht prüfen (kein Rendering), nur der Knotenzustand. Screenshots stehen aus. Bei einem anderen Startfehler (Regeldaten, Tags, Host-Werte, Klasse B) hängt der Host keinen Ladebildschirm an (Test `test_anderer_startfehler_haengt_keinen_ladebildschirm_an`); das Fehlerbild gehört einer späteren Story. Nur ein Fehler der eigenen Darstellungsdaten wird gemeldet, ohne einen früheren zu überschreiben.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`
- Unlocks: Story 004

Abschluss (Koordinator, 2026-12-19): Web-Export in Chromium über die Hauptszene gestartet; Ladebildschirm bei verzögertem Spielstand nach 0,5 s und 1,5 s byte-identisch aufgenommen, Konsole ohne Startfehler. Architektur-Scan nimmt `src/anzeige/` als Darstellungsschicht aus (architecture.md Zeile 82). Status Complete.

Nachtrag (Koordinator, 2026-12-19): Spielname jetzt „Ocean Trade Dominion“. Schriftzug bricht nach ganzen Wörtern um (Datenfeld `rand_px`); Screenshots neu aufgenommen, auch auf 320 × 568 (`einstieg-003-evidence.md`).
