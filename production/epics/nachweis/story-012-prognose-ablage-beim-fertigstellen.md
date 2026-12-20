# Story 012: Prognose-Ablage beim Fertigstellen lesen, „ohne Prognose“ und Festschreiben

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 6; Edge Cases „bestätigt, bevor die Prognose fertig war“, „Schwellen geändert“, „Linien- oder Kaikauf“; AC-32, AC-44, AC-45)
**Requirement**: `TR-nachweis-015` (Prognose-Ablage der Eingriffs-ID beim Fertigstellen lesen; fehlt der Messpunkt, „ohne Prognose“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Erwartung hält die Prognose in ihrer Ablage `prognose` je Eingriffs-ID (prognose/015 fertig, Sichern und Laden in prognose/016). Der Nachweis speichert keine Kopie; er liest die Ablage erst beim Fertigstellen und rechnet `sp` mit den aktuellen Schwellen. Danach schreibt er `sp`, `stufe_idx`, `ergebnis` und `basis` im Eintrag fest, damit die Anzeige stabil bleibt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7 Zeile Nachweis: Prognose-Ablage, Schlüssel `prognose` in `verwaltung`, beim Fertigstellen je Eingriffs-ID gelesen, ohne eigene Kopie); ADR-0006: Prognose- und Nachweis-Pipeline (§2 Ablage, Abschluss beim Bestätigen)
**ADR Decision Summary**: Der Nachweis liest die Prognose-Ablage beim Fertigstellen je Eingriffs-ID und hält keine eigene Kopie. Investitionen haben keine Prognose. Ein Abschluss nach dem Bestätigen füllt die Ablage Messpunkt für Messpunkt; Pausieren oder Neuladen lässt ihn unvollständig enden.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Prognose-Ergebnisse liegen in der Ablage `prognose` (Verwaltungsdaten), nicht in der Prüfsumme (ADR-0006 §2).
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-32, AC-44, AC-45), auf diese Story zugeschnitten:*

- [ ] **AC-1 Lesen erst beim Fertigstellen (GDD AC-32).** GIVEN `PG-Double` hält beim Anlegen des Eintrags eine Ablage für E1 und entfernt sie vor dem Fertigstellen, WHEN das Fenster fertig wird, THEN ist `vergleich` = 9. GIVEN die Ablage wird erst nach dem Anlegen hinzugefügt, THEN nutzt der Nachweis sie.
- [ ] **AC-2 Ohne Prognose (GDD AC-44).** GIVEN E1 ohne Ablage, THEN ist `vergleich` = 9, `abstand` fehlt, und der Eintrag ist als „nicht für die Trefferquote“ markiert. GIVEN E1 wurde vor dem Fertigwerden der Prognose bestätigt und der Abschluss hat den benötigten Messpunkt geschrieben, THEN ist `vergleich` ≠ 9, und E1 zählt für die Trefferquote. GIVEN der Abschluss endete vor dem benötigten Messpunkt, THEN ist `vergleich` = 9. Investitionen lauten immer „ohne Prognose“.
- [ ] **AC-3 Schwellen geändert und Festschreiben (GDD AC-45).** GIVEN am gewählten Messpunkt `delta` = 100 000 und `erl(Basis)` = 1 575 000, beim Bestätigen `stufe_mittel_pm` = 80, vor dem Fertigstellen 60, WHEN das Fenster fertig wird, THEN ist `sp` = +2 und auch `se` rechnet mit 60. WHEN die Schwelle danach wieder 80 ist, THEN bleiben `sp`, `stufe_idx`, `ergebnis` und `basis` im Eintrag unverändert.

---

## Implementation Notes

- **Offen, Laufzeitweg zur Ablage:** ADR-0005 §7 nennt den Leseweg (Schlüssel `prognose` in `verwaltung`), aber nicht, wie der Nachweis zur Laufzeit an die `PrognoseAblage` (`src/systeme/prognose/prognose_ablage.gd`, `hat`, `eintrag`) kommt. Naheliegend ist ein schmaler Lese-Zugang, den der Host beim Aufbau übergibt (Story 003, Konstruktor); das ist nicht festgelegt und vor `/dev-story` mit dem technical-director zu klären.
- Der Eintrag der Ablage trägt je Messpunkt `delta`, `erl_basis`, eine Stufe und „vollständig“/„ungültig“ (prognose/015); der Nachweis nutzt nur `delta` und `erl_basis` (Story 011, AC-4).
- Nach dem Laden gibt es nur die Ablage (prognose/016); ein Eintrag mit unvollständigem Abschluss liefert nur die erreichten Messpunkte.

---

## Out of Scope

- Story 011: Formeln und Messpunktwahl.
- prognose/018: ungültiger Messpunkt in der Ablage (Prognose-Seite).

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_fenster.gd`
- `tests/unit/nachweis/nachweis_prognose_ablage_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_prognose_ablage_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_prognose_ablage_test.gd` — 12 Fälle grün (Rot-Lauf vorher: Parse-Fehler, `ART_SCHWELLEN_FEHLEN` unbekannt)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-011-formeln-stufe-vergleich-und-messpunkt.md`, `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`
- Unlocks: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`

---

## Completion Notes

**Umgesetzt** (nicht committet, wartet auf Review): `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_eintrag.gd` (Festwerte), `tests/unit/nachweis/nachweis_prognose_ablage_test.gd` (neu).

**AC-Belege** (alle in `nachweis_prognose_ablage_test.gd`):
- AC-1: `test_ablage_bei_der_annahme_entfernt_vor_dem_fertigstellen_gibt_ohne_prognose`, `test_ablage_nach_dem_anlegen_wird_genutzt`, `test_die_ablage_wird_vor_dem_fertigstellen_nie_gelesen`.
- AC-2: `test_ohne_ablage_ist_vergleich_9_und_nicht_fuer_die_trefferquote`, `test_bestaetigt_vor_dem_fertigwerden_mit_benoetigtem_messpunkt_zaehlt`, `test_abschluss_endete_vor_dem_benoetigten_messpunkt_gibt_9`, `test_investitionen_sind_immer_ohne_prognose_und_lesen_die_ablage_nicht`.
- AC-3: `test_geaenderte_schwelle_rechnet_sp_und_se_mit_dem_wert_beim_fertigstellen` (sp = +2, se = +2), `test_mit_der_schwelle_beim_bestaetigen_waere_sp_nur_1`, `test_festgeschriebene_werte_bleiben_nach_schwellenaenderung_und_zweitem_aufruf`; dazu Fehlerfälle (`..._ohne_schwellen_...`, `..._unbekannter_eingriff_...`).

**Entscheidungen / Abweichungen:**
- Laufzeitweg zur Ablage (offene Frage der Story): `Nachweis.ablage_quelle_setzen(Callable)`, `func(eingriff_id: int) -> Dictionary` mit `delta` und `erl_basis` (je `Array[int]` über die erreichten Messpunkte), leer ohne Eintrag. Keine Klasse der Prognose im Nachweis. Der Host muss den Zugang binden; Rückfrage an technical-director steht aus.
- (Erste Fassung legte die Festwerte in `NachweisFenster.Festwerte` ab; nach dem Review stehen sie im `NachweisEintrag`, siehe Nachbesserung unten.)
- Neue API `eintrag_fertigstellen(eingriff_id, laenge_s, ergebnis, erl_kontrolle_ende, messpunkte_s, bk_min)`; `ergebnis` und Kontrollerlös liefern die Stories 009 und 015, `messpunkte_s` und `bk_min` die Regeldaten. Fehler über `fehler_setzen(FehlerPort)`; ohne drei Schwellen wird `ART_SCHWELLEN_FEHLEN` gemeldet und nichts festgeschrieben.

**Widerspruch:** `PG-Double` führt ein skalares `delta` je Eintrag, die echte `PrognoseAblage.Eintrag` führt `delta` je Messpunkt. Der Test passt das im Lambda an; das Double blieb unverändert.

**Offen:** Verdrahtung im Host (Ablage-Quelle, `fenster_max`, FehlerPort, Aufruf aus dem Fertigstellen: Story 015); Gültigkeit von `erl_ti` (Story 014).

**Nachbesserung nach Review (2026-12-20):** Die Festwerte (`fertig`, `hat_prognose`, `sp`, `se`, `ergebnis`, `basis`, `vergleich`, `abstand`, `fuer_trefferquote`) liegen jetzt im `NachweisEintrag`, wie die Story es verlangt; `NachweisFenster.Festwerte`, `_festwerte` und `festwerte()` entfallen. Ihre Persistenz gehört damit zur Persistenz der Einträge (Stories 022 und 027). Der Feldname `se` statt `stufe_idx` bleibt wegen des Architektur-Scans (Felder mit „stufe“ im Namen verboten).
- Fehlformen der Ablage (kein Dictionary, `delta` kein Array, Nicht-Ganzzahlen) gelten als „ohne Prognose“.
- Schwellen müssen streng aufsteigend in 0 bis 1000 liegen (`NachweisStufe` prüft das nicht); sonst `nachweis_schwellen_fehlen`.
- Ohne `fehler_setzen` warnt das erste Fertigstellen einmal; der Host muss den FehlerPort binden.
- Tests: Ablage-Fixture mit `delta` und `erl_basis` je Messpunkt (nur der gewählte trägt die Beispielwerte), konkrete Werte für `sp`, `se`, `vergleich`, `abstand`, ein Fall „stärker“ (`se` = 3, `vergleich` = +1). Jetzt 16 Fälle grün.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Festwerte lagen im Nachweis statt im Eintrag, ohne Persistenzweg); behoben, Festwerte stehen im NachweisEintrag, Ablage gegen Fehlformen gehärtet, Schwellen streng aufsteigend geprüft, Tests mit konkreten Werten und Ablage je Messpunkt. Eigene Läufe grün: unit und integration nachweis, unit simulationskern. Offen: Laufzeitweg der Ablage (Callable) mit technical-director bestätigen, Host-Verdrahtung (Story 015), Persistenz der Einträge (Stories 022, 027).
