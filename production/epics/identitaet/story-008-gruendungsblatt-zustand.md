# Story 008: Zustand des Gründungsblatts (headless): Feld, Zähler, Hinweis, Tupfen, Knopf

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review; zuvor 2026-12-19 angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 2, 3, 4, 5, 7; UI Requirements „Abbrechen“; AC-1, AC-5, Logikteil von AC-19)
**Requirement**: `TR-identitaet-006` (Anwendung der Namensformeln), `TR-identitaet-007` (Bereitstellen der Gründungsparameter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bisher steht für das Gründungsblatt im Einstieg nur ein Platzhalter (`Verteilung.Bildschirm.GRUENDUNGSBLATT`; einstieg/005 AC-1, einstieg/008 AC-1, einstieg/010). Diese Story baut den Zustand des Blatts ohne Knoten, damit er headless prüfbar ist: Namensfeld mit `name_live`, Zähler „n / name_max“, genau ein Hinweis, Tupfenwahl, Sperre von „Reederei gründen“ und die Gründungsparameter. Die Szene folgt in Story 009, der Anschluss an Host und Einstieg in Story 010.

**ADR Governing Implementation**: ADR-0014 (Wertobjekt `IdentitaetGruendungsdaten` und Erbauer `bauen`, Entscheidungen 1 bis 3 und 5); ADR-0007 (Lesewege der Darstellung; Identität (UI) erhält keinen `KommandoPort`; Gründung nur aus der Bestätigung); ADR-0011 (Formeln über `UnicodeNamen`)
**ADR Decision Summary**: Das Gründungsblatt erhält genau ein unveränderliches `IdentitaetGruendungsdaten` (Schlüsselliste, Vorwahl `minze`, fertige Hex-Werte mit Rückfall Minze, `name_max`, KI-Vergleichsformen, Heimathafen und dessen `name_key`), gebaut von der reinen Funktion `IdentitaetGruendungsdaten.bauen` des Moduls `identitaet`; das Objekt trägt keine Texte. Das Blatt ist die einzige Ausnahme von „Hausfarbe nur über `identitaet_lesen()`“. Sonst gilt: Die Darstellung schreibt nie in den Zustand; Identität (UI) sendet keine Kommandos. Eine neue Welt entsteht nur aus der Bestätigung über `Host.gruendung_bestaetigen`; Abbrechen ruft den Dienst nie.
**ADR Version**: 2026-12-19 (ADR-0014, Accepted 2026-12-19); 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine `RefCounted`-Klasse ohne Knoten; Signale typisiert.

**Control Manifest Rules (Presentation)**:
- Required: Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.
- Forbidden: Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf; Identität (UI) erhält keine Referenz auf `KommandoPort`.
- Required: Das Gründungsblatt liest Hex-Werte, Schlüsselliste, Vorwahl, `name_max`, KI-Vergleichsformen und Heimathafen nur aus `IdentitaetGruendungsdaten` (Hex-Ausnahme, ADR-0014 §5).
- Forbidden: Die Darstellung hält nie `HausfarbenLeser`, `Darstellung` oder `LadeBefund`, rechnet nie selbst Schlüssel in Hex um und setzt nie selbst Minze als Rückfall ein; kein `preload`/`load` unter `src/systeme/` (ADR-0014).
- Guardrail: Antwort auf einen Tipp innerhalb von 100 ms (GDD Game Feel; Messung in Story 009).

---

## Acceptance Criteria

- [ ] **AC-1 Öffnen (GDD AC-1).** Mit `RI-Daten` und leerem Speicher ist das Namensfeld leer, der Zähler „0 / 24“, genau ein Tupfen gewählt (`minze`), der Heimathafen-Text „Hamburg“, „Reederei gründen“ gesperrt und kein Hinweis da. Nach dem Antippen des Felds und einem Fokuswechsel ohne Eingabe steht „Gib deiner Reederei einen Namen.“.
- [ ] **AC-2 Ein Hinweis (GDD AC-5).** Mit dem Namen „---“ steht genau „Der Name braucht mindestens einen Buchstaben oder eine Ziffer.“, danach mit „südkreuz“ genau „So heißt schon eine andere Reederei.“; der Knopf ist in beiden Fällen gesperrt. Mit einem gültigen Namen ist er frei und kein Hinweis da.
- [ ] **AC-3 Tupfen und Parameter (Regel 5, 7).** Ein Tipp auf einen Tupfen wählt ihn, es ist immer genau einer gewählt, die Zeile zeigt „Hausfarbe: <Farbname>“. Der Tipp auf den freien Knopf liefert genau einmal die Gründungsparameter (`name_normalisiert` des Felds, Schlüssel, Heimathafen) und sperrt den Knopf mit „Wird gegründet …“; ein zweiter Tipp liefert nichts.
- [ ] **AC-4 Abbrechen sichtbar (GDD AC-19, Logikteil).** Im Fall „leer“ gibt es kein „Abbrechen“; in den Fällen „bestehende Welt nach neue Welt“ und „Laden gescheitert nach neue Welt“ gibt es „Abbrechen“, und Abbrechen verwirft die Eingabe, ohne Gründungsparameter zu liefern.
- [ ] **AC-5 Wertobjekt (ADR-0014 V1 bis V3).** `IdentitaetGruendungsdaten.bauen` mit `RI-Daten` und einem `HausfarbenLeser` aus Fixture liefert `hausfarben_schluessel()` = [minze, blattgruen, himmel, kornblume, violett, orchidee, rose], `vorwahl_schluessel()` = `minze`, `hausfarbe_hex(&"violett")` = `#B884F0`, `name_max()` = 24, `heimathafen()` = 1 und als `heimathafen_name_key()` den Schlüssel von Hamburg. Mit leerem `HausfarbenLeser` liefert jeder Schlüssel `#40D0B0`; mit Weltdaten ohne Hafen 1 ist `heimathafen_name_key()` leer und `heimathafen()` 1. Für denselben Schlüssel und Leser liefern `hausfarbe_hex` und `identitaet_lesen().hausfarbe_hex` denselben Wert, auch im Rückfall. AC-1 bis AC-3 laufen gegen ein über `bauen` erzeugtes Objekt ohne Host und ohne Datei; mit leerer Liste der KI-Vergleichsformen ist „südkreuz“ gültig (ADR-0014 V4), der Fall in AC-2 nutzt eine Liste mit der Vergleichsform von „Südkreuz“.

---

## Implementation Notes

- Klasse `src/anzeige/identitaet/gruendungsblatt_zustand.gd`. Eingaben: `IdentitaetGruendungsdaten` (ADR-0014) und getrennt der Fall mit oder ohne Abbrechen (eine Angabe beim Öffnen, kein Teil des Wertobjekts). Eine eigene Klasse `GruendungsblattDaten` entfällt. Farbnamen („Hausfarbe: Minze“), den Heimathafen-Namen (über `heimathafen_name_key()`, leer zeigt „—“) und alle Texte des Blatts löst das Blatt über Textschlüssel auf (`identitaet.titel` usw., Weltdaten Regel 7), nicht im Code und nicht aus dem Wertobjekt.
- Diese Story legt `src/systeme/identitaet/identitaet_gruendungsdaten.gd` mit `bauen` an (ADR-0014 Migration Plan, Schritt 2 vor Schritt 3), weil AC-1 bis AC-3 nach ADR-0014 V4 gegen ein über `bauen` erzeugtes Objekt laufen. Der Erbauer nutzt die Minze-Konstante und die Ableitung des Heimathafen-Namens aus Story 004 und die Schlüsselliste und `name_max` aus Story 003. Er nennt nur Typen aus `src/welt/`.
- **Erledigt durch ADR-0014 (Accepted 2026-12-19):** Der frühere offene Punkt „Woher kommen die Daten, solange keine Welt besteht?“ ist entschieden. Der Host baut das Objekt einmal nach dem Laden und übergibt es beim Öffnen des Blatts (Story 010).
- Die Doppeltipp-Sperre im Blatt ergänzt die Sperre im Host (`Host.gruendung_bestaetigen` liefert `false`, wenn schon eine Gründung vorgemerkt oder offen ist).

---

## Out of Scope

- Story 009: Szene, Layout, Bild und Bewegung.
- Story 010: Anschluss an `Host.gruendung_bestaetigen` und `Einstieg.gruendung_blatt_abgeglitten`.
- Story 011: Abbrechen-Wege mit den Plätzen.

---

## Files

- `src/anzeige/identitaet/gruendungsblatt_zustand.gd` (neu)
- `src/systeme/identitaet/identitaet_gruendungsdaten.gd` (neu, ADR-0014 Key Interfaces)
- `tests/unit/identitaet/identitaet_gruendungsdaten_test.gd` (neu)
- `assets/data/darstellung/` (Texte des Blatts, Ort nach dem Muster `einstieg_texte.json`)
- `tests/unit/identitaet/gruendungsblatt_zustand_test.gd` (neu)
- `src/anzeige/identitaet/gruendungsblatt_texte.gd`, `assets/data/darstellung/gruendungsblatt_texte.json` (neu)
- `tests/integration/identitaet/gruendungsblatt_texte_test.gd` (neu)
- `src/systeme/identitaet/identitaet.gd` (Konstante `HAUSFARBE_RUECKFALL_SCHLUESSEL`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/gruendungsblatt_zustand_test.gd` — must exist and pass
- Logic: `tests/unit/identitaet/identitaet_gruendungsdaten_test.gd` — must exist and pass

**Status**: Erstellt, grün: `gruendungsblatt_zustand_test.gd` (13), `identitaet_gruendungsdaten_test.gd` (6), `tests/integration/identitaet/gruendungsblatt_texte_test.gd` (2)

---

## Dependencies

- Depends on: `production/epics/identitaet/story-007-namensformeln.md`, `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`, `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`
- Unlocks: Story 009, Story 010

---

## Completion Notes (2026-12-20, In Review)

- `bauen(regeldaten: IdentitaetRegeldaten, welt: WeltLeser, hausfarben, name_max, ki_vergleichsformen)`: wich von der ADR-0014-Signatur (`regeln: Regeldaten`) ab, weil `Regeldaten.abschnitt(&"identitaet")` heute `null` liefert; Schlüsselliste und Hafen stehen in `IdentitaetRegeldaten`. ADR-0014 nachgezogen am 2026-12-20 (Nachtrag, vom Nutzer freigegeben, Option A); die Signatur ist jetzt die der ADR.
- Texte: flache Tabelle `gruendungsblatt_texte.json` (Textschlüssel -> Text, inkl. Farbnamen und `hafen.hamburg`), da es noch keine allgemeine Texttabelle gibt.
- Der Zustand erhält zusätzlich `UnicodeTabellen` (Host lädt sie, Story 010).
- Der erste Hinweis erscheint nach `feld_angetippt()` und `feld_verlassen()` ohne Eingabe (GDD Regel 4, AC-1).
- Offen: Rückkehr aus dem Bestätigungsstreifen (Eingaben bleiben, `_gegruendet` zurücksetzen) gehört zu Story 010/011.
- ADR-0014 Key Interfaces, §2, Herkunftstabelle (§3) und Diagramm nachgezogen am 2026-12-20 (Nachtrag, vom Nutzer freigegeben am 2026-12-20, Option A); Code bleibt bei der Signatur mit `IdentitaetRegeldaten` und `WeltLeser`.
- V5 als Scan-Test: `tests/integration/identitaet/gruendungsblatt_architektur_scan_test.gd`.
- Bekannte Ausnahme: `gruendungsblatt_zustand_test.gd` und `identitaet_gruendungsdaten_test.gd` nutzen `UnicodeFixture` (Datei-I/O), wie schon `identitaet_lesesicht_test.gd` und `namensregeln_test.gd`.
- `GruendungsblattTexte.pruefen(roh)` nennt den Grund (`kein_json`, `kein_text`, `fehlt:<schluessel>`) für den Befund in Story 010.
- Die Schlüssel `identitaet.titel`, `platzhalter` und `endgueltig` nutzt erst Story 009; die Textwerte im Zustand-Test sind Kopien, die Bindung an die Datei folgt in Story 009.
- Review: CHANGES REQUESTED behoben, erneute Prüfung durch den Koordinator.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (AC-1 Fokuswechsel, Signatur abweichend von ADR-0014); behoben bzw. ADR-0014-Nachtrag zur Freigabe beim Nutzer (nachgezogen am 2026-12-20); dazu V5-Scan, Fehlgrund der Textprüfung. Volle Suite vor dem Commit grün: 4100 Fälle, 0 Fehler, 0 Failures.
