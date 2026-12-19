# Story 039: Meldungen zu Import und Sperre — Screenshots je Meldung

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§4, §13, §18); die Darstellung folgt ADR-0007
**ADR Decision Summary**: „Woanders geöffnet“ erscheint als Sperre über der Karte, „Bitte aktualisieren“, „Datei beschädigt“ und „Schon geladen“ als Grund-Zeile im Kopf des Import-Sheets, „Einträge fehlen“ als Sheet nach dem Neuladen über der Karte (Träger ist die Marke `ersetzen_offen`).
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Test-Schalter lösen die Meldungen aus; Chromium über das Playwright-Plugin.

**Control Manifest Rules (Foundation)**:
- Required: Meldungen, die dem Spielstand gehören, laufen über dessen Lesesicht.
- Required: Die Information „Einträge fehlen“ übersteht das Neuladen.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-40 Teil 2):*

- [x] **AC-40** (Teil) Je Meldung „Bitte aktualisieren“, „Datei beschädigt“, „Woanders geöffnet“, „Schon geladen“, „Einträge fehlen“ und der Import-Vergleich liegt ein Screenshot in `production/qa/evidence/`, und Ort und Aktion entsprechen der Tabelle Meldungen in den UI Requirements.
- [x] **AC-32** (Anzeige) Nach dem automatischen Neuladen erscheint die Meldung „Einträge fehlen“ als Sheet über der Karte (geprüft wird, dass sie erscheint, nicht ihr Wortlaut).

---

## Implementation Notes

- Der Wortlaut ist vorläufig; Anzeigetexte groß, der Status im Fließtext klein (GDD AC-40).
- „Einträge fehlen“ nutzt `LadeErgebnis.eintraege_fehlen` aus Story 020.
- UX-Spec `design/ux/spielstand.md` benennt für „Einträge fehlen“ keinen Ort; maßgeblich ist die Tabelle Meldungen im GDD.

---

## Out of Scope

- Story 038: Sicherungsmeldungen.
- Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd` (`import_meldung`, `vergleichszeilen`, `vergleich_zeigen`, `ersetzen_erlaubt`, `sheet_eintraege_fehlen`, Sperre `woanders_geoeffnet`)
- `src/anzeige/spielstand_meldungen_werte.gd`, `assets/data/darstellung/spielstand_meldungen.json`
- `tests/unit/spielstand/spielstand_lesesicht_import_test.gd`, `tests/unit/spielstand/spielstand_meldungen_werte_test.gd`, `tests/integration/spielstand/spielstand_meldungen_sicherung_datei_test.gd`
- `tests/web/spielstand_meldungen_import_test.gd` und `.tscn`, Route in `tests/web/testgeruest_web.gd`
- `production/qa/evidence/spielstand-meldung-<Kennung>.png` (je Meldung; Chromium durch den Koordinator)

## Notizen (Story 039)

- **Evidence**: Die Szene treibt einen echten `Spielstand` gegen den `FakeAdapter` (kein IndexedDB-Beleg). Import-Sheet, Streifen, Sperre und Sheet sind Platzhalter (Presentation-Epic). Bis auf „Datei beschädigt“ (echte `ImportPruefung` über ungültige Bytes) sind die Prüfergebnisse nachgebaute `ImportPruefung`-Werte. Die Szene schreibt nie und löst keinen Download aus.
- **Entscheidung**: „Datei beschädigt“ gilt auch für Rohexport und gescheiterte Migration (die UX-Spec kennt nur „Datei beschädigt“ und „Bitte aktualisieren“). Offen für `game-designer`/`ux-designer`.
- **Entscheidung**: „Woanders geöffnet“ hat Vorrang vor „Sichern hängt“. Das GDD regelt den gleichzeitigen Fall nicht.
- **Entscheidung (Review)**: „Älter“ steht nur, wenn beide Sicherungszeiten bekannt sind (GDD Regel 16: Zeit 0 nur „unbekannt“). `ImportPruefung` (Story 018) setzt `aelter` auch bei Zeit 0; die Sicht korrigiert das. Der Fall „bekannt gegen unbekannt“ ist im GDD nicht geregelt, bis dahin gilt diese konservative Regel (kein Stand trägt „älter“).
- **Offen (GDD)**: Rohexport und gescheiterte Migration erscheinen als „Datei beschädigt“; der gleichzeitige Fall Woanders geöffnet und Sichern hängt zeigt „Woanders geöffnet“. Das GDD regelt beides nicht.
- **AC-32**: Die Szene und der Unit-Test bauen das `LadeErgebnis` über `Spielstand.lade_ergebnis_bauen` (L1 mit `eintraege_fehlen`).
- **Default `import_meldung`**: Ein unbekannter Importgrund gibt `datei_beschaedigt` und `push_error` aus; der Zweig ist mit dem jetzigen Enum unerreichbar und deshalb nicht getestet.
- **Offen für den writer (SP-OQ-2)**: Texte vorläufig, besonders „Woanders geöffnet“ (Satz) und „Einträge fehlen“ (Satz), der Wortlaut nach `writer` (SP-OQ-2). Datum der Sicherungszeit erscheint in der Szene in UTC (offen für das Presentation-Epic: Zeitzone).
- **Offen**: Die Zeitzone und das Format der Sicherungszeit im echten Import-Sheet gehören dem Presentation-Epic.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein gespeicherter Screenshot je Meldung in `production/qa/evidence/`.

**Status**: [ ] Screenshots stehen aus (Chromium-Läufe durch den Koordinator). Logik und Szene headless geprüft.

---

## Dependencies

- Depends on: `production/epics/spielstand/story-038-ui-meldungen-sicherung.md`, `production/epics/spielstand/story-018-import-vergleich.md`, `production/epics/spielstand/story-020-ersetzen-scheitert.md`, `production/epics/spielstand/story-035-kern-waechter-zwei-instanzen.md`
- Unlocks: None

Abschluss (Koordinator, 2026-12-19): Chromium-Lauf aller acht Fälle mit Bildern (`production/qa/evidence/spielstand-meldungen-import.md`). Unabhängiges Review CHANGES REQUESTED; behoben: „älter“ nur bei zwei bekannten Sicherungszeiten (GDD Regel 16), AC-32 über `Spielstand.lade_ergebnis_bauen`, Trennzeichen aus den Daten, fail-closed Default bei `import_meldung`. Offen und vermerkt: Texte vorläufig (writer, SP-OQ-2), Rohexport und gescheiterte Migration als „Datei beschädigt“, Vorrang „Woanders geöffnet“ vor „Sichern hängt“ (GDD regelt beides nicht), Zeitzone, Zeichnen im Presentation-Epic. iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
