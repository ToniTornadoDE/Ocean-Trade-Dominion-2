# Story 007: Namensformeln `name_live`, `name_normalisiert`, `name_gueltig`

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Formulas; Regel 3; Edge Cases Einfügen, nur Satzzeichen, Apostroph; AC-2, AC-3, AC-4, AC-22)
**Requirement**: `TR-identitaet-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die drei Formeln laufen nur auf dem Gründungsblatt und berühren den Zustand nicht; nur ihr Ergebnis, der Name, wird einmal geschrieben. Sie sind reine Funktionen über `UnicodeNamen`, mit `name_max` und der Liste der KI-Namen als Eingabe.

**ADR Governing Implementation**: ADR-0011 (Entscheidungen 1, 5, 6)
**ADR Decision Summary**: Länge und Vergleich nur über `UnicodeNamen`; KI-Namen werden beim Laden einmal in `vergleichsform` gebracht, und Daten mit KI-Namen außerhalb NFC werden abgewiesen; `’` und `'` gelten beim Vergleich als gleich, gespeichert wird die Eingabe.
**ADR Version**: 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-APIs.

**Control Manifest Rules (Core)**:
- Required: Namensvergleich und -länge nur über `UnicodeNamen`; KI-Namen beim Laden einmal in `vergleichsform`.
- Forbidden: Nie `TextServer.string_to_lower`; die Vergleichsform landet nie im Zustand.
- Guardrail: je Tastendruck ein Durchlauf über höchstens 32 Codepunkte.

---

## Acceptance Criteria

- [x] **AC-1 `name_live` (GDD AC-2).** Mit `name_max` 24: "" + Leerzeichen → ""; "Nordlicht" + Leerzeichen → "Nordlicht "; "Nordlicht " + Leerzeichen → "Nordlicht "; "A" + 🚢 → "A"; "A" + Zeilenumbruch → "A"; "A" + „Ж“ → "A"; "A" + „ł“ → "Ał"; 24 Zeichen + „x“ → unverändert; 30 eingefügte „a“ (Zeichen für Zeichen) → 24 „a“.
- [x] **AC-2 `name_normalisiert` (GDD AC-3).** "Nordlicht " → "Nordlicht" (Länge 9); „e“ + U+0301 → „é“ (Länge 1).
- [x] **AC-3 `name_gueltig` (GDD AC-4, AC-22 erster Teil).** Mit KI-Namen [„Südkreuz“]: falsch für "", "---", „SÜDKREUZ“, „südkreuz“; wahr für „Müller & Söhne“ und einen Namen mit genau 24 Zeichen; mit `name_max` 16 falsch für 17 Zeichen. Mit KI-Namen [„Nordlicht's“] falsch für „Nordlicht’s“ und „NORDLICHT’S“. Ohne KI-Namen (leere Liste) entfällt nur die Gleichheitsprüfung.
- [x] **AC-4 Hinweis-Reihenfolge (Regel 4).** Eine Funktion liefert für einen ungültigen Namen genau einen Grund in der Reihenfolge leer → ohne Buchstabe oder Ziffer → gleich KI-Name; für einen gültigen keinen.

---

## Implementation Notes

- Reines Modul `src/systeme/identitaet/namensregeln.gd` (statisch), Eingaben `name_max: int` und `ki_vergleichsformen: PackedStringArray`; keine Daten aus globalem Zustand.
- **`ki_name` existiert noch nicht** (weder in den Regeldaten noch in `src/`; Klasse B laut KI-Reederei-GDD). Diese Story injiziert die Liste; der Datenanschluss mit NFC-Prüfung beim Laden (ADR-0011 §5) folgt, sobald das Epic KI-Reederei `ki_name` liefert. Das GDD nennt die Abhängigkeit weich: ohne `ki_name` entfällt die Gleichheitsprüfung.
- `erlaubt(z)` zählt Buchstaben und Ziffern für „mindestens ein Buchstabe oder eine Ziffer“ im Sinne des Vorrats, Satzzeichen und Akzente allein zählen nicht.

---

## Out of Scope

- Story 008: Anwendung der Formeln im Zustand des Blatts (Zähler, Hinweis nach dem ersten Antippen, Sperre des Knopfs).

---

## Files

- `src/systeme/identitaet/namensregeln.gd` (neu)
- `tests/unit/identitaet/namensregeln_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/namensregeln_test.gd` — must exist and pass

**Status**: [x] `tests/unit/identitaet/namensregeln_test.gd`, 13 Tests grün

---

## Dependencies

- Depends on: `production/epics/identitaet/story-006-unicode-namen-modul-und-tabellen.md`, `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`
- Wartet auf (ohne Story, nicht blockierend): `ki_name` als Klasse-B-Wert aus dem Epic KI-Reederei
- Unlocks: Story 008

---

## Completion Notes

- `src/systeme/identitaet/namensregeln.gd` (`Namensregeln`, statisch): `name_live(alt, z, name_max, tabellen)`, `name_normalisiert`, `name_gueltig(n, name_max, ki_formen, tabellen)`, `hinweis_grund` (leer, ohne_buchstabe_oder_ziffer, gleich_ki_name, danach zu_lang), `ki_vergleichsformen` (einmal beim Laden, ADR-0011 §5) und `ki_namen_in_nfc` (Prüfung für den Datenanschluss, der die KI-Namen außerhalb NFC abweist). Die Tabellen kommen als Parameter, sonst gelten die Standardtabellen.
- Der Datenanschluss von `ki_name` bleibt offen (Epic KI-Reederei liefert ihn noch nicht); die Funktionen nehmen die Liste als Eingabe. Die Ablehnung von KI-Namen außerhalb NFC beim Laden der Daten ist damit vorbereitet (`ki_namen_in_nfc`), aber nicht verdrahtet.
- OFFEN: Lader-Prüfung „KI-Namen in NFC“ (ADR-0011 §5) und die einmalige Bildung der Vergleichsformen beim Laden, sobald das Epic KI-Reederei `ki_name` liefert.
- Zusätzlich übernommen (Freigabe des Koordinators): Der Host lädt die Unicode-Tabellen. `Host.Eingaben.unicode_tabellen_roh`, Startfehler `Host.FEHLER_UNICODE_TABELLEN` bei leerem oder ungültigem Text (kein Kern, Grund mit den verletzten Schlüsseln, Klasse A), `UnicodeNamen.laden` setzt die Standardtabellen, `HostSysteme.bauen(befund, einstellungen, unicode)` gibt sie per DI an `Identitaet.new`. Der Produktweg liest `UnicodeNamen.PFAD_TABELLEN`.
- Export: Der Spieler-Build nimmt `assets/data/text/unicode_namen.json` über `all_resources` mit; der Testbau-Filter in `export_presets.cfg` hat die Datei zusätzlich. Beide Exporte nach `/tmp/claude-1000/s/404529434412/scratchpad/exp-unicode1` und `exp-unicode2` gemacht: die `.pck` enthält den Pfad und den Inhalt (Schlüssel `unicode_version`).
- Test-Aufbauten nachgezogen: `tests/support/identitaet/unicode_fixture.gd` (neu), Aufrufer von `HostSysteme.bauen` in wirtschaft, schiffe, spielstand, liniennetz, einstieg, `echter_kern_aufbau`, `fracht30_lauf`; `host_spielstart_test` und `host_klasse_b_test` setzen den Tabellentext. Neuer Test `tests/integration/host/host_unicode_tabellen_test.gd` (4 Tests: Produktweg misst zerlegte Namen nach NFC, 33 zerlegte Zeichen werden abgelehnt, fehlende Datei ist `FEHLER_DATEI_FEHLT`, ungültiger Text `FEHLER_UNICODE_TABELLEN`); `namensregeln_test.gd` hat 16 Tests (Reihenfolge bei mehreren Gründen, `zu_lang`).
- Rot-Proben: `name_live` mit `>` statt `>=` (Höchstlänge-Test rot), Gleichheitsprüfung mit KI-Namen abgeschaltet (Test für KI-Name rot); danach wiederhergestellt.

Abschluss (Koordinator, 2026-12-19): Review-Nacharbeit (Tabellen nur per Parameter, fehlende Unicode-Tabellen = `FEHLER_DATEI_FEHLT`, `host_unicode_tabellen_test`) eingearbeitet. Offen: NFC-Prüfung der KI-Namen (Vermerk in der Story). Nachlauf Koordinator: volle Suite grün (3893 Tests, 0 Fehler). Status Complete.
