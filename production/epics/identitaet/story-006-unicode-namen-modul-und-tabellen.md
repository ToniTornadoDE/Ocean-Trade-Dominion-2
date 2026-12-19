# Story 006: Modul `UnicodeNamen` mit NFC, Casefolding und erzeugten Tabellen

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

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

- [ ] **AC-1 Werkzeug und Datei.** `tools/unicode/tabellen_erzeugen.py` schreibt `assets/data/text/unicode_namen.json` mit Kopf `unicode_version` (von Python gemeldet), Codepunkten als Ganzzahlen und den Tabellen für Zerlegung, `ccc`, Zusammensetzung (auch mit Ergebnis außerhalb U+017F, etwa e + U+0323 → U+1EB9) und Casefolding; die Ladeprüfung weist fehlenden Kopf oder falsche Form ab.
- [ ] **AC-2 Gleich mit Python (ADR-0011 T2).** `nfc`, `casefold` und `vergleichsform` stimmen mit einer erzeugten Referenzdatei unter `tests/unit/identitaet/` überein: jedes erlaubte Zeichen allein, jedes Paar Grundzeichen + Akzent, jede Folge Grundzeichen + zwei Akzente.
- [ ] **AC-3 Validierungsfälle.** `laenge("e" + U+0301)` = 1; `vergleichsform("Straße")` = `vergleichsform("STRASSE")`; `vergleichsform("Nordlicht's")` = `vergleichsform("Nordlicht’s")`; `erlaubt` ist wahr für „ł“, U+0301, „’“ und falsch für „Ж“, 🚢, Zeilenumbruch und Tab.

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

- `tools/unicode/tabellen_erzeugen.py` (neu)
- `assets/data/text/unicode_namen.json` (neu, erzeugt)
- `src/systeme/identitaet/unicode_namen.gd` (neu)
- `tests/unit/identitaet/unicode_namen_test.gd` (neu), `tests/unit/identitaet/unicode_namen_referenz.json` (neu, erzeugt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/unicode_namen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: Story 007
