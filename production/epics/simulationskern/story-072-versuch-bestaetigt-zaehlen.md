# Story 072: Ein Kontrollversuch zählt erst mit bestätigter Marke

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 4)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26, Edge Case Z.402, AC-37), `design/gdd/nachweis.md` (AC-53 zweiter Teil)
**Requirement**: `TR-nachweis-008` (Neustart ab Zwischenstand höchstens `kontroll_versuche_max` Mal)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein nur im Speicher gezählter Versuch kommt nie auf die Platte, wenn der Kontrollverlauf den Tab abstürzen lässt; `kontroll_versuche_max` begrenzt dann nichts (Kern Edge Case Z.402). Nach ADR-0015 Lücke 4, Regel 3 schreibt `versuch_starten` deshalb die Marke des Versuchs nach `klein` und startet die Rechnung erst nach der Bestätigung. Die Auswertung der Marke beim Laden gehört zu Story 071.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 4, Regel 3; Lücke 2: `kontrolle_gestartet` erst nach der bestätigten Marke); ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Unterbrechungen“); ADR-0001: Simulationskern (Entscheidung 3, Drosselung)
**ADR Decision Summary**: `versuch_starten` zählt den Versuch, schreibt `kontroll_versuch_schreiben(t_z, eingriff_id, versuche)` und startet die Rechnung erst nach `ok`. Scheitert das Schreiben, startet in diesem Bild kein Versuch, und der Zähler wird zurückgesetzt. Ohne angebundenen `SpeicherPort` startet der Versuch sofort wie heute. `kontrolle_gestartet` kommt erst nach der Bestätigung.
**ADR Version**: 2026-12-20 (ADR-0015)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Foundation, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Ein Versuch rechnet erst, wenn die Marke in `klein` bestätigt ist, sobald ein `SpeicherPort` angebunden ist.
- Required: `kontrolle_gestartet` kommt erst nach der bestätigten Versuchsmarke.
- Forbidden: Zurückstellen wegen Drosselung zählt keinen Versuch und schreibt keine Marke.

---

## Acceptance Criteria

- [ ] **AC-1 Erst bestätigen, dann rechnen.** GIVEN eine `KontrollVerwaltung` mit Fake-Speicher und ein fälliger Auftrag, WHEN `versuch_starten` läuft, THEN ruft sie `kontroll_versuch_schreiben(t_z, eingriff_id, versuche)` mit dem neuen Zählerstand; vor der Bestätigung `ok` rechnet kein Kontrollverlauf und kommt kein `kontrolle_gestartet`, nach der Bestätigung beides in dieser Reihenfolge.
- [ ] **AC-2 Gescheitertes Schreiben zählt nicht.** GIVEN der Fake-Speicher meldet für die Marke einen Fehler, THEN startet in diesem Bild kein Versuch, `versuche` steht wieder auf dem Wert davor, und kein `kontrolle_gestartet` kommt. Im nächsten Bild versucht die Verwaltung es mit demselben Zählerstand erneut.
- [ ] **AC-3 Ohne `SpeicherPort` wie heute.** Mit `speicher` = `null` startet der Versuch sofort; `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd` bleibt unverändert grün, und Kern AC-37 gilt weiter.
- [ ] **AC-4 Folge der Marken.** GIVEN ein Kontrollverlauf, der vor seinem Ende dreimal abgebrochen und neu gestartet wird, THEN schreibt die Verwaltung die Marken mit `versuche` 1, 2 und 3, und nach dem dritten Abbruch startet kein vierter Versuch (`kontroll_versuche_max` = 3).
- [ ] **AC-5 Drosselung.** Werden die Kontrollverläufe wegen Drosselung zurückgestellt, schreibt die Verwaltung keine Marke, zählt keinen Versuch und meldet nichts.
- [ ] **AC-6 Verdrahtung im Kern.** Der Kern baut die `KontrollVerwaltung` mit seinem `SpeicherPort`, sobald einer angebunden ist; ein Integrationstest mit echtem Kern und Fake-Speicher zeigt nach einem Eingriff und dem Fensterende genau eine Marke in `klein`.

---

## Implementation Notes

- Signatur `KontrollVerwaltung._init(zwischenstand_max_, kontroll_versuche_max_, nachweis, speicher = null)` aus ADR-0015. Falls Story 071 den Parameter schon eingeführt hat, nutzt diese Story ihn mit.
- Die Rückmeldung des Speichers kommt asynchron über das Signal des `SpeicherPort`; die Verwaltung hält den Auftrag bis dahin im Zustand „Marke ausstehend“, der nicht in `fenster.kontrolle` geschrieben wird.
- Das Ende-zu-Ende-Verhalten „drei Abbrüche mit Neuladen ergeben ‚Versuche erschöpft‘“ prüft nachweis/023 mit Story 071 zusammen.

---

## Out of Scope

- Story 071: Lesen der Marke beim Laden (`versuche` = Maximum aus Platz und Marke).
- spielstand/049: `kontroll_versuch_schreiben` im Fake- und IndexedDB-Adapter.

---

## Files

- `src/kern/kontroll_verwaltung.gd` (`_init`, `versuch_starten`)
- `src/kern/kern.gd` (Verwaltung mit `SpeicherPort` bauen)
- `tests/integration/simulationskern/simulationskern_versuch_marke_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/simulationskern/simulationskern_versuch_marke_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/spielstand/story-049-speicherport-zwischenstaende-und-versuchsmarke.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`
