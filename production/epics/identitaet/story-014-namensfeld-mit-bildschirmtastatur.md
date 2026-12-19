# Story 014: Namensfeld mit Bildschirmtastatur und Blatt über der Tastatur

> **Epic**: Reederei-Identität
> **Status**: Blocked — BLOCKED: fehlende Vorarbeit, kein ADR-Grund. `PlattformPort`, `PlattformLage` und der Adapter `WebPlattform` mit eigener HTML-Shell (ADR-0009 §1, §2, §9) haben weder Epic noch Story. Dazu muss der Spike aus Story 013 laufen (TR-identitaet-005 verlangt ihn vor dem Bau).
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag, ohne den Plattform-Adapter)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (UI Requirements Größe und Trefferflächen; Edge Case „Tastatur verdeckt das Blatt“; Game Feel; AC-17)
**Requirement**: `TR-identitaet-005`, `TR-identitaet-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Auf iPhone und Android öffnet ein Tipp aufs Namensfeld die Tastatur mit Großschreibung am Wortanfang und ohne Autokorrektur. Jede Änderung geht als Text an GDScript, die Identität wendet `name_live` an und schreibt das Ergebnis zurück. Bei offener Tastatur rückt das Blatt darüber und folgt ihr ohne eigene Verzögerung; „Reederei gründen“ bleibt sichtbar.

**ADR Governing Implementation**: ADR-0009 §9 (Bildschirmtastatur und Texteingabe), Key Interfaces `PlattformPort` (`texteingabe_oeffnen`, `texteingabe_setzen`, `texteingabe_schliessen`, Signal `texteingabe_geaendert`, `PlattformLage.tastatur_hoehe`); ADR-0011 (`name_live`)
**ADR Decision Summary**: Eine Tastatur erscheint nur für das Namensfeld und „Import als Text“, über ein HTML-Feld des Plattform-Skripts; `html/experimental_virtual_keyboard=false` bleibt. Die Tastaturhöhe kommt aus `visualViewport`.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Verhalten im Browser ungeprüft bis zum Spike; Urteil aus Story 013 übernehmen.

**Control Manifest Rules (Presentation)**:
- Required: Browser-Wissen nur über den Port des Hosts; die Darstellung liest `PlattformLage`.
- Guardrail: Wirkung einer Zeicheneingabe innerhalb von 100 ms.

---

## Acceptance Criteria

- [ ] **AC-1 Tastatur (GDD AC-17).** Auf iPhone und Android öffnet ein Tipp aufs Namensfeld die Tastatur; Umlaute und `’` kommen an, und `name_live` wirkt (unerlaubte Zeichen fallen weg, Zähler stimmt).
- [ ] **AC-2 Über der Tastatur (TR-identitaet-009).** Bei offener Tastatur liegt „Reederei gründen“ vollständig über der Tastatur; das Blatt scrollt bei Bedarf und folgt der Tastatur ohne eigene Verzögerung. Screenshot vom Referenzgerät in `production/qa/evidence/`.
- [ ] **AC-3 Schließen.** Nach dem Schließen des Felds (Bestätigung, Abbrechen oder Tipp außerhalb) ist das HTML-Feld entfernt, und Tasten kommen wieder bei Godot an.

---

## Implementation Notes

- **Eigene Entscheidung beim Anlegen (2026-12-19, zur Prüfung; keine Rückfrage des Skills, nicht vom Nutzer bestätigt):** Status Blocked statt „Ready mit Wartet auf“, weil ohne `PlattformPort` nichts davon gebaut werden kann; der Grund ist fehlende Vorarbeit, kein Proposed-ADR.
- `texteingabe_oeffnen(&"name", vorgabe, rechteck)` mit dem Rechteck des Felds aus Story 009; Rückschreiben über `texteingabe_setzen`.
- Auf dem Desktop bleibt die Eingabe der Szene aus Story 009.

---

## Out of Scope

- `PlattformPort`/`WebPlattform` selbst (ADR-0009 §1, §2): gehört in ein eigenes Epic Web-Plattform-Bündel, das noch nicht angelegt ist.

---

## Files

- `src/anzeige/identitaet/gruendungsblatt.gd` (Anschluss an `PlattformPort`)
- `tests/integration/identitaet/gruendungsblatt_texteingabe_test.gd` (neu, mit Fake-Port)
- `production/qa/evidence/identitaet-014-evidence.md` und Screenshots (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot vom Referenzgerät mit offener Tastatur in `production/qa/evidence/`; Fake-Port-Test `tests/integration/identitaet/gruendungsblatt_texteingabe_test.gd`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-013-spike-p6-texteingabe-im-web.md`, `production/epics/identitaet/story-009-gruendungsblatt-szene.md`
- Wartet auf (ohne Story, blockierend): `PlattformPort` und `WebPlattform` nach ADR-0009 §1, §2, §9
- Unlocks: None
