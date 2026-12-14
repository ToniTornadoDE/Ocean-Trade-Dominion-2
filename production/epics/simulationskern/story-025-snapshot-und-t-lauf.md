# Story 025: Snapshot und `t_lauf` als Rechengrenze

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14 (Sprint 16, Bahn K, S16-15: AC-33, AC-80, AC-B1, AC-B3 umgesetzt; AC-B2 umgesetzt, Status Complete)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 23 und 24)
**Requirement**: `TR-kern-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Snapshot ist nur lesbar und gilt für einen Zeitpunkt zwischen zwei Ereignissen. Solange ein Abnehmer angemeldet ist, beginnt der Kern keine neue Scheibe, wenn seine Spielzeit `t_lauf` erreicht hat; die Spielzeit liegt damit höchstens eine Scheibe über `t_lauf`. Abmelden hebt die Grenze auf. Prüfsumme und Zusammenfassungen ändern sich dadurch nicht.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0001 Entscheidung 1
**ADR Decision Summary**: `LesesichtPort.snapshot()` liefert eine unveränderliche Sicht mit tiefen Kopien; der Abnehmer meldet `t_lauf` über `EreignisstromPort.t_lauf_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Snapshots enthalten nur Werte oder tiefe Kopien (`duplicate(true)`, bei `Resource` `duplicate_deep()`); Packed-Array-Elementschreiben ohne Setter (4.7) darf keine Zustandsänderung verlieren, daher kein Packed-Array-Aliasing zwischen Snapshot und Zustand.

**Control Manifest Rules (this layer)**:
- Required: Ein Snapshot ist nur lesbar; Lesesichten enthalten nur Werte oder tiefe Kopien
- Required: Scheiben enden nur zwischen Ereignissen, daher bleibt die Prüfsumme gleich
- Forbidden: Zustand ändern über den Snapshot

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-33** GIVEN ein Snapshot am Ende einer Scheibe, WHEN ein Test ihn zu verändern versucht, THEN bleibt die Prüfsumme gleich.
- [x] **AC-80** (Teil „Zusammenfassungen gleich“ umgeschnitten, siehe Umschnitt 2026-12-14; geprüft wird hier nur die Prüfsumme) (Integration, Regel 24) GIVEN `SZ` mit angemeldetem Abnehmer, der `t_lauf` je Bild meldet, WHEN der Lauf läuft, THEN beginnt keine Scheibe bei Spielzeit ≥ `t_lauf`, und die Spielzeit liegt in jedem Bild höchstens eine Scheibe über `t_lauf`; WHEN sich der Abnehmer abmeldet, THEN rechnet der Kern ohne Grenze bis zur Zielzeit. Prüfsumme und Zusammenfassungen gleichen dem Lauf ohne Abnehmer (AC-31).

---

- [x] **AC-B1** (Übertrag aus simulationskern/055 AC-B3, Koordinator 2026-12-14) Test: Holt der Kern in Live auf, schreibt die Nachholen-Sicherung (`_sicherung_pruefen`) am Ereignisrand einen Platz. Hinweis aus Teil B: Mit gebundenem Haken und Frist 30000 ms schrieb `bild()` keinen Platz; Vermutung: `ereignis_melden` wird nicht gerufen. Muster: `simulationskern_nachholen_sicherung_test.gd`.
- [x] **AC-B2** (Übertrag aus simulationskern/055 AC-B4 Punkt 2 und Rest AC-B9, Koordinator 2026-12-14) Prüfsummentest am echten Kern: Ein zur Laufzeit verworfenes Journal-Kommando ergibt im Hauptverlauf, nach Sichern und Laden und im Replay mit `log_voll` dieselbe Prüfsumme.
- [x] **AC-B3** (Übertrag aus simulationskern/055, Teil C, Koordinator 2026-12-14) Die Produktions-Brücke zum Speicher-Port entsteht in `src/spielstand/` und baut die Platz-Abschnitte über `PlatzVersionen.platz_bauen`; Test, dass der erste Platz einer neuen Welt den Abschnitt `kern` mit `KernAbschnitt.VERSION` trägt.

## Implementation Notes

- Der Test verändert Snapshot-Container gezielt (Array anhängen, Wert überschreiben) und vergleicht die Prüfsumme vorher und nachher.
- `t_lauf` wirkt nur in Nachholen und nur mit Abnehmer.

### Umschnitt 2026-12-14 (Sprint 16, Vorbedingung V3) — Entscheidung TD 2026-12-14
Wie AC-31 in Story 024: Der Teil von AC-80 „Zusammenfassungen gleichen dem Lauf ohne Abnehmer“ geht an das künftige Epic „Zeitraffer, Rückkehr, Logbuch“ (GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`), weil die Logbuch-Zusammenfassungen dort entstehen und es dafür im Backlog weder Epic noch Story gibt (Stand 2026-12-14). Die erste Story dieses Epics, die Zusammenfassungen aus dem Ereignisstrom bildet, übernimmt ihn als AC-B2 (AC-B1 dort ist schon der Rest von AC-31): GIVEN `SZ` mit angemeldetem Abnehmer, der `t_lauf` je Bild meldet, WHEN der Lauf mit `t_lauf`-Grenze und ohne Abnehmer läuft, THEN sind die Logbuch-Zusammenfassungen gleich. Diese Story prüft für AC-80 die `t_lauf`-Grenze, das Abmelden und die Prüfsummengleichheit mit dem Lauf ohne Abnehmer; damit kann sie ohne den Logbuch-Teil schließen. Status bleibt Ready. Kein Pfeiler und kein MVP-Umfang berührt, nur der Ort des Nachweises wechselt.

---

## Completion Notes (2026-12-14, Sprint 16)

- AC-33: `Snapshot.bauen` hält tiefe Kopien, `abschnitt()` liefert wieder Kopien. AC-80: `Ereignisstrom.t_lauf_erreicht` (nur mit Abnehmer und gemeldeter Grenze), `Nachholen.scheibe_rechnen` beginnt dann keine Scheibe; `Nachholen.wartet_auf_abnehmer`. Entscheidung: ohne gemeldetes `t_lauf` gilt keine Grenze (sonst stünde jeder Abnehmer vor der ersten Meldung).
- AC-B1: Die Vermutung „`ereignis_melden` fehlt“ traf nicht zu; der Test scheiterte an der Einrichtung (Live braucht `zeit_pruefen` bei Rückstand 0 vor dem Vorrücken der Uhr). Der Haken schreibt beim Aufholen in Live am Ereignisrand einen Platz.
- AC-B3: `SpeicherBruecke` (`laden_starten` und `klein_schreiben` bewusst nicht verdrahtet, siehe Klassenkommentar).
- AC-B2: `test_025_b2_verworfenes_kommando_gibt_gleiche_pruefsumme_in_hauptverlauf_laden_und_replay` in `tests/integration/spielstand/spielstand_kern_log_abschnitt_test.gd` (ART_A besteht `_vorab_gueltig`, fällt in `_gueltig`; Prüfsumme und Besitz-Zähler gleich in Hauptverlauf, Sichern/Laden und Replay mit `log_voll`; Folgekommando behält Log-Index 1). Kein Kernfehler gefunden. Beim Laden des Platzes bleibt das Log leer (log_ende 0), die Kommandos kommen aus dem Journal. OFFEN (nicht AC): `SpeicherBruecke.laden_starten`/`klein_schreiben`. Review und story-done: nur Kernphasen, Urteil siehe Bericht.

### Review Sprint 16

- F1 erledigt, ohne Formatwechsel: Die Fensterenden müssen nicht persistiert werden. Beim Laden desselben Stands bleibt die Verwaltung samt `_fensterenden` bestehen; bei einem anderen Stand ist sie neu und hält keinen Zwischenstand, ein später Auftrag endet sofort mit `zwischenstand_fehlt`. Bereinigung: `verdraengen()` entfernt das Fensterende des verdrängten Zwischenstands. Tests: `simulationskern_kontroll_verwaltung_fensterende_test.gd` (3, mit Laden dazwischen). Der Bereinigungstest wurde nicht gegen den ungefixten Code rot gesehen.
- F2 erledigt: `simulationskern_kern_review16_test.gd` (Aufruf kehrt zurück, Spielzeit bleibt, `sicherungen()` 0). Die Grenze steht auf der Spielzeit, weil ohne Ereignisse eine einzige Scheibe bis zur Zielzeit liefe. Ein Lauf mit mehreren Scheiben unter t_lauf ist nicht belegt.
- F3 erledigt: `Kern.welt_seed_setzen` und `Kern.welt_gruenden` weisen Seeds unter 0 über den FehlerPort ab (Art `welt_seed_negativ`), ohne Signaturänderung. Tests im selben File. `GruendungAblauf.welt_gruenden` direkt hat keine Prüfung (kein FehlerPort dort).
- F4 erledigt: Doc-Kommentar von `Kern.arbeit_offen` und Test `test_f4_...`.
- F5 erledigt: `spielstand_speicher_bruecke_review16_test.gd` (Platz, Journal, `gekuerzt` mit derselben ID, geteilter ID-Zähler, `_auf_welt_angelegt` mit `welt_bestaetigt`, Kopf unverändert, -1-Pfade). `welt_anlegen` arbeitet auf einer Kopie des Kopfs. OFFEN: Die -1-Pfade bleiben stumm, die Brücke hat keinen FehlerPort (im Klassenkommentar vermerkt). `journal_kuerzen` gibt weiterhin -1.
- F6 erledigt: Doc-Absätze von `strom_setzen` neu geordnet; Zeilen über 120 Zeichen in `kern_fork.gd`, `kern.gd`, `nachholen.gd` gekürzt (nur die dort gefundenen). Wortverbot per grep in `src/kern/`: keine Treffer.
- F7 erledigt: Parameter von `hat_abschnitt` heißt `schluessel_name`; Unit-Tests `tests/unit/simulationskern/simulationskern_snapshot_test.gd`.

## Out of Scope

- Story 024: Puffer und Überspringen
- Darstellungs-Epic: Lesesichten der Fachsysteme

---

## Files

- `src/kern/snapshot.gd`
- `src/kern/ereignisstrom.gd` (`t_lauf_erreicht`)
- `src/kern/kern.gd` (Schleife in `auf_zielzeit_vorruecken` endet, wenn der Abnehmer wartet)
- `src/spielstand/speicher_bruecke.gd` (AC-B3)
- `tests/integration/spielstand/spielstand_speicher_bruecke_test.gd`
- `tests/integration/simulationskern/simulationskern_snapshot_t_lauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_snapshot_t_lauf_test.gd` — must exist and pass

**Status**: [x] Created: `simulationskern_snapshot_t_lauf_test.gd` (AC-33, AC-80, AC-B1), `tests/integration/spielstand/spielstand_speicher_bruecke_test.gd` (AC-B3); AC-B2 offen

---

## Dependencies

- Depends on: `story-024-ereignisstrom-puffer-und-ueberspringen.md`
- Unlocks: None
