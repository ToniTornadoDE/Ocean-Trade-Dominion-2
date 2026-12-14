# Story 024: Ereignisstrom, Puffer und Überspringen

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13 (/dev-story)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 22 und 24; Edge Cases „Ereignispuffer“)
**Requirement**: `TR-kern-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Ereignisstrom gibt die Ereignisse des Hauptverlaufs geordnet aus, dazu die KI-Kommandos `linie_kaufen` und `region_erschliessen`; andere Kommandos und alles aus Forks stehen nicht darin. Der Puffer hat eine feste Obergrenze; ist er voll und ein Abnehmer angemeldet, wartet das Rechnen. Überspringen meldet den Abnehmer ab und leert den Puffer.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0001 Entscheidung 1 (Port)
**ADR Decision Summary**: `EreignisstromPort` mit `abonnieren(zeitraffer_us)`, `t_lauf_melden`, `entnehmen(max_n)` und `abmelden()`; der Kern bemisst `ereignis_puffer` aus `zeitraffer_us`. Im Strom stehen die Ereignisse des Hauptverlaufs und die zwei KI-Kommandoarten.
**ADR Version**: 2026-12-11 (ADR-0007), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Die Kommandoart im Strom darf als Nummer (65 536 + Nummer aus ADR-0005 Abschnitt 4) erscheinen, weil der Strom nie gespeichert wird; Journal und Log tragen den Namen. Der Test prüft beide Darstellungen getrennt.

**Control Manifest Rules (this layer)**:
- Required: Der Ereignisstrom enthält nur Hauptverlauf-Ereignisse und die KI-Kommandos `linie_kaufen`, `region_erschliessen`
- Forbidden: Forks berühren den Ereignisstrom
- Guardrail: `puffer_max` 65 536, vorläufig (Klasse B)

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-31** (Teil „Logbuch-Zusammenfassungen gleich“ umgeschnitten, siehe Umschnitt 2026-12-14) GIVEN `SZ`, WHEN es mit Zeitraffer-Abnehmer und mit Überspringen läuft, THEN sind Prüfsumme und Logbuch-Zusammenfassungen gleich, nach der ersten Scheibe liegen Ereignisse geordnet im Puffer, und Überspringen meldet erst beim Rechen-Ende fertig.
- [x] **AC-32** GIVEN voller Puffer mit Abnehmer, WHEN der Spieler überspringt, THEN rechnet der Kern vorher nicht weiter, danach ist der Puffer leer und das Rechnen läuft bis zur Zielzeit.

---

## Implementation Notes

- Gegendruck gibt es nur bei einem angemeldeten Abnehmer; headless nie.
- Zusammenfassungen für das Logbuch entstehen unabhängig vom Puffer.
- Der Zeitraffer erfindet keine Ereignisse; ein leerer Puffer wartet auf die nächste Scheibe.

---

## Out of Scope

- Story 025: `t_lauf` als Rechengrenze und Snapshot
- Zeitraffer-Epic: Abnehmer und Anzeige

---

## Files

- `src/kern/ereignisstrom.gd` (neu)
- `src/kern/ereignis_lauf.gd` (additiv: `strom_setzen`, Aufruf nach Ereignis und Kommando)
- `src/kern/nachholen.gd` (additiv: `strom_setzen`, Gegendruck vor jedem Schritt)
- `tests/integration/simulationskern/simulationskern_ereignisstrom_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_ereignisstrom_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün (Suite 1112 Fälle, Exit 0)

---

## Dependencies

- Depends on: `story-023-nachholen-in-scheiben.md`
- Unlocks: `story-025-snapshot-und-t-lauf.md`

---

## Completion Notes

**Belegt:** AC-32 (`test_ac32_voller_puffer_haelt_das_rechnen_an_bis_zum_ueberspringen`); AC-31 für Prüfsummengleichheit, Ordnung im Puffer nach der ersten Scheibe und Rechen-Ende (`test_ac31_abnehmer_und_ueberspringen_geben_gleiche_pruefsumme`).
**Offen:** AC-31, Teil „Logbuch-Zusammenfassungen gleich“: Der Kern hat noch keine Zusammenfassungen; sie sind nicht erfunden. Story bleibt In Progress, bis sie existieren.

**Eigene Entscheidungen:**
- `Ereignisstrom` bekommt die Tabellen Ereignisart-ID und Kommandoart-Nummer sowie `puffer_max` vom Aufrufer (Klasse A/B, nichts hartcodiert). Die Zulassung `linie_kaufen`/`region_erschliessen` und der Ausschluss des Spielers (Besitzer 1) sind Konstanten.
- `abonnieren(0)` heißt Überspringen: kein Abnehmer, kein Puffer, kein Gegendruck.
- Kapazität eines Abnehmers mindestens 1 (`bemessen`), sonst bliebe das Rechnen bei N_e = 0 stehen.
- Gegendruck wird vor jedem Schritt geprüft; die Scheibe rechnet dann auch den Mindesteintrag nicht, und eine Scheibe ohne Eintrag zählt nicht in `scheiben()`.
- Fork und Lauf ohne `strom_setzen` schreiben nie in den Strom.
- `t_lauf_melden` speichert nur; die Rechengrenze ist Story 025.
- Kommando-Einträge lesen `quelle`, `haefen` bzw. `region` aus den Nutzdaten (Schlüssel angenommen, das KI-Kommandoformat steht noch nicht fest).

**Offen / Folge:** Anbindung an `kern.gd` (Strom anlegen, `bemessen` mit Abwesenheit und `ereignisse_pro_tag`, `abonnieren` über den Port) gehört nach 029 und nicht in diese Story. Der Test verdrahtet `EreignisLauf` und `Nachholen` direkt.

### Unabhängiges Review (2026-12-13, Sprint 8)
**Review**: APPROVED WITH SUGGESTIONS (Teil `ereignisstrom.gd`). **story-done**: NOT ASSESSED für AC-31, weil die Logbuch-Zusammenfassungen fehlen; Status bleibt In Progress. AC-32 belegt, Suite 1167 Tests, Exit 0. Gerätenachweis nicht betroffen.
- Vorschlag: `kommando_aufnehmen` (`ereignisstrom.gd` Z. 160 bis 165) wirft bei nicht numerischen Werten in `haefen` einen Laufzeitfehler (`int()` auf Nicht-Zahl); das KI-Kommandoformat steht noch nicht fest.
- Information: Ohne Abnehmer zählt `ereignis_aufnehmen` unbekannte Ereignisarten nicht in `unbekannte()`; so gewollt (kein Puffer).

### Umschnitt 2026-12-14 (Sprint 14, S14-01, Vorbedingung V1)
Der offene Teil von AC-31 („Logbuch-Zusammenfassungen gleich“ bei Zeitraffer-Abnehmer und Überspringen) geht an das künftige Epic „Zeitraffer, Rückkehr, Logbuch“ (GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`), weil die Zusammenfassungen dort entstehen und es im Backlog weder Story noch Epic dafür gibt (Lücke L4 aus sprint-009.md). Die erste Story dieses Epics, die Logbuch-Zusammenfassungen aus dem Ereignisstrom bildet, übernimmt ihn als AC-B1: GIVEN `SZ`, WHEN es mit Zeitraffer-Abnehmer und mit Überspringen läuft, THEN sind die Logbuch-Zusammenfassungen gleich. Der Kern-Teil von AC-31 (Prüfsumme, Ordnung im Puffer, Rechen-Ende) ist belegt. Entscheidung nach Empfehlung des Producers (Nutzervorgabe 2026-12-12: Empfehlung nehmen); kein Pfeiler und kein MVP-Umfang berührt, weil nur der Ort des Nachweises wechselt. Damit ist die Story Complete und simulationskern/050 frei.
