# Story 007: Spielstand-Abschnitt `logbuch` als `EigenabschnittQuelle`

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 18 und 18a, Formulas F7, Edge Case „Spielstand ohne Schlüssel `logbuch`“)
**Requirement**: `TR-zeitraffer-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der einzige eigene Zustand des Systems ist der Spielstand-Abschnitt `logbuch`: höchstens `logbuch_zeilen_max` Zeilen zu 16 B, dazu 32 B für `gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen`, `kasse_neu_ab` und das Kennzeichen „verworfen“. Er liegt außerhalb der Simulations-Prüfsumme und in der Datenprüfsumme des Platzes. Die Story baut die Quelle mit Kodierung und den Anschluss im Host. Der Host hat den Platz `Eingaben.logbuch_quelle` und meldet ihn im Web-Bau schon an (`src/host/host.gd`, `_anmelden`); die echte Quelle setzt dort noch niemand. Beim Nachweis fehlte genau diese Bindung lange; deshalb ist sie hier ein eigenes Kriterium.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15, §16 Schritt 4); ADR-0005: Fachsystem-Modulvertrag (§7, Schreibweg der Eigenabschnitte)
**ADR Decision Summary**: Einstieg, Zeitraffer und Test-Messung implementieren `EigenabschnittQuelle`; der Host meldet jede Quelle beim Start mit `eigenabschnitt_anmelden` an. Neue Welt: der Spielstand zieht `neue_welt_wert()` (für `logbuch` leer) und ruft vor `welt_angelegt` `laden(wert)`. Fehlt der Abschnitt beim Laden, beginnt das Logbuch leer. Headless und im Golden-Run gibt es `logbuch` nicht (keine Quelle).
**ADR Version**: ADR-0002 2026-12-20; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kodierung als `PackedByteArray` bzw. Packed-Arrays mit fester Breite; Packed-Array-Element schreiben ruft keinen Setter (4.7).

**Control Manifest Rules (this layer)**:
- Required: Eigenabschnitte: Zeitraffer implementiert `EigenabschnittQuelle` für `logbuch`, setzt Werte sofort im eigenen Speicher; bei neuer Welt liefert er den leeren Wert.
- Forbidden: Die Darstellung nutzt nie den Spielstand-Adapter direkt; nie `KommandoPort`.

---

## Acceptance Criteria

*Aus ADR-0002 §15/§16 und `TR-zeitraffer-007`, ohne eigene GDD-AC-Nummer (der Inhalt der Zeilen und die Haltung sind Stories 008 bis 010):*

- [ ] **L-1** (TR-zeitraffer-007, F7) GIVEN eine Quelle mit 128 Zeilen und gesetzter Besuchsgrenze, WHEN `wert_lesen()` und danach `laden(wert)` in einer neuen Quelle laufen, THEN sind Zeilen, `gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen`, `kasse_neu_ab` und Kennzeichen „verworfen“ gleich, der Wert ist höchstens 128 · 16 + 32 B plus Kennzeichen groß, und die Prüfsumme des Simulationszustands ändert sich durch den Abschnitt nicht.
- [ ] **L-2** (ADR-0002 §15 „Neue Welt“, §16 Schritt 4) GIVEN eine Quelle mit Zeilen aus der alten Welt, WHEN eine neue Welt gegründet wird, THEN liefert `neue_welt_wert()` den leeren Wert ohne eigenen Zustand zu ändern, die Quelle erhält vor `welt_angelegt` genau diesen Wert über `laden`, und kein späterer Platz enthält alte Zeilen.
- [ ] **L-3** (ADR-0002 §15, Host-Anmeldung) GIVEN der Web-Bau des Hosts, WHEN er startet, THEN ist die Zeitraffer-Quelle für `logbuch` beim Spielstand angemeldet; GIVEN der headless Bau bzw. Golden-Run, THEN ist keine Quelle für `logbuch` angemeldet, und ein Platz ohne `logbuch` legt keinen an.

---

## Implementation Notes

*Derived from ADR-0002 §15/§16 and ADR-0005 §7:*

- Zeile 16 B: Weltzeit, Art und Bezüge (F7 `zeile_bytes`). Die Belegung legt `/dev-story` fest; sie muss Abrechnung (Saldo), Ereignis (W, k, Phase) und KI (Besitzer, Art, Region bzw. Hub/Ziel) tragen.
- „Fehlt `logbuch`“: leer; `gesehen_bis_s` = `neu_ab_s` = `t0`, beide Kassenstände fehlen (Regel 18a). „Fehlen“ braucht einen eigenen Marker im Wert, nicht 0.
- `laden(wert)` ersetzt den Speicher vollständig (ADR-0002 §15, I4).
- Host: `Eingaben.logbuch_quelle` im Aufbau des Web-Baus mit der echten Quelle füllen (Muster `e.einstieg_quelle = EinstiegFortschritt.new()`, `src/host/host.gd`). Änderung in `src/host/` mit dem Koordinator abstimmen, weil andere Sessions dort arbeiten.
- Werte setzt die Quelle sofort im eigenen Speicher; gesichert wird mit dem nächsten Platz.

---

## Out of Scope

- Story 008: Fortschreiben der Besuchsgrenze.
- Story 009: Haltung F7 und Kennzeichen „verworfen“ setzen.
- Story 010: Zeilen aus den Kern-Zusammenfassungen.

---

## Files

- `src/anzeige/zeitraffer/logbuch_quelle.gd`
- `src/host/host.gd (produktions_eingaben setzt LogbuchQuelle; _lader_bauen nimmt logbuch nur im Web-Build)`
- `tests/integration/zeitraffer/logbuch_quelle_test.gd`
- `tests/integration/host/host_logbuch_quelle_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/logbuch_quelle_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: None (Spielstand-Epic mit `EigenabschnittQuelle` ist Complete)
- Unlocks: `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md`, `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`, `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (L-1, L-2, L-3)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/zeitraffer/logbuch_quelle_test.gd (8 Fälle), tests/integration/host/host_logbuch_quelle_test.gd (5 Fälle), grün; Gegenprobe: ohne web-Bedingung im Lader schlägt der headless-Fall fehl
**Run result**: Host, Host-Unit und Zeitraffer: 460 Fälle, 1 Fehlschlag fremd (host_nachweis_quittung_test.gd:226 meldet die unversionierte EO-Datei src/anzeige/oberflaeche/folge.gd)
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- L-3 erst nach dem host.gd-Commit der Karte (4296b83d) eingetragen, um die laufende Arbeit dort nicht zu überschreiben · kept 2026-12-21
- _lader_bauen bekommt den Parameter web wie _anmelden, damit Anmeldung und Ladequelle denselben Bau-Schalter haben · kept 2026-12-21
- Host-Test ruft _lader_bauen und _anmelden direkt und liest HostLaden._quellen und Spielstand._quellen (private Felder, nur im Test) · kept 2026-12-21
