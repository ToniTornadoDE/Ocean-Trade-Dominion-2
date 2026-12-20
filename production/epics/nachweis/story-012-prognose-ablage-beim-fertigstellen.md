# Story 012: Prognose-Ablage beim Fertigstellen lesen, „ohne Prognose“ und Festschreiben

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-011-formeln-stufe-vergleich-und-messpunkt.md`, `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`
- Unlocks: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`
