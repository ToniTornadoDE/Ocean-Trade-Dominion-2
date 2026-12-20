# Story 002: Regeldaten-Abschnitt `investitionen` laden und prüfen

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Formulas „Startwerte“ und „Wertebereiche beim Laden der Regeldaten“; AC-3, AC-4, AC-35)
**Requirement**: `TR-investitionen-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story legt die Regeldaten von Investitionen und Netzstile als eigenen Abschnitt `investitionen` im Regeldaten-Bündel an, nach dem Muster aus weltdaten/030. Sie liest die zehn Startwerte, prüft die Wertebereiche und die vier Kreuzprüfungen und lässt das Laden bei einem Verstoß scheitern wie in Weltdaten Regel 13. `kais_max` gehört nach GDD Regel 13 diesem System; Engpass hält bisher eine Vorbelegung und bekommt den Wert über `kais_max_setzen`.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§2 Abschnitte, §5 Ladeprüfung mit Kreuzprüfungen); ADR-0005 (§1 Konstruktor-Abhängigkeiten)
**ADR Decision Summary**: Regeldaten Klasse A liegen je System in einem Abschnitt des Bündels, Zahlen laufen über den eigenen Ganzzahl-Parser, und eine verletzte Lade- oder Kreuzprüfung ist ein Verstoß Klasse A ohne Kern und ohne Spielstand. Die typisierten Objekte reicht der Host an die Konstruktoren.
**ADR Version**: ADR-0004 2026-11-23; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zahlen nie über JSON-Zahlen, sondern als Text über den eigenen Ganzzahl-Parser (ADR-0004, JSON-Verhalten HIGH). Keine weitere Post-Cutoff-API.

**Control Manifest Rules (this layer)**:
- Required: Ports und Objekte des Hosts (Regeldaten, Weltdaten-API) bleiben Konstruktor-Abhängigkeiten.
- Forbidden: Kein Fachsystem liest die Regeldatei selbst; keine Setzmethode des Hosts für fremde Fachsystem-APIs.
- Guardrail: Geldwerte und Zwischenprodukte bleiben unter 10^13 bzw. 3 · 10^16 (Formulas), damit nichts überläuft.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-3** GIVEN `region_faktor_pm` 3000 und 6 Regionen, also `region_preis(5)` = 81 · `region_basis`, WHEN Regeldaten mit `region_basis` 123 456 790 123 beziehungsweise 123 456 790 124 geladen werden, THEN wird der erste angenommen (9 999 999 999 963) und der zweite abgelehnt (10 000 000 000 044 > 10^13). Die alten Regeldaten bleiben gültig, kein Zwischenprodukt läuft über.
- [ ] **AC-4** GIVEN `IN0`, WHEN je ein Wert der Tabelle in AC-4 des GDD geändert geladen wird, THEN gilt die Spalte „angenommen“ beziehungsweise „abgelehnt“ für `linie_preis`, `kai_preis`, `region_basis`, `region_faktor_pm`, die Rundungsprüfung, die Kai-Kreuzprüfung, `start_kais` an Hafen 3, `kais_max`, `start_takt_stufe`, `stil_min_linien`, `stil_min_haefen` und das Schwellenpaar. Eine Ablehnung lässt das Laden scheitern wie in Weltdaten Regel 13.
- [ ] **AC-35** GIVEN die ausgelieferten Regeldaten, WHEN der Smoke-Check läuft, THEN entsprechen die Werte den Startwerten, bestehen alle Prüfungen aus AC-4 einschließlich der Kreuzprüfungen (`region_preis(5)` = 62 985 600 ≤ 10^13; 6 000 000 · 800 ≥ 500; 3 000 000 · 3 ≤ 10^13), `kaufpreis` ist 7 200 000 für K und 24 000 000 für H, und `kais_max` ist 4. Ein Verstoß bricht den Bau ab.

---

## Implementation Notes

*Aus ADR-0004 (§2, §5) und der Entscheidung zu weltdaten/030:*

- Form wie die übrigen Abschnitte: ein Abschnitt `investitionen` auf oberster Ebene des Bündels mit den Feldnamen aus dem GDD (`linie_preis`, `kai_preis`, `region_basis`, `region_faktor_pm`, `start_takt_stufe`, `stil_min_linien`, `stil_min_haefen`, `stil_direkt_max_pm`, `stil_hub_min_pm`, `kais_max`), Zahlen als Text, mit eigenem `abdruck`.
- Werte stehen in `assets/data/regeldaten/quelle/regeldaten_quelle.json`; `regeldaten.json` und `abdruecke.json` erzeugt das Bauwerkzeug, nie von Hand. `regeldaten_version` steigt.
- Die Kreuzprüfungen brauchen Werte anderer Abschnitte: `regionen_zahl` aus den Weltdaten, `start_kais` je Hafen aus den Weltdaten, `takt_stufen_s` und `linien_max` aus dem Abschnitt `liniennetz`. Der Ladepfad ruft `aus_abschnitt` von `investitionen` deshalb nach `liniennetz` auf und reicht diese Werte hinein.
- `region_preis(regionen_zahl − 1)` wird beim Laden iterativ mit `rund_div` gerechnet; das Zwischenprodukt ist höchstens 10^13 · 3000.
- `kais_max` reicht der Host an Engpass über die vorhandene Methode `kais_max_setzen` weiter (engpass/011); Investitionen ruft dafür keine Engpass-Klasse auf.
- Achtung: `src/host/host.gd` hat zurzeit ungesicherte Änderungen einer anderen Session. Vor dem Bearbeiten `git status` prüfen und sich abstimmen.

---

## Out of Scope

- Story 003: die Formeln `kaufpreis_von`, `region_preis` und das Stilmaß zur Laufzeit.
- Story 009: die Prüfung `kais_ungueltig` beim Kaikauf (Teilprüfung von Engpass).

---

## Files

- `src/systeme/investitionen/investitionen_regeldaten.gd` (neu)
- `src/welt/lader.gd` (Ladepfad um `investitionen` ergänzen)
- `src/welt/lade_befund.gd` (typisiertes Objekt am Befund)
- `src/host/host_systeme.gd` (Regeldaten an `Investitionen`, `kais_max` an Engpass; `host.gd` blieb unberührt)
- `assets/data/regeldaten/quelle/regeldaten_quelle.json`, erzeugt: `assets/data/regeldaten/regeldaten.json`, `assets/data/regeldaten/abdruecke.json`
- `tests/fixtures/investitionen-und-netzstile/regeldaten_in0.json` (neu, Regeldaten `IN0`; Story 004 verwendet sie wieder)
- `tests/unit/investitionen/investitionen_regeldaten_test.gd` (neu)
- `tests/integration/investitionen/investitionen_regeldaten_laden_test.gd` (neu: Ladepfad, AC-3, AC-4, AC-35, Host-Aufbau)
- `src/host/host_systeme.gd` (Regeldaten an Investitionen, `kais_max_setzen` an Engpass), `src/systeme/investitionen/investitionen.gd` (optionaler Konstruktor-Parameter `regeldaten`)
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (Version 10, 10 Einträge in `abdruecke.json`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_regeldaten_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün
- `tests/unit/investitionen/investitionen_regeldaten_test.gd` (19 Fälle, Rot-Lauf: Parse-Fehler ohne Klasse)
- `tests/integration/investitionen/investitionen_regeldaten_laden_test.gd` (15 Fälle, Rot-Lauf: fehlende Eigenschaft am Befund)
- Grün: tests/unit/{investitionen,weltdaten,host,simulationskern,wirtschaft}, tests/integration/{investitionen,weltdaten,host,simulationskern,spielstand}

---

## Dependencies

- Depends on: `production/epics/investitionen/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/weltdaten/story-030-regeldaten-abschnitte-der-fachsysteme-und-ladepfad.md`, `production/epics/engpass/story-011-kais-setzen-pruefkette.md`
- Unlocks: `production/epics/investitionen/story-003-formeln-kaufpreis-regionspreis-und-stilmass.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`, `production/epics/investitionen/story-009-kai-kaufen.md`

---

## Completion Notes

- Regeldaten-Version 9 auf 10, Abschnitt `investitionen` in der Quelle; `regeldaten.json` und `abdruecke.json` mit `tools/weltdaten/bauen.gd` erzeugt. Fixture `regeldaten_in0.json` ist eine Kopie des gebauten Bündels (Test prüft, dass der Abschnitt dem Bestand gleicht).
- Verstoßnamen der Kreuzprüfungen: `kreuz.region_preis`, `kreuz.region_rundung`, `kreuz.kai_preis`, `kreuz.start_kais` (Art `bereich`). Der Lader liest `investitionen` nach `liniennetz`; fehlt `liniennetz`, ist das ein Verstoß `feld_fehlt`.
- Host: `HostSysteme` reicht die Regeldaten an `Investitionen` (optionaler Konstruktor-Parameter, damit Tests der Hülle unverändert laufen) und `kais_max` über `kais_max_setzen` an Engpass. Die Aussage in der Story, `host.gd` zu ändern, wurde durch `host_systeme.gd` erfüllt; `host.gd` blieb unberührt.
- Review: Der Abschnitt `investitionen` bleibt im Bündel optional wie `schiffe`, `engpass` und die übrigen (ADR-0004 §5 nennt außer `welt` keinen Pflichtabschnitt; Bündel nur mit `welt` laden in vielen Tests). Der Host baut `Investitionen` nur mit Regeldaten, sonst bleibt die Stelle leer und `Kern.starten` lehnt ab.
- Review: AC-35 "Bauabbruch" bleibt eine offene Entscheidung (das Bauwerkzeug führt die Lader-Stufen nicht aus).
- Widerspruch AC-4: `start_kais` 5 an Hafen 3 wird schon vom Weltdaten-Schema (Maximum 4) in Stufe 2 abgelehnt, nicht von der Kreuzprüfung. Die Kreuzprüfung ist mit `kais_max` 3 und `start_kais` 4 belegt.
- Offen AC-35: "Ein Verstoß bricht den Bau ab". Das Bauwerkzeug führt die Lader-Stufen 1 bis 5 nicht aus (README); der Bruch kommt nur über den Test auf die ausgelieferten Daten.
- Fremd: tests/unit/prognose/prognose_strichelung_test.gd bricht wegen der uncommitteten Klasse `NachweisFenster` (nachweis/008) mit Namenskonflikt, nicht durch diese Story.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (fehlender Abschnitt wurde still übergangen, Host baute Investitionen mit null); behoben: Abschnitt bleibt nach ADR-0004 §5 optional wie die übrigen Fachabschnitte, der Host baut Investitionen nur mit Regeldaten, start_kais-Kreuzprüfung nur bei gültigem kais_max, Test für kais_max im Engpass. Volle Suite grün (4643 Fälle, 0 Fehler). Offen: AC-35 Bauabbruch im Bauwerkzeug (eigene Entscheidung).
