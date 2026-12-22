# Story 032: Spielstand-Sheets Export, Import, Vergleich und Neue Welt

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (Oberfläche gebaut; Host-Anschluss und Web-Lauf offen)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 5, 7, 11, 13, 21), `design/gdd/spielstand.md` (Regel 16)
**UX**: `design/ux/spielstand.md` (SL1 A, SL2 A, SL3 A, SZ1 A, SZ2 A, B1 bis B4)
**Requirement**: `TR-oberflaeche-004`, `TR-oberflaeche-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Einträge des Menüs Spielstand (Story 021) führten ins Leere. Diese Story baut die Sheets dahinter. Die Oberfläche zeigt und meldet, der Host liest, prüft und schreibt.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2); ADR-0009: Web-Plattform-Bündel (§9 Texteingabe)
**ADR Decision Summary**: Die Darstellung ruft weder Speicher noch Browser-Brücke; Text kommt über den `PlattformPort`.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `<textarea>` über dem Canvas; auf dem Gerät ungeprüft.

---

## Acceptance Criteria

- [x] **Exportieren:** Stand, Dateiname, „Datei sichern / teilen“ und „Als Text kopieren“; beim Rohexport nur ein Eintrag mit Grund. Das Ergebnis steht am Eintrag (Unterzeile und Kerbe) oder als Fehlersatz im Kopf.
- [x] **Importieren:** zwei Einträge; ein Grund steht als erste Kopfzeile, die Einträge bleiben.
- [x] **Text einfügen:** Sheet über der Tastatur, Zeichenzahl, „Prüfen“ ohne Text gesperrt.
- [x] **Vergleich:** beide Stände, „älter“, „Diese Welt zuerst exportieren“, „Abbrechen“ und „Ersetzen“ als Umriss. Außerhalb von Live steht „Netz holt auf“, „Ersetzen“ bleibt frei.
- [x] **Neue Welt:** Streifen mit Name, Hausfarbe und Heimathafen; „Abbrechen“ schließt und meldet.
- [x] **Warten:** Nach „Prüfen“, „Ersetzen“ und „Neue Welt“ wirkt keine Eingabe, bis der Host antwortet. Jede Bestätigung und jeder Abbruch kommt genau einmal.
- [ ] **Host:** Alle Signale haben einen Empfänger (`src/host`, andere Session).
- [ ] **Web:** Tipp-Lauf im Web-Build mit echtem `<textarea>`.

## Vertrag mit dem Host

| Host ruft | Oberfläche meldet |
|---|---|
| `spielstand_export_zeigen(dateiname, roh, zeichen, sicherungszeit, spielzeit_s)`, `spielstand_export_melden(ergebnis)` | `spielstand_export_datei_getippt`, `spielstand_export_text_getippt` |
| `spielstand_import_zeigen(grund)` | `spielstand_import_datei_getippt`, `spielstand_import_text_geprueft(text)` |
| `spielstand_vergleich_zeigen(pruefung)` | `spielstand_ersetzen_bestaetigt`, `spielstand_ersetzen_abgebrochen` |
| `spielstand_neue_welt_streifen_zeigen(reederei, hausfarbe, heimathafen)` | `spielstand_neue_welt_bestaetigt`, `spielstand_neue_welt_abgebrochen` |
| `spielstand_sheet_schliessen()` | `spielstand_zuerst_exportieren_getippt` |

## Test Evidence

- `tests/integration/entscheidungs_oberflaeche/spielstand_sheets_test.gd`
- `tests/unit/entscheidungs_oberflaeche/spielstand_sheets_werte_test.gd`
- Bilder aus `tests/web/spielstand_sheets_szene.tscn` (Desktop, Fakes für Kern, Karte und Plattform): `production/qa/evidence/sp-export.png`, `sp-exportiert.png`, `sp-rohexport.png`, `sp-fehler.png`, `sp-text.png`, `sp-vergleich.png`, `sp-ersetzen.png`, `sp-neue-welt.png`

## Offen

- Wortlaut von Fehlersatz, Wartezuständen und Rohexport-Grund ist ein Vorschlag (SP-OQ-2).
- „Ersetzen“ trägt noch kein Icon (B1), die Namen der Stände im Vergleich sind nicht fett, und Unterzeilen haben dieselbe Schriftgröße wie der Eintrag.
- Bilder `sp-menue-tab.png`, `sp-menue-app.png`, `sp-klein.png` und `sp-130.png` fehlen; das Menü hat noch keine Stand-Zeile (Story 021).
- Datei sichern, Datei wählen und Text kopieren brauchen einen Nachtrag zu ADR-0009 (`PlattformPort`).

## Dependencies

- Depends on: Story 021, Spielstand-Story 039
- Unlocks: Host-Anschluss des Menüs Spielstand
