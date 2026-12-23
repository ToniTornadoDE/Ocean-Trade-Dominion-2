# Story 054: Gründungszeit im Platzkopf

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 4, 16 und 17; Edge Case ältere Formatversion; AC-03, AC-25, AC-29)
**Requirement**: `TR-spielstand-002`

Export und Vergleich zeigten „20809 Tage“ statt des Alters der Welt, weil die Spielzeit in Unix-Sekunden zählt. Entscheidung des Nutzers vom 2026-12-22: Die Gründungszeit steht im Kopf des Platzes.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§7 mit Nachtrag 2026-12-22, §9)
**ADR Decision Summary**: Formatversion 2, zwölf int64-Felder, Kopf 100 Byte, Gründungszeit direkt nach der Sicherungszeit. Die Formatmigration setzt 0; die Rückrechnung folgt nach dem Lesen der Abschnitte, einmal je Laden.
**ADR Version**: ADR-0002 2026-12-22

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-03** Der Kopf ist 100 Byte lang: `LWSS`, elf int64-Felder, als zwölftes die Zahl der Abschnitte.
- [x] **AC-25** Plätze der Formatversionen 0 und 1 laden; ihre Gründungszeit wird beim Laden zurückgerechnet, stimmt mit der wirklichen Gründung überein und steht nach der nächsten Sicherung in beiden Plätzen. Ohne eindeutiges Ergebnis bleibt sie 0.
- [x] **AC-29** Der Vergleich und der Export zeigen die Dauer seit der Gründung, ohne Gründungszeit „unbekannt“.
- [x] Ein Export der Formatversion 1 lässt sich importieren; nach Ersetzen und Laden ist die Gründungszeit bekannt.
- [x] Rundlauf: Eine neue Welt trägt die Gründungszeit in beiden Plätzen und behält sie nach Laden und Sichern.

| Kriterium | Testfall |
|---|---|
| AC-03 | `spielstand_lwss_kopf_test.gd`: `test_platz_beginnt_mit_lwss_und_hat_92_byte_kopf` (100 Byte mit `LWSS`; der Name stammt vom alten Kopf) |
| AC-25 | `host_gruendungszeit_test.gd`: `test_alter_platz_rechnet_die_gruendung_beim_laden_zurueck_und_schreibt_sie` (Versionen 0 und 1), `test_ohne_eindeutiges_ergebnis_bleibt_die_gruendungszeit_unbekannt` |
| AC-29 | `spielstand_lesesicht_import_test.gd`: `test_die_spielzeit_ist_die_dauer_seit_der_gruendung_oder_unbekannt`; `spielstand_import_pruefen_test.gd`: `test_alter_export_ist_lesbar_und_seine_gruendungszeit_unbekannt` |
| Export der Version 1 | `host_gruendungszeit_test.gd`: `test_import_eines_alten_exports` |
| Rundlauf | `host_gruendungszeit_test.gd`: `test_neue_welt_traegt_die_gruendungszeit_in_beiden_plaetzen_und_behaelt_sie` |

---

## Implementation Notes

- **Rückrechnung** (`EreignisPlanung.gruendungszeit`): Die erste Planung liegt auf der Gründung, jede weitere um `abstand_s` später. Die Gründung ist also `naechste_planung` minus alle bisherigen Abstände, die der Welt-Seed wieder liefert.
- **Eindeutig** heißt hier: Der Wert liegt über 0 und nicht nach der Spielzeit, und der Beginn jedes gespeicherten Ereignisses fällt auf seine Planung plus `vorlauf_s`. Sonst gilt „unbekannt“. Das ist eine Festlegung der Umsetzung; der Wortlaut in GDD und ADR steht noch aus.
- **Grenze:** Haben sich die Regeln des Abstands geändert und sind alle Ereignisse von davor schon aufgeräumt, fällt das nicht auf, und der Wert ist falsch. `ereignis_takt_s` und `streu_pm` sind seit ihrer Einführung am 2026-12-14 unverändert.
- **„Unbekannt“ bis zur Sicherung:** Der Vergleich eines alten Exports erscheint vor dem Laden und zeigt deshalb „unbekannt“. Dasselbe gilt für Export und Vergleich des eigenen alten Stands, bis die nächste Sicherung geschrieben ist (GDD Regel 4, ADR-0002 §7).
- Ein Build mit Formatversion 1 lehnt einen Platz der Version 2 mit „Bitte aktualisieren“ ab. Ein Rückschritt auf einen älteren Build ist damit nicht möglich.

---

## Test Evidence

- `tests/integration/host/host_gruendungszeit_test.gd`
- `tests/unit/ereignisse/ereignisse_gruendungszeit_test.gd`
- `tests/integration/spielstand/spielstand_formatmigration_test.gd`, `spielstand_import_pruefen_test.gd`
- `tests/unit/spielstand/spielstand_lwss_kopf_test.gd`, `spielstand_daten_pruefsumme_test.gd`, `spielstand_lesesicht_import_test.gd`
- Feste alte Fixtures: `platz_st_v0.bin`, `platz_st_v1.bin`, `export_st_v1.lws`

- Bildbelege: `production/qa/evidence/spielstand-054-export-390x844.png`, `production/qa/evidence/spielstand-054-import-alter-stand-390x844.png`

**Ergebnis (2026-12-22):** Volle Regression auf 027f199f grün (7090 Tests in 798 Dateien, dazu 7 Tests der Build-Kennung einzeln). Nach dem Zusammenführen mit ecb2319d liefen die betroffenen Ordner erneut (host, einstieg, spielstand, ereignisse, simulationskern, entscheidungs_oberflaeche, nachweis), alle grün.

**Im Browser (Chromium, Web-Bau, 390 × 844, Zusammenführung mit bc4d09a7):** Eine Welt, die der Bau 124dab8 gegründet und gesichert hat, zeigt nach dem Laden und 48 h vorgestellter Uhr „Spielzeit 2 Tage 0 h“. Ein Export aus dem Bau 124dab8 zeigt im Vergleich „Spielzeit unbekannt“. Nicht im Browser geprüft: das Ersetzen durch den alten Export und das Laden danach; das deckt der Host-Test ab. Ein iPhone wurde nicht geprüft.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
