# Story 024: Prüftest Brücke B — binäre Schlüssel, `getBigInt64`, `res://`-Laden, Base64

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Verification Required Punkte 3, 4 und 5)
**ADR Decision Summary**: Das Journal nutzt binäre IndexedDB-Schlüssel (8 Byte Big Endian), die Brücke vergleicht Generationen mit `DataView.getBigInt64`, `Marshalls.raw_to_base64` liefert den Export-Text, und das Brücken-Skript wird aus `res://` im Export geladen. Alle vier sind nur am Build zu belegen.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Binäre Schlüssel und `getBigInt64` in Safari 27.2; die Auffüllung von `raw_to_base64` ist NOT SOURCEABLE.

**Control Manifest Rules (Foundation)**:
- Required: Journal-Schlüssel sind binär aus Log-Index und Generation, je 8 Byte Big Endian; Text-Schlüssel ordnet IndexedDB vor allen binären.
- Required: Vergleiche in JS laufen über `DataView.getBigInt64`.
- Required: Das Brücken-Skript liegt in `src/spielstand/adapter/idb_bruecke.js`.

---

## Acceptance Criteria

*Quelle: ADR-0002, Verification Required (3), (4), (5) und GDD AC-11 / AC-41 (Base64 auf dem Gerät); das GDD hat für Schlüssel und `res://` kein eigenes Kriterium.*

- [x] Einträge mit Schlüsseln aus Log-Index und Generation (8 Byte Big Endian) kommen in Chromium und auf dem iPhone in numerischer Reihenfolge zurück; die Text-Schlüssel `waechter` und `ersetzen_offen` stehen davor.
- [x] `DataView.getBigInt64` vergleicht Generationen bis 2^63−1 ohne Abweichung in beiden Browsern.
- [x] Das Brücken-Skript lässt sich im Export aus `res://` laden und ausführen; der Beleg nennt den Weg (Laden zur Laufzeit, Einbettung in die Seite).
- [x] Die Längen aus AC-11 (n = 0, 1, 2, 3, 4, 1000 → 0, 4, 4, 4, 8, 1336) gelten auch im Web-Build und auf dem iPhone.

---

## Implementation Notes

- Das Ergebnis zum Laden des Skripts bestimmt, wie Story 025 das Skript einbindet.
- Zeigt `raw_to_base64` im Web eine andere Auffüllung, ist das ein Befund für ADR-0002 (Story 017 hängt davon ab).

---

## Out of Scope

- Story 023: Puffer-Übergabe.
- Story 043: Text-Export zwischen Tab und App.

---

## Files

- `tests/web/pruefbruecke_schluessel.gd` und `.tscn`
- `tests/web/testgeruest_web.gd` (Weiche `?szene=schluessel`)
- `tools/versuchsprotokoll-server/auswerten.py` und `README.md` (`--fall schluessel`)
- `tests/unit/spielstand/spielstand_pruefbruecke_schluessel_test.gd`
- `tests/web/rollback_bruecke.js`
- `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Lauf in `production/qa/evidence/spielstand-pruefbruecke-schluessel.md` (Chromium und iPhone).

**Status**: [x] Chromium- und iPhone-Lauf bestanden

---

## Dependencies

- Depends on: `production/epics/spielstand/story-023-pruefbruecke-puffer.md`
- Unlocks: Story 025, 026

---

## Completion Notes

**Abgeschlossen 2026-12-13: COMPLETE.** Alle vier AC sind in Chromium (Lauf 1797174559) und am iPhone mit iOS 27.2.1 (Lauf 1797183816) bestanden; `auswerten.py --fall schluessel` endet mit Exit 0.

- AC 1: 169 Schlüssel aus Log-Index und Generation (16 Byte Big Endian) kommen numerisch geordnet zurück, `ersetzen_offen` und `waechter` stehen davor.
- AC 2: `getBigInt64` vergleicht 11 Werte bis 2^63−1 richtig, auch 2^53 gegen 2^53+1.
- AC 3: Weg für das Brücken-Skript ist Laden zur Laufzeit aus `res://`. Die Einbettung in die Seite ist nicht geprüft.
- AC 4: Längen 0, 4, 4, 4, 8, 1336 gelten im Web-Build auf beiden Geräten.
- Hinweis für Story 017 und 025: `Marshalls.raw_to_base64` mit leerem Puffer schreibt eine Engine-Fehlerzeile, liefert aber `""`. Leere Puffer vorher abfangen.
- Nachweise: Protokolle und Screenshots unter `production/qa/evidence/story-024-pruefbruecke-schluessel/`, Beleg `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`.
- Reviewed by: Eigenprüfung der umsetzenden Instanz und des Koordinators; kein Engine-Helfer (skill-gates=skip).

### Notizen aus der Umsetzung

**Stand 2026-12-13: In Progress, Gerätelauf offen.** Alles ohne Gerät ist umgesetzt: Szene `?szene=schluessel` mit vier Prüfungen (laden, reihenfolge, bigint, laenge), Brücken-Funktionen, Auswertung `--fall schluessel`, 10 Unit-Tests (Suite 431 Tests, Exit 0), Export des Presets Testbau, Anleitung im Beleg.

| AC | Nachweis |
|---|---|
| AC 1 Reihenfolge | Browser: Prüfung `reihenfolge` (offen). Logik: `test_bytevergleich_der_schluessel_folgt_der_numerischen_reihenfolge`, `test_reihenfolge_besteht_bei_gleicher_liste_und_nennt_die_erste_abweichung` |
| AC 2 getBigInt64 | Browser: Prüfung `bigint` (offen). Logik: `test_bigint_*`; JS-Teil in Node geprüft |
| AC 3 res://-Laden | Browser: Prüfung `laden` (offen) |
| AC 4 Längen | Browser: Prüfung `laenge` (offen). Godot: `test_base64_laengen_aus_ac_11_gelten_in_godot` |

Entscheidungen: Schlüssel sind 16 Byte (Log-Index, dann Generation, je 8 Byte Big Endian), so liest der Verweis "je 8 Byte" in ADR-0002 §3. Eigene Datenbank statt `plaetze`, damit Rollback-Daten unberührt bleiben. Bytes laufen als Base64 (Entscheid Story 023, vorläufig).
