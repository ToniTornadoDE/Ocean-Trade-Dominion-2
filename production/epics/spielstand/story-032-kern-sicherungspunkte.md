# Story 032: Mit dem Kern — Sicherungspunkte (Nachholen, Verstecken)

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-005`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (§6, Sicherungsanstoß beim Verstecken); ADR-0002 §6
**ADR Decision Summary**: Der Host stößt die Sicherung beim Verstecken über `Kern.sichtbarkeit_setzen(false)` an; den Platz schreibt der Kern über `SpeicherPort`. Fristen zählen nur sichtbare Zeit.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern, die Fake-Uhr `U` und die Fake-Sichtbarkeit `V`.

**Control Manifest Rules (Foundation)**:
- Required: Nur der Kern schreibt `zuletzt_aktiv` und den Platz; der Host ruft `SpeicherPort` nicht selbst auf.
- Required: Ein Platz wird nur am Ereignisrand und nur ohne offenen Journal-Eintrag geschrieben.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-17** GIVEN `ST` im Nachholen über 10 · `nachhol_sicherung_s` Wanduhrsekunden, WHEN `U` läuft, THEN gibt es genau 10 Platzschreiben und ein weiteres am Ende des Nachholens.
- [x] **AC-18** GIVEN Live mit sichtbarem Tab, WHEN `V` den Tab versteckt, THEN startet ein zusätzlicher Versuch, und `t_platz_ok` bleibt bis zu seiner Bestätigung unverändert. Bestätigt `FS` ihn, endet „nicht gesichert“, `t_platz_ok` ist gesetzt, und die enthaltenen Journal-Einträge zählen für Regel 9. Bestätigt `FS` ihn nicht, schreibt das Spiel nach dem Wiedersichtbarwerden am ersten Ereignisrand.
  *(Koordinator 2026-12-14 nach Empfehlung: Der Teil „die enthaltenen Journal-Einträge zählen für Regel 9“ braucht das echte Journal am Kern und ist als AC-B1 nach spielstand/033 verschoben; der Rest ist belegt.)*
  *(Offen: belegt sind Versuch, `t_platz_ok` erst nach Bestätigung, Ende von „nicht gesichert“ und der Rand-Platz. Nicht belegt: „die Journal-Einträge zählen für Regel 9“, weil dafür ein echtes Journal am Kern fehlt; gehört zu Story 033.)*
- [x] **AC-B1** (Zusatz des Koordinators) Nach dem Laden ruft `kern.gd` `GruendungAblauf.laden_ausgewertet(ergebnis)`; bei L11 liefert `welt_gruenden` über den echten Kern −1.

---

## Implementation Notes

- `zuletzt_aktiv` und `zielzeit` laufen über `SpeicherPort.klein_schreiben`, aufgerufen vom Kern; diese Story fügt keinen Weg vom Host oder vom Spielstand aus hinzu.

---

## Out of Scope

- Story 011: Formeln.
- Story 012: Schreibablauf.
- Host-Epic: Sichtbarkeits-Callbacks im Browser.

---

## Files

- `src/kern/kern.gd`
- `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd` — must exist and pass

**Status**: [x] Erstellt, 5 Tests grün; Gesamtsuite 1542 Tests, Exit 0

---

## Dependencies

- Depends on: `production/epics/spielstand/story-011-sicherungsformeln.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Story 040

---

## Completion Notes

- `src/kern/kern.gd`: Verstecken schreibt den Platz jetzt über den Ablauf `Laden` (`_nachhol_sichern`), `t_platz_ok_s()` und `platz_nachzusichern()` neu. `t_platz_ok` setzt der Kern erst bei bestätigter Antwort (Port-Signal `geschrieben`, wenn `schreibt()` false ist). Nach unbestätigtem Verstecken bindet der Kern beim Zeigen eine 1-ms-Frist, die am ersten Ereignisrand feuert und danach die Klasse-B-Frist wiederherstellt. Am Ende des Nachholens schreibt der Kern einen Platz (nur mit `nachhol_sicherung_s` >= 1 und ohne offenen Journal-Eintrag). `laden_ausgewertet` wird nach jedem Laden gerufen und bei Anlage des `GruendungAblauf` nachgereicht.
- Test: `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd` (AC-17, AC-18 in zwei Teilen, AC-B1 mit Gegenprobe).
- Offen: Regel-9-Teil von AC-18; Platz am Ende des Nachholens wird bei offenem Journal-Eintrag ausgelassen, nicht nachgeholt; /code-review und /story-done nicht formal gelaufen; Status daher In Progress.
