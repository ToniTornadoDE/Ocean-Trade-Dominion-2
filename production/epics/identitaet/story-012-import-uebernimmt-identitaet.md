# Story 012: Import übernimmt die Identität ohne Blatt

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regel 2; States „Ohne Welt“, „Gegründet“; Edge Case „importierte Welt mit anderer Identität“; AC-14, AC-21)
**Requirement**: `TR-identitaet-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Import bringt eine fertige Welt ohne Gründungsblatt; seine Werte gelten vollständig. Die Maschinerie des Spielstands (`ImportPruefung`, `Ersetzen`) existiert. Diese Story belegt, dass die Identität danach aus dem Import gelesen wird, mit Hex-Wert.

**ADR Governing Implementation**: ADR-0002 (Import, Ersetzen, Laden); ADR-0005 §2 (`abschnitt_lesen`), §3 (Lesesicht)
**ADR Decision Summary**: Ein geprüfter Import ersetzt die Welt nach Rückfrage und wird über die normale Ladefolge gelesen; jeder Abschnitt kommt aus dem Block.
**ADR Version**: 2026-12-16 (ADR-0002); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher.

**Control Manifest Rules (Core)**:
- Required: `abschnitt_lesen` läuft auf einer Kopie; ein scheiternder Abschnitt lässt das ganze Laden scheitern.

---

## Acceptance Criteria

- [ ] **AC-1 Import ersetzt (GDD AC-14).** Mit einer Welt „Nordlicht“ und einem bestätigten Import „Südwind“ mit `himmel` liefert die Lesesicht danach „Südwind“ und `#58B0F0`.
- [ ] **AC-2 Import bei leerem Speicher (GDD AC-21).** Mit leerem `FS` öffnet ein gültiger Import „Südwind“/`himmel` kein Gründungsblatt, und die Lesesicht liefert „Südwind“ und `#58B0F0`.

---

## Implementation Notes

- Vor allem ein Integrationstest über `ImportPruefung.pruefen`, `Ersetzen.ersetzen` und das Laden. Code nur bei Befund.
- Für AC-2 zählt der Zustand des Einstiegs (kein Bildschirm `GRUENDUNGSBLATT`), nicht eine Szene.

---

## Out of Scope

- Link „Spielstand importieren“ auf dem Blatt und die Import-Oberfläche (Text oder Datei): keine Story; Besitzer Spielstand und Entscheidungs-Oberfläche.

---

## Files

- `tests/integration/identitaet/identitaet_import_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/identitaet_import_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`
- Unlocks: None
