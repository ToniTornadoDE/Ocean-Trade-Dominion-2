# Story 001: Schließzeiten des Nachweises als Klasse-B-Gruppe im Lader, Wertobjekt und Übergabe durch den Host

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Foundation (Lader, `src/welt/`) mit Host-Verdrahtung; Werte im Besitz des Feature-Systems Nachweis
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-19 (umgesetzt, In Review; angelegt durch technical-director nach Annahme von ADR-0013, Migration Plan Schritt 1 und 3)

## Context

**GDD**: `design/gdd/nachweis.md` (Tuning Knobs: `schliessen_halten_ms`, `schliessen_max_ms`, „Alle Werte sind Klasse B“; Visual/Audio, Tabelle „Schließen der Striche“); Verbraucher `design/gdd/einstieg.md` (Regel 9, „Schließen abwarten“)
**Requirement**: `TR-nachweis-014` (Nachweis-Stellschrauben in einer Klasse-B-Datei außerhalb der Regeldaten-Version); Verbraucher `TR-einstieg-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Einstieg und Karte brauchen die beiden Klasse-B-Werte des Nachweises, aber kein Weg führte bisher zur Darstellung. ADR-0013 legt fest: Die Werte stehen in den Stellschrauben-Dateien, der Lader prüft sie als eigene Gruppe in den Stufen 4 und 5, legt sie als unveränderliches `NachweisSchliesszeiten` in den `LadeBefund`, und der Host reicht das Objekt beim Aufbau an den Einstieg. Diese Story baut genau diesen Datenweg. Die Formel der Wartezeit gehört dem Einstieg (einstieg/009), die Schließ-Folge der Karte deren Epic.

Der getrennte Rückfall je Gruppe besteht im Arbeitsstand schon (`Lader._GRUPPEN`, `_gruppe_pruefen`; Gruppen Brennpunkte, Identität und Prognose aus prognose/002 und identitaet/003). Diese Story fügt eine weitere Gruppe nach diesem Muster hinzu und baut den Rückfall nicht um.

**ADR Governing Implementation**: ADR-0013: Schließzeiten des Nachweises für die Darstellung (Entscheidungen 1 bis 4, Key Interfaces, Implementation Guidelines, V1, V2, V5); ADR-0004 (Klasse B, Zahlen als Text nach §2, Prüfstufen 4 und 5 nach §5, schmaler Leser nach §4)
**ADR Decision Summary**: `schliessen_halten_ms` und `schliessen_max_ms` bleiben Klasse B des Nachweises in `vorgaben.json` und `stellschrauben.json`; `schliessen_max_ms` ist eine Liste aus genau zwei Texten (Index 0 ein Fenster, Index 1 zwei Fenster). Der Lader prüft sie als eigene Gruppe mit `WeltSchema.NACHWEIS_SCHLIESSZEITEN`: Ein Verstoß in den Vorgaben verhindert den Start, ein Verstoß in der aktiven Datei lässt nur diese Gruppe auf die Vorgaben zurückfallen. Das Ergebnis ist `LadeBefund.nachweis_schliesszeiten`, ein unveränderliches `RefCounted` mit nur Gettern. Der Host übergibt es beim Aufbau an den Einstieg (und später an die Karte), nie an Kern, Fachsysteme, Nachweis oder Spielstand und nie über Lesesicht, Snapshot, Zustand oder Prüfsumme.
**ADR Version**: 2026-12-19 (ADR-0013, Accepted 2026-12-19); 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: LOW (ADR-0013 Knowledge Risk LOW; JSON-Zahlen über den eigenen Parser)
**Engine Notes**: Godot-JSON liest Zahlen als Fließkomma; jeder Eintrag läuft als Text durch `Ganzzahl.lesen`. Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Foundation / Presentation)**:
- Required: Die Gruppe Nachweis-Schließzeiten wird in Stufe 4 und 5 je Gruppe angenommen oder abgelehnt; andere Gruppen bleiben unberührt, und umgekehrt (ADR-0013 §2).
- Required: `LadeBefund.nachweis_schliesszeiten` ist ein unveränderliches `NachweisSchliesszeiten`, `null` nur bei `verstoss_a`; der Host reicht es nur an Einstieg und Karte (ADR-0013 §3, §4).
- Required: Jeder Zahlenwert steht als JSON-String und läuft durch `Ganzzahl.lesen` (ADR-0004 §2).
- Forbidden: `NachweisSchliesszeiten` geht nie an Kern, Fachsysteme, Nachweis oder Spielstand und nie in Lesesicht, Snapshot, Zustand, Prüfsumme, Abdruck oder `regeldaten_version` (ADR-0013).
- Forbidden: `einstieg_nachweis_warten_ms` wird kein Datenschlüssel (ADR-0013 §5).
- Forbidden: Der Lader ruft kein `FileAccess`; die Texte liest der Host (ADR-0004 Key Interfaces).

---

## Acceptance Criteria

- [ ] **AC-1 Daten (ADR-0013 §1; Nachweis Tuning Knobs).** `assets/data/stellschrauben/vorgaben.json` und `stellschrauben.json` führen `"schliessen_halten_ms": "400"` und `"schliessen_max_ms": ["1000", "1600"]`. Mit diesen Dateien trägt `LadeBefund.nachweis_schliesszeiten` `halten_ms()` 400, `max_ein_fenster_ms()` 1 000 und `max_zwei_fenster_ms()` 1 600.
- [ ] **AC-2 Vorgaben verletzt, Stufe 4 (ADR-0013 V1).** Jeder dieser Fehler in den Vorgaben ist ein Stufe-4-Verstoß, und das Spiel startet nicht: `schliessen_halten_ms` fehlt, ist keine Ganzzahl nach der Grammatik oder liegt außerhalb 250 bis 600; `schliessen_max_ms` fehlt, hat nicht genau zwei Einträge, ein Eintrag ist keine Ganzzahl, Index 0 liegt außerhalb 700 bis 1 600 oder Index 1 außerhalb 1 200 bis 2 400; Index 1 ist kleiner als Index 0. Der Verstoß nennt Stufe, Feld und Art. Grenzwerte 250, 600, 700, 1 600, 1 200 und 2 400 sind gültig; 249, 601, 699, 1 601, 1 199 und 2 401 nicht.
- [ ] **AC-3 Aktive Datei verletzt, Stufe 5 (ADR-0013 V2).** Trägt `stellschrauben.json` einen der Fehler aus AC-2 in der Gruppe Nachweis-Schließzeiten, aber gültige Werte der anderen Gruppen, entsteht ein Protokolleintrag der Stufe 5; `nachweis_schliesszeiten` trägt die Vorgaben, `brennpunkte_regeln`, `identitaet_stellschrauben` und `prognose_einstellungen` tragen die aktiven Werte, und das Spiel startet. Umgekehrt: Ist eine andere Gruppe fehlerhaft und die Gruppe Nachweis-Schließzeiten gültig, trägt `nachweis_schliesszeiten` die aktiven Werte.
- [ ] **AC-4 Wertobjekt (ADR-0013 §3, Key Interfaces).** `NachweisSchliesszeiten` (`src/welt/nachweis_schliesszeiten.gd`) ist ein `RefCounted` mit `_init(p_halten_ms, p_max_ein_fenster_ms, p_max_zwei_fenster_ms)` und nur den Gettern `halten_ms()`, `max_ein_fenster_ms()`, `max_zwei_fenster_ms()`; es hat keine Setter, keine weiteren öffentlichen Methoden und kennt keine Regel des Einstiegs oder der Karte. `LadeBefund.nachweis_schliesszeiten` ist nur bei `verstoss_a` `null`.
- [ ] **AC-5 Host reicht weiter (ADR-0013 §4).** Der Host übergibt `LadeBefund.nachweis_schliesszeiten` beim Aufbau an den Einstieg (`src/anzeige/einstieg/einstieg.gd`, Eingang beim Aufbau; einstieg/009 reicht es an `teil2_bedingung.gd` weiter). Ein Integrationstest prüft, dass der Einstieg nach dem Produktionsstart dasselbe Objekt hält, das der Lader gebaut hat.
- [ ] **AC-6 Scan (ADR-0013 V5, Teil Lader und Host).** `NachweisSchliesszeiten` kommt in `src/kern/` und `src/systeme/` nicht vor; `stellschrauben.json` und `vorgaben.json` werden außerhalb von `src/host/` nicht gelesen; `schliessen_halten_ms` und `schliessen_max_ms` erscheinen in keiner Lesesicht und in keinem Abschnitt des Zustands.

---

## Implementation Notes

*Aus ADR-0013 Entscheidungen 1 bis 4 und dem Arbeitsstand des Laders:*

- Neue Gruppe in `Lader._GRUPPEN` mit eigener Schema-Tabelle `WeltSchema.NACHWEIS_SCHLIESSZEITEN` (Bereiche wie in AC-2). Vorbild für das Listenfeld ist `_prognose_pruefen` mit `messpunkte_s` (Liste aus Texten, jeder Eintrag einzeln durch `Ganzzahl.lesen`); die bisherige Skalarprüfung in `_gruppe_pruefen` kennt keine Liste.
- Reihenfolge innerhalb der Gruppe wie bei den anderen Gruppen: Felder, Grammatik, Bereiche, dann die Querbedingung Index 1 ≥ Index 0.
- Unbekannte Schlüssel einer anderen Gruppe stören die Prüfung nicht; der Lader prüft je Gruppe nur deren Pflichtfelder.
- Die beiden neuen Pflichtfelder brechen jede Fixture, die eigene Vorgaben oder Stellschrauben baut. Nachzug wie in prognose/002, mindestens `tests/fixtures/brennpunkte/stellschrauben_bm0.json` und die Tests, die eigene Klasse-B-Texte bauen (siehe Files).
- Die Wartezeit des Einstiegs (`einstieg_nachweis_warten_ms`) ist nicht Teil dieser Story und bekommt keinen Datenschlüssel; sie rechnet einstieg/009.
- `src/welt/lader.gd`, `welt_schema.gd`, `lade_befund.gd` und `src/host/` werden zur Zeit von anderen Bahnen geändert (prognose/002, identitaet/003). Diese Story setzt auf deren Stand auf.

---

## Out of Scope

- einstieg/009: Formel `warten_ms` und Startbedingung von Teil 2.
- Schließ-Folge auf der Karte (Epic Karte und Netzdarstellung, noch ohne Stories).
- Zeitraffer, Rückkehr, Logbuch: nur bei Bedarf einer ihrer Stories, über dasselbe Objekt.
- Klarstellung im GDD Einstieg Regel 9 („aus der Regeldatei von Nachweis“) und Vermerk in `design/registry/entities.yaml`; das sind Design-Dokumente.

---

## Files

- `assets/data/stellschrauben/vorgaben.json`, `assets/data/stellschrauben/stellschrauben.json`
- `src/welt/nachweis_schliesszeiten.gd` (neu)
- `src/welt/lader.gd`, `src/welt/welt_schema.gd`, `src/welt/lade_befund.gd`
- `src/host/host.gd` (Übergabe an den Einstieg beim Aufbau)
- `src/anzeige/einstieg/einstieg.gd` (Eingang beim Aufbau)
- `tests/unit/weltdaten/weltdaten_lader_nachweis_schliesszeiten_test.gd` (neu), `tests/integration/weltdaten/weltdaten_nachweis_schliesszeiten_daten_test.gd` (neu)
- `tests/integration/host/host_nachweis_schliesszeiten_test.gd` (neu)
- Nachzug der Fixtures und Tests mit eigenen Klasse-B-Texten: `tests/fixtures/brennpunkte/stellschrauben_bm0.json`, `tests/integration/host/host_klasse_b_test.gd`, `tests/integration/host/host_spielstart_test.gd`, `tests/integration/prognose/prognose_einstellungen_daten_test.gd`, `tests/integration/identitaet/identitaet_hausfarben_daten_integration_test.gd`, `tests/unit/brennpunkte/brennpunkte_regeln_test.gd`, `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd` und weitere Treffer von `grep -rl "vorgaben.json\|stellschrauben_bm0" tests`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_nachweis_schliesszeiten_test.gd` — must exist and pass
- Integration (AC-5): `tests/integration/host/host_nachweis_schliesszeiten_test.gd` — must exist and pass

**Status**: [x] Created: `tests/unit/weltdaten/weltdaten_lader_nachweis_schliesszeiten_test.gd` (16 Tests, ohne Datei-I/O), `tests/integration/weltdaten/weltdaten_nachweis_schliesszeiten_daten_test.gd` (4 Tests: echte Dateien AC-1, Scans AC-6), `tests/integration/host/host_nachweis_schliesszeiten_test.gd` (1 Test)

---

## Dependencies

- Depends on: `production/epics/prognose/story-002-stellschrauben-klasse-b.md`, `production/epics/identitaet/story-003-hausfarben-daten-und-name-max.md`
- Unlocks: `production/epics/einstieg/story-009-startbedingung-teil-2.md`; Schließ-Folge der Karte (noch ohne Story)

---

## Completion Notes (Umsetzung, Stand In Review)

- Umgesetzt: neue Gruppe `&"nachweis"` in `Lader._GRUPPEN` (`_nachweis_pruefen` für die Liste), `WeltSchema.NACHWEIS_SCHLIESSZEITEN` samt Listenbereichen und `INV_SCHLIESSEN_MAX`, `NachweisSchliesszeiten`, `LadeBefund.nachweis_schliesszeiten`, `Einstieg.nachweis_schliesszeiten` (Host setzt es beim Bau des Einstiegs), Daten in beiden Dateien und in `stellschrauben_bm0.json`.
- Art der Verstöße: Anzahl falsch oder keine Liste: `bereich`; Eintrag keine Ganzzahl: `nicht_ganzzahlig`; Eintrag außerhalb: `bereich`; Index 1 < Index 0: `invariante` mit Name `schliessen_max_zwei>=ein`. Index 1 = Index 0 ist gültig.
- Kein weiterer Fixture-Nachzug nötig: Die übrigen Tests lesen die echten Dateien oder prognose-eigene Texte.
- Nachzug der Fixtures: `tests/fixtures/brennpunkte/stellschrauben_bm0.json`, `tests/unit/identitaet/identitaet_hausfarben_daten_test.gd`, `tests/unit/prognose/prognose_einstellungen_test.gd` (eigene Klasse-B-Texte).
- Suite nach der Umsetzung: 3898 Fälle; die zwei eigenen Rotstände (siehe Nachzug) sind behoben, offen bleiben zwei fremde (parallele Bahnen: `weltdaten_leser_test`, `prognose_wartet_rueckfall_test`).
- Review-Nachzug: Datei-I/O und Scans in die Integrationsdatei verschoben (Scans auch auf `.tscn`, `.tres`, `.cfg`; Kommentarzeilen zählen beim Dateinamen-Scan nicht); `Lader._klasse_b` nutzt benannte Gruppen-Indizes `_G_*`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Datei-I/O im Unit-Test, Scans nur über .gd); behoben durch Integrationsdatei, Scans über .tscn/.tres/.cfg und benannte Gruppen-Indizes. Volle Suite vor dem Commit grün: 3962 Fälle, 0 Fehler, 0 Failures.
