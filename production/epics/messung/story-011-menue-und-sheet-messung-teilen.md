# Story 011: Menüpunkt und Sheet „Messung teilen“

> **Epic**: Test-Messung
> **Status**: In Review
> **Layer**: Feature
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review; Variante A vom Nutzer entschieden)

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 2, 11 und 12; UI Requirements)
**Requirement**: `TR-messung-007`, `TR-messung-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§4); ADR-0008 §4 (Scans); ADR-0009 §13 (Tippflächen `text_kopieren` und `datei_sichern`)
**ADR Decision Summary**: Die Darstellung liest nur über Lesesichten und sendet nie Kommandos; Scans prüfen die Texttabelle. ADR-0009 §13 legt ein HTML-Element über den Eintrag; Kopieren und Teilen laufen im Tipp, der Inhalt liegt vorher bereit.
**ADR Version**: ADR-0007 2026-12-11; ADR-0008 2026-12-07; ADR-0009 Nachtrag 2026-12-22

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Auf dem iPhone nicht gemessen: Teilen-Menü (P11, dort nur für `.otd` gefragt, hier `.json`), langer Text in der Zwischenablage (P12), Download in der App (P14).

**Control Manifest Rules (this layer)**:
- Forbidden: Darstellung und Test-Messung senden nie über `KommandoPort` (Presentation).
- Required: UI-Prüfung im Web-Build hochkant 390 × 844 mit Playwright (`playwright@claude-plugins-official`), Screenshots in `production/qa/evidence/`.

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [x] **AC-3** (Regel 2, Teil Menü) GIVEN `messung_aktiv` = false, WHEN das Menü Spielstand geöffnet wird, THEN enthält es keinen Punkt „Messung teilen“.
- [ ] **AC-23** (Regel 11) GIVEN eine Welt mit 10 Besuchen und 20 Eingriffen, WHEN Karte, Rückkehr-Ansicht, Logbuch, Menü Spielstand und das Sheet „Messung teilen“ geöffnet werden, THEN zeigt kein Bildschirm einen Tageszähler, eine Quote, ein Prozentzeichen oder eine Serie, und in der Texttabelle enthält außer `menue.messung_teilen`, `menue.messung_teilen.untertitel`, `messung.sheet.titel`, `messung.sheet.satz`, `messung.kopieren`, `messung.datei_teilen` und `messung.kopiert` kein Schlüssel das Wort `messung`.
- [x] **AC-24** (Regel 12, Teil Bedienung) GIVEN das Menü Spielstand, WHEN „Messung teilen“ und dann „Als Text kopieren“ getippt werden, THEN liegt in der Zwischenablage der Text aus Story 010. „Datei teilen“ bietet `otd-messung-JJJJ-MM-TT.json` an.

---

## Implementation Notes

- Menü Spielstand: Punkt zwischen Importieren und Neue Welt, Untertitel „Für die Testauswertung“, nur bei `messung_aktiv`.
- Sheet: Satz aus den UI Requirements, Vorschau der ersten Zeilen in Monospace, zwei Einträge wie im Sheet „Exportieren“ (Variante A, Entscheidung des Nutzers vom 2026-12-23): zuerst „Als Text kopieren“, darunter „Datei teilen“; Rückmeldung „Kopiert“ in der Unterzeile, kein Knopf „Schließen“; keine Zusammenfassung, keine Zahl außerhalb der Vorschau.
- Abweichung vom Entwurf (2026-12-23): Die Vorschau steht im Web in der normalen Spielschrift, nicht in Monospace. `SystemFont` mit `monospace` findet im Web-Build keine Systemschrift und fällt auf die Spielschrift zurück. „Text einfügen“ (`design/ux/spielstand.md`, Monospace 13 dp) ist nur zum Teil betroffen: Bei der Eingabe liegt das HTML-Feld des Browsers darüber, und das zeigt Monospace (im Tipplauf gesehen); das Feld der Szene darunter nutzt dieselbe Funktion wie die Vorschau und fällt ebenso zurück. Echte Monospace-Schrift bräuchte eine mitgelieferte Schriftdatei unter freier Lizenz; vorläufige Festlegung des Koordinators: keine Schriftdatei, die Entscheidung des Nutzers steht aus.
- Große Schrift (2026-12-23, Oberflächen Regel 25): Satz und Vorschau scrollen, Titel und Einträge stehen fest. Der Umbruch der Einträge wird selbst gesetzt (`EoSpielstandSheetKnoten.umbrechen`), weil der Web-Build den automatischen Umbruch einer Schaltfläche nicht in ihre Höhe zählt. Nach „Kopiert“ setzt das Blatt seinen Platz neu, sonst wüchse es auf 320 × 568 aus dem Bild.
- Bedienelemente im unteren Drittel (Säule 2). Texte vorläufig, endgültig aus der UX-Spezifikation.
- Teile der Karte, Rückkehr-Ansicht und Logbuch stammen aus den Presentation-Epics Karte und Zeitraffer; AC-23 prüft dort nur das Fehlen von Messwerten.

---

## Out of Scope

- Story 010: Inhalt des Textes.
- Story 014: Budget 100 ms.

---

## Files

- `src/anzeige/messung_teilen_werte.gd` und `assets/data/darstellung/messung_teilen.json` (neu; Texttabelle mit den sieben Schlüsseln aus AC-23)
- `src/anzeige/oberflaeche/`: `menue_spielstand.gd`, `oberflaeche.gd`, `schrift.gd`, `spielstand_sheet_knoten.gd`, `spielstand_sheets.gd`
- `src/host/`: `host.gd`, `host_messung.gd`, `host_oberflaeche.gd`, `host_spielstand_ablauf.gd`, `host_spielstand_anschluss.gd`, `plattform_port.gd`; `src/spielstand/spielstand_lesesicht.gd`
- `tests/unit/messung/messung_menue_eintrag_test.gd`, `tests/unit/messung/messung_texttabelle_scan_test.gd`, `tests/integration/messung/messung_teilen_host_test.gd`, `tests/integration/entscheidungs_oberflaeche/messung_teilen_sheet_test.gd` (neu); `sheet_scrollen_test.gd`
- `tools/web/tipplauf/teile/messung.cjs` (neu), `hilfe.cjs`, `README.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched (Menü Spielstand mit und ohne Punkt, Sheet), in `production/qa/evidence/`

**Status**: [x] Erstellt: `production/qa/evidence/messung-011-evidence.md`

**Offen**: AC-23 ist für Texttabelle und Sheet belegt. Karte, Rückkehr-Ansicht und Logbuch wurden mit 10 Besuchen und 20 Eingriffen nicht geöffnet.

---

## Dependencies

- Depends on: `production/epics/messung/story-010-lwme-text-bauen.md`; `design/ux/spielstand.md`; entscheidung/story-032 (ändert dieselben Dateien)
- Unlocks: `production/epics/messung/story-014-budget-auf-dem-referenzgeraet.md`
