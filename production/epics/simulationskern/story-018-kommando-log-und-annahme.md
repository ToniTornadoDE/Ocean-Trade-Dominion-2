# Story 018: Kommando-Log, wirkungsfreie Prüfung und Annahme

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 bis 14; Edge Cases „Kommandos und Kontrollverläufe“, „Wert verlässt Bereich“)
**Requirement**: `TR-kern-003`, `TR-kern-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jede Änderung von außen ist ein Kommando. Es wird zuerst geprüft (wirkungsfrei, über `kommando_pruefen`); besteht es, merkt der Kern Log-Index, Eingriffs-ID und IDs neuer Stammobjekte vor. Mit der Annahme hängt der Kern das Kommando unverändert an das Log an und erhöht die Zähler. KI-Kommandos stehen ebenfalls im Log. Diese Story baut Log, Prüfung, Vormerkung und Reihenfolge; das Journal vor der Wirkung folgt in Story 027.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 2); Prüfreihenfolge: ADR-0005 §4
**ADR Decision Summary**: Alle Zustandsänderungen von außen laufen über `kommando_pruefen` (wirkungsfrei) und `kommando_senden`. Spieler und KI nutzen dieselbe Schnittstelle; ein abgelehntes Kommando kommt nicht ins Log und verbraucht keinen Log-Index.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kommandos tragen die Art als Namen (`StringName`). **Befund K1 (Commit 99de8804, 2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Nummer; die Nummer (65 536 + Nummer) gilt nur im Ereignisstrom. Der Prüfsummenvergleich vor und nach `kommando_pruefen` hängt an `testbau`.

**Control Manifest Rules (this layer)**:
- Required: `KommandoPort` ist der einzige Weg, der den Simulationszustand ändert; Kommandos haben Phase 255 und Quelle 0
- Required: Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Kommandoart-Nummer
- Forbidden: `kommando_pruefen` mit Wirkung (Zähler, Log, Journal)

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-21** GIVEN zwei Kommandos derselben Sekunde, das zweite abhängig vom ersten, WHEN die Sekunde läuft, THEN sieht das zweite das Ergebnis des ersten, und Folgeereignisse liegen frühestens bei t + 1.
- [x] **AC-57** GIVEN eine Sekunde mit einem KI-Ereignis und einem Spielerkommando, WHEN die Sekunde im Hauptverlauf läuft, THEN liegt der Log-Index des KI-Kommandos vor dem des Spielerkommandos.
- [x] **AC-79** GIVEN Besitzer 2 hat in Bereich 1 die letzte Laufnummer vergeben (`quelle` 25 165 823), WHEN ein Stub-KI-Kommando ein Stammobjekt anlegen würde, THEN gilt: Ist es sonst annehmbar, lehnt der Kern mit `quelle_erschoepft` ab, ohne Log-Eintrag und ohne Objekt, und E bleibt gleich; hat das Zielsystem einen Grund (etwa `kasse_reicht_nicht`), kommt dieser Grund; ein Kommando ohne neues Stammobjekt wird angenommen; ein Spielerkommando aus Bereich 0 ist nicht betroffen.

---

## Implementation Notes

- Feste Ablehnungsreihenfolge laut ADR-0005 §4: Der Grund des Zielsystems hat Vorrang vor `quelle_erschoepft`.
- Bei der Wiedergabe setzt der Kern jeden Zähler auf das Maximum aus seinem Wert und der im Kommando eingetragenen ID plus 1.
- Das Log wird als Wertbaum serialisiert (Story 001); die Kommandoart steht darin als Text (K1). Ein Test legt ein Kommando an, serialisiert das Log und prüft, dass die Art als Name erscheint und keine Nummer.
- Ist der Log-Index erschöpft, wird das Kommando abgelehnt.

---

## Out of Scope

- Story 019: Annahme nach Zustand (Laden, Nachholen, Live, Pausiert)
- Story 027: Journal vor Wirkung, `nicht_gesichert`, `wartet_auf_sicherung`
- Story 033: Kontrollverlauf mit eigenen Log-Indizes

---

## Files

- `src/kern/kommando_log.gd`
- `src/kern/kommando_dienst.gd`
- `tests/unit/simulationskern/simulationskern_kommando_log_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_kommando_log_test.gd` — must exist and pass

**Status**: [x] Created, 12 Tests grün; Suite 654/654, Exit 0

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`, `story-015-besitzer-quelle-und-eingriffs-id.md`, `story-017-terminkalender-und-sekundengrenze.md`
- Unlocks: `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-026-fork-tiefe-kopie.md`, `story-027-journal-vor-wirkung.md`, `story-033-kontrollverlauf-regel-17.md`

---

## Completion Notes

**Completed**: 2026-12-13 (dev-story, code-review und story-done von Hand nach SKILL.md, kein Skill-Tool)

**Dateien**: `src/kern/kommando_log.gd`, `src/kern/kommando_dienst.gd`, `tests/unit/simulationskern/simulationskern_kommando_log_test.gd`.

**AC-Nachweise**: AC-21 `test_zweites_kommando_sieht_das_erste_und_folgeereignisse_liegen_ab_t_plus_1`; AC-57 `test_ki_kommando_liegt_vor_dem_spielerkommando_derselben_sekunde`; AC-79 `test_ki_anlegen_im_erschoepften_bereich_wird_ohne_spur_abgelehnt`, `test_grund_des_zielsystems_hat_vorrang_vor_quelle_erschoepft`, `test_kommando_ohne_neues_stammobjekt_wird_im_erschoepften_bereich_angenommen`, `test_spielerkommando_aus_bereich_0_ist_nicht_betroffen_und_traegt_die_id_ein`. Dazu K1 (Art als Text, Rundlauf über Kodierer und Dekodierer), Wirkungsfreiheit, Wiedergabe-Maximum, Log-Index erschöpft.

**Entscheidungen**: (1) Nutzdaten-Schlüssel als Text: `stammobjekte_neu` (Sender), `neue_quellen` (Kern), `eingriff_anfordern` (Spieler); die ADR nennt keinen Weg, wie ein Kommando neue Stammobjekte meldet. (2) Bereich: Besitzer 1 = Bereich 0, alle anderen Bereich 1. (3) Der Kern arbeitet auf einer Kopie; das Kommando des Aufrufers bleibt unverändert. (4) Zusätzliche Gründe: `besitzer_ungueltig`, `kommandoart_unbekannt`, `eingriff_erschoepft`, `log_erschoepft`, `nicht_planbar`. (5) AC-79 nennt `quelle` 25 165 823; das ist die reservierte Konto-Quelle. Der Test erschöpft Bereich 1 über die letzte vergebbare Laufnummer (2^23-2, quelle 25 165 822).

**Offen**: Kern-Zustandsprüfung (`nicht_live`) Story 019; Journal und `wartet_auf_sicherung`/`nicht_gesichert` Story 027 (Stelle `_journal`); Prüfsummenvergleich unter `testbau` hängt am Kern-Zustand. V10: Besitz-Zähler gehen unter `kern`/`besitz` in die Prüfsumme; der `kern`-Abschnitt wird in dieser Story nicht geschrieben, nur vermerkt. `kern.gd` hält den Dienst noch nicht (Felder `kommandos` usw. fehlen weiterhin).

**Unabhängiges Review 2026-12-13 (lead-programmer)**: Verdikt COMPLETE WITH NOTES, Status bleibt Complete.
- AC-79 nennt `quelle` 25 165 823. Das ist die reservierte Konto-Quelle (ADR-0005 §6: `besitzer·2^23 + 2^23−1`; `Kennungen.letzte_laufnummer` gibt für Bereich 1 `LAUFNUMMER_MAX − 1` zurück). Die letzte vergebbare Quelle von Besitzer 2 ist 25 165 822. Der Test deckt die Absicht des AC mit 25 165 822 ab. **Offen für GDD/ADR (nicht angefasst):** `design/gdd/simulationskern.md` AC-79 muss „25 165 822“ nennen.
- Nutzdaten-Schlüssel `stammobjekte_neu`, `neue_quellen`, `eingriff_anfordern` stehen in keiner ADR und keinem GDD (nur „IDs neuer Stammobjekte in das Kommando eintragen“, Regel 11). Sie sind eine Entscheidung des Umsetzers; Fachsysteme der späteren Stories müssen sie mit denselben Namen senden. **Offen:** Nachtrag in ADR-0001/ADR-0005, sonst driften Wirtschaft/Linien/KI auseinander. Vorläufig behalten.
- Behoben im Review: Doc-Kommentare an `kommando_pruefen` und `kommando_senden`; `_quellen_vormerken` bricht früh ab, wenn der Bereich nicht reicht (vorher bis zu 4 Mio. Schleifendurchläufe bei riesigem `stammobjekte_neu`).
- Advisory, offen: `bool(...)` auf `eingriff_anfordern` und `int(...)` auf `stammobjekte_neu` akzeptieren Text stillschweigend (`"false"` gilt als wahr); Nutzdaten-Typprüfung gehört zum Zielsystem.
