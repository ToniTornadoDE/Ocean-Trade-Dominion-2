# Story 006: Modul `UnicodeNamen` mit NFC, Casefolding und erzeugten Tabellen

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (dev-story: umgesetzt, In Review; angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Formulas `erlaubt`, `laenge`, `casefold`, `apostroph_falten`; Regel 3 Namensvergleich)
**Requirement**: `TR-identitaet-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Godot 4.7.2 hat weder Normalisierung noch Casefolding (ADR-0011, geprüft headless). Die Namensformeln brauchen beides deterministisch, auch headless und im Golden-Run. Diese Story baut das reine Modul und die Tabellen; die Formeln selbst folgen in Story 007.

**ADR Governing Implementation**: ADR-0011 (Entscheidungen 1 bis 6)
**ADR Decision Summary**: Ein reines Modul `UnicodeNamen` (statische Funktionen, keine Knoten, keine Plattform-APIs) im Fachsystem Identität mit `erlaubt`, `nfc`, `casefold`, `vergleichsform` = `nfc(casefold(nfd(text)))` und `laenge`. NFC nach UAX #15 auf dem Vorrat, volles Casefolding (C und F, ohne türkische Regeln). Tabellen erzeugt `tools/unicode/tabellen_erzeugen.py` aus Python `unicodedata` nach `assets/data/text/unicode_namen.json` mit Kopf `unicode_version`. `vergleichsform` faltet U+2019 vor dem Casefolding zu U+0027.
**ADR Version**: 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: LOW (ADR-0011: nur `String`, `PackedInt32Array`, `Dictionary`)
**Engine Notes**: Keine Post-Cutoff-APIs. Nie `TextServer.string_to_lower` (Kleinschreibung, kein Casefolding).

**Control Manifest Rules (Core)**:
- Required: Namensvergleich und -länge nur über `UnicodeNamen`; Tabellen nur aus `tools/unicode/tabellen_erzeugen.py`, Lader prüft Kopf und Form als Klasse A nach ADR-0004; `vergleichsform` faltet U+2019 zu U+0027.
- Forbidden: Nie `TextServer.string_to_lower` für den Namensvergleich.
- Guardrail: je Tastendruck ein Durchlauf über höchstens 32 Codepunkte; Tabellen unter 50 KB (Schätzung).

---

## Acceptance Criteria

- [x] **AC-1 Werkzeug und Datei.** `tools/unicode/tabellen_erzeugen.py` schreibt `assets/data/text/unicode_namen.json` mit Kopf `unicode_version` (von Python gemeldet), Codepunkten als Ganzzahlen und den Tabellen für Zerlegung, `ccc`, Zusammensetzung (auch mit Ergebnis außerhalb U+017F, etwa e + U+0323 → U+1EB9) und Casefolding; die Ladeprüfung weist fehlenden Kopf oder falsche Form ab.
- [x] **AC-2 Gleich mit Python (ADR-0011 T2).** `nfc`, `casefold` und `vergleichsform` stimmen mit einer erzeugten Referenzdatei unter `tests/unit/identitaet/` überein: jedes erlaubte Zeichen allein, jedes Paar Grundzeichen + Akzent, jede Folge Grundzeichen + zwei Akzente.
- [x] **AC-3 Validierungsfälle.** `laenge("e" + U+0301)` = 1; `vergleichsform("Straße")` = `vergleichsform("STRASSE")`; `vergleichsform("Nordlicht's")` = `vergleichsform("Nordlicht’s")`; `erlaubt` ist wahr für „ł“, U+0301, „’“ und falsch für „Ж“, 🚢, Zeilenumbruch und Tab.

---

## Implementation Notes

- Modul `src/systeme/identitaet/unicode_namen.gd`, nur statische Funktionen; Tabellen beim Laden einmal gelesen und als unveränderliche Struktur gehalten (Weg der Übergabe wie bei anderen Klasse-A-Lesern, nicht als globaler Zustand im Modul, wenn das die Testbarkeit bricht).
- Pfad: ADR-0011 nennt `assets/data/text/`, ADR-0004 §1 nennt für Sprachtexte `assets/data/texte/`. Es gilt ADR-0011 (eigene Datei, keine Sprachtexte); die Abweichung ist im Bericht gemeldet.
- KI-Namen in `vergleichsform` beim Laden (ADR-0011 §5) gehört zu Story 007, weil `ki_name` noch nicht existiert.

---

## Out of Scope

- Story 007: `name_live`, `name_normalisiert`, `name_gueltig`.

---

## Files

- `tools/unicode/tabellen_erzeugen.py` (neu; `--referenz` schreibt auch die Referenzdatei)
- `assets/data/text/unicode_namen.json` (neu, erzeugt, 22,5 KB, Unicode 15.1.0 von Python 3.13.5)
- `src/systeme/identitaet/unicode_namen.gd`, `src/systeme/identitaet/unicode_tabellen.gd` (neu; Tabellen und Klasse-A-Prüfung)
- `tests/unit/identitaet/unicode_namen_test.gd` (neu), `tests/unit/identitaet/unicode_namen_referenz.json` (neu, erzeugt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/unicode_namen_test.gd` — must exist and pass

**Status**: [x] Created, 27 Tests grün (0,8 s); Rot-Proben: Sortierung nach `ccc` abgeschaltet 6 Failures, Apostroph-Faltung abgeschaltet 1 Failure, leerer Tabellen-Ersatz statt Fehler 5 Failures, danach grün

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: Story 007

---

## Completion Notes

- Modul `UnicodeNamen` (statische Funktionen `erlaubt`, `nfd`, `nfc`, `casefold`, `vergleichsform`, `laenge`) und `UnicodeTabellen` (unveränderliche Daten, `aus_text` prüft Kopf und Form als Klasse A, Fehler benennt den Schlüssel). Jede Funktion nimmt die Tabellen als letzten Parameter; ohne Angabe gilt `UnicodeNamen.standard_setzen(...)` oder beim ersten Gebrauch die Datei (`push_error` und leere Tabellen, wenn die Prüfung sie abweist).
- AC-2: Die Referenzdatei (`tests/unit/identitaet/unicode_namen_referenz.json`, 3 MB) enthält je Fall die Ausgaben von `nfc`, `casefold` und `vergleichsform`; der Test erzeugt die Eingaben in derselben Reihenfolge. Umfang: jedes erlaubte Zeichen allein, jedes Paar Grundzeichen + Akzent (alle erlaubten Nicht-Akzente mal alle 112 Akzente), jede Folge Grundzeichen + zwei Akzente für die 52 ASCII-Buchstaben mit allen Akzenten, die an einer Zerlegung oder Zusammensetzung beteiligt sind. Bewusst nicht „alle Grundzeichen mal alle Akzente zum Quadrat“ (rund 5 Mio. Fälle).
- Abweichung vom Story-Text: ADR-0011 nennt `assets/data/text/`, ADR-0004 §1 nennt `assets/data/texte/`; es gilt ADR-0011.
- Zusatz: ẞ (U+1E9E) steht im Casefolding, obwohl es nicht zum Vorrat gehört (ADR-0011 §3).
- Hinweis: `tests/unit/identitaet/identitaet_hausfarben_daten_test.gd` (identitaet/003, Bahn U) hatte beim Lauf einen Failure (`test_fehlende_oder_falsch_getypte_liste_wird_abgelehnt`); er gehört nicht zu dieser Story.
- Review-Korrektur (2026-12-19): Kein stiller Rückfall. `UnicodeNamen` liest keine Datei mehr; `UnicodeNamen.laden(text)` liefert die `UnicodeTabellen.Pruefung` an den Aufrufer und setzt die Standardtabellen nur bei Erfolg. Der Start (Host oder Startprüfung, Story 007 hängt sich dort an) muss `laden` mit dem Text von `UnicodeNamen.PFAD_TABELLEN` rufen und bei `not ok()` mit einem Startfehler abbrechen (Klasse A, ADR-0004). Ohne gültige Tabellen: `push_error` und unbrauchbare Werte (`erlaubt` falsch, `laenge` -1, Text leer), nie ein leerer Vorrat.
- Referenzdatei jetzt 329 KB: `einzeln` im Klartext, `paare` (alle 29232) und `folgen` (13 Grundzeichen mal 29 mal 29 Akzente) als FNV-1a-Werte; Testlaufzeit der Suite 0,8 s. Werkzeug bricht ab, wenn Python nicht Unicode 15.1.0 meldet.
- ADR-0011 gegen den Code: `erlaubt`, `nfc`, `casefold`, `vergleichsform`, `laenge` wie in §1 (zusätzlich `nfd`); NFC nach §2 mit Zusammensetzungen außerhalb U+017F; Casefolding C und F nach §3 (Python `str.casefold`, ohne T-Regeln); Tabellen, Kopf, Ganzzahlen nach §4; §6 Apostrophfaltung vor dem Casefolding. Abweichungen: (1) ADR-0004-Lader hat einen eigenen Ergebnistyp (`UnicodeTabellen.Pruefung` mit Schlüsselnamen) statt `Verstoss`-Protokoll, weil die Datei nicht Teil des Regeldaten-Laders ist; (2) §5 (KI-Namen in `vergleichsform` beim Laden) bleibt Story 007; (3) die Folgen mit zwei Akzenten decken 13 Grundzeichen ab, nicht alle (ADR T2 nennt „jede Folge“; vollständig wären rund 5 Mio. Fälle).

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (stiller Rückfall auf leere Tabellen bei Ladefehler); behoben: `UnicodeNamen.laden` liefert das Prüfergebnis an den Aufrufer, ohne gültige Tabellen liefern alle Funktionen unbrauchbare Werte (`laenge` -1), Rot-Probe gesehen. Referenzdatei auf 329 KB verkleinert (FNV-1a für Paare und Folgen), Werkzeug bricht ohne Unicode 15.1.0 ab. Nachlauf: `unicode_namen_test.gd` 27 grün. Offen: Startfehler beim Laden der Tabellen im Host (Story 007), KI-Namen in `vergleichsform` (ADR-0011 §5, Story 007), T2-Referenz deckt bei zwei Akzenten 13 Grundzeichen statt aller ab. Status Complete.
