# Story 011: Hafenwahl, Linie anlegen, Verweis „Kai bauen“ und Nach dem Schiffskauf

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 8 Investieren-Blatt, Linie anlegen, Nach dem Schiffskauf; Regel 19 Hafenwahl; AC-23, AC-33, AC-34)
**Requirement**: `TR-oberflaeche-009` (Häfen nur über die Karte), `TR-oberflaeche-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Häfen wählt der Spieler nur auf der Karte: in „Linie anlegen“ (2 bis 4 Häfen in Reihenfolge), im Kaikauf (ein Hafen) und bei der Region (nur zeigen). Die Oberfläche hält die Folge, prüft mit `kauf_vorpruefen` und ruft die Karte mit der jeweiligen Hafenwahl-Form. Verweise aus Brennpunkten öffnen das Investieren-Blatt als Ebene 2; ein angenommenes `schiff_kaufen` führt zu „Nach dem Schiffskauf“.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Ruf-Schnittstellen, §2); ADR-0009: Web-Plattform-Bündel (§9 keine Tastatur)
**ADR Decision Summary**: Die Karte meldet nur Treffer; die EO wertet sie in der Hafenwahl und ruft „Hafenwahl“ mit Folge, „ein Hafen“ oder „nur zeigen“. Käufe prüft die EO mit `kauf_vorpruefen` (wirkungsfrei). Keine Bildschirmtastatur außer „Import als Text“ und Namensfeld.
**ADR Version**: ADR-0007 2026-12-11; ADR-0009 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: `kauf_vorpruefen` vor jedem Kauf; Kommandos nur über `KommandoPort`.
- Forbidden: Texteingabe für Häfen oder Beträge.
- Guardrail: Hafenwahl-Sheet 240 dp hoch (Beleg in Story 024).

---

## Acceptance Criteria

- [x] **AC-23** (Regel 19) **GIVEN** Linie anlegen mit wählbaren Häfen Hamburg, Rotterdam, New York, Dakar und nicht erschlossenem Savannah, **WHEN** Hamburg, New York, Savannah, Dakar, Rotterdam und noch einmal New York gemeldet werden, **THEN** erhält `FAKE_KARTE` Hafenwahl-Rufe mit den Folgen [Hamburg], [Hamburg, New York], unverändert mit Satz „Dieser Hafen ist noch nicht erschlossen.“, [Hamburg, New York, Dakar], [Hamburg, New York, Dakar, Rotterdam], [Hamburg, Dakar, Rotterdam]; „Weiter: Takt wählen“ ist ab 2 Häfen frei. Ein fünfter wählbarer Hafen bei 4 gewählten lässt die Auswahl unverändert und ergibt „Eine Linie braucht 2 bis 4 Häfen.“ (IV13). **GIVEN** Kontor → Investieren → Kai kaufen, Hamburg mit 4 Kais, **WHEN** der Eintrag getippt wird, **THEN** erhält `FAKE_KARTE` „Hafenwahl, ein Hafen“ mit Hamburg hohl; ein Treffer Rotterdam wählt Rotterdam, ein Treffer Dakar ersetzt die Wahl, ein Treffer Hamburg ändert nichts, und „Weiter“ öffnet den Bestätigungsstreifen für Dakar (IV10). **GIVEN** „Direkte Linie planen“ aus `BM_R`, **WHEN** `FAKE_KARTE` „Brennpunkt Rotterdam (Hafen)“ meldet, **THEN** wird Rotterdam herausgenommen und beim nächsten solchen Treffer wieder angehängt; ein Treffer „leer“ oder „Brennpunkt an Linie“ ändert nichts und schließt nichts. **GIVEN** Investieren mit „Nächste Region: Westafrika“, **WHEN** der Eintrag getippt wird, **THEN** erhält `FAKE_KARTE` „Hafenwahl, nur zeigen“ mit den Häfen der Region, und jeder Treffer bleibt ohne Wirkung, bis „Abbrechen“ oder „Kaufen“.
- [x] **AC-33** (Investitionen, Verweis) **GIVEN** `BM_R` und `kai_kaufen` annehmbar, **WHEN** „Kai bauen ›“ getippt wird, **THEN** öffnet das Investieren-Blatt als Ebene 2 mit dem Kai-Eintrag für Rotterdam und offenem Bestätigungsstreifen; nach „Kaufen“ und Annahme steht der Brennpunkt weiter in der Liste.
- [x] **AC-34** (Investitionen UI-4) **GIVEN** ein angenommenes `schiff_kaufen`, **WHEN** die Antwort kommt, **THEN** ersetzt „Nach dem Schiffskauf“ die Ebene 2, bietet `schiffszahl_setzen` mit Prognose-Zeile an, und „Später“ schließt ohne Kommando.

---

## Implementation Notes

- Hafenwahl als Zustand des Investieren-Blatts (kein eigenes Sheet, Regel 5); drei Formen: Folge, ein Hafen, nur zeigen.
- Wählbar und erschlossen aus der Lesesicht von Investitionen; Sätze aus deren Schlüsseln.
- AC-33 läuft gegen `FAKE_KERN` mit echter Lesesicht-Form von Investitionen (`FAKE_LS`); der echte Kauf ist im Investitionen-Epic geprüft.
- „Nach dem Schiffskauf“ liefert 1 Kandidaten an die Prognose (Story 007).

---

## Out of Scope

- Story 009: Bestätigungsstreifen selbst
- Story 024: Beleg `eo-hafenwahl.png` (AC-38) und Investitionen AC-36, AC-37
- Epic Karte: Zeichnen der Hafenwahl (karte/story-012)

---

## Files

- `src/anzeige/oberflaeche/investieren_blatt.gd` (neu), `src/anzeige/oberflaeche/hafenwahl.gd` (neu)
- `tests/integration/entscheidungs_oberflaeche/hafenwahl_und_kauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/hafenwahl_und_kauf_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-009-bestaetigungsstreifen-und-folgen.md`, `production/epics/entscheidung/story-007-prognose-steuerung-und-zeile.md`
- Unlocks: `production/epics/entscheidung/story-024-beleg-bogen-hafenwahl-kaeufe.md`


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: AC-23, AC-33, AC-34 mit Integrationstest
**Deviations**: ADVISORY: `Karte.hafenwahl(haefen)` kennt keine Form („ein Hafen“, „nur zeigen“) und keine Hohl-Liste; Notlösung `Hafenwahl.karten_ruf_zu`, Erweiterung bei der Karte-Session angefragt (karte/012). Einhängen in `oberflaeche.gd` offen (`_auf_treffer`-Zweig, `nimmt_treffer()`, öffentliches `ebene_ersetzen`), Quellen vom Host (Story 023). Schritt „Takt wählen“ und `linie_kaufen` nicht gebaut (Folgearbeit, GDD Regel 19). Sheet-Höhe 240 dp und Screenshot `eo-hafenwahl.png` in Story 024.
**Test Evidence**: `tests/integration/entscheidungs_oberflaeche/hafenwahl_und_kauf_test.gd`, 11 Fälle grün; EO-Gesamtlauf 273 grün (2026-12-21)
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- Jeder gewertete Hafentreffer ruft die Karte erneut, auch bei gleicher Folge · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Bei „ein Hafen“ kein Ruf für nicht wählbaren Hafen · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- „Später“ schließt nur Ebene 2 · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Wechsel zu „Nach dem Schiffskauf“ über `Bestaetigungsstreifen.beendet` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Grenzen 2–4 Häfen als Parameter aus Regeldaten; hohl/wählbar kommt fertig herein · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Test setzt `BesitzerSicht._erschlossene_haefen` direkt · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)

## Nachtrag 2026-12-22 (Review vor dem Push)
- Nachgezogen: „Neue Linie“ mit Kopf, „Weiter: Takt wählen“, Takt-Schritt (Schiffsbedarf, „Frei: … · fehlt …“), Streifen und `linie_kaufen` mit Eingriffs-ID; nach einer Ablehnung führt der linke Knopf zu den Häfen. Test am Produktionshost: `tests/integration/host/host_oberflaeche_linienkauf_test.gd`.
- Offen: Zeile „Gekauft: …“ mit Kerbe nach der Annahme (IZ1 A, `investieren.md`).
- Offen: Linien-Vorschau (etwa 94 dp, nur lesen) und Ringe an den Stufen-Chips im Takt-Schritt.
- Offen: Nachweis-Zeile („Nachweis: ja“ / „Ohne eigenen Nachweis“) und Nachweis-Warnung N18 im Streifen von `linie_kaufen` und `kai_kaufen`; in der Produktion gibt es dafür keine Quelle.
- Offen: erneutes Senden mit dem neuen Preis nach `preis_abweichend` (IV-6, Investitionen AC-27). Die Preise sind heute fest, der Fall tritt nicht ein.
- Erledigt 2026-12-22: Alle Eingriffe der Oberfläche, auch „Kai kaufen“, fordern ihre Eingriffs-ID in `KommandoWeg` an (GDD Nachweis Regel 1).
- Die offenen Punkte übernimmt [Story 031](story-031-liste-ebene-2-und-nach-dem-kauf.md).

## Nachtrag 2026-12-22 (Schiffskauf im Kontor)
- Nachgezogen: je Schiffsklasse ein Eintrag mit Preis und „fehlen N“, Hafenwahl mit einem Hafen, Streifen mit „Hafen: X · ändern ›“ und Sperre ohne Deckung (IV-2, IV-5), „Nach dem Schiffskauf“ mit Linienliste, einem Feld und Prognose-Zeile, „Maßnahme gesetzt“ und „Fertig“ (IV-10, IZ2 A), ohne eigene Linie „Neue Linie ›“ (IZ3 A).
- Tests: `tests/integration/host/host_oberflaeche_schiffskauf_test.gd` (Kontor bis Schiff auf der Linie), `tests/unit/entscheidungs_oberflaeche/schiffskauf_knoten_test.gd`; im Web-Bau der Tipplauf-Teil `kauf`. Bild: `production/qa/evidence/eo-schiffskauf-ablauf-2026-12-22.png`.
- Annahmen: „Nähe“ der Linien ist die kürzeste Entfernung vom Hafen des Schiffs zu einem Hafen der Linie. Wortlaute „Neuer {klasse}“ und „Frei auf Reede in {hafen} · kostet Betrieb“, weil IV-OQ-2 keinen festlegt.
- Offen: Kopf des Blatts mit Kasse und Netzstil, Preise an „Neue Linie“, „Kai kaufen“ und „Nächste Region“, V-Kerbe am gesetzten Feld, `zeile_h` 80 auf schmalen Bildern (K10).

## Nachtrag 2026-12-22 (Verweise im Brennpunkt-Sheet)
- Nachgezogen: Verweis-Knopf links in der Knopfzeile („Kai bauen ›“, „Schiff kaufen ›“, bei mehreren „Investieren ›“), Verweis-Einträge mit zitierter Raute über der Liste, „Direkte Linie planen“ mit dem Hafen des Brennpunkts als Hafen 1, „Größere Klasse“ als Hochseefrachter; „Hier hilft gerade keine Maßnahme.“ ohne annehmbaren Eintrag (17 Regel 8, Formel `bedien_h`, Edge Cases).
- Tests: `brennpunkte_kandidaten_test.gd`, `schiffskauf_knoten_test.gd`, `brennpunkt_sheet_eingehaengt_test.gd`. Bild aus dem Web-Bau mit eingesetzten Brennpunkten: `production/qa/evidence/eo-brennpunkt-verweise-2026-12-22.png`.
- Ungeklärt, vorläufig gelöst: Die Specs nennen für „Schiff kaufen ›“ keine Schiffsklasse. Der Verweis öffnet darum die Liste statt des Streifens; der Hafen des Brennpunkts gilt als bekannt, nach der Wahl der Klasse steht gleich der Streifen. Steht „Schiff kaufen“ neben anderen Verweisen, hat es keinen eigenen Eintrag.
- Ungeklärt, vorläufig gelöst: Eine Linie aus dem Takt hat keinen Hafen; dort fragt die Hafenwahl.
- Offen: Umriss-Form des Verweis-Knopfs (`brennpunkt.md`), „‹ Zurück“ auf Ebene 2 (Story 031), gesperrte Maßnahmen als Feld mit „Kein freies Schiff“ (K6).
