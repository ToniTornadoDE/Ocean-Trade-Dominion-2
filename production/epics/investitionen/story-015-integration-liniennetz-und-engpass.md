# Story 015: Integration mit echtem Liniennetz und Takt und echtem Engpass und Grundsätze

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (In Review; angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 11, 13; Edge Cases „Linie ohne freies Schiff“, „Kai an einem Hafen ohne eigene Linie“; AC-29, AC-31)
**Requirement**: `TR-investitionen-002`, `TR-investitionen-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ersetzt `LT-Double` und `EG-Double` durch die echten Systeme. Eine gekaufte Linie ohne Schiffe ist aktiv, aber ohne Abfahrt; `linien_max` greift vor der Kasse; `kauf_vorpruefen` hält Käufe über nicht erschlossene Häfen vom Kern fern und erfüllt damit Liniennetz und Takt AC-40. Ein Kaikauf weist wartenden Schiffen in derselben Sekunde Kais zu.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Investitionen → Liniennetz und → Engpass, Wiedereintritt Engpass → Schiffe; §7 `kauf_vorpruefen`)
**ADR Decision Summary**: Teilwirkungen laufen synchron im Kommando; `kai_zugewiesen` ist ein direkter Aufruf, kein Kern-Ereignis. `kauf_vorpruefen` ist eine wirkungsfreie Abfrage der Lesesicht.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Einziger erlaubter Wiedereintritt: Schiffe → Engpass `kai_freigeben` löst `kai_zugewiesen` aus.
- Forbidden: Meldungen wie `linie_angelegt` oder `kai_zugewiesen` nie als Kern-Ereignisse.
- Guardrail: Tiefengrenze der Fachaufrufe als Test-Invariante.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-29** GIVEN das echte Liniennetz und Takt, WHEN `linie_kaufen([1, 3], 0)` nach `region_erschliessen(2)` angenommen ist, THEN ist die Linie aktiv, ihre Lage `ohne_schiffe`, und 7 Tage lang entsteht keine Abfahrt. Mit 12 aktiven Linien lautet ein weiterer Kauf `linien_max`, auch bei `kasse` 0. Über einen nicht erschlossenen Hafen lehnt `kauf_vorpruefen` mit `hafen_nicht_erschlossen` ab, und es entsteht kein Kommando; damit ist Liniennetz und Takt AC-40 erfüllt.
- [x] **AC-31** GIVEN das echte Engpass und Grundsätze, Hafen 2 mit 1 Kai, S1 am Kai, S2, S3 und S4 wartend und `kasse` 10 000 000, WHEN `kai_kaufen(2, 3)` in t angenommen ist, THEN kommen in t `kai_zugewiesen(S2)` und `kai_zugewiesen(S3)`, S4 wartet. Die Lesesicht von Engpass zeigt 3 Kais, `kasse` ist 4 000 000.

---

## Implementation Notes

*Aus ADR-0005 §7, §8:*

- Aufbau mit echtem Kern und den echten Systemen Liniennetz, Schiffe, Engpass und Wirtschaft; die Warteschlange an Hafen 2 entsteht über echte Anläufe oder über die Test-Seams von Engpass (engpass/009).
- Liniennetz AC-40 verweist auf diesen Test; nach dem Abschluss bei Liniennetz den Verweis prüfen.

---

## Out of Scope

- Story 014: Integration mit echtem Wirtschaft und Schiffe.

---

## Files

- `tests/integration/investitionen/investitionen_liniennetz_engpass_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_liniennetz_engpass_test.gd`

**Status**: [x] Created, 5 Tests grün

---

## Dependencies

- Depends on: `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`
- Unlocks: None

---

## Completion Notes

Datei: `tests/integration/investitionen/investitionen_liniennetz_engpass_test.gd` (5 Tests, echter Kern über `EchterKernAufbau`, Kommandos über `ZwischenstandAblauf`).

- AC-29: `test_ac29_neue_linie_ohne_schiffe_ist_aktiv_ohne_abfahrt_in_sieben_tagen` (echter Kauf nach `region_erschliessen(2)`, Lage `ohne_schiffe`, 7 Tage ohne Abfahrt, Zähler 0); `test_ac29_zwoelf_aktive_linien_...linien_max_auch_bei_kasse_null_ab`; `test_ac29_kauf_vorpruefen_lehnt_nicht_erschlossenen_hafen_ab_und_es_entsteht_kein_kommando` (Log, Kasse, Linienzahl unverändert; nach Erschließung `ok`). Damit ist Liniennetz AC-40 belegt; der Verweis dort ist bei Liniennetz zu prüfen.
- AC-31: `test_ac31_kai_kaufen_weist_wartenden_schiffen_in_derselben_sekunde_kais_zu` (S2, S3 in t zugewiesen, S4 wartet, `kasse` 4 000 000); derselbe Test prüft die Lesesicht von Engpass (3 Kais).
- Zusatz: `test_kais_setzen_zuwachs_der_echten_api_ist_ziel_minus_aktuell` deckt `EngpassApi.kais_setzen_zuwachs` an der echten Api ab (Plus, 0, Rückbau negativ, wirkungsfrei). Ein eigener Unit-Test unter tests/unit/engpass fehlt weiter.
- Abweichungen: Die Warteschlange an Hafen 2 entsteht über die echte `kai_anfragen` mit Schiffskennungen ohne Schiffe-Eintrag; der Engpass ist dafür mit einer aufzeichnenden `SchiffeApi`-Hülle neu verdrahtet (`kai_zugewiesen` wirkt nicht auf echte Schiffe, siehe Engpass Story 028). Die zwölf Linien bis `linien_max` entstehen über echte `linie_kaufen` (Startlinie [1, 2] zählt mit, danach verschiedene Hafenfolgen, Regionen 2 und 3 erschlossen), weil `linie_doppelt` vor `linien_max` prüft. Review-Nachbesserung 2026-12-20 umgesetzt.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: zwölf Linien über echte Käufe neben der Startlinie (GDD AC-22), Eingriffs-ID größer 0, Lesesicht in den AC-31-Test gezogen, Konstanten statt Literale. Abweichung: AC-31 zeichnet kai_zugewiesen über eine Hülle statt echter Schiffe auf (Wirkung auf Schiffe: Engpass Story 028). Offen: Unit-Test für EngpassApi.kais_setzen_zuwachs unter tests/unit/engpass. Eigener Lauf grün: investitionen_liniennetz_engpass_test (5 Fälle).
