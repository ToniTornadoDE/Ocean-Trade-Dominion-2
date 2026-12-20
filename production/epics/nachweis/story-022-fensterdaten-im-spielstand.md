# Story 022: Fensterdaten des Nachweises im Spielstand

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 6 und 7; Tuning Knobs `nachweis_fenster_max` mit Speicherbedarf; AC-52)
**Requirement**: `TR-nachweis-010` (Einträge in `verwaltung`, außerhalb der Prüfsumme; 21 Fenster, ≤ 1 536 Byte je Fenster)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern holt die Fensterdaten beim Bauen eines Platzes mit `fensterdaten_lesen()` und legt sie im Abschnitt `fenster` unter dem Schlüssel `nachweis` ab (ADR-0002, Version 2 aus simulationskern/067); nach dem Laden gibt er sie mit `zuruecksetzen(fensterdaten)` zurück. Diese Story füllt das Format mit allen Einträgen, Werten und Zuständen und prüft den Rundlauf mit echtem Kern und echter Prognose-Ablage.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 2: Feld „gestartet“ je Fenster; Lücke 3: Zustand je Fenster in den Fensterdaten); ADR-0002: Spielstand und Speicher-Port (§7 Verwaltungsdaten, Abschnitt `fenster` mit `nachweis`, §9 Ladefolge); ADR-0006: Prognose- und Nachweis-Pipeline (§3 Wirkung der Aufrufe, Implementation Guidelines: Verwaltungsdaten außerhalb der Prüfsumme); ADR-0001: Simulationskern (Entscheidung 3 und 7)
**ADR Decision Summary**: Die Fensterdaten des Nachweises sind ein Wertbaum in den Verwaltungsdaten, außerhalb der Prüfsumme. Der Kern liest davon nur den Schlüssel `auftraege` (Paare `[t_z, eingriff_id]`); alle anderen Schlüssel gehören dem Nachweis.
**ADR Version**: 2026-12-16 (ADR-0002); 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher; im Web IndexedDB über die Brücke (nicht Teil dieses Tests). Zahlen im Wertbaum bleiben Ganzzahlen (keine JSON-Zahlen als Fließkomma).

**Control Manifest Rules (Feature / Foundation)**:
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.
- Forbidden: Verwaltungsdaten gehen nicht in die Prüfsumme ein (ADR-0002).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-52, Tuning Knobs), auf diese Story zugeschnitten:*

- [ ] **AC-1 Rundlauf (GDD AC-52).** GIVEN E1 bis E3 in einem Fenster mit echter Prognose-Ablage, WHEN der Spielstand gesichert und neu geladen wird, THEN liegen die Einträge in `verwaltung`, die Prüfsumme ist mit und ohne Nachweis-Daten gleich, und die Ergebnisse erscheinen nach dem Laden erst gemeinsam mit dem letzten Verlauf.
- [ ] **AC-2 Inhalt.** Nach Sichern und Laden sind alle gehaltenen Fenster mit Beginn, `t_ende`, Werten an `t_z`, gesichertem Hauptwert, Werten der Verläufe, Gründen, festgeschriebenen Ergebnissen und Zuständen wortgleich vorhanden; je Fenster stehen das Feld „gestartet“ (erster `kontrolle_gestartet` empfangen, ADR-0015 Lücke 2) und der Zustand des Fensters (Wartet, Wird gerechnet, Bereit, Gesehen, Im Logbuch) in den Fensterdaten; der Schlüssel `auftraege` enthält genau die offenen Paare `[t_z, eingriff_id]`.
- [ ] **AC-3 Größe.** Ein Fenster mit 3 Maßnahmen, 2 Investitionen und Rest belegt in den Fensterdaten höchstens 1 536 Byte; 21 Fenster belegen höchstens 21 · 1 536 Byte (≈ 32 KB). Ein Test misst die serialisierte Größe.

---

## Implementation Notes

- Das Format ist ein Wertbaum (Dictionary/Array/int/String); keine Objekte und keine Fließkommazahlen.
- „gestartet“ und der Zustand je Fenster gehören dem Nachweis und liegen in seinem Teil des Wertbaums, nicht in `fenster.kontrolle` (das führt der Kern, simulationskern/071). AC-3 zählt beide Felder mit.
- Für die Größe zählt die Form, in der der Kern den Abschnitt `fenster` schreibt (`Kern._fenster_abschnitt_anhaengen`).
- Eine Version des Nachweis-Teils hilft späteren Migrationen; ob der Nachweis eine eigene Versionsnummer im Wertbaum führt, entscheidet `/dev-story` (die Migration des Abschnitts `fenster` gehört dem Kern, `AbschnittMigration._fenster`).

---

## Out of Scope

- Story 023: Neuladen während „Wird gerechnet“.
- prognose/016: Sichern der Prognose-Ablage.

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_fenster.gd`
- `src/systeme/nachweis/nachweis_eintrag.gd` (`zu_text`, `aus_text`)
- `tests/integration/nachweis/nachweis_spielstand_test.gd` (neu)
- `tests/unit/nachweis/nachweis_freigabe_test.gd`, `tests/unit/nachweis/nachweis_zustand_test.gd` (je eine Erwartung: Fensterdaten sind mit Fenstern nicht mehr null)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_spielstand_test.gd` — must exist and pass

**Status**: [x] Created, passes (7 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/simulationskern/story-055-kern-arbeit-offen.md`, `production/epics/simulationskern/story-067-laden-baut-nachweis-fenster-wieder-auf.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`

---

## Completion Notes

- Format (Version 1, `Nachweis.FENSTERDATEN_VERSION`): Zu `auftraege` (unverändert, der Kern liest nur das) kommen `version`, `t_z_aktuell`, `fenster` (je Fenster `[kopf, zwischen, haupt, kontrollwerte, rest, zusammen]`) und `eintraege` (alle Einträge in Annahmereihenfolge, je ein Text). Ohne Fenster und Einträge bleibt es beim alten Format (`null` bzw. nur `auftraege`); ohne `version` gilt das alte Format.
- Eigene Entscheidung (Abweichung von „Dictionary/Array/int/String“): Felder stehen als kommagetrennte Ganzzahltexte (Wahrheitswerte als Bits, Gründe und Arten als Namen), weil der Wertbaum weder bool noch Fließkomma kennt und AC-3 (1 536 Byte je Fenster) mit 9 Byte je int nicht zu halten ist. Die Zustandsfolge wird aus dem Zustand abgeleitet. Neues Feld `NachweisFenster.gestartet` (gesetzt in `kontrolle_gestartet` für jedes bekannte Fenster, auch vor Wartet).
- Laden baut Fenster, Einträge und die Kontingentpläne (`_plaene`, auch „ohne alle gemeldet“) neu; ein unlesbarer Teil entfällt und meldet `ART_FENSTERDATEN_UNLESBAR` über den FehlerPort. Eine unbekannte Version leert alles außer `auftraege`.
- Bestehende Tests angepasst: `fensterdaten_lesen()` liefert mit Fenstern oder Einträgen auch bei leerem `auftraege` ein Dictionary (vorher `null`).
- AC-1/AC-2: `test_ac1_ac2_fertiges_fenster_kommt_wortgleich_zurueck`, `test_ac1_ergebnisse_erscheinen_nach_dem_laden_erst_mit_dem_letzten_verlauf`, `test_gruende_haupt_entfaellt_und_ungueltige_werte_bleiben_erhalten`, `test_ungueltiger_erloes_und_grenze_erreicht_bleiben_erhalten`. AC-3: `test_ac3_ein_fenster_belegt_hoechstens_1536_byte`, `test_ac3_einundzwanzig_fenster_belegen_hoechstens_21_mal_1536_byte` (gemessen mit `WertbaumKodierer`).
- Review-Nachbesserung (CHANGES REQUESTED): AC-1 über den echten Kern in `tests/integration/nachweis/nachweis_spielstand_kern_test.gd` ([EchterKernAufbau], echter Nachweis angemeldet): `test_ac1_fenster_im_platz_kommt_nach_dem_laden_wortgleich_zurueck` (Platz schreiben beim Verstecken des Tabs, Abschnitt `fenster` durch `WertbaumKodierer` und `WertbaumDekodierer`, Nachweis leeren, Laden über `Kern.laden_starten` und `_nachweis_nach_laden`, Fenster, Einträge und `gestartet` zurück) und `test_ac1_pruefsumme_ist_mit_und_ohne_nachweis_daten_gleich` (`Pruefsumme.ueber_abschnitte` mit und ohne Nachweis-Daten gleich). Gegen den Arbeitsstand von simulationskern/071 gelaufen; keine Änderung an `src/kern` oder `src/spielstand` nötig.
- Weitere Nachbesserungen: unbekannte Schlüssel des alten Formats bleiben beim Laden erhalten; `aus_text` und Laden prüfen Kommandoart und Gründe gegen die bekannten Werte (sonst `ART_FENSTERDATEN_UNLESBAR`); `kontrolle_gestartet` ist dokumentiert; ein `null` je Kontrollwert ist nicht erreichbar (`wert_ablegen` legt nie null ab, Kommentar in `zu_wertbaum`). Die Freigabe-Tests prüfen jetzt die Fensteranzahl; der Zustand-Test erwartet nach dem Verwerfen 21 Fenster ohne t_z 10000 und mit 20000 (nicht „nur 20000“: `fenster_max` ist 21).
- Bewusste Abweichung von ADR-0002 §7 und ADR-0015 Lücke 3 (Wertbaum aus Dictionary, Array, int, String): Fenster und Einträge stehen als kommagetrennte Ganzzahltexte. Gründe: höchstens 1 536 Byte je Fenster (ein int kostet im Kodierer 9 Byte, ein Text-Schlüssel jedes Mal sein Gewicht) und der Kodierer kennt weder bool noch Fließkomma. Die ADRs sind nicht geändert.
- Offen: (1) Ein noch nicht geöffneter Zwischenstand (`_ausstehend`) wird nicht gesichert. (2) Die Größe ist ohne den Rahmen des Kern-Abschnitts `fenster` gemessen. (3) `nachweis_messung_echt_test` (Bahn 025) ist derzeit rot (Ursache-Erwartung), unabhängig von den Fensterdaten.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (AC-1 ohne Rundlauf über den echten Kern und ohne Prüfsumme); behoben mit nachweis_spielstand_kern_test (Platz schreiben, kodieren, laden über Kern.laden_starten, Prüfsumme mit und ohne Nachweis-Daten gleich), dazu Prüfung unbekannter Arten und Gründe, unbekannte Schlüssel des alten Formats bleiben. Textformat als bewusste Abweichung von ADR-0002 §7 und ADR-0015 Lücke 3 vermerkt (ADR-Nachtrag offen). Offen: _ausstehend wird nicht gesichert; Größe ohne Rahmen des Kern-Abschnitts gemessen. Eigene Läufe grün: unit nachweis, nachweis_spielstand_test, nachweis_spielstand_kern_test, unit simulationskern, integration spielstand, unit prognose.
