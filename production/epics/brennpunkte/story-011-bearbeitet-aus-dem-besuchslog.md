# Story 011: „Bearbeitet“ aus dem Log des laufenden Besuchs

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 11; States and Transitions „Bearbeitet“; Edge Cases „dieselbe Maßnahme an zwei Brennpunkten“, „Grundsatz bestätigt“; AC-19, AC-20, AC-38)
**Requirement**: `TR-brennpunkte-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Brennpunkt gilt im laufenden Besuch als bearbeitet, wenn in diesem Besuch eine Maßnahme angenommen wurde, die eine Ziel-Linie oder ein Fach seines Katalogs ändert, auch eine andere als die angebotene. Ein angenommener `kai_kaufen` an seinem Hafen oder `linie_kaufen` mit seinem Hafen in der Hafenfolge zählt ebenfalls. Gelesen wird aus der Log-Lesesicht (angenommene Spielerkommandos seit der Besuchsgrenze), nichts wird gespeichert. Ein bearbeiteter Brennpunkt bleibt sichtbar, solange seine Bedingung gilt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, Log-Lesesicht); ADR-0001 (Kommando-Log, Besuch)
**ADR Decision Summary**: Brennpunkte liest die angenommenen Spielerkommandos des laufenden Besuchs und die Besuchsgrenze über die Log-Lesesicht; es hat keinen Zustandsabschnitt.
**ADR Version**: 2026-12-15 (ADR-0005, Nachtrag §7 Log-Lesesicht: Nutzdaten je Eintrag, `besuch_log_beginn()`, Leseweg über `LesesichtRegister`); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `LesesichtPort.log_lesen(ab_index, max_n)` liefert `Array[LogEintrag]`; nur lesen, nie behalten.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten und Lesewegen.
- Required: Log nur über die Log-Lesesicht; Besuchsgrenze vom Kern
- Forbidden: gespeichertes „bearbeitet“; eigener Zustandsschlüssel

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-19** GIVEN Engpass(3) mit Kai-Katalog, ein Kai-Engpass an Hafen 5 und Takt(B), WHEN im Besuch `grundsatz_setzen(bei_stau, kurz_laden)` angenommen wird, THEN tragen beide Engpässe „Maßnahme gesetzt“, Takt(B) nicht. WHEN zusätzlich `takt_setzen(B, 2)` angenommen wird, THEN ist auch Takt(B) bearbeitet. Im nächsten Besuch sind alle drei wieder gemeldet, solange ihre Bedingung gilt. Bearbeitet steht nicht im Zustandsschlüssel. Eine angenommene `schiffszahl_setzen(B, 1)` bearbeitet Takt(B) ebenfalls.
- [x] **AC-20** GIVEN FB(2, B) und Takt(B) bieten beide `schiffszahl_setzen(B, 3)`, WHEN die Maßnahme an FB(2, B) angenommen wird, THEN sind beide bearbeitet, und am Takt(B) fehlt der Eintrag nach der neuen Lesung.
- [x] **AC-38** GIVEN ein gemeldeter Kai-Engpass an Hafen 2 und ein gemeldeter Frachtberg an Hafen 3, WHEN im selben Besuch `kai_kaufen(2, 2)` und `linie_kaufen([3, 4])` angenommen werden, THEN sind beide Bearbeitet. GIVEN stattdessen `kai_kaufen(4, 2)`, THEN bleiben beide Gemeldet. `schiff_kaufen` allein setzt nichts.

---

## Implementation Notes

- AC-38 läuft mit Log-Einträgen aus dem `Kern-Double`; das Epic `investitionen` hat noch keine Stories, daher keine Kante dorthin.
- Abgleich je Brennpunkt: Ziel-Linien und Fächer des ungefilterten Katalogs (Story 009), nicht nur der gerade angebotenen Einträge.
- KI-Kommandos (ID 0) zählen nie.

---

## Out of Scope

- Story 012: natürlicher Stopp
- Anzeige „Maßnahme gesetzt“ (`bm_gesetzt`): Presentation-Epic Entscheidungs-Oberfläche (AC-31)

---

## Files

- `src/systeme/brennpunkte/brennpunkte_bearbeitet.gd`
- `tests/unit/brennpunkte/brennpunkte_bearbeitet_test.gd`
- `tests/unit/brennpunkte/doubles/kern_double.gd` (Nutzdaten im Log, `besuch_log_beginn`, KI-Einträge)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_bearbeitet_test.gd` — must exist and pass

**Status**: [x] `tests/unit/brennpunkte/brennpunkte_bearbeitet_test.gd`, 14 Testfälle, grün; Gesamtsuite Exit 0 (2026-12-15)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-062-log-lesesicht-nutzdaten-und-besuchsgrenze.md`, `production/epics/brennpunkte/story-010-annehmbarkeit-ueber-kommando-pruefen.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`, `production/epics/simulationskern/story-037-besuch-und-fenster.md`
- Unlocks: `production/epics/brennpunkte/story-012-natuerlicher-stopp.md`, `production/epics/brennpunkte/story-015-hinweis-ohne-eigenen-nachweis.md`

---

## Completion Notes

**Completed**: 2026-12-15
**Criteria**: 3/3 erfüllt. AC-19: `test_ac19_*` (3 Tests); AC-20: `test_ac20_*`; AC-38: `test_ac38_*` (3 Tests). Dazu: KI-ID 0, Besuchsgrenze, ungefilterter Katalog, Umstieg, Seitenlesung.
**Umsetzung**: `BrennpunkteBearbeitet.lesen(lesesicht)` liest seitenweise ab `besuch_log_beginn()` die Einträge mit Eingriffs-ID ≠ 0; `ist_bearbeitet(brennpunkt, massnahmen, sichten)` gleicht gegen Ziel-Linien und Fächer des ungefilterten Katalogs (nicht gegen `eintraege()`, das an Grenzen kürzt) und gegen den Hafen ab. Kein Zustand, kein Schlüssel.
**Review (2026-12-15, /code-review nach SKILL.md)**: APPROVED WITH SUGGESTIONS. Ohne Engine-Helfer-Agent (Subagent ohne Agent-Tool): Engine-Review NOT ASSESSED. ADR-0005 §7 / ADR-0001: COMPLIANT, keine Verstöße. Ziel-Linien und Fächer spiegeln `BrennpunktKatalog._engpass` / `_linie` / `_leer`. Gesamtsuite Exit 0 nach der Kommentar-Korrektur.
**Suggestions (ADVISORY, offen)**: (1) `lesen()` hat keine Schutzklausel gegen einen Port, der `SEITE` Einträge ohne wachsenden `log_index` liefert (Endlosschleife); Kern-Port tut das nicht. (2) Kopfzeile 4 in `tests/unit/brennpunkte/doubles/kern_double.gd` ist über 120 Zeichen lang.
**Nutzdaten-Schlüssel (geprüft 2026-12-15)**: `haefen` (`linie_kaufen`) ist durch `src/kern/ereignisstrom.gd` (`kommando_aufnehmen`) gestützt. `hafen` (`kai_kaufen`) ist durch nichts festgelegt: `kai_kaufen` steht nicht in `KOMMANDOS_IM_STROM`, und `design/gdd/investitionen-und-netzstile.md` (Tabelle, Regel 13) sowie `entscheidungs-oberflaeche.md` nennen nur die Bezeichnungen „Hafen, Zahl, Kaufpreis“, keine Schlüssel. Bleibt Annahme; beim Bau von Investitionen abgleichen und die Konstanten `NUTZ_HAFEN`/`NUTZ_HAEFEN` umstellen.
**Eigene Entscheidungen (behalten)**: Ein Kauf am Hafen zählt für jeden Brennpunkt mit `hafen != 0` (Engpass, Frachtberg), nicht nur für die in AC-38 genannten Arten; Regel 11 sagt „Hafen des Brennpunkts“.
**Abweichungen**: keine.
**Offen**: Anbindung an die echte Lesesicht (`Kern.lesesicht_port()`) folgt mit der Liste in Story 012/015; kein Test gegen den echten Kern. Gerätenachweis nicht nötig (Logic).
