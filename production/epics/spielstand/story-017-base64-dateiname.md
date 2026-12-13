# Story 017: Export-Text (Base64) und Dateiname

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13; Verification Required Punkt 4)
**ADR Decision Summary**: Datei und Base64-Text entstehen aus demselben Block; der Dateiname trägt das lokale Datum aus `UhrPort` und dem Zeitzonenversatz, den der Host beim Export übergibt.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Auffüllung von `Marshalls.raw_to_base64` ist NOT SOURCEABLE und wird hier mit Zeichenlängen aus AC-11 headless geprüft; der Gerätevergleich folgt in Story 024.

**Control Manifest Rules (Foundation)**:
- Required: Der Spielstand liest mit dem Zeitzonenversatz das Datum des Exports; die Uhr kommt aus `UhrPort`.
- Required: Export und Download werden nur aus einem Tipp des Spielers ausgelöst.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-11** GIVEN Blöcke mit n = 0, 1, 2, 3, 4 und 1000 Byte, WHEN sie als Base64 kodiert werden, THEN ist die Länge 0, 4, 4, 4, 8 beziehungsweise 1336 Zeichen, gleich `export_text_laenge`; die Ausgabe enthält keine Zeilenumbrüche, und n = 1000 endet auf „=“.
- [ ] **AC-27** (Dateiname) Die Datei heißt bei Fake-Datum 2026-11-13 (lokale Zeit) `linienwerk-2026-11-13.lws`, der Rohexport `linienwerk-roh-2026-11-13.lws`, und der Base64-Text dekodiert zur selben Datei.

---

## Implementation Notes

- Das Datum rechnet aus Sekunden der Fake-Uhr plus Versatz; es gibt keinen Zugriff auf `Time` oder `OS`.
- Beim Wert 1336 für n = 1000 hängt die Ergebniszahl an der Auffüllung; weicht Godot ab, ist das ein Befund für ADR-0002, nicht ein Grund, das Kriterium anzupassen.

---

## Out of Scope

- Story 016: Block-Aufbau.
- Story 024: Prüfung der Base64-Auffüllung auf dem Gerät.
- UI-Stories: Dateiauslösung per Tipp.

---

## Files

- `src/spielstand/export.gd`
- `tests/unit/spielstand/spielstand_export_text_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_export_text_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-016-export-lwex.md`; `production/epics/host/story-004-host-uhr.md`, `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md` (`HostUhr` und Zeitzonenversatz)
- Unlocks: Story 018, 043
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `host` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
