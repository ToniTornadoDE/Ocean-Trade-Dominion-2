# Story 009: Kommando `kai_kaufen` mit Zielzahl, Kaufpreis und ohne Rückbau

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 2, 7, 13; Kommandotabelle Zeile `kai_kaufen`; Edge Cases „Ziel und Grenzen“; AC-20, Zeilen `kai_kaufen` in AC-27)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-002`, `TR-investitionen-003`, `TR-investitionen-006`, `TR-investitionen-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kai_kaufen(hafen, zahl)` nennt die neue, absolute Zahl der Kais des Käufers am Hafen. Seine Prüfung weicht von der Grundreihenfolge ab: zuerst `hafen_unbekannt` (Engpass), dann `kein_rueckbau` gegen die aktuelle Zahl, dann die übrigen Gründe von `kais_setzen`, dann `preis_abweichend`, zuletzt `kauf_pruefen`. Der Preis ist `kai_preis · (zahl − aktuell)`. Das Kommando trägt eine Eingriffs-ID und vergibt keine `quelle`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Prüfung und Kaufpreis, §8 Investitionen → Engpass)
**ADR Decision Summary**: Investitionen verkettet die Teilprüfung `kais_setzen_pruefen` von Engpass in seine eigene Prüfkette und ruft in der Wirkung `kais_setzen` nach `kauf_buchen` im selben Schritt.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

**Control Manifest Rules (this layer)**:
- Required: Fremde APIs nur über `apis_verdrahten(register)` (Matrix `investitionen>engpass>EngpassApi`).
- Forbidden: Kein Aufruf außerhalb der Matrix; keine konkrete Engpass-Klasse nennen.
- Guardrail: Prüfkette mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-20** GIVEN Hafen 3 mit 1 Kai von Besitzer 1, ohne eigene Linie dort, Region 2 erschlossen, `kasse` 10 000 000, WHEN `kai_kaufen(3, 3)` gegeben wird, THEN zahlt er 6 000 000, hat 3 Kais, und `kasse` ist 4 000 000. Danach lauten `(3, 3)`, `(3, 2)` und `(3, 0)` `kein_rueckbau`, `(3, 5)` lautet `kais_ungueltig`. `(3, 4)` lautet bei `kasse` 2 999 999 `kasse_reicht_nicht`; bei 3 000 000 wird es angenommen, `kasse` ist danach 0. Senkt eine Regeldaten-Version `kais_max` auf 3, bleiben die 4 Kais, und `(3, 5)` lautet `kais_ungueltig`.
- [x] **AC-27** (Zeilen `kai_kaufen`) GIVEN den Startzustand mit 1 Kai je Hafen, WHEN `kai_kaufen` läuft, THEN gilt: (99, 2) mit `kasse` 0 ergibt `hafen_unbekannt`; (1, 1) mit `kasse` 0 ergibt `kein_rueckbau`; (1, 5) ergibt `kais_ungueltig`; (1, 2) mit `kasse` 2 999 999 ergibt `kasse_reicht_nicht`; (1, 2) mit Kaufpreis 2 999 999 statt 3 000 000 und `kasse` 0 ergibt `preis_abweichend`. Jede Ablehnung lässt Log, P, E, Kasse und Zähler unverändert.

---

## Implementation Notes

*Aus ADR-0005 §4, §8:*

- `aktuell` kommt aus Engpass. `EngpassApi` bietet nur `kais_setzen_pruefen` und `kais_setzen`; die aktuelle Zahl liest das System über die Engpass-Lesesicht im `LesesichtRegister` (Lesewege ADR-0005 §7). Reicht das nicht, ist eine Lese-Methode an `EngpassApi` nötig; das vor dem Bau mit `/story-readiness` klären.
- `hafen_unbekannt` kommt vor `kein_rueckbau`, weil `kein_rueckbau` die aktuelle Zahl am Hafen braucht. `kais_unveraendert` von Engpass ist durch `kein_rueckbau` verdeckt und über dieses Kommando unerreichbar.
- `kais_max` gehört nach Story 002 diesem System; die Grenze prüft weiterhin `kais_setzen_pruefen` von Engpass (`kais_ungueltig`).
- Ab dieser Story meldet `kommandoarten()` zusätzlich `kai_kaufen` an (Nummer 41).

---

## Out of Scope

- Story 015: Integration mit echtem Engpass und Kai-Zuweisung wartender Schiffe (AC-31).
- Story 010: Preis eines zusätzlichen Kais in der Lesesicht.

---

## Files

- `src/systeme/investitionen/investitionen.gd` (Kommandoart, Prüfung, Anwendung)
- `tests/unit/investitionen/investitionen_kai_kaufen_test.gd` (neu)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (erwartete Liste von `kommandoarten()` um `kai_kaufen` erweitern)
- `tests/unit/investitionen/investitionen_schiff_kaufen_test.gd`, `investitionen_region_erschliessen_test.gd` (Listen, Register mit Engpass, Nutzdaten je Art)
- `src/systeme/engpass/api/engpass_api.gd`, `src/systeme/engpass/engpass.gd` (neue Methode `kais_setzen_zuwachs`)
- `tests/support/investitionen/in_eg_double.gd` (`kais_setzen_zuwachs`)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (Matrix: investitionen darf `EngpassApi`)
- `tests/integration/simulationskern/wirkung_alter_wert_test.gd`, `tests/integration/nachweis/nachweis_eingriffe_echt_test.gd` (AC-1 von nachweis/024)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_kai_kaufen_test.gd` — must exist and pass

**Status**: [x] Created, grün

---

## Dependencies

- Depends on: `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/engpass/story-007-kaikapazitaet-und-belegung-lesen.md`, `production/epics/engpass/story-011-kais-setzen-pruefkette.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`
- Unlocks: `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/investitionen/story-015-integration-liniennetz-und-engpass.md`

---

## Completion Notes

- `Investitionen.KaiKaufen` (innere Kaufart), `kai_nutzdaten(hafen, zahl, kaufpreis)`, Konstanten `ART_KAI_KAUFEN`, `NUTZ_ZAHL`, `KAUFART_KAI = 2`. Prüfreihenfolge: Nutzdaten, `hafen_unbekannt`, `kein_rueckbau`, übrige Gründe von Engpass, `preis_abweichend` (`regeldaten_fehlen` ohne Regeldaten), Kasse. Keine `quelle`.
- Neue API-Methode `EngpassApi.kais_setzen_zuwachs(besitzer, hafen, zahl) -> int` (Zuwachs `zahl − aktuell`, mit Vorzeichen) als zweiter Teil der Teilprüfung von `kais_setzen` (Matrixzeile `investitionen>engpass`); eine Methode, die die aktuelle Zahl herausgibt, gibt es nicht. Investitionen leitet daraus `kein_rueckbau` (Zuwachs höchstens 0, eigener Grund-Name von Investitionen) und den Preis `kai_preis · Zuwachs` ab. Die Reihenfolge der Gründe von `kais_setzen_pruefen` in Engpass bleibt unverändert; Investitionen ruft zuerst `kais_setzen_pruefen` (nur `hafen_unbekannt` gilt vorab), dann den Zuwachs, dann die übrigen Gründe. Nicht `@abstract` (über 15 Doubles); der Standard meldet mit `push_error` und liefert 0, kein stiller Wert. `Engpass.Aufrufe` rechnet `zahl − kais_von`.
- Aufrufprotokoll einer Wirkung: `kais_setzen_pruefen`, `kais_setzen_zuwachs` (Ziel), `kais_setzen_zuwachs` (Preis), `kauf_pruefen`, `kais_setzen_zuwachs` (Preis in der Buchung), `kauf_buchen`, `kais_setzen`.
- Kontingent: `KontrollPlaner.INVESTITIONSARTEN` enthält `kai_kaufen`; `nachweis_eingriffe_echt_test` prüft `ist_investition(kai_kaufen)` und den Eintrag. Ein Test der Kontingentgrenze mit `kai_kaufen` fehlt; er gehört zu Story 011 (Registrierung, Eingriffs-IDs).
- `EngpassApi` ist jetzt Pflicht-API von Investitionen (fehlt sie, bleibt der Kaufrahmen aus).
- Belege: AC-20 und AC-27 in `investitionen_kai_kaufen_test.gd` (alter_wert = 0 in `test_ac20_kauf_von_eins_auf_drei_kais_zahlt_sechs_millionen`); Integration mit echtem Kern in `nachweis_eingriffe_echt_test.gd`. Echter Engpass mit Kai-Zuweisung bleibt Story 015.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: kein neuer Lesezugriff auf Engpass, der Zuwachs kommt als Teil der Teilprüfung kais_setzen (kais_setzen_zuwachs, Matrixzeile Investitionen → Engpass), Standard der API-Methode meldet einen Fehler statt still 0, Klammern im Preisvergleich von LinieKaufen. kai_kaufen zählt im KontrollPlaner als Investition. Offen: Kontingenttest mit kai_kaufen (Story 011), in_szenario baut kai_kaufen ohne kaufpreis, eigener Engpass-Unit-Test für kais_setzen_zuwachs. Eigene Läufe grün: unit und integration investitionen, unit und integration engpass, unit simulationskern, wirkung_alter_wert_test, nachweis_eingriffe_echt_test, nachweis_erschliessung_echt_test, integration host.
