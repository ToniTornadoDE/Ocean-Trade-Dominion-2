# Story 024: Prüftest Brücke B — binäre Schlüssel, `getBigInt64`, `res://`-Laden, Base64

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] Einträge mit Schlüsseln aus Log-Index und Generation (8 Byte Big Endian) kommen in Chromium und auf dem iPhone in numerischer Reihenfolge zurück; die Text-Schlüssel `waechter` und `ersetzen_offen` stehen davor.
- [ ] `DataView.getBigInt64` vergleicht Generationen bis 2^63−1 ohne Abweichung in beiden Browsern.
- [ ] Das Brücken-Skript lässt sich im Export aus `res://` laden und ausführen; der Beleg nennt den Weg (Laden zur Laufzeit, Einbettung in die Seite).
- [ ] Die Längen aus AC-11 (n = 0, 1, 2, 3, 4, 1000 → 0, 4, 4, 4, 8, 1336) gelten auch im Web-Build und auf dem iPhone.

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

- `tests/web/pruefbruecke_schluessel.gd`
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-023-pruefbruecke-puffer.md`
- Unlocks: Story 025, 026
