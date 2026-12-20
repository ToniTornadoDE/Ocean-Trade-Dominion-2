# Story 011: Abbrechen und die Wege über „neue Welt“

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review; Host-Anbindung offen, siehe Completion Notes)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 2, 7; States „Laden gescheitert“, „Gründung“; UI Requirements „Abbrechen“; AC-13 erster Teil, AC-19, AC-20)
**Requirement**: `TR-identitaet-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Abbrechen auf dem Blatt verwirft die Eingabe; Plätze und Generation bleiben unverändert, und der vorherige Zustand gilt wieder. Aus „Laden gescheitert“ öffnet das Blatt nur über „neue Welt“ in der Meldung des Spielstands; die Meldung bietet `neue_welt` schon an (`Verteilung`, Zeilen L4 bis L7). Abbrechen führt dorthin zurück.

**ADR Governing Implementation**: ADR-0007 Implementation Guidelines (Abbrechen ruft `gruendung_bestaetigen` nie); ADR-0002 §16 (Generation erst mit der Bestätigung); ADR-0001 Entscheidung 7
**ADR Decision Summary**: Erst die Bestätigung beansprucht eine neue Generation; Abbrechen ruft keinen Dienst und lässt beide Plätze bytegleich.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-16 (ADR-0002); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher `FS`; Bytevergleich der Plätze vor und nach.

**Control Manifest Rules (Presentation)**:
- Forbidden: Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf.
- Required: Auslöser einer neuen Welt ist nur die Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.

---

## Acceptance Criteria

- [x] **AC-1 Laden gescheitert (GDD AC-20).** Mit zwei ungültigen Plätzen in `FS` und in einem zweiten Lauf mit einem Abschnitt `identitaet` höherer Version öffnet beim Start kein Blatt; der Einstieg zeigt die Meldung, die Lesesicht ist leer, beide Plätze bleiben bytegleich. „neue Welt“ öffnet das Blatt mit „Abbrechen“ links und „Reederei gründen“ rechts (GDD AC-19); Abbrechen führt zur Meldung zurück, beide Plätze bleiben bytegleich.
- [x] **AC-2 Abbrechen bei bestehender Welt (GDD AC-13, erster Teil).** Mit einer Welt in `FS` öffnet ein Aufruf „neue Welt“ das Blatt mit „Abbrechen“; Abbrechen lässt beide Plätze bytegleich und die Generation unverändert, und die alte Welt gilt weiter.
- [x] **AC-3 Kein Dienstaufruf.** In beiden Fällen ruft Abbrechen `Host.gruendung_bestaetigen` nie auf (Spion im Test).

---

## Implementation Notes

- Für AC-2 gibt es im Produkt noch keinen Auslöser „neue Welt“ bei gültiger Welt (Spielstand-Menü der Entscheidungs-Oberfläche, kein Epic). Der Test ruft den Einstieg direkt mit dem Fall „bestehende Welt“; die Anbindung an das Menü folgt mit der Entscheidungs-Oberfläche.
- Der Weg „gründen, dann im Bestätigungsstreifen ‚Neue Welt‘ abbrechen, Blatt mit Eingaben zurück“ (GDD AC-13, zweiter Teil) und der Doppeltipp mit Streifen brauchen den Streifen, den es nicht gibt. Sie sind hier nicht enthalten (Wartet auf unten).

---

## Out of Scope

- Bestätigungsstreifen „Neue Welt“ mit Hinweis und „Diese Welt zuerst exportieren“ (UX-Spec `spielstand.md`, SP4): Besitzer Spielstand und Entscheidungs-Oberfläche.
- Story 010: Bestätigung und Schreibfehler bei leerem Speicher.

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (Fall, `neue_welt_waehlen`, `neue_welt_bei_bestehender_welt`, `gruendung_abbrechen`)
- `src/host/host.gd` (Fall, Abbrechen-Verbindung, Streifen-Sperre in `gruendung_bestaetigen`, Zähler `bestaetigungs_aufrufe()`)
- `tests/web/gruendungsblatt_test.gd` (Parameter `fall=bestehende_welt` und `fall=laden_gescheitert`; die Zeile `GRUENDUNGSBLATT: OFFEN fall=...` trägt den Fall)
- `src/anzeige/identitaet/gruendungsblatt.gd` (unverändert: Abbrechen, Reihenfolge und Signal standen schon)
- `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd` (neu)
- `tests/unit/einstieg/einstieg_neue_welt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün
- Integration: `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd` (3 Fälle: AC-1 in zwei Läufen, AC-2, GDD AC-19 leer) grün.
- Unit: `tests/unit/einstieg/einstieg_neue_welt_test.gd` (12 Fälle) grün; Rot-Lauf vor der Umsetzung: 10 von 11 Fällen rot (Methoden fehlten).
- Suiten: tests/integration/identitaet 80, tests/unit/identitaet 121, tests/integration/einstieg 56, tests/unit/einstieg 93, tests/unit/simulationskern 435 Fälle, alle grün.

---

## Dependencies

- Depends on: `production/epics/identitaet/story-010-gruendungsblatt-an-host-und-einstieg.md`
- Wartet auf (ohne Story, nicht blockierend): Bestätigungsstreifen „Neue Welt“ und Menüpunkt „neue Welt“ bei gültiger Welt (Spielstand, Entscheidungs-Oberfläche)
- Unlocks: None

---

## Completion Notes

**Umgesetzt**: `Einstieg` trägt jetzt den Fall des Blatts (`gruendungsfall()`, vor den Signalen gesetzt), `neue_welt_waehlen()` (nur aus Meldung L4 bis L6 mit Knopf `neue_welt`), `neue_welt_bei_bestehender_welt()` (nur Karte mit Welt) und `gruendung_abbrechen()` (zurück zu Meldung oder Karte; nie bei LEER, nach Bestätigung oder nach Schreibfehler). Die Übernahme einer früheren Gründung wird beim Öffnen zurückgesetzt und beim Abbrechen wiederhergestellt, damit eine zweite Gründung übernommen wird. Blatt und Zustand brauchten keine Änderung (Abbrechen links, Signal und Fall gab es aus 009/010).

**Host (erledigt auf Anweisung des Koordinators)**: `src/host/host.gd` `_gruendungsblatt_zeigen` baut das Blatt mit `e.einstieg.gruendungsfall()` statt `Fall.LEER` und verbindet `blatt.abbrechen_getippt` mit `e.einstieg.gruendung_abbrechen`. Der Integrationstest nutzt jetzt das Blatt des Hosts. Offen bleibt, dass kein Bildschirm den Knopf `neue_welt` der Meldung auf `neue_welt_waehlen` legt und kein Menü `neue_welt_bei_bestehender_welt` ruft (Spielstand, Entscheidungs-Oberfläche); der Test ruft beide Methoden direkt.

**Abweichungen/Hinweise**: Die Fall-Namen in der Story-Anweisung (NEUE_WELT, NACH_FEHLER) heißen im Code `BESTEHENDE_WELT` und `LADEN_GESCHEITERT`. Spion auf `gruendung_bestaetigen`: `Host._gruendung_vorgemerkt` bleibt `null`, kein `gruenden_getippt`, kein Beanspruchen und Schreiben im Fake-Adapter. „Lesesicht leer“ ist nicht eigens geprüft (kein Zugriff über das Host-Ergebnis); es folgt daraus, dass bei Laden gescheitert nichts geladen wird (Pipeline-Test identitaet_ladepruefung). Visueller Beleg (Screenshot) für Abbrechen links steht aus: Browser-Lauf macht der Koordinator. Beim Befund-Code des zweiten Laufs (neuere `identitaet`) reicht dem Test eine Meldung L4 bis L6.

**Nachbesserung nach dem Review**
- Streifen-Schutz (BLOCKING): `Host.gruendung_bestaetigen` lehnt ab (mit `push_warning`), solange `Einstieg.gruenden_erlaubt()` falsch ist. Das gilt in den Fällen BESTEHENDE_WELT und LADEN_GESCHEITERT bis `Einstieg.neue_welt_streifen_bestaetigt()`. Den Streifen „Neue Welt“ baut eine spätere Story (Spielstand, Entscheidungs-Oberfläche); sie ruft diese Methode nach „Bestätigen“. Grenze: Tippt der Spieler im Blatt auf „Gründen“, bevor es den Streifen gibt, bleibt das Blatt in „Wird gegründet …“ stehen; im Produkt ist das erst mit dem Auslöser „neue Welt“ erreichbar, den es noch nicht gibt. Der Streifen-Bau muss das Zurückholen des Blatts (Abbrechen im Streifen, GDD AC-13 zweiter Teil) mitbringen. Tests: `test_bestehende_welt_beansprucht_nur_nach_dem_streifen`, `test_laden_gescheitert_beansprucht_nur_nach_dem_streifen`.
- Bekannte Lücke: Nach `bildschirm_gewechselt(MELDUNG)` oder `(KARTE)` macht heute nichts die Meldung oder die Karte sichtbar; der Host entfernt nur das Blatt. Meldung und Karte gehören anderen Epics (Spielstand, Einstieg, Karte).
- `_gruendungsfall` wird nach Übernahme und nach gescheitertem Schreiben auf LEER gesetzt; `gruendungsblatt_oeffnen` setzt LEER, wenn das Blatt nicht schon steht. Kein Abbrechen-Knopf ohne Rückweg.
- `_blatt_weg` wird beim Abbrechen wie `_uebernommen` wiederhergestellt; Test mit TEIL1-Zweig ergänzt.
- AC-3: Zähler `Host.bestaetigungs_aufrufe()` bleibt über Abbrechen unverändert (Test vergleicht gegen den Stand davor).
- Lesesicht (AC-1/AC-20): Das ApiRegister gibt `identitaet_lesen` nur nach der Matrix heraus und ist über das Host-Ergebnis nicht erreichbar; der Test prüft stattdessen, dass der Kernzustand und die Plätze gleich bleiben. Dass die Lesesicht ohne Welt leer ist, belegt `simulationskern_gruendung_gescheitert_test`.
- Screenshot: Szene `?szene=gruendungsblatt&fall=bestehende_welt` bzw. `&fall=laden_gescheitert`; der Browserlauf steht aus (Koordinator).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Gründen über bestehender Welt ohne Streifen-Schutz, Screenshot fehlte); behoben: Host lehnt Gründung in BESTEHENDE_WELT und LADEN_GESCHEITERT ohne neue_welt_streifen_bestaetigt() ab, Fall nach Übernahme zurückgesetzt, _blatt_weg symmetrisch, Aufrufzähler im Host-Test. Screenshots production/qa/evidence/identitaet-011-*.png (Abbrechen links in beiden Fällen, LEER ohne Abbrechen). Eigene Läufe grün: integration identitaet, host, einstieg, unit einstieg. Folgearbeit: Streifen „Neue Welt“ samt Zurückholen des Blatts, Auslöser neue_welt in Meldung und Menü, Karte und Meldung als Bildschirme.
