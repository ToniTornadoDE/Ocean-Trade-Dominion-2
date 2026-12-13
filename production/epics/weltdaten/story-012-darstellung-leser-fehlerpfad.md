# Story 012: Darstellung-Leser und nicht blockierender Fehlerpfad

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Darstellungsdaten liest ein eigener Leser `Darstellung`, der nicht zu `Regeldaten` gehört und nicht an den Kern geht. Stufe 6 ist nie blockierend: leere Bogenliste (Gerade), Paar in `darstellungsfehler`, Protokolleintrag; der Abdruck bleibt unverändert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Darstellungsdaten blockieren nie; Zahlen auch hier als Strings über `Ganzzahl.lesen`.
- Forbidden: Darstellungsdaten in Abdruck, Version oder Prüfsumme; `Darstellung` im Kern.
- Guardrail: Fehlerhaft heißt: Feld fehlt, falscher Typ, außerhalb des Bereichs oder mehr als zwei Bögen.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Edge Cases, AC-27 auf Einheitenebene):*

- [x] Fehlen die Darstellungsdaten ganz oder ist ein Bogen fehlerhaft, liefert der Leser für das Paar eine leere Bogenliste, das Paar steht in `darstellungsfehler`, und das Protokoll erhält einen Eintrag mit Art und Kennung.
- [x] Der Abdruck der Regeldaten ist mit und ohne Darstellungsdaten gleich.
- [x] Fehlt die Lage eines Hafens, liefert der Leser keine Lage für ihn, und der Hafen bleibt in der Regeldaten-Liste.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und 5 (Stufe 6):*

`class_name Darstellung`, gebaut vom Lader als Teil von `LadeBefund`. Der Test für den Spielstart (AC-27 vollständig) liegt in Story 023. Der Rückfall des Anzeigetexts „Hafen 3“ gehört zur Textschicht (Lokalisierung) und nicht zu dieser Story.

---

## Out of Scope

- Story 013: `HausfarbenLeser`.
- Story 023: Spielstart mit fehlenden Darstellungsdaten.

---

## Files

- `src/welt/darstellung.gd`
- `tests/unit/weltdaten/weltdaten_darstellung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_darstellung_test.gd` — must exist and pass

**Status**: [x] Created, 12/12 passing

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`, `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`
- Unlocks: `production/epics/weltdaten/story-013-hausfarben-leser.md`, `production/epics/weltdaten/story-023-integration-ladefehler-start.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing. AC 1: `test_fehlende_daten_geben_leere_bogenliste_fuer_jedes_paar`, `test_fehlerhafter_bogen_betrifft_nur_sein_paar`, `test_jede_fehlerart_gilt_als_fehlerhaft`. AC 2: `test_abdruck_der_regeldaten_bleibt_gleich`. AC 3: `test_fehlende_lage_liefert_keine_lage_und_hafen_bleibt_in_regeldaten`, `test_hafen_ohne_eintrag_und_ungueltige_seite`.
**Entscheidungen**: (1) Format von `weltkarte.json` war nirgends festgelegt; gewählt: `haefen[{id,karte_x,karte_y,namen_seite}]`, `distanzen[{hafen_a,hafen_b,boegen[{a,k,b}]}]`, Punkt `{x,y}`, alle Zahlen als Text. (2) `Darstellung.aus_text(roh, welt: WeltLeser)`: das Paar- und Hafenverzeichnis kommt aus den Regeldaten, damit auch bei fehlender Datei jedes Paar in `darstellungsfehler` steht. (3) Eigene Protokollarten `ART_FEHLT`, `ART_FEHLERHAFT` (Stufe 6, Abschnitt `darstellung`, Kennung `id` oder `a:b`). (4) Leere `boegen`-Liste in der Datei gilt als gültige Gerade; fehlendes `boegen`, doppelte oder fehlende Paarzeile gilt als fehlerhaft. (5) Bereiche: Endpunkte x 0..390, y 0..844, Kontrollpunkt x -250..650, y -200..1100 (GDD Kartenlänge).
**Offen**: `LadeBefund.darstellung` und der Aufruf im Lader (`lader.gd` gehört einer parallelen Instanz) sind nicht verdrahtet; Story 023/Lader-Anschluss. Ausgabe von `Verstoss` mit Stufe 6 wird dort ins `LadeBefund.protokoll` übernommen. Format von `weltkarte.json` ist in der ADR nicht beschrieben (Nachtrag nötig).
**Code Review**: Kernphasen, Selbstprüfung: keine BLOCKING-Befunde.

**Unabhängiges Review (2026-12-13, lead-programmer)**: Urteil CHANGES REQUIRED, danach behoben und APPROVED WITH SUGGESTIONS; story-done COMPLETE WITH NOTES, Status bleibt Complete.
- Behoben (BLOCKING, GDD Regel 11 „einen oder zwei Bögen“): Eine leere `boegen`-Liste in der Datei galt als gültige Gerade (`darstellung.gd`, `_boegen_lesen`). Jetzt fehlerhaft; eine Gerade ist ein Bogen mit `k` gleich `a`. Entscheidung 4 oben ist damit überholt.
- Behoben (ADVISORY): Eine doppelte Hafenzeile gewann still mit der ersten (`_haefen_lesen`); jetzt fehlerhaft wie eine doppelte Paarzeile.
- Neue Tests: `test_leere_bogenliste_in_der_datei_ist_fehlerhaft`, `test_doppelte_hafenzeile_ist_fehlerhaft`. Suite 14 Fälle grün.
- ADR-0004 Nachtrag zum Format von `weltkarte.json` ist eingetragen (Status bleibt Accepted; Freigabe des Nachtrags durch den Nutzer offen). Damit ist der Punkt „Nachtrag nötig“ oben erledigt.
- Advisory, offen: `test_abdruck_der_regeldaten_bleibt_gleich` ist schwach, weil der Leser den Abschnitt nie schreibt; er belegt AC 2 nur als Nichtänderung. Der Anschluss an Lader und `LadeBefund` folgt in Story 023.
