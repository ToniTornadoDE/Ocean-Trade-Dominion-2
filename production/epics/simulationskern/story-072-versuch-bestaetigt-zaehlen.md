# Story 072: Ein Kontrollversuch zählt erst mit bestätigter Marke

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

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
- [ ] **AC-5 Drosselung.** (Die Sperre liegt im `RechenPlaner`, der den Vorlauf bei Drosselung nicht ruft; die Verwaltung prüft Drosselung bewusst nicht.) Werden die Kontrollverläufe wegen Drosselung zurückgestellt, schreibt die Verwaltung keine Marke, zählt keinen Versuch und meldet nichts.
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
- `tests/support/fakes/fake_speicher.gd` (`ausliefern_mit_fehler`, nur ergänzt)
- `src/kern/nachweis_vorlauf.gd` (bricht den Lauf bei ausstehender Marke ab, statt zu kreisen; nicht in der ursprünglichen Liste)
- `tests/integration/simulationskern/simulationskern_versuch_marke_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/simulationskern/simulationskern_versuch_marke_test.gd` — must exist and pass

**Status**: [x] Erstellt, 14 Fälle grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/spielstand/story-049-speicherport-zwischenstaende-und-versuchsmarke.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`

---

## Completion Notes

- Umsetzung: `KontrollVerwaltung._init(..., speicher = null)`; `versuch_starten` schreibt die Marke mit `versuche + 1`, zählt erst bei `ok` (sofort im Schreibaufruf oder über das Signal `geschrieben`), meldet dann `kontrolle_gestartet` und gibt den Verlauf zurück. Ausstehende Marke: `null`, `marke_ausstehend()` fragt sie ab; `versuche` bleibt bis zur Bestätigung unverändert, so landet eine unbestätigte Marke nie in `fenster.kontrolle`.
- Entscheidung: Rückgabe `null` bei ausstehender Marke; `NachweisVorlauf.rechnen` bricht dann ab (sonst Endlosschleife, der Auftrag bleibt offen). Der nächste Lauf versucht es erneut.
- Entscheidung: `kontrolle_gestartet` kommt beim Aushändigen des Verlaufs (nach der Bestätigung, vor der Rechnung). Stürzt der Tab dazwischen, holt Regel 8 (Story 071) den Aufruf nach dem Laden nach.
- Test: `tests/integration/simulationskern/simulationskern_versuch_marke_test.gd` (AC-1 bis AC-6, plus Vorlauf-Fall).
- Review-Nachbesserung: Neuladen mit behaltener Verwaltung ruft `ausstehende_marken_verwerfen()` (in `Kern._besuch_verdrahten`); eine verwaiste Marke wird mit demselben Zählerstand neu geschrieben (idempotent, `versuche` war nie erhöht). Bestätigte, schon gezählte Versuche bleiben. Ersetzte Verwaltungen rufen `trennen()` (Teardown in `kern.gd`). Ob der Speicher nach dem Laden noch auf alte Schreibvorgänge antwortet, habe ich in `src/spielstand` nicht untersucht; der Fix ist davon unabhängig.
- Bekannte Grenze: Eine Marke ohne Antwort blockiert ihren Auftrag (und wegen Reihenfolge im Vorlauf die späteren) bis zum nächsten Neuladen oder zur nächsten Generation. Keine Frist, da keine einfache deterministische Frist bestimmt ist.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (verwaiste Marke nach Neuladen, verzögertes Scheitern, trennen(), Reihenfolge-Belege, Drosselung im Planer dokumentiert); behoben. Volle Suite (suite-10): 4388 Fälle, 1 Fehler in nachweis_modulhuelle_test durch den halbfertigen Stand der Parallelbahn nachweis/006, Nachlauf grün. Grenze: Eine Marke ohne Antwort blockiert bis zur nächsten Besuchsgeneration.
- Nachtrag 2026-12-23 (ADR-0015 Regeln 3 und 4): Die Versuchsmarke ist eine Liste mit einem Satz je Auftrag, höchstens ein Schreibvorgang steht aus. Ein Auftrag, der fertig wird, verlässt die Liste sofort (`KontrollVerwaltung._austragen`), nicht erst beim nächsten Versuch: Sonst endete ein gesunder Vergleich nach drei Neuladen ohne bestätigten Platz als „Versuche erschöpft“. AC-6 gilt für die Zeit bis zum Ende des Verlaufs. Test: `tests/integration/simulationskern/simulationskern_versuchsmarke_liste_test.gd`.
