# Story 005: Messwerte eines Verlaufs mit `messwerte_lesen`

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean); 2026-12-20 umgesetzt, In Review

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 3 und 4; Formel `wert_kumuliert`; AC-1 bis AC-5)
**Requirement**: `TR-nachweis-003` (fünf Messwerte je Verlauf am Zwischenstand und am Fensterende, sekundengenau, nur Besitzer 1)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Nachweis misst Haupt- und Kontrollverlauf mit derselben Funktion. Sie liest über das `LesesichtRegister` des gemessenen Verlaufs: Wirtschaft `wert_kumuliert` für `erloes`, `teu` und `betrieb` (wirtschaft/030, gerade In Review; dieselbe Lesesicht nutzt prognose/020), Schiffe `wartezeit_kai_s` und Fracht den Bestand der wartenden TEU. Die Sekunde wird übergeben und nie aus der Laufzeit genommen, weil die Ereignisschleife Sekunden ohne Ereignis überspringt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Messen am Zwischenstand und am Fensterende“, Key Interfaces `Messwerte`, `messwerte_lesen`); ADR-0005: Fachsystem-Modulvertrag (§3 `LesesichtRegister`, §7 Lesewege des Nachweises)
**ADR Decision Summary**: Eine einzige Funktion `messwerte_lesen(sichten: LesesichtRegister, t_s) -> Messwerte` liest die fünf Werte nur für Besitzer 1 aus dem aktuellen Stand des Verlaufs, ohne Snapshot; die Sekunde wird ausdrücklich übergeben. Gesättigte Summanden setzen `gueltig` auf falsch. Eine Lesesicht aus dem Register darf nicht zwischengespeichert werden.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine int64-Rechnung ohne Fließkomma (Fließkomma-Scan, ADR-0008). Keine Engine-API nach dem Stichtag außer `@abstract` der Lesesicht-Basisklassen.

**Control Manifest Rules (Feature)**:
- Required: Messen mit einer einzigen Funktion `messwerte_lesen(sichten: LesesichtRegister, t_s)` für Haupt- und Kontrollverlauf; fünf Werte nur für Besitzer 1; die Sekunde wird ausdrücklich übergeben. Gesättigte Summanden setzen `gueltig` auf falsch (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-1 bis AC-5), auf diese Story zugeschnitten:*

- [ ] **AC-1 Werte und Hauptwert (GDD AC-1, AC-2, AC-3).** GIVEN das `WA-Double` mit einem K in der ersten Periode, `S` = 0, keinen gehaltenen Zeilen und laufenden Erlösen 1 575 000, WHEN `messwerte_lesen` bei t = 28 800 liest, THEN ist `betriebskosten` = 266 667 und `betriebsergebnis()` = 1 308 333. Mit `S_erloes` = 500 000, Zeilen 300 000 und 200 000 und laufend 1 575 000 ist `erloes` = 2 575 000; 14 gehaltene Zeilen gehen alle ein. Kauf, Kredit, Zinsen und Tilgung im Hauptbuch ändern `betriebsergebnis()` nicht.
- [ ] **AC-2 Nur Besitzer 1 (GDD AC-4).** GIVEN Besitzer 2 hat im selben Verlauf Erlöse von 900 000 und eigene Schiffe in „Wartet auf Kai“, WHEN die fünf Werte gelesen werden, THEN enthalten sie nur Werte von Besitzer 1, und eine Änderung der Werte von Besitzer 2 ändert keinen von ihnen, auch nicht `wartezeit_kai_s`.
- [ ] **AC-3 Sekunde übergeben (GDD AC-5).** GIVEN dieselbe Sekunde t, WHEN zweimal hintereinander gelesen wird, THEN sind alle Werte gleich, auch mitten in einer Periode. GIVEN ein Register, dessen Laufzeit unter t liegt (letztes Ereignis vor t), WHEN bei t gelesen wird, THEN gelten die Werte der Formeln zur Sekunde t, nicht zur Laufzeit.
- [ ] **AC-4 Gültigkeit.** GIVEN ein gesättigter Summand von `erloes` oder `betrieb` (`wert_gueltig` falsch), THEN ist `gueltig` falsch. Ein gesättigter Summand von `teu` setzt `gueltig` nicht auf falsch; die Ungültigkeit von `teu` ist für Story 014 getrennt lesbar (GDD Formel `wert_gueltig`: „ein ungültiger Erklärwert setzt nur dessen c_v auf 0“).

---

## Implementation Notes

- `Messwerte` liegt laut ADR-0006 Key Interfaces unter `src/kern/nachweis/messwerte.gd` (neben `halt_marke.gd`), `messwerte_lesen` im Nachweis-Modul.
- Die Wirtschaft liefert `wert_kumuliert(art, t)` und `wert_gueltig(art, t)` für `erloes`, `teu`, `betrieb` und `betriebsergebnis` (`src/systeme/wirtschaft/wirtschaft_lesesicht.gd`, wirtschaft/030).
- **Offen, Schiffe:** `SchiffeLesesicht.wartezeit_kai_s(besitzer)` liest zur Zeit der Sicht (`gueltig_ab_s`), also zur Laufzeit des Verlaufs, und nimmt keine Sekunde entgegen. ADR-0006 §3 verlangt die übergebene Sekunde (Formel `wartezeit_kai_s` ist in t geschlossen). AC-3 ist für `wartezeit_kai_s` erst erfüllbar, wenn die Schiffe-Lesesicht eine Sekunde annimmt. Das braucht eine Folgestory im Epic Schiffe und Reisen (nicht Teil dieses Epics); bis dahin vor `/dev-story` klären.
- **Offen, Fracht:** Für „wartende Fracht auf den eigenen Linien“ (`fracht_wartend_teu`, Lesesicht Fracht und Nachfrage) gibt es keine eindeutige Methode. Die `FrachtLesesicht` bietet `wartend_besitzer(hafen, besitzer)` und `linie_wartend(linie, richtung, hafen)`; welche Summe das GDD meint (eigene Ladung, Welt-Ladung auf eigenen Linien oder beides), ist nicht festgelegt. Vor `/dev-story` mit dem Design klären; nicht still wählen.
- Das Register liefert je Aufruf frische Sichten; der Nachweis speichert nur die gelesenen Zahlen.

---

## Out of Scope

- Story 008: wann gelesen wird (Zwischenstand, Fensterende) und wo der Wert liegt.
- Story 010: Differenzen über das Fenster.

---

## Files

- `src/kern/nachweis/messwerte.gd` (neu)
- `src/systeme/nachweis/nachweis_messung.gd` (neu, `messwerte_lesen`)
- `tests/unit/nachweis/nachweis_messwerte_test.gd` (neu)
- `tests/support/nachweis/nw_echtform.gd` (neu, Doubles in der Form von `SchiffeLesesicht` und `FrachtLesesicht`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_messwerte_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_messwerte_test.gd`, 15 Fälle grün (2026-12-20)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-030-lesesicht-wert-kumuliert-und-testvektor-anteiliger-betrieb.md`, `production/epics/nachweis/story-002-testgeruest-nw1-und-doubles.md`
- Unlocks: `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`, `production/epics/nachweis/story-010-formeln-fenster-delta-und-basis.md`

---

## Completion Notes

- `NachweisMessung.messwerte_lesen(sichten, t_s)` (statisch, `class_name NachweisMessung`) und `Messwerte` (Kern). Zustandsschlüssel als eigene Namenskonstanten, weil der Architektur-Scan fremde Systemklassen verbietet.
- **Fracht (GDD Regel 3 und Variablentabelle `fenster_delta` legen „auf den eigenen Linien“ fest):** `fracht_wartend_teu` = Summe von `FrachtLesesicht.linie_wartend(linie, richtung, hafen)` über die Linien des Besitzers 1 (aus `LiniennetzLesesicht.linien()`), beide Richtungen und alle `haefen()` der Fracht-Sicht. Ladung an Häfen ohne eigene Linie und auf Linien von Besitzer 2 zählt nicht; Welt-Ladung auf einer eigenen Linie zählt.
- **Schiffe:** `SchiffeLesesicht.wartezeit_kai_s(besitzer)` nimmt keine Sekunde an und liest zur Laufzeit der Sicht. Liest sie nicht bei `t_s` (`gueltig_ab_s != t_s`) oder fehlt die Sicht, ist `wartezeit_zur_sekunde` falsch und `gueltig` falsch (der Nachweis schätzt nie). Das weicht von der GDD-Formel `wert_gueltig` ab, die nur Sättigung von `erloes` und `betrieb` prüft; Story 008 muss das beachten (Lesen bei Laufzeit = Messsekunde sicherstellen). Folgearbeit: `wartezeit_kai_s(besitzer, t)` mit Sekunde in der Schiffe-Lesesicht. Eine solche Story gibt es im Epic Schiffe nicht (Story 009 liefert die Formel `wartezeit_kai_s(b, t)` im Zähler, Story 030 nennt `wartezeit_kai_s(t)`, die Sicht hat sie nicht); keine Story angelegt.
- Fehlt die Fracht- oder Liniennetz-Sicht, bleibt der Bestand 0 und `gueltig` unberührt (GDD prüft nur `erloes` und `betrieb`).
- `Messwerte.teu_gueltig` trägt die Gültigkeit von `teu` getrennt (AC-4).
- Tests nutzen für AC-1 die echte `WirtschaftLesesicht` (Betrieb 266 667 aus der Formel). `tests/support/nachweis/nw_echtform.gd` bildet Schiffe, Fracht und Liniennetz in der Form der echten Sichten; `nw1.gd` nur um Konstanten ergänzt.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Fracht auf den eigenen Linien laut GDD Regel 3, Wartezeit nur zur Messsekunde gültig, Betriebsformel gegen die echte Wirtschaftssicht, Besitzer-2-Fall, Fixture-Konstanten); behoben. Läufe vom Koordinator: unit/nachweis 18, integration/nachweis 31 Fälle, Scan Systeme 6 Fälle grün. Folgearbeit: SchiffeLesesicht.wartezeit_kai_s mit Sekunde (keine Story im Epic Schiffe).
