# Story 009: Katalog je Brennpunkt, Ziel-Linie und Katalog-Grenzen

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 9 und 10; Formulas Katalog-Grenzen; Edge Case „zwei Gründe“; AC-5, AC-15, AC-16)
**Requirement**: `TR-brennpunkte-007`, `TR-brennpunkte-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jeder Brennpunkt bietet höchstens `massnahmen_je_brennpunkt` Einträge aus seinem Katalog in Tabellenreihenfolge. Jeder Eintrag ist ein fertiges Kommando `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` mit Besitzer 1 und absolutem Zielwert, dazu ein Verweis auf Investitionen. Die Ziel-Linie ist eindeutig: Weiterlinie mit größtem `wartend_hl`, meiste Schiffe in der Warteschlange, kürzester Takt; bei Gleichstand die kleinere `quelle`. Ein Engpass mit zwei Gründen nutzt den Katalog des schwereren Grunds, bei Gleichstand Kai. Der Kai-Grundsatz (`am_kai`) wird nie angeboten.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, §4)
**ADR Decision Summary**: Brennpunkte erzeugt die fertigen Kommandos der Maßnahmen als Kandidaten mit Besitzer 1 und sendet nie; die Eingriffs-ID vergibt der Kern erst bei der Annahme in `kommando_senden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kommandos als `Kommando`-Objekte des Kerns; Art als Name (`StringName`), nie als Nummer im Code.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Kommandos und Lesesichten.
- Required: Kommandoarten im Code nur als Namen; absolute Zielwerte
- Forbidden: Senden eines Kommandos; relative Ziele („+1“); Eingriffs-ID im Kandidaten

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-15** GIVEN jeder Brennpunkt mit allen Einträgen gültig, WHEN der Katalog gelesen wird, THEN gilt die GDD-Tabelle in genau dieser Reihenfolge (Kai-Engpass an Hafen 3: `schiffszahl_setzen(B, 1)`, `takt_setzen(B, 2)`, `grundsatz_setzen(bei_stau, kurz_laden)`, Verweis Kai bauen; Umstieg an Hafen 2 mit B auf Stufe 2: `schiffszahl_setzen(B, 3)`, `takt_setzen(B, 3)`, `grundsatz_setzen(beim_laden, direkt)`, Verweis direkte Linie; FB(1, A); Takt(B) `hinkt` und `unterbesetzt`; Leer(C)). Bei Gleichstand von B und D gewinnt B. Mit geltendem Grundsatz fehlt der dritte Eintrag. Kein Katalog enthält `am_kai`. Bei `massnahmen_je_brennpunkt` 2 enden die Kataloge nach dem zweiten Eintrag.
- [x] **AC-5** GIVEN ein Frachtberg auf A und eine leere Linie C, WHEN der Katalog gelesen wird, THEN gilt: „Takt dichter“ fehlt bei Stufe 3 und zielt bei Stufe 2 auf 3; „Takt länger“ fehlt bei Stufe 0 und zielt bei Stufe 1 auf 0; „+1 Schiff“ erscheint bei 2/3 mit Ziel 3 und fehlt bei 3/3 und 4/3; „−1 Schiff“ erscheint bei 2 zugeteilten mit Ziel 1 und fehlt bei 1.
- [x] **AC-16** GIVEN an Hafen 3 hat der Kai-Grund die Schwere 1500 und der Umstieg 1300, THEN gilt der Kai-Katalog. Sind beide 1300, gilt ebenfalls der Kai-Katalog. Bei Umstieg 1600 gilt der Umstieg-Katalog.

---

## Implementation Notes

- `BrennpunktKatalog.eintraege(brennpunkt, sichten) -> Array[KatalogEintrag]` mit Kommando, Verweis und noch ohne Prüfstatus; der Prüfstatus folgt in Story 010.
- Stufen aus `takt_stufen_s` der Liniennetz-Regeldaten, `schiffe_bedarf` aus der Liniennetz-Lesesicht (`liniennetz/story-021`).
- Die Verweise (Kai bauen, Schiff kaufen, direkte Linie, größere Klasse) sind Kennungen, keine Kommandos.

---

## Out of Scope

- Story 010: Annahmeprüfung und Gesperrt
- Darstellung des Sheets: Presentation-Epic Entscheidungs-Oberfläche (AC-32)

---

## Files

- `src/systeme/brennpunkte/brennpunkt_katalog.gd`
- `src/systeme/brennpunkte/brennpunkt_katalog_sichten.gd` (neu: abstrakter Port der Lesesichten)
- `src/systeme/brennpunkte/katalog_eintrag.gd` (neu: Kandidat plus Verweise)
- `tests/unit/brennpunkte/brennpunkte_katalog_test.gd`
- `tests/unit/brennpunkte/doubles/katalog_sichten_double.gd` (neu: Test-Double des Ports)
- `.uid`-Dateien der vier neuen Skripte

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_katalog_test.gd` — must exist and pass

**Status**: [x] Created, 15 Tests grün; Gesamtsuite 2860/2860, Exit 0

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-008-liste-ordnung-und-gesamtzahl.md`, `production/epics/liniennetz/story-021-schiffe-bedarf-und-vorschau.md`
- Unlocks: `production/epics/brennpunkte/story-010-annehmbarkeit-ueber-kommando-pruefen.md`

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-15, AC-5, AC-16 durch `brennpunkte_katalog_test.gd`)
**Deviations**: Advisory: `eintraege` nimmt als dritten Parameter `regeln: BrennpunkteRegeln` (für `massnahmen_je_brennpunkt`); die Story nennt nur `(brennpunkt, sichten)`.
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_katalog_test.gd`
**Reviewed by**: self, Phasen von /code-review (APPROVED WITH SUGGESTIONS), kein unabhängiger Reviewer
**Run result**: N/A — Logic-Story ohne sichtbare Ausgabe

## Calls beyond the design
- `BrennpunktKatalogSichten` ist ein neuer abstrakter Port (statt `BrennpunkteQuellen` zu erweitern, das hätte das Double in tests/ gebrochen); Bindung ans `LesesichtRegister` folgt wie bei den Quellen · kept 2026-12-15
- `KatalogEintrag.verweise` ist ein Array von Kennungen: Umstieg trägt `direkte_linie` und `groessere_klasse`, Kai `kai_bauen`, Frachtberg und Takt `schiff_kaufen`, Leer keine · kept 2026-12-15
- Fehlt ein Eintrag an einer Grenze, rückt der nächste nach, bevor auf `massnahmen_je_brennpunkt` gekürzt wird · kept 2026-12-15
- Kai-Engpass ohne Linie mit Wartenden: Einträge 1 und 2 entfallen, der Grundsatz bleibt · kept 2026-12-15
- Takt-Stufen-Index: höherer Index = dichterer Takt (`takt_stufen_s` absteigend); „dichter“ = Index + 1 · kept 2026-12-15
