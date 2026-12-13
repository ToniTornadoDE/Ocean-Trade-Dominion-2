# Story 019: Ersetzen — Ablauf mit neuer Generation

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

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13, §18)
**ADR Decision Summary**: Das Ersetzen beansprucht eine neue Generation, schreibt Platz A und B nacheinander bestätigt und danach in einer Journal-Transaktion das alte Journal löschen und die Einträge des Blocks mit der neuen Generation schreiben; dann lädt das Spiel neu. Beide Plätze tragen die Sicherungszeit des Blocks.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Logik gegen `FakeAdapter`; das Neuladen löst der Host aus, hier endet der Ablauf mit einem Signal.

**Control Manifest Rules (Foundation)**:
- Required: Höchstens eine Platztransaktion ist offen; zwei bestätigte Plätze, dann eine Journal-Transaktion.
- Required: Marke `ersetzen_offen` im Beanspruchen schreiben (nur bei mindestens einem Journal-Eintrag im Block), in der Journal-Transaktion löschen.
- Required: Das Ersetzen übernimmt die Sicherungszeit des Blocks, nicht die der Geräteuhr.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-31, Teil Ablauf; Prüfsummen-Gleichheit und zweite Kern-Instanz in Story 034):*

- [x] **AC-31** GIVEN eine bestätigte Ersetzung bei lokalen Plätzen mit den Nummern 7 und 8, WHEN sie läuft, THEN ist die Reihenfolge im Protokoll: Generation, Platz A bestätigt mit Nummer 9, Platz B bestätigt mit Nummer 10, eine Journal-Transaktion, die das alte Journal löscht und die Einträge des Blocks mit der neuen Generation schreibt, Neuladen.
- [x] **AC-31** (Sicherungszeit) Beide Plätze tragen die Sicherungszeit des Blocks, auch wenn `U` eine andere Zeit zeigt.

---

## Implementation Notes

- Die Marke `ersetzen_offen` ist hier Teil des Ablaufs, ihre Auswertung nach einem Scheitern (Meldung „Einträge fehlen“) liegt in Story 020.
- Die Journal-Einträge des Blocks behalten die Kommandoart als Namen (Befund K1); der Spielstand liest sie nicht um.

---

## Out of Scope

- Story 020: Scheitern nach dem ersten Platz oder in der Journal-Transaktion.
- Story 034: Prüfsumme nach Wiedergabe, zweite Kern-Instanz, offener Journal-Eintrag (AC-33).

---

## Files

- `src/spielstand/ersetzen.gd`
- `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd`
- Adapter-Erweiterung: `src/spielstand/adapter/speicher_adapter.gd`, `fake_adapter.gd`, `idb_adapter.gd`, `idb_bruecke.js`, `adapter_format.gd`; Test angepasst: `tests/unit/spielstand/spielstand_fake_adapter_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_ersetzen_ablauf_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `production/epics/spielstand/story-018-import-vergleich.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-013-journal-kuerzen.md`
- Unlocks: Story 020, 034

---

## Completion Notes

- Umgesetzt als `SpielstandErsetzen` (`ersetzen.gd`): beanspruchen (Marke nur bei Einträgen), Platz A (Nr. 9), Platz B (Nr. 10), `journal_ersetzen`, Signale `ersetzt` und `neu_laden_angefordert`. Sicherungszeit bleibt in den Platz-Bytes des Blocks; Geräteuhr wird nie gelesen.
- **Abweichung zur ADR-0002**: Der Port hatte keine Operation für die Journal-Transaktion (ADR: „außer Beanspruchen genau ein Store“, aber kein Aufruf dafür). Neu: `SpeicherAdapter.journal_ersetzen(auftrag_id, schluessel, werte, generation)`; Fake und IdbAdapter (gebündelte Paare per Base64) umgesetzt, Brücken-Funktion `journal_ersetzen` in `idb_bruecke.js`. ADR-Nachtrag offen.
- Offen: Brücken-JS nur per Textprüfung abgedeckt, kein Lauf im Browser/iPhone. Scheitern auswerten: Story 020.

### Unabhängiges Review und story-done (2026-12-13)
- Review: APPROVED WITH SUGGESTIONS. AC-31 (Reihenfolge, Nummern 9 und 10, Sicherungszeit des Blocks) ist im Integrationstest belegt; Marke nur bei Einträgen, Sperre, laufendes Ersetzen und schon geladener Block sind geprüft.
- Behoben: Magische Versätze in `ersetzen.gd` (`_feld(3..5)`, 8, 24) als benannte Konstanten. Zwei Tests ergänzt: unlesbarer Block-Eintrag endet mit `gescheitert` ohne Journal-Transaktion; `AdapterFormat.paare_buendeln` (Bündelformat, Big Endian).
- ADR-0002: Nachtrag „Freigabe offen“ zu `SpeicherAdapter.journal_ersetzen` am Ende von §18 geschrieben. Entscheidung des Nutzers steht aus.
- Offen (Gerätenachweis): `journal_ersetzen` in `idb_bruecke.js` ist nur per Textprüfung abgedeckt und nicht im Browser oder auf dem iPhone gelaufen (Rollback und Wächter in WebKit). Kein AC hängt daran: AC-31 läuft gegen `FakeAdapter`. Der Lauf bleibt offener Punkt, ein Folge-Beleg gehört zur ADR-Klausel „WebKit-Rollback-Test“.
- Nicht getestet: `woanders_geoeffnet` im Ersetzen-Ablauf und der Wächter in `FakeAdapter.journal_ersetzen`; Scheitern nach dem ersten Platz wertet Story 020.
- story-done: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer (unabhängig).
