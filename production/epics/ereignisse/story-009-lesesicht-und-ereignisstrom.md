# Story 009: Lesesicht `ereignisse` und Einträge im Ereignisstrom

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 13 und 14; AC-20, AC-21)
**Requirement**: `TR-ereignisse-008`, `TR-ereignisse-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht zeigt Angekündigte, Aktive und Beendete mit `ende + nachlauf_s > jetzt`, je Ereignis Kennung, Hafen, Sprachschlüssel des Anlasses, Richtung, Faktor, Beginn, Ende und Zustand, dazu je Hafen das angekündigte oder aktive Ereignis. Die Richtung folgt aus dem Faktor. Die Lesesicht gibt es auch im Fork; die KI liest sie nicht. Die drei Ereignisarten stehen im Ereignisstrom wie alle Kern-Ereignisse.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7 Lesewege); ADR-0007: Darstellung (§3 Inhalt des Ereignisstroms)
**ADR Decision Summary**: Lesesichten sind schreibgeschützte Werte oder tiefe Kopien mit `snapshot_id` und `gueltig_ab_s`; der Ereignisstrom führt die `ereignis_*`-Arten für Zeitraffer und Logbuch.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `duplicate(true)` für Array und Dictionary in der Lesesicht.

**Control Manifest Rules (this layer)**:
- Required: Unterklasse von `Lesesicht`; Lesen im Verlauf über dessen `LesesichtRegister`
- Forbidden: Referenzen auf Zustandsobjekte in der Lesesicht; Zwischenspeichern einer Lesesicht; KI als Leser
- Guardrail: berechnete Lesesicht ohne Wirkung auf Zähler oder Zufallsindex

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-20** GIVEN den Zustand nach AC-10, WHEN die Lesesicht gelesen wird, THEN zeigt (W, 5) Hafen 9, den Sprachschlüssel von `hafenstreik`, Richtung Flaute mit `ereignis.richtung.flaute`, Faktor 550, Beginn S + 176 400, Ende S + 349 200 und Zustand Angekündigt. Je Hafen zeigen 1, 2, 3 und 9 ihr Ereignis, alle anderen einen leeren Wert. Ein Prognose-Fork, der in S nach der Planung startet, liefert dieselbe Lesesicht.
- [x] **AC-21** GIVEN AC-10, WHEN die Zeit bis S + 349 200 läuft, THEN enthält der Ereignisstrom diese vier Einträge als Teilfolge in dieser Reihenfolge: `ereignis_planen` in S (k 5), `ereignis_planen` in S + 103 550 (k 6), `ereignis_beginn` (W, 5) in S + 176 400 und `ereignis_ende` (W, 5) in S + 349 200. Andere Einträge dürfen dazwischen stehen. Für (W, 5) stehen genau ein `ereignis_beginn` und genau ein `ereignis_ende` im Strom.

---

## Implementation Notes

- Die Lesesicht-Prüfungen aus AC-15 und AC-16 (Story 008) laufen nach dieser Story gegen die echte Lesesicht.
- Kein Leseweg der KI auf diese Lesesicht; die Tabelle „Lesewege“ in ADR-0005 §7 bleibt so.

---

## Out of Scope

- **AC-35 (UI)**: Hafen-Panel, Logbuch, Vorleser und Zeitraffer zeigen Ankündigung und Wirkung. Das baut das noch nicht angelegte Presentation-Epic der Karte bzw. von Zeitraffer, Rückkehr, Logbuch (Übertrag, Definition of Done des Epics).
- Story 013: Sprachschlüssel der Richtung bei fehlendem Anlass (AC-32)

---

## Files

- `src/systeme/ereignisse/sicht/ereignisse_lesesicht.gd`
- `tests/unit/ereignisse/ereignisse_lesesicht_strom_test.gd`
- `src/systeme/ereignisse/ereignisse.gd` (Methode `lesesicht`, `werte[0]` = k im Termin)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_lesesicht_strom_test.gd` — must exist and pass

**Status**: [x] Created, 11 Fälle grün

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`
- Unlocks: `production/epics/ereignisse/story-013-integration-fracht-und-datenwechsel.md`, `production/epics/ereignisse/story-014-integration-unabhaengigkeit-und-determinismus.md`, `production/epics/ereignisse/story-015-integration-nachholen-und-laden.md`, `production/epics/ereignisse/story-016-integration-nachweis-und-prognose.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 2/2 passing (AC-20, AC-21); Teile von AC-15 und AC-16 (Story 008) laufen jetzt gegen die echte Lesesicht.
**Deviations**: Keine zum GDD. Offen: Registrierung beim `LesesichtRegister` (ADR-0005 §3/§8 Nachtrag offen); die Sicht kommt über `Ereignisse.lesesicht(jetzt)`.
**Test Evidence**: `tests/unit/ereignisse/ereignisse_lesesicht_strom_test.gd`
**Reviewed by**: self, no independent review (code-review-Phasen selbst ausgeführt; kein Engine-Helfer gestartet)

## Calls beyond the design
- `Ereignisse._termin` setzt `werte[0]` = k (Planungsnummer), damit der Ereignisstrom (Wert 4) k trägt; ohne das ist AC-21 „(k 5)“ im Strom nicht prüfbar. `src/systeme/ereignisse/ereignisse.gd` · Eigene Entscheidung, Bestätigung durch Koordinator offen
- Leerer Wert je Hafen ist `null`; Ereignisse kommen als Kopien. `ereignisse_lesesicht.gd`
- Sicht trägt keine `naechste_planung`; damit zeigt sie `KEINE_PLANUNG` nie als Zeitpunkt (Auflage ereignisse/010).
- Faktor genau 1000 gilt als Flaute („über 1000 Schub, sonst Flaute“).
- Fehlt Regeldatei (null): `nachlauf_s` 0, Anlass-Schlüssel = Richtungsschlüssel.
