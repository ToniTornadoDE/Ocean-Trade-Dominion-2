# Story 048: Kern wählt das Kodieren in Scheiben

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (angelegt durch den Koordinator als Folgearbeit aus Story 041)

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 8 und 10)
**Requirement**: `TR-spielstand-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10)
**ADR Decision Summary**: Liegt das Maximum der Kodierdauer über `c_max_us`, gilt der Ausweichweg: Zustandskopie am Ereignisrand, Kodieren in Scheiben aus dem Restbudget nach Live und vor Prognose.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scheiben über `ScheibenPort`; `thread_support=false`, also keine Threads.

Story 041 hat `PlatzKodierer`, `PlatzSchreiber.schreiben_in_scheiben` und `PlatzSchreiber.scheibe` gebaut (e9bdb1fa). Heute ruft der Kern am Ereignisrand weiter `SpeicherBruecke.platz_schreiben` (`src/kern/laden.gd`), das in einem Zug kodiert. Im laufenden Spiel ändert sich daher noch nichts. Story 040 hat headless ein Maximum über `c_max_us` gemessen, der Ausweichweg ist also ausgelöst.

**Control Manifest Rules (Foundation)**:
- Required: Der Spielstand kodiert am Ereignisrand; bei Überschreitung gilt der Ausweichweg.
- Guardrail: Kein Ereignis über `c_max_us` 2 000 µs.

---

## Acceptance Criteria

- [ ] **AC-1 Weg am Ereignisrand.** Am Ereignisrand übergibt der Kern Abschnitte, Kopf und `log_ende` an `SpeicherBruecke`; die Brücke startet `PlatzSchreiber.schreiben_in_scheiben` mit `c_max_us` aus `assets/data/regeldaten/kern_klasse_b.json`. Ein Integrationstest mit echten Systemen zeigt, dass der Platz byteweise gleich dem Weg in einem Zug ankommt.
- [ ] **AC-2 Scheiben aus dem Restbudget.** Der Kern ruft `scheibe(...)` je Rahmen nach Live und vor der Prognose mit dem Restbudget; keine Scheibe überschreitet `c_max_us` (Fake-Scheibe, virtuelle Zeit). Ein laufendes Kodieren sperrt ein zweites Platzschreiben wie bisher.
- [ ] **AC-3 Determinismus.** Golden-Runs und der Determinismus-Test des Kerns bleiben grün; die Prüfsumme ändert sich nicht.

---

## Implementation Notes

- `SpeicherBruecke.klein_schreiben` liefert heute -1 (`zuletzt_aktiv` wird nicht geschrieben). Nicht Teil dieser Story; nur vermerken, falls es den Weg berührt.
- Der Weg in einem Zug bleibt als Rückfall bestehen, bis Gerätewerte vorliegen.

---

## Out of Scope

- Gerätemessung auf dem iPhone.
- Änderungen an `PlatzKodierer` selbst.

---

## Dependencies

- spielstand/041 (Complete)
