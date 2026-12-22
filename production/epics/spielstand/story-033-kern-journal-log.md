# Story 033: Mit dem Kern — Journal vor Wirkung, Log und Wiedergabe

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-011`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§2, §3, §9 Schritt 6, §11); daneben ADR-0005 Abschnitt 4 (Kommando-Format)
**ADR Decision Summary**: Ein Journal-Eintrag wird bestätigt, bevor das Spielerkommando wirkt, und wartet nie auf ein laufendes Platzschreiben. Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Nummer; die Nummer gilt nur im Ereignisstrom, der nie gespeichert wird (Befund K1, entschieden 2026-12-12).
**ADR Version**: 2026-12-12 (ADR-0005: 2026-12-11)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern und echte Kommandoarten mindestens eines Fachsystems (etwa `takt_setzen` aus dem Liniennetz); bis dahin Stub-Kommandos mit Namen.

**Control Manifest Rules (Foundation)**:
- Required: Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Kommandoart-Nummer.
- Required: Ändert ein Build das Format einer Kommandoart, liefert das besitzende System eine Kommando-Migration.
- Required: Ein Eintrag wirkt erst ab Schritt 11 der Ladereihenfolge.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-26** *(Teil: Platz mit Log plus Journal; belegt durch `test_ac26_platz_mit_log_plus_journal_gleicht_dem_ununterbrochenen_lauf` und `..._log_voll_...`; das gekürzte Log mit `log_beginn` > 0 ist nach AC-B2 verschoben)* GIVEN ein Platz mit gekürztem Log plus Journal, WHEN neu geladen und weitergerechnet wird, THEN gleicht die Prüfsumme des Simulationszustands dem ununterbrochenen Lauf; in einem Build mit `log_voll` beginnt das Log bei `log_beginn` des Platzes.
- [x] **AC-21** *(`test_ac21_haengender_platz_...`, `test_ac21_onabort_...`)* GIVEN ein `FS`, der Lese-Schreib-Transaktionen mit überlappendem Umfang wie IndexedDB nacheinander startet, und ein Platzschreiben, auf das er nicht antwortet, WHEN `platz_frist_ms` sichtbare Zeit vergeht, THEN gilt „nicht gesichert“, der Kern rechnet weiter, das Protokoll zeigt keine zweite Platztransaktion, und ein Spielerkommando in dieser Zeit wird im Journal bestätigt. Bestätigt `FS` danach die alte Transaktion, endet „nicht gesichert“, und der Platz lädt als gültig; meldet `FS` stattdessen `onabort`, geht der nächste Versuch auf denselben Platz.
- [x] **AC-B1** *(`test_acb1_verstecken_zaehlt_...`; nur für Einträge aus dem geladenen Journal, Live-Kommandos siehe AC-B3)* (Koordinator 2026-12-14 nach Empfehlung, verschoben aus spielstand/032 AC-18) GIVEN Live mit sichtbarem Tab und offenen Journal-Einträgen, WHEN `V` den Tab versteckt und der zusätzliche Platzversuch bestätigt wird, THEN zählen die im Platz enthaltenen Journal-Einträge für Regel 9 (sie gelten als gesichert und werden nicht erneut wiedergegeben).
- [x] *(Journal belegt durch `test_k1_...`; der Log-Teil ist nach spielstand/046 AC-3 verschoben)* Ein Journal und ein Log mit Kommandos tragen die Kommandoart als Namen: ein Test liest den gespeicherten Wertbaum und prüft Text statt Nummer (Quelle: Befund K1; ADR-0002 §3).

- *(AC-B2 verschoben nach spielstand/046 AC-1, Koordinator 2026-12-14)*
- *(AC-B3 verschoben nach spielstand/046 AC-2, Koordinator 2026-12-14)*

---

## Implementation Notes

- Eine spätere Umnummerierung der Kommandoarten darf keinen Spielstand brechen; ein Test mit geänderter Nummernzuordnung bei gleichen Namen lädt denselben Spielstand.
- AC-26 und AC-21 ergänzen Kern AC-41 und AC-75.

---

## Out of Scope

- Story 013: Journal-Logik allein gegen `FakeAdapter`.
- Story 036: AC-21 gegen `IdbAdapter`.

---

## Files

- `tests/integration/spielstand/spielstand_kern_journal_log_test.gd`
- `src/spielstand/journal_leser.gd` (neu: Store-Werte des Journals zu `JournalWiedergabe.Eintrag`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_journal_log_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-013-journal-kuerzen.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`; `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`, `production/epics/simulationskern/story-027-journal-vor-wirkung.md`, `production/epics/simulationskern/story-014-pruefsumme.md`
- Unlocks: Story 036

## Completion Notes

- Stand 2026-12-14: In Progress, weil AC-B2 und AC-B3 offen sind und K1 für das Log noch fehlt.
- `lade_stand_bauen` füllt `log`, `log_ende` und `eintraege` weiterhin nicht; der Test setzt sie selbst (Log aus den gesendeten Kommandos, Einträge über `JournalLeser`). Die Verdrahtung im echten Ladeweg (Journal lesen, Log-Abschnitt) braucht den echten SpeicherPort (Story 036).
- Nachtrag 2026-12-22: Der echte Ladeweg füllt `log` und `log_ende` seit Story 046 und `eintraege` seit Story 051.
