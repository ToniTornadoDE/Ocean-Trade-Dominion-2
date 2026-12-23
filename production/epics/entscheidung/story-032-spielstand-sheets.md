# Story 032: Spielstand-Sheets Export, Import, Vergleich und Neue Welt

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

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
- [x] **Tippflächen (ADR-0009 §13):** Über „Datei“ und „Text“ im Export und „Datei“ im Import liegt eine Fläche des `PlattformPort`. Sie folgt dem Eintrag, zeigt seinen Druck und geht beim Schließen, unter einem weiteren Sheet und unter einer Sperre der ganzen Oberfläche. Ohne Fläche wirkt der Knopf.
- [x] **Host:** Alle Signale haben einen Empfänger (`src/host/host_spielstand_anschluss.gd`).
- [x] **Web:** Tipp-Lauf im Web-Build mit echtem `<textarea>` (`production/qa/evidence/eo-tippen-2026-12-22.md`, `eo-text-einfuegen.png`).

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

### Web-Lauf der Tippflächen (2026-12-22)

Export Preset „Spieler“ (release) aus der Arbeitskopie über `09dc80bf`, Chromium über das Playwright-Plugin, 390 × 844, Touch, neue Welt mit dem echten Host.

| Schritt | Ergebnis |
|---|---|
| Lage | beide Flächen je 358 × 52 genau über den Einträgen; nach dem Verlassen des Sheets keine mehr im Dokument |
| „Datei sichern / teilen“ | Eintrag beim Drücken dunkler; Download `otd-2026-12-22.otd`, 9 362 Byte; „Gesichert als Datei“ mit Kerbe |
| „Als Text kopieren“ | 12 484 Zeichen in der Zwischenablage, „Kopiert“ mit Kerbe |
| Import einer Datei aus 3 Byte | „Datei beschädigt.“, die Fläche liegt weiter richtig |
| Grundsatz geändert, dann die gesicherte Datei importiert, „Ersetzen“ | Vergleich ohne Fläche; nach dem Neuladen gilt wieder der alte Grundsatz |

Die Datei wurde direkt am `<input>` gesetzt; der Dateidialog selbst und das Teilen-Menü sind hier nicht geprüft. Gerät: nicht gemessen. Konsole: nur die bekannte Warnung zur Prognose-Nummer.
Bilder: `production/qa/evidence/sp-tippflaeche-druck.png`, `-gesichert.png`, `-kopiert.png`, `-import.png`, `-beschaedigt.png`, `-vergleich.png`.

## Offen

- Wortlaut von Fehlersatz, Wartezuständen und Rohexport-Grund ist ein Vorschlag (SP-OQ-2).
- „Ersetzen“ trägt noch kein Icon (B1), die Namen der Stände im Vergleich sind nicht fett, und Unterzeilen haben dieselbe Schriftgröße wie der Eintrag.
- Bilder `sp-menue-tab.png`, `sp-menue-app.png`, `sp-klein.png` und `sp-130.png` fehlen; das Menü hat noch keine Stand-Zeile (Story 021).
- Ein eigener Text fehlt für eine zu große Datei (zeigt „Datei beschädigt“). „Der Import hat nicht geklappt. Versuch es noch einmal.“ ist ein Vorschlag (SP-OQ-2).
- Der Import per Datei bei leerem Speicher hat noch keinen Wartezustand (Befund zu Story 038).
- Das Band „Exportiert, weiter in der App“ (SP-3) fehlt.
- Die Spielzeit steht in Export und Vergleich als „20809 Tage 12 h“ bei einer neuen Welt; der übergebene Wert zählt offenbar seit 1970, nicht seit der Gründung.

## Dependencies

- Depends on: Story 021, Spielstand-Story 039
- Unlocks: Host-Anschluss des Menüs Spielstand

## Completion Notes
**Completed**: 2026-12-23
**Behoben**: 2026-12-23. „Host“: Ein Tipp auf „Datei wählen“, der am Knopf in Godot ankommt, meldet „Der Import hat nicht geklappt“. „Warten“: Der Streifen „Neue Welt“ bleibt mit „Wird angelegt …“ gesperrt stehen, bis die Karte der neuen Welt kommt oder das Anlegen scheitert. Tests in `host_spielstand_anschluss_test.gd`: `test_datei_waehlen_am_html_element_vorbei_meldet_nicht_geklappt` und `test_neue_welt_wartet_mit_wird_angelegt_bis_die_karte_der_neuen_welt_steht` (beide vor der Änderung rot), dazu `test_neue_welt_scheitert_schliesst_den_wartenden_streifen`. Bilder aus dem Spiel: `sp-neue-welt-wird-angelegt.png`, `sp-import-nicht-geklappt.png`, je auch mit `-320`. Für das erste Bild war die CPU gedrosselt; für das zweite war die Tippfläche abgeschaltet.
**Reopened**: 2026-12-23 (Entscheidung des Nutzers nach dem Code-Review). „Host“: `spielstand_import_datei_getippt` hat keinen Empfänger; ohne Tippfläche bleibt „Datei wählen“ ohne Wirkung statt „nicht geklappt“ (ADR-0009 §13). „Warten“: Nach „Neue Welt“ schließt das Sheet sofort, „Wird angelegt …“ erscheint nie.
**Criteria**: 9/9 belegt, vom Nutzer geschlossen
**Deviations**: Nur Hinweise. Die Punkte unter „Offen“ bleiben Folgearbeit. Story 021 steht noch auf „In Review“. Am iPhone nicht gemessen.
**Test Evidence**: `tests/integration/entscheidungs_oberflaeche/spielstand_sheets_test.gd` (19 Fälle), `tests/unit/entscheidungs_oberflaeche/spielstand_sheets_werte_test.gd` (3) und `tests/integration/host/host_spielstand_anschluss_test.gd` (20), am 2026-12-23 grün; Bilder `production/qa/evidence/sp-*.png`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Eine zu große Importdatei meldet „Datei beschädigt“. · kept 2026-12-23
- Rohexport-Grund „Kein gültiger Stand gefunden. Gesichert werden die Rohdaten.“ (`assets/data/darstellung/spielstand_sheets.json`) · kept 2026-12-23
- Wartetexte „Wird geprüft …“, „Wird ersetzt …“, „Wird angelegt …“ (gleiche Datei) · kept 2026-12-23
- Fehlersatz „Der Import hat nicht geklappt. Versuch es noch einmal.“ (gleiche Datei) · kept 2026-12-23
