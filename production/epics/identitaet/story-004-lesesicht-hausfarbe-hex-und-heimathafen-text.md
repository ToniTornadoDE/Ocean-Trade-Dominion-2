# Story 004: Lesesicht mit `hausfarbe_hex`, Rückfall Minze und entferntem Heimathafen

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regel 10; Edge Cases „Schlüssel unbekannt“, „Hafen entfernt“, „Lesesicht vor der Anlage“; AC-9, AC-10, AC-12)
**Requirement**: `TR-identitaet-002`, `TR-identitaet-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

story-001 hat die Lesesicht ohne `hausfarbe_hex` gebaut. Der Kern hält den `HausfarbenLeser` schon (`Kern._hausfarben`, typisiert als `RefCounted`), reicht ihn aber nicht an `identitaet` weiter; `Identitaet.new(regeldaten, weltdaten)` kennt ihn nicht. Diese Story schließt den Weg und macht die Lesesicht nach Regel 10 vollständig.

**ADR Governing Implementation**: ADR-0004 §4 „Ausnahme Hausfarben“; ADR-0005 §3 (Lesesicht nur Werte), §7 (`HausfarbenLeser` nur in `identitaet`, Lesewege); ADR-0001 Entscheidung 4 (unveränderliche Objekte im Fork geteilt)
**ADR Decision Summary**: Nur `identitaet` hält den `HausfarbenLeser`, den es vom Kern erhält; Fork und Kontrollverlauf teilen dieselbe Referenz. Der Hex-Wert entsteht nur beim Lesen; den Rückfall Minze `#40D0B0` hält `identitaet` als eigene Konstante (fehlender Schlüssel, ungültiger Eintrag, fehlende Datei).
**ADR Version**: 2026-11-23 (ADR-0004); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesicht enthält nur Werte; bei Containern `duplicate(true)`, nie flaches `duplicate()`.

**Control Manifest Rules (Core)**:
- Required: Nur `identitaet` hält den `HausfarbenLeser`; es erhält ihn vom Kern. Den Rückfall Minze hält `identitaet` als eigene Konstante.
- Required: Eine Lesesicht enthält nur Werte oder tiefe Kopien; ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
- Forbidden: Kein anderes Fachsystem als `identitaet` hält den `HausfarbenLeser`; ein Hex-Wert gelangt nie in Zustand, Prüfsumme oder Zwischenstand.

---

## Acceptance Criteria

- [x] **AC-1 Felder (GDD AC-9).** Eine Welt mit `violett` liefert über `identitaet_lesen()` `hausfarbe_schluessel` `violett`, `hausfarbe_hex` `#B884F0`, `heimathafen` 1, `heimatregion` 1. Ein Schreibversuch auf das Ergebnis lässt die Prüfsumme des Zustands unverändert.
- [x] **AC-2 Unbekannter Schlüssel (GDD AC-10).** Ein geladener Abschnitt mit `hausfarbe` „gold“ liefert `hausfarbe_hex` `#40D0B0`; im Zustand bleibt „gold“ stehen, und die Prüfsumme gleicht der vor dem Laden. Dasselbe gilt ohne `hausfarben.json` (leerer Leser).
- [x] **AC-3 Hafen entfernt (GDD AC-12).** Mit Weltdaten ohne Hafen 1 liefert die Lesesicht `heimatregion` leer (0) und `heimathafen` 1; der Zustand bleibt 1. Der Text des Heimathafens für Leser ist „—“; mit Hafen 1 ist er der Name über dessen `name_key` („Hamburg“).
- [x] **AC-4 Verdrahtung.** Der Kern übergibt seinen `HausfarbenLeser` nur an `identitaet` (Host über `host_systeme.gd`, Testgerüst ebenso); `kopieren()` teilt die Referenz. Der Architektur-Scan (simulationskern/059) bleibt grün.

---

## Implementation Notes

- `Identitaet._init` erhält den Leser zusätzlich (oder über einen Setter vor dem Start); `kopieren()` gibt dieselbe Referenz weiter. Den Typ in `Kern` auf `HausfarbenLeser` schärfen, wenn der Scan das zulässt (Kommentar in `kern.gd` Zeile 205 f.).
- `IdentitaetLesesicht` bekommt `hausfarbe_hex: String`. Leere Lesesicht (Ohne Welt): `hausfarbe_hex` ist Minze, Name leer (GDD Edge Case „vor der Anlage“).
- Heimathafen-Text: das GDD legt ihn nicht in die Felder der Regel 10. Vorschlag: eine reine Funktion neben der Lesesicht, die aus `heimathafen` und den Weltdaten den `name_key` liefert oder „—“; der Text selbst kommt über die Textschlüssel (Weltdaten Regel 7). Das ist eine Ableitung aus AC-12, kein neues Feld im Abschnitt.
- Der Hex-Wert entsteht nur in `_lesesicht()`; nichts davon in `abschnitt_schreiben`.

---

## Out of Scope

- Story 003: Inhalt von `hausfarben.json` und der Schlüsselliste.
- Karte: Mittelpixel der Startlinie in Hausfarbe (GDD AC-16) ist ein Übertrag an das noch nicht angelegte Epic Karte und Netzdarstellung.

---

## Files

- `src/systeme/identitaet/identitaet.gd`, `identitaet_lesesicht.gd`
- `src/host/host_systeme.gd` (Weitergabe an `identitaet`)
- `tests/support/` (Testgerüst, falls es `Identitaet` baut)
- `tests/unit/identitaet/identitaet_lesesicht_test.gd` (neu)
- Zusätzlich: `src/systeme/identitaet/identitaet_heimathafen.gd` (neu), `src/welt/welt_leser.gd` (`text_schluessel`), `src/host/host.gd` (eine Zeile: Leser an `HostSysteme.bauen`), `src/kern/kern.gd` (nur ein Kommentar), `tests/unit/weltdaten/weltdaten_leser_test.gd` (Whitelist), `tests/integration/identitaet/identitaet_hausfarben_verdrahtung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/identitaet_lesesicht_test.gd` — must exist and pass

**Status**: [x] `identitaet_lesesicht_test.gd` (12 Tests) und `identitaet_hausfarben_verdrahtung_test.gd` (3 Tests) bestehen

---

## Dependencies

- Depends on: `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`
- Unlocks: Story 012

---

## Completion Notes

- AC-1: `test_ac1_felder_mit_violett`, `test_ac1_hex_steht_nicht_im_abschnitt`; Integration: Kern-Prüfsumme vor und nach `identitaet_lesen()` gleich. AC-2: `test_ac2_unbekannter_schluessel_ergibt_minze`, `test_ac2_ohne_datei_und_ohne_leser_ergibt_minze`, `test_ac2_ungueltiger_eintrag_ergibt_minze`, `test_vor_der_anlage_ist_die_sicht_leer_mit_minze`. AC-3: `test_ac3_hafen_entfernt`, `test_ac3_text_ueber_name_key`, `test_ac3_text_randfaelle`, `test_text_hafen_fehlt_tabelle_hat_den_schluessel`. AC-4: `test_ac4_kopie_teilt_den_leser`, `test_ac4_konstruktor_nimmt_den_leser`, Integration `test_host_systeme_geben_den_leser_nur_an_identitaet_...`, `test_fork_teilt_den_leser_ueber_die_kopie`, `test_spielstart_ohne_leser_liest_minze`.
- Weg des Lesers: Konstruktor-Abhängigkeit nach ADR-0005 §1. `HostSysteme.bauen(..., hausfarben)` übergibt ihn nur an `Identitaet.new`; `host.gd` reicht `e.darstellung.hausfarben()` durch; `kopieren()` teilt die Referenz, der Fork erhält ihn nur über die Kopie. Der Kern braucht den Leser dafür nicht; `Kern._hausfarben` bleibt unverändert `RefCounted`.
- Heimathafen-Text: `IdentitaetHeimathafen.text(hafen, welt, texte)`; `texte` (String-Schlüssel zu Text) reicht der Aufrufer, bis es eine Texttabelle gibt. Fehlt Hafen oder Text: „—“.
- `WeltLeser.text_schluessel` ergänzt (additiv, `name_key` war nicht lesbar).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Sonderregel `HAUSFARBEN_EMPFAENGER` ohne ADR-Deckung); behoben über den Konstruktor-Weg nach ADR-0005 §1. Volle Suite vor dem Commit grün: 3962 Fälle, 0 Fehler, 0 Failures.
