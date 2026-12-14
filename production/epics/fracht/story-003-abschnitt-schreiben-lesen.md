# Story 003: Abschnitt `fracht` Version 1 schreiben und lesen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 13; AC-45 Abschnittsinhalt, AC-47)
**Requirement**: `TR-fracht-005`, `TR-fracht-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story schreibt den Zustand von Fracht und Nachfrage in den Abschnitt `fracht` (Version 1) und liest ihn wieder. Der Abschnitt enthält Gewichte, Faktoren mit Ende, wartende und fahrende Ladungen, Kennungszähler und Index je Hafen, die Menge der bedienten Linien und die Zähler abgelieferter TEU. Der Wegplan gehört nicht hinein.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2); ADR-0002: Spielstand und Speicher-Port (§8)
**ADR Decision Summary**: Jedes System schreibt und liest seinen Abschnitt in fester, im Code dokumentierter Feldreihenfolge über `AbschnittSchreiber`. `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück; ein fehlender oder unbekannter Abschnitt folgt Spielstand Regel 12.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0002 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ganzzahlen sind in GDScript 64 Bit; der Schreiber nutzt nur Ganzzahl, Text, Bytes, Liste mit Länge und Tabelle mit aufsteigenden Schlüsseln.

**Control Manifest Rules (this layer)**:
- Required: feste Feldreihenfolge; derselbe Code schreibt in Prüfsumme und Wertbaum; Listen aufsteigend nach `quelle`
- Forbidden: Wegplan im Abschnitt; Fließkomma
- Guardrail: Scheitern eines Abschnitts lässt das ganze Laden scheitern

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`, AC-45 (Abschnittsinhalt) und AC-47:*

- [x] **AC-45 (Inhalt)** Der Abschnitt `fracht` hat Version 1 und enthält Gewichte, Faktoren mit Ende, wartende und fahrende Ladungen, Kennungszähler und Index je Hafen, die bedienten Linien und die Zähler abgelieferter TEU (gesamt und heute); er enthält keinen Wegplan. Schreiben und Lesen in einer frischen Instanz liefert denselben Zustand und dieselbe Prüfsumme.
- [x] **AC-47** GIVEN ein Spielstand ohne Abschnitt `fracht` beziehungsweise mit `fracht` Version 2, WHEN er geladen wird, THEN verhält sich das Laden genau wie die Regel für fehlende oder unbekannte Abschnitte (Spielstand Regel 12) es vorschreibt, und F bleibt 0.

---

## Implementation Notes

- Die Feldreihenfolge steht als Kommentar an `abschnitt_schreiben`; Ladungen und Häfen aufsteigend nach Kennung.
- Der Versionspfad `abschnitt_lesen(leser, version)` kennt nur Version 1 und lehnt jede andere mit `false` ab; die Regel 12 entscheidet der Spielstand, nicht Fracht.
- Das Verhalten bei fehlendem Abschnitt prüft der Test über den Fake-Speicher des Simulationskerns (Epic `simulationskern`, Story 010).

---

## Out of Scope

- Story 017: Neubau des Wegplans nach dem Laden
- Story 026: Verlauf über Speichern und Laden

---

## Files

- `src/systeme/fracht/fracht.gd` (Abschnitt-Methoden, `_gruppen_lesen`, `_ladungen_lesen`)
- `src/systeme/fracht/fracht_zustand.gd` (neu: Faktoren, bediente Linien, abgelieferte TEU, Hafenlisten)
- `tests/integration/fracht/fracht_abschnitt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_abschnitt_test.gd` OR playtest doc

**Status**: [x] Created, 9 Tests grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`, `production/epics/fracht/story-002-modulgeruest-und-api.md`; `production/epics/simulationskern/story-001-wertbaum-kodierer.md`, `production/epics/simulationskern/story-010-fake-speicher.md` (Wertbaum-Kodierer, Fake-Speicher)
- Unlocks: `production/epics/fracht/story-026-speichern-laden-und-fork.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Wertbaum-Kodierer kommt aus Kern-Story 001, Fake-Speicher aus Kern-Story 010. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Format Version 1: acht Gruppen, nur Ganzzahlen, je Gruppe Länge davor, Schlüssel aufsteigend (Feldreihenfolge als Kommentar an `abschnitt_schreiben`). `abschnitt_lesen` baut einen neuen Zustand und übernimmt ihn nur bei Erfolg; Version != 1, Formfehler, Reste, unsortierte Schlüssel, negative Werte, Menge < 1 liefern `false`.

**Eigene Entscheidungen**
- `FrachtZustand` (steht in der Files-Liste als "neu", bestand aber seit Story 001) bekam die Felder für Faktoren (`faktor_pm`, `ende_s` je Hafen), bediente Linien und abgelieferte TEU (gesamt je Besitzer, heute je Besitzer und Ziel) samt Zugriffen, weil der Zustand sie bisher nicht trug. Story 021 und 018 bis 020 bauen darauf auf.
- AC-47 geprüft am echten Kern: fehlender Abschnitt gibt `lade_grund` `abschnitt_fehlt`, Version 2 gibt `abschnitt_unlesbar`; der Kern bleibt in Laden, E bleibt 0. Es gibt keinen Zähler F (ADR-0005).

**Offen**: Gesamtsuite hat fremde Fehler (liniennetz_modulvertrag, fracht_testgeruest/fracht 005, simulationskern_architektur_scan/rechen_planer.gd:106).

## Review 2026-12-14 (lead-programmer, unabhängig)
Code-Review: APPROVED WITH SUGGESTIONS; story-done: COMPLETE WITH NOTES. Determinismus: bestätigt. Jede Gruppe läuft über aufsteigend sortierte Schlüssel (`gewichts_haefen`, `faktor_haefen`, `abgeliefert_heute_ziele` usw. sortieren; Wörterbuch-Einfügereihenfolge geht nicht ein), Ladungen liegen durch `_einfuegestelle` immer nach Kennung geordnet; der Test füllt sie bewusst in unsortierter Reihenfolge und prüft Wortfolge, Prüfsumme und Bytes. Das Lesen lehnt unsortierte Schlüssel ab.
Advisory: (1) `abschnitt_schreiben` hat 55 und `_gruppen_lesen` 85 Zeilen (Grenze 40, Wiederholung gleicher Hafenpaar-Schleifen); Refactor in einen Helfer `_paare_lesen` ist offen. (2) Kein Test lehnt unsortierte Ladungen oder unsortierte Gruppen jenseits der ersten ab; `herkunft` und `ziel` einer gelesenen Ladung werden nicht auf >= 1 geprüft. (3) Ein Besitzer mit leerem Tageszähler schreibt nichts und kommt nach dem Laden nicht zurück; die Bytes bleiben gleich, der Zustandsvergleich über Objekte nicht.
