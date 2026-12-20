# Story 012: Import übernimmt die Identität ohne Blatt

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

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

- [x] **AC-1 Import ersetzt (GDD AC-14).** Mit einer Welt „Nordlicht“ und einem bestätigten Import „Südwind“ mit `himmel` liefert die Lesesicht danach „Südwind“ und `#58B0F0`.
- [x] **AC-2 Import bei leerem Speicher (GDD AC-21).** Mit leerem `FS` öffnet ein gültiger Import „Südwind“/`himmel` kein Gründungsblatt, und die Lesesicht liefert „Südwind“ und `#58B0F0`.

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
- `tests/integration/identitaet/identitaet_import_test.gd.uid` (neu, vom Editor)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/identitaet_import_test.gd` — must exist and pass

**Status**: [x] Created, passing (3 Fälle)

---

## Dependencies

- Depends on: `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`
- Unlocks: None

---

## Completion Notes

- Nur der Integrationstest, kein Produktionscode geändert; kein Befund. Nach Review (CHANGES REQUESTED) überarbeitet.
- Weg des Produkts: `SpielstandExport.importieren_pruefen` mit `HostLaden.ModulAbschnitt` über die Module eines echten Kerns (wie `Host._module_des_kerns`, volle Modulliste); `SpielstandErsetzen` mit `Spielstand` und `FakeAdapter` des Hosts; Neuladen als zweiter Start der Hauptszene `host.tscn` über demselben Adapter (`HostLaden.laden_starten`, echte `LadePipeline` mit echtem `RegeldatenPruefer`, Übernahme durch den Kern). Gelesen wird vom echten `Identitaet`-Modul des Kerns, ohne handgerufenes `abschnitt_lesen`.
- AC-1: `test_ac1_import_ersetzt_die_lokale_identitaet_und_liefert_den_hex_wert` (vorher „Nordlicht“ aus dem Host, danach „Südwind“, `himmel`, `#58B0F0`).
- AC-2 App: `test_ac2_import_bei_leerem_speicher_oeffnet_in_der_app_kein_gruendungsblatt` (Kontrolle L2 und `GRUENDUNGSBLATT`; mit Import L1, `KARTE`).
- AC-2 Tab: `test_ac2_import_bei_leerem_speicher_zeigt_im_tab_die_karte_statt_der_anleitung` (Kontrolle L2 ergibt L3/`ANLEITUNG`; mit Import L1, `KARTE`).
- Lücke: Der Test gibt dem `Einstieg` den Code aus `SpeicherPort.geladen` selbst; die Verdrahtung des Hosts zum `Einstieg` gehört einstieg/002 und wird hier nicht geprüft.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Abschnitt von Hand angewendet statt über HostLaden und Kern, Stub-Prüfer, Tab-Fall fehlte); behoben: Neuladen als zweiter Start von host.tscn, echter Prüfer, App- und Tab-Fall. Nur Testdatei, kein Produktionscode; Lauf 3/3 grün.
