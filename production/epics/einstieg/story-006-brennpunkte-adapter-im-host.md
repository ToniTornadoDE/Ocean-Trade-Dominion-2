# Story 006: Brennpunkte-Adapter im Host verdrahten

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (dev-story: AC-1 und AC-2 umgesetzt, AC-3 blockiert; 2026-12-16 angelegt durch producer, S21-A1, `/create-stories einstieg`; Befunde B10 und B29)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 9: Teil 2 wartet auf den ersten echten Brennpunkt); `design/gdd/brennpunkte-und-massnahmen.md` (Quellen der Brennpunkte)
**Requirement**: `TR-einstieg-009` (nur der Teil „Brennpunkte“ der Startbedingung; die Wartezeit aus dem Nachweis bleibt in Story 009)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B10 (`brennpunkte/020`): Die Register-Adapter `BrennpunkteQuellenRegister` und `BrennpunktKatalogSichtenRegister` sind nirgends verdrahtet; außerhalb von `src/systeme/brennpunkte/` nutzt kein Code sie, die Fracht-Teile sind ungetestet, und `takt_teile` ist leer. Befund B29: Takt-Brennpunkt mit Schwere 0. Beide hängen am Epic Einstieg, weil der Host erst nach Story 001 Systeme startet (`production/sprints/sprint-020-td-befunde.md`, Teil 3).

**ADR Governing Implementation**: ADR-0005 §3 und §8 (Register-Adapter lesen über das `LesesichtRegister` des Verlaufs); ADR-0003 §2 (Host verdrahtet)
**ADR Decision Summary**: Ein Adapter liest bei jedem Aufruf die Lesesichten des Verlaufs, dem das Register gehört (Hauptverlauf oder `KernFork`), speichert nichts zwischen und schreibt nichts. Fehlt eine Sicht, liefern die Lesungen leere Werte, nie einen Fehler. Der Host baut die Verdrahtung beim Start.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Engine-API; headless.

---

## Acceptance Criteria

- [x] **AC-1 Verdrahtung (Live).** Nach dem Produktionsstart (Story 001) hält Brennpunkte einen `BrennpunkteQuellenRegister` und einen `BrennpunktKatalogSichtenRegister` über dem `LesesichtRegister` des Hauptverlaufs.
- [ ] **AC-1 Fork-Verdrahtung.** Ein Fork erhält Adapter über seinem eigenen Register. Offen: Folgestory mit dem ersten Fork-Leser (Prognose); bis dahin nur der Helfer `HostBrennpunkte.fuer_fork` (Test am Helfer, kein Produktaufrufer).
- [x] **AC-2 Fracht-Teile.** Ein Integrationstest mit echten Systemen erzeugt wartende Fracht über der Schwelle und belegt, dass die Brennpunkt-Liste einen Fracht-Brennpunkt mit Schwere größer 0 trägt.
- AC-3 Takt-Teile (B29) ausgegliedert: Folgestory Liniennetz: LinienSicht-Taktdaten für Brennpunkt-Takt-Teile (B29), `production/epics/liniennetz/story-030-liniensicht-taktdaten-fuer-brennpunkte.md`.

---

## Implementation Notes

- Die Story schreibt nicht in fremde Systeme (`src/systeme/liniennetz`, `fracht`, `schiffe`); Befund B10 nennt die fehlende Stufe in `LinienSicht`. Ist sie nötig, wird daraus eine Liniennetz-Story.
- Der Einstieg liest die Liste später nur über `LesesichtPort` (Manifest Presentation), nie über das Register.

---

## Out of Scope

- Startbedingung von Teil 2 (Story 009)
- Darstellung der Brennpunkte (Karte, Entscheidungs-Oberfläche)

---

## Files

- `src/host/host_brennpunkte.gd` (neu), `src/host/host_start.gd`, `src/host/host.gd` (Felder `brennpunkte_quellen`, `brennpunkt_sichten`)
- `src/kern/kern.gd` (neuer Zugriff `lesesicht_register()`, siehe Completion Notes)
- `tests/integration/einstieg/einstieg_brennpunkte_adapter_test.gd` (neu); `tests/support/simulationskern/echter_kern_aufbau.gd` (Feld `ergebnis`)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_brennpunkte_adapter_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün (AC-1 Live, AC-2); der Startfehler-Test lief rot bei auskommentiertem Fehlerpfad in `HostStart` (4 Failures), dann grün

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`, `production/epics/brennpunkte/story-020-adapter-auf-echte-lesesichten.md` (Complete)
- Unlocks: Story 009

---

## Completion Notes

- AC-1: `HostStart.starten` ruft nach geglücktem `Kern.starten` `HostBrennpunkte.am_ergebnis_verdrahten`; die Adapter liegen in `Host.Ergebnis`. Forks: `HostBrennpunkte.fuer_fork(fork, befund)` baut sie über `fork.register`.
- AC-2: echter Kern (`EchterKernAufbau`), 100000 TEU wartend an Hafen 1 ergibt Frachtberg mit Schwere > 0.
- Abweichung: `Kern.lesesicht_register()` neu (src/kern/kern.gd), weil der Host das Register des Hauptverlaufs sonst nicht erreicht (`_lesesichten` ist privat). Braucht Freigabe des Koordinators.
- AC-3 ausgegliedert (Koordinator, 2026-12-19): Folgestory Liniennetz: LinienSicht-Taktdaten für Brennpunkt-Takt-Teile (B29), `production/epics/liniennetz/story-030-liniensicht-taktdaten-fuer-brennpunkte.md`. Grund: `LinienSicht` trägt nur `takt_h`, mittlere Abstände in Stunden und `frei_ab_*`; für `teil_mittel`, `teil_frueh`, `teil_still` fehlen Summe, Anzahl, kleinster Abstand und letzte Abfahrt je Richtung in Sekunden sowie `takt_s`. `takt_teile` bleibt bis dahin leer.
- Review-Korrektur 2: `Kern.lesesicht_register()` liefert eine schreibgeschützte Fassade `LesesichtRegisterLesend` (`src/kern/modul/`), keine Schreibmethoden wirken. Gewählt statt „Kern baut die Adapter“, weil der Kern sonst an Brennpunkte koppelte; die Adapter bleiben unverändert, da die Fassade ein `LesesichtRegister` ist.
- Review-Korrektur 1: Forks entstehen im Produkt nur im Kern (`ZwischenstandAblauf`, `KontrollVerwaltung`, `KontrollPlaner`); `Kern.fork` hat keinen Produktaufrufer. Fork-Helfer `HostBrennpunkte.fuer_fork` vorhanden, Verdrahtung folgt mit dem ersten Fork-Aufrufer (Prognose, die Brennpunkte liest). Das ist kein AC-1-Fork-Erfolg im Produktpfad; der Test belegt nur den Helfer.
- Fehlen Weltdaten oder Liniennetz-Regeldaten, meldet `HostStart` den Startfehler `brennpunkte` (`HostStart.FEHLER_BRENNPUNKTE`). Ein neues Kern-Objekt muss neu verdrahtet werden (`HostBrennpunkte.am_ergebnis_verdrahten`).
- Zusatzauftrag umgesetzt (2026-12-19), ohne Änderung in `src/spielstand/`: `HostGruendung` (`src/host/host_gruendung.gd`) ist die Gründung der `SpeicherBruecke`; Adapter und Uhr bindet `Host.starten`, die echte `SpielstandGruendung` entsteht erst in `welt_anlegen` mit `ohne_speicher` aus `Spielstand.status() == OHNE_SPEICHER` (L10). `Host.Ergebnis.einstieg` hängt am `Ladebildschirm.beendet` (`assert_bei_fehler = false`); `_process` ruft nach Live einmal `Einstieg.kern_ist_live()`. `platz_frist_ms` kommt aus `assets/data/spielstand/spielstand_werte.json`. Test: `tests/integration/host/host_gruendung_produktion_test.gd` (3 Tests, vorher rot). Offen: Sicherungsnummern bleiben UNGUELTIG (nur L10 ohne Wirkung), `Einstieg.ist_app` wird nicht gesetzt (Host kennt Tab/App noch nicht; L2 im Tab wäre ein gemeldeter Programmfehler); `einstieg_ohne_speicher_test.gd` (Bahn K) kann seine Handverdrahtung entfernen.
- Review 2: Startfehler-Test läuft jetzt über `HostStart.starten` (Fehlerart, Senke, `startweg_nach_aufrufe == 0`). `befund == null` bleibt ohne Fehler, weil `host_start_test` und `host_start_wirtschaft_test` ihr Ergebnis ohne Befund bauen (beim Versuch brachen 2 Suiten). `platz_frist_ms` hat keinen Ersatzwert mehr: fehlt `spielstand_werte.json` oder der Schlüssel, meldet `Host._ready` `datei_fehlt` (`Eingaben.platz_frist_ms`, `_fehlende_pflichtdatei`). `HostGruendung`: `SpielstandGruendung._init` ist mit null Adapter und Uhr sicher (liest nur `spielstand.auftraege()`), alle öffentlichen Basis-Methoden sind überschrieben.
- Folgearbeit: (1) Fork-Aufrufer und -Verdrahtung mit dem ersten Fork-Leser (Prognose); (2) `Einstieg.ist_app` im Host setzen (Tab oder App); (3) Sicherungsnummern der Gründung (heute UNGUELTIG, nur bei L10 ohne Wirkung); (4) Bahn K entfernt die Handverdrahtung in `tests/integration/einstieg/einstieg_ohne_speicher_test.gd`.

Abschluss (Koordinator, 2026-12-19): Review und ein Re-Review CHANGES REQUESTED, alle BLOCKING behoben (schreibgeschützte Register-Fassade, Startfehler `FEHLER_BRENNPUNKTE` über `HostStart.starten` getestet und rot gesehen, `platz_frist_ms` als Pflichtwert). AC-1 Fork-Verdrahtung bleibt offen und geht an eine Folgestory mit dem ersten Fork-Leser (Prognose); AC-3 liegt in liniennetz/030. Nachlauf: tests/integration/einstieg, tests/integration/host, tests/unit/host grün, volle Suite grün (3600 Fälle). Folgearbeit: Fork-Aufrufer, `Einstieg.ist_app` im Host, Sicherungsnummern der Gründung. Status Complete.
