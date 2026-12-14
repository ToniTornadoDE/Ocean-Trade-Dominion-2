# Story 012: Kennung der Abfahrt und Fehlaufrufe von `abfahrt_reservieren`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rule 9; Edge Cases „Reservieren“; Vertrag: Bewegungsobjekte)
**Requirement**: `TR-liniennetz-003`, `TR-liniennetz-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jede Reservierung vergibt die Kennung eines Bewegungsobjekts Abfahrt aus der `quelle` der Linie und dem Zähler `abfahrt` (bis 2^32 je Linie). Der Zustand enthält keine Liste offener Abfahrten; die offene Abfahrt hält Schiffe und Reisen. Diese Story baut die Vergabe, die Erschöpfung des Zählers und das Verhalten bei unbekannter oder aufgelöster Linie.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 1, Bewegungsobjekte); ADR-0005 §6 und §8
**ADR Decision Summary**: Bewegungsobjekte tragen eine Kennung aus der Eltern-`quelle` und einem Zähler und liegen nicht als Liste im Zustand des Elternsystems. Fehlaufrufe lassen den Zustand unverändert und erhöhen E über `Kern.fehler_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Obergrenze 2^32 je Linie passt in `int` (64 Bit); sie steht als benannte Konstante.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe über die einzige Methode `Kern.fehler_melden(art, schluessel)`
- Forbidden: Kein eigener Fehlerzähler; keine Tags in Rückgaben; keine Liste offener Abfahrten im Zustand
- Guardrail: Kennungen werden nie wiederverwendet

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-14** GIVEN eine Linie `quelle` 8388608 ohne Abfahrt, WHEN zweimal reserviert wird, THEN liefern die Aufrufe die Kennungen (8388608, 0) und (8388608, 1), `abstaende` bleibt leer, und der Zustand `liniennetz` enthält keine Liste offener Abfahrten.
- [ ] **AC-38 (Teil `abfahrt_reservieren`)** GIVEN eine unbekannte und eine aufgelöste Linie, WHEN bei 1794090000 reserviert wird, THEN ist das Ergebnis 1794090000 ohne Kennung, `liniennetz` bleibt unverändert, E steigt je Aufruf um 1.
- [ ] **AC-39** GIVEN eine Linie, deren Zähler `abfahrt` den letzten Wert 2^32−1 vergeben hat, WHEN reserviert wird, THEN ist das Ergebnis `t_bereit`, es entsteht keine Kennung, `letzte_abfahrt` bleibt und E steigt um 1.
- [ ] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus liniennetz/018) `Liniennetz.kommando_anwenden` ruft im Zweig `ART_LINIE_AUFLOESEN` `LinieAufloesenWirkung.anwenden` auf statt nur den Status zu setzen; am echten Kern erhalten Schiffe und Fracht `linie_aufgeloest` je genau einmal, Schiffe zuerst.
- [ ] **AC-B2** (Koordinator 2026-12-14 nach Empfehlung, aus liniennetz/018) `Liniennetz.apis_verdrahten` holt zusätzlich die `SchiffeApi` (Matrix Liniennetz → Schiffe und Host-Angebot prüfen; fehlt die Richtung in `ApiRegister.MATRIX`, ADR-0005-Nachtrag mit Freigabe offen).

---

## Implementation Notes

*Aus ADR-0001 Entscheidung 1 und der GDD:*

- Die Kennung ist ein Wertobjekt (`quelle` der Linie, Zähler). Der Zähler steigt nur bei erfolgreicher Vergabe.
- Reihenfolge im Aufruf: Linie finden und Status prüfen, Zähler prüfen, Zeit rechnen (Story 011), Zähler erhöhen, `letzte_abfahrt` setzen. Bei jedem Fehlerpfad zuerst nichts ändern, dann `fehler_melden` mit Art und Schlüssel.
- Kennung einer stornierten Abfahrt wird nicht wiederverwendet (Story 017): der Zähler fällt nie.

---

## Out of Scope

- Story 011: die Zeitrechnung
- Story 013 und 015 und 017: Fehlaufrufe der anderen drei Aufrufe

---

## Files

- `src/systeme/liniennetz/abfahrt/abfahrt_kennung.gd`
- `src/systeme/liniennetz/abfahrt/abfahrt_reservierung.gd`
- `tests/unit/liniennetz/liniennetz_abfahrt_kennung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_abfahrt_kennung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-046-kern-fehler-melden.md` (Fehlerzähler E, Kern-Zugang des Fachsystems; `Kern.fehler_melden`)
- Unlocks: `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`, `production/epics/liniennetz/story-017-abfahrt-storniert.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Den Fehlerzähler E baut Kern-Story 002, den Kern-Zugang Kern-Story 008; `Kern.fehler_melden` (ADR-0005) weist keine Kern-Story aus und fehlt in `src/`. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
