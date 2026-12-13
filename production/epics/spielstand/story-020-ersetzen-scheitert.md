# Story 020: Ersetzen scheitert — Marke `ersetzen_offen` und „Einträge fehlen“

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§18)
**ADR Decision Summary**: Scheitert das Ersetzen nach dem ersten Platz oder in der Journal-Transaktion, lädt das Spiel neu und meldet danach, dass Einträge fehlen. Die Information überlebt das Neuladen als Marke `ersetzen_offen` im Store `journal`; jedes Beanspruchen liest und löscht sie, und `LadeErgebnis.eintraege_fehlen` trägt sie.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`.

**Control Manifest Rules (Foundation)**:
- Required: Die Marke wird im Beanspruchen geschrieben und in der Journal-Transaktion des Ersetzens gelöscht; Lesen, Kürzen und Export überspringen sie.
- Required: `LadeErgebnis.eintraege_fehlen` ist nur bei L1 gesetzt, wenn die Marke bestand und der gewählte Platz ihre Generation trägt.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-32** GIVEN `FS` bricht die Ersetzung nach dem ersten Platz ab beziehungsweise lässt die Journal-Transaktion scheitern, WHEN ersetzt wird, THEN lädt das Spiel ohne Zutun des Spielers neu; danach gilt der importierte Stand, auch wenn er älter ist, ohne die Einträge des Blocks, und `eintraege_fehlen` ist gesetzt (die sichtbare Meldung prüft Story 039, nicht ihr Wortlaut).
- [x] **AC-32** (Folge) Im ersten Fall überschreibt die nächste Sicherung den alten Platz; ein erneuter Import desselben Blocks bringt die Einträge zurück.

---

## Implementation Notes

- „Lädt ohne Zutun neu“ ist hier ein Signal an den Host; das tatsächliche Neuladen der Seite prüfen die Web-Tests (Story 036, 039).

---

## Out of Scope

- Story 019: erfolgreicher Ablauf.
- Story 039: Anzeige der Meldung „Einträge fehlen“ als Sheet.

---

## Files

- `src/spielstand/ersetzen.gd`
- `src/spielstand/lade_pipeline.gd` (`Ergebnis.eintraege_fehlen()`)
- `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd`
- `tests/support/ersetzen_aufbau.gd`
- `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd` (zwei Erwartungen von 019 auf Neuladen umgestellt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd` — must exist and pass

**Status**: [x] Created, 12 Tests grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-019-ersetzen-ablauf.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`
- Unlocks: Story 034, 039

---

## Completion Notes

**Completed**: 2026-12-13 | Suite: 1350 Tests, 0 Fehler (`bash tools/ci/run-tests.sh`, Exit 0)

- `SpielstandErsetzen._ende` fordert nach `gescheitert` zusätzlich `neu_laden_angefordert`, wenn das Scheitern im zweiten Platz oder in der Journal-Transaktion lag (Reihenfolge: `ersetzt`, dann `neu_laden_angefordert`). Scheitert der erste Platz, bleibt die alte Welt: kein Neuladen. `woanders_geoeffnet` löst nie ein Neuladen aus.
- `LadePipeline.Ergebnis.eintraege_fehlen()` leitet das Merkmal ab (GEWAEHLT, Marke bestand, Platz trägt ihre Generation). Die Marke selbst las die Pipeline schon (`marke_generation`). Das Befüllen von `LadeErgebnis.eintraege_fehlen` ist Sache von Story 030 (Kern-Übernahme); `kern.gd`/`laden.gd` blieben unberührt.
- Zwei Tests aus 019 erwarteten bei Scheitern der Journal-Transaktion bzw. unlesbarem Eintrag kein Neuladen; sie erwarten jetzt eines (AC-32).
- Nachgeholt aus dem Review zu 019: `woanders_geoeffnet` im Ablauf (erster Platz, Journal) und der Wächter in `FakeAdapter.journal_ersetzen`.
- Offen: Anzeige der Meldung (Story 039), Übernahme in `LadeErgebnis` (Story 030), Web-Test des echten Neuladens (Stories 036, 039).

Review 2026-12-13 (lead-programmer, unabhängig): `/code-review` APPROVED WITH SUGGESTIONS, `/story-done` COMPLETE WITH NOTES. Die zwei geänderten Erwartungen aus 019 (Journal-Transaktion scheitert, unlesbarer Block-Eintrag) folgen AC-32 und ADR-0002 §18; Code und Tests stimmen mit dem ADR überein. Hinweis: AC-32 nennt „`eintraege_fehlen` ist gesetzt“; bis Story 030 das Merkmal in `LadeErgebnis` übernimmt, belegt der Test nur `LadePipeline.Ergebnis.eintraege_fehlen()`. Der unlesbare Block-Eintrag ist im GDD-Wortlaut nicht ausdrücklich genannt (nur „Journal-Transaktion scheitert“); der Code behandelt ihn als Scheitern im Schritt Journal.
