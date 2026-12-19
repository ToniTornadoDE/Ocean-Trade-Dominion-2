# Story 002: Stellschrauben der Klasse B und Ladeprüfung

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Tuning Knobs, „Prüfung beim Laden“; AC-23 Ladeteil, AC-50 Ladeteil)
**Requirement**: `TR-prognose-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Stellschrauben der Prognose sind Klasse B. Heute führt `WeltSchema.HORIZONT_S_VORGABE` die Vorgabe von `horizont_s` ausdrücklich nur, „bis die Klasse B der Prognose sie führt“; `Lader` prüft INV-2 (`vorlauf_s` > `horizont_s`) gegen diese Vorgabe. Diese Story legt die Werte `P0` in die Klasse-B-Daten und prüft sie beim Laden gemeinsam mit Klasse A.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (Abschnitte 1, 5 und 6)
**ADR Decision Summary**: Stellschrauben der Klasse B ändern die Regeldaten-Version nicht. Die Ladeprüfung korrigiert nie still: Verletzt die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt und die Vorgaben gelten; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht. Zahlen liest der eigene Zahlenparser, nicht JSON.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: Godot-JSON liest Zahlen als Fließkomma; Ganzzahlen über den eigenen Parser (`Ganzzahl.lesen`).

**Control Manifest Rules (Feature)**:
- Required: Rechner und Werte der Prognose stammen aus Klasse B; keine Gameplay-Werte im Code (Coding Standards).
- Forbidden: Keine stille Korrektur ungültiger Werte (ADR-0004).

---

## Acceptance Criteria

- [x] **AC-1 Vorgaben `P0`.** Die Klasse-B-Daten führen `horizont_s` 172 800, `messpunkte_s` [3600, 14400, 43200, 86400, 172800] mit je einem Sprachschlüssel für „lohnt …“, `stufe_klein_pm` 20, `stufe_mittel_pm` 80, `stufe_gross_pm` 200, `ablage_max` 256 und `abschluesse_max` 3. Ein Leser im Modul liefert diese Werte. Die Vorgabe von `horizont_s` für INV-2 im `Lader` kommt aus diesen Daten statt aus `WeltSchema.HORIZONT_S_VORGABE`.
- [x] **AC-2 Aktive Datei abgelehnt (GDD AC-23 und AC-50, je Ladeteil).** Eine aktive Klasse-B-Datei mit einer dieser Verletzungen wird ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag nennt Bedingung und Werte, und das Spiel startet: Schwellen 80 / 80 / 200; eine Schwelle außerhalb des sicheren Bereichs; `abschluesse_max` 0, 7 oder kleiner als `eingriffe_nachweis_max`; `messpunkte_s` nicht streng steigend, mit 1 oder 6 Punkten, erster Punkt unter 900 oder letzter ungleich `horizont_s` oder `fenster_max_s`; ein Messpunkt ohne Sprachschlüssel.
- [x] **AC-3 Vorgaben oder Klasse A verletzt.** Verletzen schon die Vorgaben eine dieser Bedingungen, oder ist `vorlauf_s` aus Ereignisse (klein) nicht größer als `horizont_s` (INV-2), startet das Spiel nicht, und der Startfehler nennt die Bedingung.

---

## Implementation Notes

*Aus ADR-0004 Abschnitte 5 und 6:*

- Die Prüfung läuft gemeinsam mit Klasse A (Stufen 3 bis 5 der Ladeprüfung). Vorbild: die Klasse-B-Prüfung des Kerns (`Kern.klasse_b_uebernehmen`, `KontrollPlaner.protokoll`).
- `massnahmen_je_brennpunkt`, `eingriffe_nachweis_max`, `fenster_max_s`, `prognose_erstanzeige_us` und `kontroll_anteil_min` werden nur gelesen, nicht hier geführt (GDD Tuning Knobs).
- `ART_PROGNOSE_SEED` ist eine Konstante, keine Stellschraube.

---

## Out of Scope

- Story 005: Überlauffreiheit von `stufe` zur Laufzeit (GDD AC-23 Formelteil)
- Story 014: `abschluesse_max` zur Laufzeit (GDD AC-50 Laufzeitteil)

---

## Files

- `assets/data/regeldaten/kern_klasse_b.json` (oder eigene Klasse-B-Datei der Prognose; Entscheidung in `/dev-story`)
- `src/systeme/prognose/prognose_einstellungen.gd` (neu)
- `src/welt/lader.gd`, `src/welt/welt_schema.gd` (Vorgabe `horizont_s`)
- `tests/unit/prognose/prognose_einstellungen_test.gd` (neu), `tests/integration/prognose/prognose_einstellungen_daten_test.gd` (neu)
- `assets/data/stellschrauben/vorgaben.json`, `stellschrauben.json` (Datenort: die bestehenden Klasse-B-Dateien, keine eigene)
- `src/host/host.gd`, `src/host/host_klasse_b.gd` (Host gibt `fenster_max_s` und `eingriffe_nachweis_max` des Kerns an den Lader)
- `tests/integration/ereignisse/ereignisse_regeldaten_bestand_test.gd`, `tests/unit/identitaet/identitaet_hausfarben_daten_test.gd`
- `src/welt/lade_befund.gd`, `tests/fixtures/brennpunkte/stellschrauben_bm0.json`, `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd` (Nachzug)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_einstellungen_test.gd` — must exist and pass

**Status**: [x] Unit `tests/unit/prognose/prognose_einstellungen_test.gd` (22), Integration `tests/integration/prognose/prognose_einstellungen_daten_test.gd` (3)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`

---

## Completion Notes

**Stand 2026-12-19, In Review.**
- **Datenort:** `vorgaben.json` und `stellschrauben.json` (wie Brennpunkte und `name_max`), nicht `kern_klasse_b.json`. Felder: `horizont_s`, `messpunkte_s` (Liste von Zahlen als Text), `messpunkte_lohnt` (Sprachschlüssel `prognose.lohnt.sofort`, `.bald`, `.halber_tag`, `.morgen`, `.uebermorgen`; die Texte selbst gehören der Lokalisierung), `stufe_klein_pm`, `stufe_mittel_pm`, `stufe_gross_pm`, `ablage_max`, `abschluesse_max` mit den Werten `P0`.
- **Träger:** `PrognoseEinstellungen` (`src/systeme/prognose/prognose_einstellungen.gd`), unveränderlich, Listen als Kopie; `LadeBefund.prognose_einstellungen`.
- **Lader:** Dritte Gruppe der Klasse B mit eigenem Rückfall (wie `brennpunkte` und `identitaet`): `_gruppe_pruefen` prüft Felder, Grammatik, Bereiche aus `WeltSchema.PROGNOSE_STELLSCHRAUBEN` und dann in `_prognose_pruefen` in dieser Reihenfolge INV-2 (`vorlauf_s` > `horizont_s`), Zahl der Messpunkte (2 bis 5), streng steigend, erster mindestens 900 s, letzter gleich `horizont_s`, `horizont_s` gleich `fenster_max_s`, Sprachschlüssel je Messpunkt, Schwellen streng steigend, INV-3. Vorgaben verletzt: Stufe 4, kein Spielstart; aktive Datei verletzt: Stufe 5, Vorgaben der Gruppe gelten.
- **AC-1, Vorgabe für INV-2:** Der Lader liest `horizont_s` aus den Vorgaben für die Prüfung 1 von Ereignisse (Stufe 2); `WeltSchema.HORIZONT_S_VORGABE` bleibt nur als Rückfall (Member `horizont_vorgabe_s`), wenn die Vorgaben keinen lesbaren Wert tragen.
- **Gelesene Werte des Kerns:** `fenster_max_s` und `eingriffe_nachweis_max` sind Klasse B des Kerns (`kern_klasse_b.json`); der Lader kennt sie nicht und führt Members `fenster_max_s` und `eingriffe_nachweis_max`. Der Host setzt sie vor dem Laden aus `kern_klasse_b.json` (`HostKlasseB.prognose_bezug`); die Konstanten in `WeltSchema` sind nur Testvorgabe. Fehlt `horizont_s` in den Vorgaben, ist das ein Ladefehler der Stufe 4.
- **Eigene Entscheidungen / Abweichungen:**
  - Die alte INV-2 in der Brennpunkte-Gruppe (optionales `horizont_s`) ist in die Prognose-Gruppe gewandert.
  - Schwellen „80 / 80 / 200“ scheitern schon am Bereich von `stufe_klein_pm` (10 bis 50), nicht erst an der Reihenfolge; die Reihenfolge prüft der Lader, wenn alle drei im Bereich liegen (z. B. 50 / 50).
  - Die Klasse-B-Dateien verlangen jetzt alle Felder der Prognose (Pflichtfelder wie bei Brennpunkte): Fixture `stellschrauben_bm0.json` ergänzt.
  - `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd` angepasst: Horizont aus den Vorgaben meldet die Prüfung 1 von Ereignisse schon in Stufe 2 (Regel 6, Fall 1); in Fall 2 bleibt die Brennpunkte-Gruppe aktiv (eigener Rückfall).
- Nicht Teil der Story: Anwendung der Werte in Rechner und Ablage (Stories 005, 014, 015).

Abschluss (Koordinator, 2026-12-19): Review CHANGES REQUESTED, alle Punkte behoben: `fenster_max_s` und `eingriffe_nachweis_max` setzt der Host aus `kern_klasse_b.json`, Prognose ist eine eigene Klasse-B-Gruppe mit eigenem Rückfall (ADR-0004 §5, Nachtrag 2026-12-19), Ladefehler der Stufe 4 statt stillem Rückfall bei `horizont_s`. Folgearbeit: `Prognose.MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG` (3) steht noch in `prognose.gd`; der Wert `massnahmen_je_brennpunkt` gehört zur Gruppe Brennpunkte und wird laut dieser Story nur gelesen, eine Folgestory muss ihn verdrahten. Nachlauf Koordinator: volle Suite grün (3893 Tests, 0 Fehler). Status Complete.
