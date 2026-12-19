# Story 007: Kandidaten annehmen und filtern

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 1 und 2; AC-1 bis AC-4)
**Requirement**: `TR-prognose-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Prognose erzeugt und prüft keine Kandidaten; die Oberfläche liefert sie geprüft und ungefiltert in Anzeigereihenfolge. Die Prognose verwirft Kommandos ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1) und rechnet die ersten `massnahmen_je_brennpunkt`. Bleibt nichts übrig, startet kein Lauf.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Kandidaten“)
**ADR Decision Summary**: Die Prognose verwirft Kandidaten ohne Prognose und rechnet die ersten `massnahmen_je_brennpunkt`; ist danach keiner übrig, startet kein Lauf (0 Forks). Das Filtern im Aufruf zählt nicht als Rechnen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Typed Arrays (`Array[Kommando]`); keine post-cutoff-API außer `@abstract`.

**Control Manifest Rules (Feature)**:
- Required: Die Prognose verwirft Kandidaten ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1) und rechnet die ersten `massnahmen_je_brennpunkt`.

---

## Acceptance Criteria

- [x] **AC-1 Keine eigene Prüfung (GDD AC-1).** Liefert eine Oberfläche `takt_setzen(B, 2)` und `schiffszahl_setzen(A, 3)`, ruft die Prognose `kommando_pruefen` kein einziges Mal auf, erzeugt keinen eigenen Kandidaten und rechnet genau diese 2 Kandidaten.
- [x] **AC-2 Sheet (GDD AC-2).** Ein Brennpunkt-Sheet mit 3 angebotenen Maßnahmen, von denen eine gesperrt ist, ergibt genau 2 Kandidaten. Bei 4 gelieferten Kandidaten rechnet der Lauf genau die ersten 3 in Lieferreihenfolge (`massnahmen_je_brennpunkt` = 3).
- [x] **AC-3 Einzelne Änderung (GDD AC-3).** Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“ mit je einer gewählten Änderung ergeben genau 1 Kandidaten; das vorausgehende `schiff_kaufen` startet keinen Lauf.
- [x] **AC-4 Ohne Prognose (GDD AC-4).** Die Kandidaten `schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen` und ein KI-Kommando (Besitzer 2) starten keinen Lauf, und die echte Prognose legt 0 Forks an.

---

## Implementation Notes

- Ob ein gesperrter Kandidat schon von der Oberfläche weggelassen wird oder die Prognose ihn verwirft, steht im Brennpunkte-Katalog (`BrennpunkteLesesicht`, Story brennpunkte/013). Der Test liefert über den `Oberflaechen-Double` die Liste, die die Oberfläche liefern würde.
- Der `Oberflaechen-Double` entsteht hier unter `tests/fixtures/prognose/`; den Fork-Zähler liefert die echte Prognose (`forks_erzeugt`), ein `Kern-Double` entfällt.

---

## Out of Scope

- Story 008: Anlage der n + 1 Forks
- Story 011: Ersetzen eines laufenden Laufs und Anforderungsnummer

---

## Files

- `src/systeme/prognose/kandidaten.gd` (neu)
- `tests/fixtures/prognose/prognose_oberflaechen_double.gd`, `prognose_kern_double.gd` (neu; der `Kern-Double` nur mit Fork-Zähler, Prüfzähler und Seed-Aufzeichnung)
- `tests/unit/prognose/prognose_kandidaten_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_kandidaten_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün; Rot-Proben: ohne Verwerfen und ohne Begrenzung schlugen Tests fehl, danach grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-001-modulhuelle-port-fork-leser.md`
- Unlocks: `production/epics/prognose/story-008-forks-anlegen.md`

---

## Completion Notes

- `PrognoseKandidaten.filtern(geliefert, massnahmen_max)` verwirft zuerst Kommandos ohne Prognose (Whitelist `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, Besitzer `Prognose.BESITZER`), begrenzt danach auf die ersten `massnahmen_max`; `fork_anzahl` liefert 0 oder n + 1. Whitelist statt Sperrliste, damit auch unbekannte Arten keine Prognose bekommen; die Arten stehen als Namen da, weil die Prognose nur Lesesichten anderer Systeme nutzt (ADR-0005 §8).
- Review-Korrektur: `Prognose.lauf_anfordern` ruft jetzt `PrognoseKandidaten.filtern` vor dem Einreihen. Die Nummer wird immer vergeben (ADR-0006 §2); bleibt kein Kandidat, gibt es keine Anforderung, keinen Fork und keinen Lauf. `massnahmen_max` ist bis Story 002 die Konstante `Prognose.MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG` = 3 (GDD P0); Story 002 ersetzt sie durch die Einstellungen. Die Tests aus 001 (`prognose_warteschlange_test.gd`, `prognose_huelle_fork_leser_test.gd`) und `prognose_seed_test.gd` liefern jetzt gültige Kandidaten (`takt_setzen`, Besitzer 1).
- AC-1 bis AC-4 stehen jetzt gegen die echte Prognose und den echten Kern in `tests/integration/prognose/prognose_kandidaten_lauf_test.gd` (`lauf_anfordern` plus `anforderungen_verarbeiten(kern)`). „Keine eigene Prüfung“ ist ein Quelltext-Scan von `src/systeme/prognose/` auf `kommando_pruefen` (Kommentarzeilen ausgenommen) plus unveränderte Prüfsumme und E. Der `Kern-Double` und der Helfer `_lauf` sind entfallen; die reine Funktion prüft `tests/unit/prognose/prognose_kandidaten_test.gd` (13 Tests, darunter die Art-Literale gegen `Liniennetz`, `SchiffeSystem` und `Engpass`). Rot-Proben: ohne Filter in `lauf_anfordern` 2 Failures, mit `kommando_pruefen` im Quelltext 1 Failure.
- Lücken: (1) Die Hülle legt noch einen Fork je Lauf an, nicht n + 1 (Story 008); `fork_anzahl` ist die Vorgabe dafür. (2) Die Sperrfilterung gesperrter Maßnahmen liegt im Katalog von Brennpunkte (brennpunkte/013); der `Oberflaechen-Double` lässt sie nur weg und prüft die Länge der Sperrliste per `assert`.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (Filter nicht in `Prognose.lauf_anfordern` verdrahtet; Tests bildeten Filter und Forkzahl selbst nach), beide BLOCKING-Punkte behoben: `lauf_anfordern` filtert vor dem Einreihen, ohne Kandidat gibt es Nummer, aber keinen Fork; AC-1 bis AC-4 laufen in `tests/integration/prognose/prognose_kandidaten_lauf_test.gd` gegen den echten Kern. `massnahmen_max` ist bis Story 002 die Konstante `MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG` = 3. Mit diesem Commit auch die Review-Nacharbeit zu 004/005 (Vorbedingung `basis_m`, Testkorrekturen, Sättigungstests). Nachlauf Koordinator: `tests/unit/prognose` und `tests/integration/prognose` alle Suiten grün. Offen: n+1 Forks (Story 008), Klasse-B-Wert statt Konstante (Story 002). Status Complete.
