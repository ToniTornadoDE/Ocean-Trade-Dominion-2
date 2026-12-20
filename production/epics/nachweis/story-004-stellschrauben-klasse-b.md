# Story 004: Stellschrauben des Nachweises als Klasse B und Übergabe an den Nachweis

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Foundation (Lader, `src/welt/`) mit Host-Verdrahtung; Werte im Besitz des Feature-Systems Nachweis
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Tuning Knobs: `nachweis_fenster_max`, `ursache_min_pm`, `gew_wz_pm`, `gew_wt_pm`, Stufen-Schwellen „gemeinsam mit Prognose, Prognose führt“; Zusammenhänge; AC-59 zweiter Satz, AC-60)
**Requirement**: `TR-nachweis-014` (Nachweis-Stellschrauben in einer Klasse-B-Datei außerhalb der Regeldaten-Version)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Story 001 hat die Schließzeiten des Nachweises als eigene Gruppe in den Lader gebracht. Die übrigen eigenen Stellschrauben des Nachweises stehen noch in keiner Datendatei (`ursache_min_pm`, `gew_wz_pm`, `gew_wt_pm`, `nachweis_fenster_max`). Die Stufen-Schwellen gehören der Prognose (prognose/002, `PrognoseEinstellungen`); der Nachweis liest dieselben Werte und hält keine eigene Kopie. Diese Story bringt die vier Werte in die Stellschrauben-Dateien, prüft sie im Lader und gibt sie beim Aufbau an den Nachweis.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§1 Klasse B, §2 Zahlen als Text, §5 Prüfstufen 4 und 5); ADR-0013: Schließzeiten des Nachweises (Muster der eigenen Gruppe und des Wertobjekts, Abgrenzung)
**ADR Decision Summary**: Klasse-B-Stellschrauben stehen außerhalb der Regeldaten-Version und außerhalb von Abdruck und Prüfsumme; jeder Zahlenwert ist ein JSON-String und läuft durch `Ganzzahl.lesen`. Der Lader prüft je Gruppe: Ein Verstoß in den Vorgaben verhindert den Start (Stufe 4), ein Verstoß in der aktiven Datei lässt nur die betroffene Gruppe auf die Vorgaben zurückfallen (Stufe 5). `NachweisSchliesszeiten` geht nach ADR-0013 nie an den Nachweis.
**ADR Version**: 2026-11-23 (ADR-0004); 2026-12-19 (ADR-0013)

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten nach ADR-0004)
**Engine Notes**: Godot-JSON liest Zahlen als Fließkomma; jeder Eintrag läuft als Text durch `Ganzzahl.lesen`.

**Control Manifest Rules (Foundation)**:
- Required: Jeder Zahlenwert steht als JSON-String und läuft durch `Ganzzahl.lesen` (ADR-0004 §2).
- Required: Prüfung je Gruppe in Stufe 4 und 5; andere Gruppen bleiben unberührt (ADR-0013 §2 als Muster).
- Forbidden: Der Lader ruft kein `FileAccess`; die Texte liest der Host (ADR-0004 Key Interfaces).
- Forbidden: `NachweisSchliesszeiten` geht nie an Kern, Fachsysteme oder den Nachweis (ADR-0013).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (Tuning Knobs, AC-59, AC-60), auf diese Story zugeschnitten:*

- [ ] **AC-1 Daten und Bereiche.** `vorgaben.json` und `stellschrauben.json` führen `ursache_min_pm` "200", `gew_wz_pm` "1000", `gew_wt_pm` "500" und `nachweis_fenster_max` "21". Gültig sind 100 bis 500, 0 bis 2000, 0 bis 2000 und 7 bis 60 (Tuning Knobs, „Sichere Spanne“); die Grenzwerte selbst sind gültig, je ein Wert darunter und darüber nicht. Ein Fehler in den Vorgaben ist ein Stufe-4-Verstoß mit Stufe, Feld und Art, und das Spiel startet nicht.
- [ ] **AC-2 Getrennter Rückfall.** Ein Fehler in der aktiven Datei bei diesen vier Werten ergibt einen Protokolleintrag der Stufe 5; nur diese Gruppe fällt auf die Vorgaben zurück, die Schließzeiten und die Gruppen der Prognose, Brennpunkte und Identität behalten ihre aktiven Werte. Umgekehrt bleibt diese Gruppe aktiv, wenn eine andere Gruppe fällt.
- [ ] **AC-3 Übergabe an den Nachweis.** Der Lader legt die vier Werte als unveränderliches Wertobjekt in den `LadeBefund`; der Host übergibt es zusammen mit den Stufen-Schwellen aus `PrognoseEinstellungen` beim Aufbau an den Nachweis (Story 003). Der Nachweis hat keine eigenen Felder für `stufe_klein_pm`, `stufe_mittel_pm`, `stufe_gross_pm` in seinen Daten, und `NachweisSchliesszeiten` erreicht den Nachweis nicht (Scan).
- [ ] **AC-4 Klasse B bleibt außerhalb (AC-59 zweiter Satz, AC-60).** Die vier Werte gehen weder in `regeldaten_version` noch in Abdruck oder Prüfsumme ein; eine geänderte `stellschrauben.json` des Nachweises verwirft daher keinen Zwischenstand. Aus den Datendateien gelesen gilt `fenster_min_s` = 21 600 < `fenster_max_s` = 172 800, und die drei Stufen-Schwellen steigen streng an.

---

## Implementation Notes

- Vorbild ist Story 001 (`Lader._GRUPPEN`, `_gruppe_pruefen`, `WeltSchema`, `LadeBefund`). Der Gruppenname `&"nachweis"` ist durch die Schließzeiten belegt; ADR-0013 §2 verlangt, dass diese Gruppe für sich zurückfällt. Die vier neuen Werte bekommen deshalb eine eigene Gruppe neben ihr. Ihren Namen und den des Wertobjekts legt `/dev-story` fest; keine ADR nennt einen.
- Die Bereiche in AC-1 sind die „Sichere Spanne“ der GDD-Tabelle Tuning Knobs; keine ADR nennt sie als Prüfgrenzen. Dasselbe Vorgehen hat prognose/002 für die Prognose-Stellschrauben gewählt (Schwellen „außerhalb des sicheren Bereichs“ werden abgelehnt).
- `fenster_min_s` liegt schon in `assets/data/regeldaten/kern_klasse_b.json` (Besitzer der Tabelle ist der Kern, Wert vom Nachweis festgelegt); diese Story verschiebt ihn nicht, sie prüft nur AC-60.
- Für `basis_boden` und `erklaerwert_rang` braucht der Nachweis außerdem `bk_min` und `betriebskosten_tag` je Klasse (Weltdaten), `erloes_grund` und `skala_geld` (Wirtschaft). Das sind Klasse-A-Werte; ihr Weg zum Nachweis ist Teil von Story 013 und Story 010, nicht dieser Story.
- Fixture-Nachzug wie in Story 001: Tests mit eigenen Klasse-B-Texten (`grep -rl "vorgaben.json\|stellschrauben_bm0" tests`).

---

## Out of Scope

- Story 001: Schließzeiten (fertig).
- Story 028: Klasse-A-Wechsel ergibt „Regeln geändert“ (AC-59 erster Satz).

---

## Files

- `assets/data/stellschrauben/vorgaben.json`, `assets/data/stellschrauben/stellschrauben.json`
- `src/welt/lader.gd`, `src/welt/welt_schema.gd`, `src/welt/lade_befund.gd`, neues Wertobjekt unter `src/welt/`
- `src/host/host.gd` (Übergabe an den Nachweis)
- `tests/unit/weltdaten/weltdaten_lader_nachweis_stellschrauben_test.gd` (neu)
- `tests/integration/nachweis/nachweis_stellschrauben_daten_test.gd` (neu)
- Nachzug der Fixtures mit eigenen Klasse-B-Texten, etwa `tests/fixtures/brennpunkte/stellschrauben_bm0.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_nachweis_stellschrauben_test.gd` — must exist and pass
- Integration (AC-3, AC-4): `tests/integration/nachweis/nachweis_stellschrauben_daten_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (unit 10 Fälle, integration 6 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-001-schliesszeiten-klasse-b-und-lader.md`, `production/epics/prognose/story-002-stellschrauben-klasse-b.md`, `production/epics/nachweis/story-003-modulhuelle-port-und-anmeldung.md`
- Unlocks: `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`

## Completion Notes

- Neue Gruppe `nachweis_stellschrauben` (Lader `_GRUPPEN`, `WeltSchema.NACHWEIS_STELLSCHRAUBEN`), Wertobjekt `NachweisStellschrauben` (`src/welt/`), `LadeBefund.nachweis_stellschrauben`.
- `nachweis_fenster_max` ist laut GDD eine Anzahl Fenster (7 bis 60), keine Tage.
- Übergabe: `Nachweis.stellschrauben_setzen(NachweisStellschrauben)` und `schwellen_quelle_setzen(Callable)`; die Quelle ist die Host-Methode `_nachweis_schwellen_lesen` (per `bind(e)`), die die Schwellen je Aufruf frisch aus `PrognoseEinstellungen` liest. Der Nachweis speichert keine Schwellenwerte und nennt keine Prognose-Klasse. Fehlen die Einstellungen, meldet der Host `push_error`.
- Fixtures nachgezogen: `stellschrauben_bm0.json`, `prognose_einstellungen_test.gd`, `identitaet_hausfarben_daten_test.gd`, `weltdaten_lader_nachweis_schliesszeiten_test.gd`.
- Offen: kein Review und kein story-done durch diese Bahn.
- Fehlende `stellschrauben.json`: schon durch `Host._fehlende_pflichtdatei` als Startfehler gemeldet; kein neuer Lader-Eintrag nötig.
- AC-4: Der Abdruck wird nur aus Regeldaten-Abschnitten gerechnet; die Klasse-B-Dateien sind nicht Teil des Bündels. Der Test zeigt gleiche Version und gleiche Abdrücke bei geänderter `stellschrauben.json`.
- Folgearbeit/Frage: AC-59 zweiter Satz (Zwischenstand bleibt bei geänderter Klasse-B-Datei erhalten) ist als Ende-zu-Ende-Fall nicht getestet; das gehört zu Story 028 oder dem Zwischenstand. GDD Z. 567 führt die vier Werte unter „Regeldaten“, obwohl sie Klasse B sind: Einordnung klären (GDD-Eigner).
- Story 013: Die Accessoren `Nachweis.stellschrauben()` und `schwellen_lesen()` werden dort zum ersten Mal genutzt.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Kopie der Prognose-Schwellen im Nachweis, Scan übersah sie, AC-4-Abdrucktest ohne Wirkung); behoben über schwellen_quelle_setzen und geschärfte Tests. Eigene Läufe grün: unit/integration weltdaten, nachweis, host, unit simulationskern (beide Architektur-Scans), unit prognose, identitaet, brennpunkte, integration brennpunkte. Folgearbeit: AC-59 zweiter Satz (Zwischenstand bei geänderter Klasse B), GDD nachweis.md Z. 567 Einordnung Regeldaten gegen Klasse B.
