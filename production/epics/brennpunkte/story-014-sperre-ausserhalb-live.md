# Story 014: Bestätigen außerhalb von Live gesperrt: Feld der Lesesicht

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 14; Edge Case „Kern nicht in Live“; AC-26)
**Requirement**: `TR-brennpunkte-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liste und Katalog bleiben in Nachholen, Pausiert und während des Zeitraffers lesbar. Die Lesesicht meldet dann „Bestätigen gesperrt“ mit dem Grund „Netz holt auf“ aus dem Kernzustand (`LesesichtPort.kern_status()`). Ein trotzdem eintreffendes Kommando lehnt der Kern mit `nicht_live` ab. Diese Story liefert nur das Datenfeld; Knopf, „Wird gesichert“, `wartet_auf_sicherung` und `nicht_gesichert` am Sheet baut die Entscheidungs-Oberfläche.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §7); ADR-0007 (§2, §7 EingabeSperre)
**ADR Decision Summary**: Der Kern nimmt Spielerkommandos nur in Live an; Prüfreihenfolge beginnt mit dem Kern-Zustand (`nicht_live`, `wartet_auf_sicherung`). Die Darstellung liest den Kernzustand über Lesesichten und sperrt die Eingabe.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Kommandos und ADR-0007.
- Required: Kernzustand nur über `kern_status()`
- Forbidden: eigener Live-Zustand; Senden

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-26 (Teil Lesesicht)** GIVEN der Kern ist in Nachholen, Pausiert beziehungsweise Zeitraffer, WHEN Liste und Katalog eines Brennpunkts gelesen werden, THEN sind beide lesbar, und die Lesesicht meldet „Bestätigen gesperrt“ mit dem Grund „Netz holt auf“.
- [x] **AC-26 (Teil Kern)** GIVEN der Kern ist nicht in Live, WHEN ein Kandidat trotzdem über `KommandoPort.kommando_pruefen` geprüft wird, THEN lautet der Grund `nicht_live`, und Brennpunkte ruft nie `kommando_senden`.
- [x] GIVEN der Kern ist in Live, WHEN gelesen wird, THEN ist das Feld nicht gesetzt.

---

## Implementation Notes

- Textschlüssel `bm_nicht_live` (UX-Spec `design/ux/brennpunkt.md`); die Lesesicht liefert den Schlüssel, nicht den Satz.
- Zeitraffer gilt als „nicht Live“ nach Zeitraffer, Rückkehr, Logbuch Regel 8; wie der Kern ihn meldet, steht in `simulationskern/story-019`.

---

## Out of Scope

- Knopf, Doppeltipp, „Wird gesichert“, `nicht_gesichert` (AC-27, AC-33 drittes Bild, AC-36): Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd`
- `tests/unit/brennpunkte/brennpunkte_sperre_live_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_sperre_live_test.gd` — must exist and pass

**Status**: [x] Created, passing (5 Tests)

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-006-lesesicht-befunde-je-besitzer.md`, `production/epics/simulationskern/story-019-zustandsmaschine-und-annahmeregeln.md`
- Unlocks: `production/epics/brennpunkte/story-016-integration-massnahme-und-kosten.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-26 Teil Kern gegen das Kern-Double; die echte Ablehnung `nicht_live` belegt simulationskern/story-019)
**Deviations**: Keine zu GDD/ADR. Das Feld ist die Funktion `BrennpunkteLesesicht.bestaetigen_sperre(kern: LesesichtPort) -> StringName` (liefert `bm_nicht_live` oder `&""`), kein Feld an `BrennpunktListe`, weil `lesen` keinen Kernport kennt.
**Test Evidence**: tests/unit/brennpunkte/brennpunkte_sperre_live_test.gd; Gesamtsuite 2817 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt, kein Engine-Helfer)

## Calls beyond the design
- „Nicht Live“ heißt jeder Zustand außer `live` (laden, nachholen, pausiert); Zeitraffer läuft im Kern als Nachholen. · kept 2026-12-15
- Der Sperrgrund ist der Schlüssel `bm_nicht_live`; der Satz kommt aus der UI. · kept 2026-12-15
