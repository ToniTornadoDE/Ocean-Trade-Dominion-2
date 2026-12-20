# Story 017: Determinismus: Live, Nachholen, Speichern und Laden; Stilmaß ohne Wirkung

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 17, 18; AC-24, AC-34)
**Requirement**: `TR-investitionen-012`, `TR-investitionen-011` (Stilmaß nicht in der Prüfsumme), `TR-investitionen-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System zieht keinen Zufall und plant keine Ereignisse. Szenario `IN` muss deshalb live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 4 bitgleiche Prüfsumme, Log und Abschnitt `investitionen` ergeben. Außerdem zeigt die Story, dass die Stilmaß-Schwellen nur das gelesene Etikett ändern und nie die Simulation.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§4 Determinismus-Läufe headless); ADR-0002 (Speichern und Laden); ADR-0001 (Ganzzahl-Pflicht, Nachholen)
**ADR Decision Summary**: Determinismus wird headless mit dem echten Kern und Fake-Speicher geprüft; derselbe Code schreibt Prüfsumme und Wertbaum, und ein Laden ergibt denselben Zustand. E und jeder System-Zähler werden einzeln geprüft.
**ADR Version**: ADR-0008 2026-12-07; ADR-0002 2026-12-16; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fließkomma-Scan (ADR-0008) über `src/systeme/investitionen/` ohne Ausnahme.

**Control Manifest Rules (this layer)**:
- Required: Die CI prüft E und jeden System-Zähler einzeln.
- Forbidden: Kein Fachsystem verwendet `OS`, `Time`, `Engine` oder einen `Node`.
- Guardrail: Ableitung nach dem Laden ist Teil der Ladezeit (`load_first_ms` 3 000).

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-34** GIVEN Szenario `IN`, WHEN es dreimal headless läuft, einmal live, einmal in einem Stück nachgeholt und einmal mit Speichern und Laden an Tag 4, THEN sind P, Log und `investitionen` in allen Läufen bitgleich. Das System zieht 0 Zufallswerte, plant 0 Ereignisse, und E ist 0.
- [x] **AC-24** GIVEN Szenario `IN` zweimal, einmal mit `IN0` und einmal mit `stil_min_linien` 1, `stil_min_haefen` 2, `stil_direkt_max_pm` 0 und `stil_hub_min_pm` 1, WHEN beide 7 Tage laufen, THEN sind P, Log, Hauptbuch und alle Abschnitte bitgleich; nur das gelesene Etikett unterscheidet sich. Der Abschnitt `investitionen` enthält kein Stilmaß. 1000 Lesungen des Stilmaßes lassen P und E unverändert.

---

## Implementation Notes

*Aus ADR-0008 §4 und ADR-0002:*

- Szenario `IN` mit KI-Double (Kauf an Tag 3) aus Story 004; die Läufe nutzen die vorhandenen Determinismus-Helfer des Kerns (simulationskern/066).
- Die zweite Regeldaten-Variante in AC-24 lädt über den echten Lader; die Werte liegen innerhalb der Wertebereiche aus Story 002.

---

## Out of Scope

- Simulationskern: Golden-Run in Chrome und Safari (simulationskern/043).

---

## Files

- `tests/integration/investitionen/investitionen_determinismus_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_determinismus_test.gd`

**Status**: [x] Erstellt, 4 Tests grün (`tests/integration/investitionen/investitionen_determinismus_test.gd`)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/investitionen/story-012-ki-kaeufe-und-kaufzeitpunkt.md`, `production/epics/simulationskern/story-066-determinismus-durch-den-echten-kern.md`
- Unlocks: None

---

## Completion Notes

- AC-34: `test_ac34_live_nachholen_und_laden_ergeben_bitgleiche_pruefsumme_log_und_abschnitt` (7 Tage, Live in Stundenschritten, Nachholen in Sprüngen je Lücke, Speichern/Laden an Tag 4 über `stand_sichern`/`laden_starten`; Prüfsumme, Log, alle Abschnitte inkl. `investitionen`, Hauptbuch, E=0). `test_ac34_das_system_zieht_keinen_zufall_und_plant_keine_ereignisse`: keine Ereignisarten, kein `geplante_ereignisse`, Quelltext-Scan ohne Zufall/Fließkomma/Uhr/Knoten.
- AC-24: `test_ac24_stilmass_aendert_nur_das_etikett_und_keinen_abschnitt` (IN0 gegen Variante über den echten Lader, Abdruck neu gerechnet; Etikett unterscheidet sich, alles andere gleich) und `test_ac24_tausend_lesungen_des_stilmasses_aendern_pruefsumme_und_e_nicht`.
- Abweichungen: (1) KI-Double-Ereignis hat in den Produktions-Regeldaten keine Phase; das KI-Kommando an Tag 3 geht direkt über den `KommandoDienst`. (2) Spielerkommandos wirken nur in Live; "in einem Stück nachgeholt" = ein Sprung je Lücke zwischen Kommandos. (3) IN0 = Produktions-Regeldaten (gleiche `investitionen`-Werte wie die Fixture).
- Review-Fixes: (1) `Konto.buchen` fügt Hauptbuchzeilen jetzt in der kanonischen Reihenfolge (Periode, Art) ein (`src/systeme/wirtschaft/konto.gd`, `_zeile_einfuegen`); Unit-Test `test_buchen_haelt_das_hauptbuch_nach_periode_und_art_geordnet` in `tests/unit/wirtschaft/wirtschaft_datenmodell_test.gd`; kein Leser von `konto.hauptbuch` hing von der Buchungsreihenfolge ab (Grep); der Determinismus-Test vergleicht das Hauptbuch jetzt unsortiert. (2) Log nach dem Laden: Vergleich gegen den Schwanz des Live-Logs ab dem Sicherungspunkt (Länge und jeder Eintrag in Reihenfolge), an Tag 4 (Schwanz leer) und nach dem dritten Kommando (Schwanz 2); Grundlage ADR-0002 §6, Nachtrag 2026-12-14 (Abschnitt `log` trägt nur Kommandos von `log_beginn` bis `log_ende`). (3) Der Live-Lauf geht in 5-s-Schritten und steht nie in Nachholen; der Nachholen-Lauf springt je Lücke und der Test belegt den Kernzustand Nachholen nach jedem Sprung. (4) Quelltext-Scan erweitert (randomize, RandomNumberGenerator, PackedFloat, Dezimalliterale, Kommentare ausgenommen). (5) AC-24 prüft die Feldliste des Abschnitts `investitionen`. (6) Kasse 60 000 000 kommentiert.
- Abweichung: Das KI-Kommando an Tag 3 geht direkt über den `KommandoDienst` statt über das KI-Double-Ereignis (keine Ereignisphase `ki_double_zug` in den Produktions-Regeldaten).
- Befund (Test-Support/071): `EchterKernAufbau.stand_sichern` füllt `LadeStand.log` und `log_beginn` nicht; der geladene Kern hat deshalb keine Platzhalter, und `log_index` der Lesesicht zählt dort ab 0 statt ab dem Sicherungspunkt. Der Test vergleicht den Schwanz ohne Index.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Konto.buchen hält das Hauptbuch in der kanonischen Reihenfolge (Periode, Art), wie Schreiben und Laden, der Test vergleicht es unsortiert; das Log nach dem Laden wird gegen den Schwanz des Live-Logs geprüft (ADR-0002 §6), der Nachholen-Lauf ist als solcher belegt, Scan erweitert, Feldliste des Abschnitts geprüft. Offen: EchterKernAufbau.stand_sichern füllt LadeStand.log und log_beginn nicht (log_index nach dem Laden ab 0); das KI-Kommando geht direkt über den KommandoDienst. Eigene Läufe grün: investitionen_determinismus_test, wirtschaft_datenmodell_test.
