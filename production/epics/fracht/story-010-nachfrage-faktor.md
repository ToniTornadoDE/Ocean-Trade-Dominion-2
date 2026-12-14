# Story 010: `nachfrage_faktor`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 6; Formulas `nachfrage_faktor`; AC-21 bis AC-24)
**Requirement**: `TR-fracht-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ereignisse (klein) kann über `nachfrage_faktor(hafen, faktor_pm, dauer_s)` den Hafen zeitweise verstärken oder schwächen. Die Story nimmt den Aufruf synchron an, klemmt `faktor_pm` auf 250 bis 3000, hält je Hafen höchstens einen Faktor mit Ende und liefert `auf_eff` und `anz_eff` beim Lesen. Das Ende wird beim Lesen geprüft, es gibt kein Ereignis dafür.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Ereignisse → Fracht `nachfrage_faktor`)
**ADR Decision Summary**: Synchrone Fachaufrufe nur in den Richtungen der Matrix; fehlerhafte Aufrufe lassen den Zustand unverändert und zählen über `fehler_melden`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufruf lässt Zustand und Prüfsumme gleich; F steigt nur über den vorgesehenen Weg
- Forbidden: Ereignis für das Ende des Faktors; `float`
- Guardrail: Ein neuer Faktor ersetzt den alten

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-21** GIVEN Hamburg `aufkommen` 480, `anziehung` 100, alle Wellen 0, WHEN in Sekunde T `nachfrage_faktor(1, faktor_pm, 3600)` kommt, THEN gilt bis T + 3599 die Tabelle (1500 → f 1500, `auf_eff` 720, `anz_eff` 150; 100 → 250, 120, 25; 5000 → 3000, 1440, 300); ab T + 3600 gilt wieder f = 1000, ohne dass dafür ein Ereignis geplant wurde.
- [x] **AC-22** GIVEN Hamburg ohne Faktor, WHEN `nachfrage_faktor` mit `dauer_s` 0, mit `dauer_s` −5 oder für Hafen 99 kommt, THEN wird jeder Aufruf abgelehnt, und die Prüfsumme P ist danach gleich.
- [x] **AC-23** GIVEN Hamburg mit Faktor 1500 bis T + 3600, WHEN in T + 100 `nachfrage_faktor(1, 500, 7200)` kommt, THEN gilt ab T + 100 f = 500 bis T + 7300, danach 1000; der Faktor 1500 wirkt nie wieder.
- [x] **AC-24** GIVEN Hamburg ohne Faktor mit einem `fracht_entsteht` bei T + 5000, WHEN in T + 1000 Faktor 1500 beginnt, THEN bleibt das Ereignis bei T + 5000; dort wird der nächste Abstand mit T = 4200 gezogen.

---

## Implementation Notes

- Die Prüfung läuft wirkungsfrei vor dem Schreiben; `auf_eff = rund_div(aufkommen · f, 1000)`.
- AC-24 wird hier mit einem direkten Aufruf der Abstandsfunktion geprüft; den Ablauf über das echte Ereignis ergänzt Story 012 (Test dort referenziert AC-24).
- Der Aufrufer Ereignisse (klein) kommt aus einem anderen Epic; der Test ruft die API direkt.

---

## Out of Scope

- Epic Ereignisse (klein): der Aufruf von `nachfrage_faktor`
- Story 012: Planung des Folgeereignisses

---

## Files

- `src/systeme/fracht/nachfrage_faktor.gd`
- `tests/unit/fracht/fracht_nachfrage_faktor_test.gd`
- `src/systeme/fracht/fracht.gd` (additiv: `lesesichten_setzen`, Rumpf `nachfrage_faktor`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_nachfrage_faktor_test.gd` — must exist and pass

**Status**: [x] Created, passes (6 Tests)

---

## Dependencies

- Depends on: `production/epics/fracht/story-002-modulgeruest-und-api.md`, `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`

---

## Completion Notes

**Completed**: 2026-12-14. Tests: `tests/unit/fracht/` und `tests/integration/fracht/` 88 Faelle gruen.

- `NachfrageFaktor` (statische Funktionen): `setzen`, `faktor`, `auf_eff`, `anz_eff`. Abgelaufener Eintrag bleibt im Zustand, wirkt aber nicht (Ende beim Lesen).
- Entscheidung: Ablehnung ruft `fehler_melden` nicht auf. ADR-0005 §13 sagt, Ablehnungen von `nachfrage_faktor` gehoeren nicht in E; AC-22 verlangt gleiches P. Die Story-Zusammenfassung ("zaehlen ueber fehler_melden") widerspricht dem.
- Entscheidung: `Fracht` bekam additiv `lesesichten_setzen`; die Zeit kommt aus `LesesichtRegister.laufzeit_s()`. Story 013 muss es in `startzustand_anlegen` und `nach_laden_ableiten` aufrufen (offen).
- Hafen gilt als bekannt, wenn der Zustand Gewichte fuer ihn hat.
- Review: nur Selbstpruefung, kein vollstaendiger /code-review-Lauf.
