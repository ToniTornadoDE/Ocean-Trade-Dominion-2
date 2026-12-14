# Story 015: Bediente Linien und Neurechnen des Wegplans genau einmal

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 8 und 15; AC-27, AC-74)
**Requirement**: `TR-fracht-006`, `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story führt die Menge der bedienten Linien im Zustand (`linie_bedient(linie, bedient)`), nimmt die Meldungen `linie_angelegt` und `linie_aufgeloest` des Liniennetzes an und rechnet den Wegplan nur dann neu, wenn sich die Menge der aktiven und bedienten Linien ändert. Mehrere Meldungen im selben Kommando setzen nur eine Schmutzmarke; die Rechnung läuft beim ersten Lesen oder in `abschluss_nach_aufruf()` genau einmal. Der Test-Seam `wegplan_rechnungen` zählt mit.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Schmutzmarken, Hook `abschluss_nach_aufruf`, §8 Matrix Liniennetz → Fracht und Schiffe → Fracht); ADR-0008: Test- und Messinfrastruktur (Test-Seams)
**ADR Decision Summary**: Mehrere Meldungen setzen nur eine Schmutzmarke; der Wegplan wird beim ersten Lesen oder spätestens im Hook genau einmal neu gerechnet. Meldungen sind direkte Aufrufe, keine Kern-Ereignisse.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Schmutzmarke in einer ausdrücklichen Methode setzen, nicht über einen Setter.

**Control Manifest Rules (this layer)**:
- Required: Schmutzmarken in ausdrücklichen Methoden; Rechnung höchstens einmal je Kommando
- Forbidden: `linie_angelegt` oder `linie_aufgeloest` als Kern-Ereignis; Signale
- Guardrail: Ein Ruf, der die Menge nicht ändert, rechnet nichts neu

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-27** GIVEN Netz `WP` und `wegplan_rechnungen` = k, WHEN 50 `ladung_holen`, 50 `ladung_abgeben` und 2 Spieltage mit Entstehung laufen, THEN bleibt der Zähler k. Legt Liniennetz danach S = [2, 4] an und `SR-Double` ruft kein `linie_bedient`, bleibt er k; mit `linie_bedient(S, ja)`, Auflösen von L und `linie_bedient(M, nein)` ist er k + 3; danach bleibt er k + 3 bei `takt_setzen` für Q, einem zweiten `linie_bedient(M, nein)` und dem Auflösen der unbedienten Linie M.
- [x] **AC-74** (Zähler, Plan und Reihenfolge belegt; Klausel „Ladung nach 4 ist Welt-Ladung“ übertragen nach fracht/016 AC-B1) GIVEN Netz `WP`, alle Linien bedient, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 4 und `wegplan_rechnungen` = k, WHEN im selben Kommando Liniennetz M auflöst und `SR-Double` `linie_bedient(M, nein)` ruft, im ersten Lauf in dieser Reihenfolge und im zweiten umgekehrt, THEN ist der Zähler in beiden Läufen k + 1, 3→5 führt über Q `hin`, und P ist am Ende beider Läufe gleich.

---

## Implementation Notes

- Die Menge der bedienten Linien liegt im Zustand (Story 003 schreibt sie); die Menge der aktiven Linien kommt aus der Liniennetz-Lesesicht.
- Neurechnung: Schmutzmarke je Besitzer; `wegplan_lesen` rechnet bei gesetzter Marke vor der Antwort neu, `abschluss_nach_aufruf()` rechnet übrig gebliebene Marken.
- Folgen für wartende Ladung (Regel 7) behandelt Story 016; die Neurechnung ruft nur den Hook dafür.

---

## Out of Scope

- Story 016: Besitz-Rückfall
- Story 017: Neubau nach Laden und Fork

---

## Files

- `src/systeme/fracht/fracht.gd`
- `src/systeme/fracht/wegplan_cache.gd`
- `tests/unit/fracht/fracht_wegplan_neurechnen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_wegplan_neurechnen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_wegplan_neurechnen_test.gd` (5 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/fracht/story-002-modulgeruest-und-api.md`, `production/epics/fracht/story-014-wegplan-rechnung.md`; `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/liniennetz/story-018-linie-aufloesen-wirkung.md` (Meldungen `linie_angelegt`, `linie_aufgeloest`)
- Unlocks: `production/epics/fracht/story-016-besitz-rueckfall.md`, `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

---

## Entscheidung TD 2026-12-14 (Review S17)

**Regel „unbekannte Distanz“ für Fracht und Schiffe.** `WeltLeser.distanz` liefert 0, wenn es zum Paar keinen Eintrag gibt. Diese 0 ist nie eine Distanz, sondern heißt „unbekannt“. Eine unbekannte Distanz ist nie besser als eine bekannte:

- Im Wegplan (`src/systeme/fracht/wegplan.gd`, `_kanten`) entfällt jede Kante, deren Abschnitt über ein Hafenpaar ohne Distanz führt. Die Linie bleibt nur in den Teilen mit bekannten Distanzen nutzbar. So bevorzugt der Plan nie eine Strecke ohne Eintrag.
- In der Zuteilung (`src/systeme/schiffe/zuteilung_auswahl.gd`) kommt ein Schiff mit unbekannter Distanz hinter alle Schiffe mit bekannter Distanz. Das setzt der Code schon so um (`DISTANZ_UNBEKANNT`).
- Beide nutzen dieselbe Konstante. Sie zieht nach `WeltLeser` um, zum Beispiel `WeltLeser.DISTANZ_UNBEKANNT` oder eine Methode `hat_distanz(a, b)`. Die Konstante in `ZuteilungAuswahl` verweist dann darauf.
- Kein Eintrag an den FehlerPort: Mit gültigen Weltdaten kommt der Fall nicht vor. Die Distanztabelle ist lückenlos (Weltdaten Regel 8), und der Lader weist eine fehlende Zeile mit `distanz_tabelle` ab (Regel 13). Eine 0 entsteht nur durch eine ungültige Kennung oder eine Fixture.

**Wirkung heute.** Die Kosten im Wegplan sind lexikografisch (Linien, sm; GDD Fracht Regel 8). Die 0 verfälscht also nur den Gleichstand bei gleicher Linienzahl. Die Regel gilt trotzdem.

**Umfang der Umsetzung.** Kleine Änderung in `wegplan.gd` (Kante entfällt) und `welt_leser.gd` (Konstante oder `hat_distanz`). Neuer Testfall in `tests/unit/fracht/fracht_wegplan_test.gd`: eine Fixture mit fehlender Distanz, und der Plan nimmt die Strecke ohne Eintrag nicht. Kann in dieser Story oder als eigener Nachtrag zu Story 014 laufen.

---

## Umsetzung TD-Entscheidung 2026-12-14 (S18-14, Teil: unbekannte Distanz)

Nur die Entscheidung „unbekannte Distanz“ ist umgesetzt. AC-27 und AC-74 (Neurechnen genau einmal) sind nicht Teil dieses Laufs; Status bleibt Ready.

- `src/welt/welt_leser.gd`: `WeltLeser.DISTANZ_UNBEKANNT` (0x7FFFFFFF) und `hat_distanz(a, b)`.
- `src/systeme/fracht/wegplan.gd` (`_kanten`): Abschnitte über ein Paar ohne Distanz entfallen; die Linie bleibt in den bekannten Teilen nutzbar.
- `src/systeme/schiffe/zuteilung_auswahl.gd` (Lane S, nur der Verweis): `DISTANZ_UNBEKANNT` verweist auf `WeltLeser`, `distanz_zum_wendehafen` prüft mit `hat_distanz`.
- Test: `tests/unit/fracht/fracht_wegplan_test.gd::test_unbekannte_distanz_kante_entfaellt` (rot vor der Umsetzung, danach grün).
- Kein Eintrag an den FehlerPort, wie entschieden.


## Completion Notes (Stand 2026-12-14, nicht abgeschlossen)

**Umgesetzt**: `WegplanCache` (`wegplan_cache.gd`) führt Schmutzmarke, Mengenvergleich je Besitzer und den Zähler. `Fracht` hat `welt_setzen`, `wegplan_lesen(besitzer)`, `wegplan_rechnungen()` und `abschluss_nach_aufruf()`. `linie_bedient` schreibt die Menge im Zustand (nur bei Änderung), `linie_angelegt` und `linie_aufgeloest` setzen nur die Marke.
**Tests**: AC-27 `test_ac27_zaehler_folgt_der_menge_aktiver_und_bedienter_linien`; AC-74 `test_ac74_aufloesen_und_unbedient_rechnet_genau_einmal` (beide Reihenfolgen, gleicher Plan P); dazu Hook, Ruf ohne Änderung, Besitzer ohne Linie.
**Offen**: AC-74 „Ladung nach 4 ist Welt-Ladung“ (Story 016). Neubau nach Laden und Fork (Story 017): `abschnitt_lesen` setzt nur die Marke, der Fork bekommt einen frischen Cache.
**Eigene Entscheidungen**: Der Zähler zählt je Besitzer (eine Rechnung für jeden Besitzer, dessen Menge sich ändert; die erste Rechnung zählt). Weltdaten kommen über `Fracht.welt_setzen` statt über den Konstruktor, weil viele Aufrufer `Fracht.new` nutzen. Die Menge aktiver Linien liest Fracht beim Lesen aus `LiniennetzLesesicht` (Schlüssel `&"liniennetz"`); die Reihenfolge der Meldungen ändert nichts. Ohne Sicht bleibt die Marke stehen.
**Reviewed by**: self, no independent review (Selbstprüfung nach code-review und story-done, keine Helfer gestartet).

**Abschluss (Koordinator, 2026-12-14)**: Klausel „Welt-Ladung“ aus AC-74 freigegeben nach fracht/016 AC-B1 übertragen; AC-27 und der übrige Teil von AC-74 sind belegt. Status Complete. Die Gesamtsuite prüft der Koordinator am Sprintende.
