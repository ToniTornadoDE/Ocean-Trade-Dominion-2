# Story 013: Journal — Einträge anhängen, `log_beginn` und Kürzen

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-011`, `TR-spielstand-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§2, §6, §11); daneben ADR-0008 (`log_voll`)
**ADR Decision Summary**: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt. Ein Eintrag trägt Log-Index, Generation, Länge, Datenprüfsumme und das Kommando als Wertbaum. Einträge entfallen erst, wenn beide Plätze sie enthalten und beide bestätigt sind. Im Spielerbetrieb wird das Log ab `log_beginn` gekürzt, `log_voll` behält es ganz.
**ADR Version**: 2026-12-12 (ADR-0008: 2026-12-07)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein Plattformcode; Schlüssel sind 8 Byte Big Endian.

**Control Manifest Rules (Foundation)**:
- Required: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt, und entfallen erst, wenn beide Plätze sie bestätigt enthalten.
- Required: **Befund K1 (entschieden 2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen (Text, etwa `takt_setzen`), nie als Nummer; die Nummer gilt nur im Ereignisstrom.
- Required: `journal_eintraege_max` (Vorschlag, vorläufig 1024): nur Zähler und Protokoll, nie ablehnen.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-09** GIVEN Zwischenstände mit Start 40 und 95, ein Auftrag mit Start 95 und `log_ende` 130, WHEN `log_beginn` rechnet, THEN ist das Ergebnis 40, und `log` hat 90 Einträge; ohne Zwischenstand und Auftrag ist das Ergebnis 130 und `log` leer; mit `log_voll` ist das Ergebnis 0; die Prüfsumme des Simulationszustands ist in allen drei Fällen gleich.
- [x] **AC-20** GIVEN ein bestätigtes Schreiben des ersten Platzes und ein offenes Schreiben des zweiten, WHEN das zweite scheitert, THEN stehen alle Einträge noch im Journal; erst nach zwei Bestätigungen fehlen die Einträge bis zum Log-Ende.
- [x] Ein Journal-Eintrag trägt die Kommandoart als Namen; ein Test baut einen Eintrag und ein Log mit der Art `takt_setzen` und prüft, dass im Wertbaum der Text steht und keine Nummer (Quelle: Befund K1, ADR-0002 §3).

---

## Implementation Notes

- AC-09 prüft die Gleichheit der Simulations-Prüfsumme über den Stub-Zustand; die echte Kern-`pruefsumme` bleibt im Kern-Test (Story 033).
- Stub-Kommandos mit Namen als Kommandoart liegen in `tests/fixtures/spielstand/`.
- Das Gating der Journal-Einträge (Ablehnung, wenn Spielstand nicht schreibt) prüft der Kern (Story 033).

---

## Out of Scope

- Story 033: Kommando-Ablehnung, Wiedergabe und Log-Prüfsumme gegen den echten Kern (AC-26, AC-21).
- Story 019: Journal beim Ersetzen.

---

## Files

- `src/spielstand/journal.gd` (neu)
- `src/spielstand/auftrags_zaehler.gd` (neu)
- `src/spielstand/platz_schreiber.gd` (additiv: Zähler, `platz_bestaetigt`, `log_ende`)
- `src/spielstand/spielstand.gd` (additiv: `auftraege()`, `journal_bauen()`, `journal()`)
- `tests/fixtures/spielstand/journal_fixture.gd`
- `tests/integration/spielstand/spielstand_journal_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_journal_test.gd` — must exist and pass

**Status**: [x] `spielstand_journal_test.gd`, 16 Tests, grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`, `production/epics/spielstand/story-012-platzschreiben.md`
- Unlocks: Story 016, 019, 033

---

## Completion Notes

**Completed**: 2026-12-13. Selbstprüfung nach /code-review (Kernphasen) und /story-done; kein Skill-Tool-Aufruf.

**Tests je AC**: AC-09 `test_log_beginn_*` (3 Fälle) und `test_pruefsumme_des_stubzustands_ist_in_allen_drei_faellen_gleich`; AC-20 `test_scheitert_der_zweite_platz_bleiben_alle_eintraege`, `test_nach_zwei_bestaetigungen_fehlen_die_eintraege_bis_zum_log_ende`, `test_gescheitertes_kuerzen_wird_beim_naechsten_platz_wiederholt`; K1 `test_eintrag_traegt_die_kommandoart_als_text`, `test_eintrag_im_store_traegt_text_und_log_traegt_text`.

**Festlegung Auftrags-ID des Platzschreibers (DoD S6-05, gilt für Story 020)**:
- Start: 1 (0 = kein Auftrag, -1 = abgelehnt). Grenze 2^31 - 1 (ADR-0002 §3).
- Lebensdauer: ein `AuftragsZaehler` je `Spielstand` (Tab-Sitzung). Ein neu gebauter `PlatzSchreiber` oder `Journal` setzt ihn nicht zurück.
- Grund: alle Aufträge teilen das eine Signal `fertig`; getrennte Zähler vergäben dieselbe ID doppelt.
- `LadePipeline` zählt noch für sich ab 1 (Story 014 ändert die Datei); unkritisch, weil sie vor dem ersten Schreiben endet. `Gruendung` (Story 021) nutzt `spielstand.auftraege()` bereits.

**Eigene Entscheidungen**: Eintragswert = vier int64 LE (Log-Index, Generation, Länge, Prüfsumme über den Wertbaum) + Wertbaum, Kommandoart als `String`. `PlatzSchreiber.schreiben(..., log_ende = -1)` und Signal `platz_bestaetigt(platz, log_ende)` tragen das bestätigte Log-Ende je Platz; gekürzt wird bis `min(ende_a, ende_b)`, ein ungültiger Platz (-1) hält zurück. Nach gescheitertem Kürzen kein Sofort-Wiederholen, erst beim nächsten bestätigten Platz. `journal_eintraege_max` nur als Zähler und Protokoll (ADR §11).

**Offen**: Das Journal-Gating (Ablehnung) und die Wiedergabe liegen bei Story 033. Der Aufrufer (Host/Kern-Anbindung) muss `log_ende` an `PlatzSchreiber.schreiben` übergeben. Suite: nur `spielstand_abschnittsmigration_test.gd` (Story 014, parallel in Arbeit) schlägt fehl; alle anderen grün.

**Unabhängiges Review 2026-12-13 (lead-programmer)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete. Kürzungsregel `min(ende_a, ende_b)` (`journal.gd` `_kuerzen_versuchen`), Grenze `journal_schluessel(ziel - 1, 2^63-1)` inklusiv (FakeAdapter `hex <= grenze`), Schlüssel Big Endian, Eintragswert Little Endian: alle korrekt. Testlücken geschlossen, 3 neue Tests in `spielstand_journal_test.gd`: unterschiedliche Log-Enden (5/3 kürzt bis 3), Grenze mit Generation 2^63-1 und Schlüssel `(ziel, 0)`, Byte-Layout Schlüssel BE und Wert LE. Vorher testeten alle Kürz-Tests gleiche Log-Enden.
Hinweise (ADVISORY, offen): `Journal.Eintrag` hat keine Doc-Kommentare an `ok`, `log_index`, `generation`; `LadePipeline` nutzt weiter einen eigenen Zähler (unkritisch, endet vor dem ersten Schreiben).
