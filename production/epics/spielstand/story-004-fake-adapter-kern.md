# Story 004: SpeicherAdapter-Schnittstelle und FakeAdapter (Stores, Wächter, Marke, Protokoll)

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001` (Fake-Speicher mit gleicher Schnittstelle), `TR-spielstand-007` (Wächter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§1, §2, §4, §14); ADR-0008 (Fake-Speicher als Testmittel)
**ADR Decision Summary**: `SpeicherAdapter` ist die interne Schnittstelle zum rohen Speicher mit zwei Implementierungen. `FakeAdapter` hält die drei Stores im Speicher, führt ein Protokoll aller Transaktionen und bildet Wächter und die Marke `ersetzen_offen` nach.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) für `SpeicherAdapter`; Überschreibungen mit typisierter Rückgabe brauchen ein explizites `return` (4.7).

**Control Manifest Rules (Foundation)**:
- Required: Jede Spielstand-Logik ist gegen `FakeAdapter` testbar; `IdbAdapter` enthält nur Übersetzung.
- Required: Außer dem Beanspruchen umfasst jede Transaktion genau einen Store; der Wächter wird in derselben Transaktion gelesen und verglichen.
- Forbidden: `user://`, `FileAccess` und `localStorage` für den Spielstand.

---

## Acceptance Criteria

*Quelle: ADR-0002 §14 und Key Interfaces; das GDD nennt `FS` nur als Fixture (Acceptance Criteria, Kopf). Keine neuen Kriterien erfunden.*

- [x] `SpeicherAdapter` hat genau die Signale und Funktionen aus ADR-0002 Key Interfaces (`fertig`, `beanspruchen`, `schreiben`, `loeschen_bis`, `lesen_alle`); `FakeAdapter` setzt sie um.
- [x] Die drei Stores `klein`, `journal`, `plaetze` liegen im Speicher; Journal-Schlüssel sind 8 Byte Big Endian aus Log-Index und Generation, Text-Schlüssel `waechter` und `ersetzen_offen` stehen vor allen Einträgen und werden von `lesen_alle` für das Journal getrennt geliefert.
- [x] `beanspruchen` erhöht die Generation um 1, schreibt Generationseintrag und beide Wächterkopien in einer Transaktion über drei Stores, liest und löscht die Marke `ersetzen_offen`, schreibt sie bei `ersetzen_marke` mit der neuen Generation.
- [x] Ein `schreiben` oder `loeschen_bis` mit kleinerer Generation als der Wächter bricht ohne Schreiben ab und meldet `woanders_geoeffnet`.
- [x] Das Protokoll nennt je Transaktion Store, Art und Ausgang, und ist nach Test auslesbar.

---

## Implementation Notes

- ADR-0002 §14: `FakeAdapter` ist auch Golden-Run- und CI-Speicher; er muss ohne Szenenbaum laufen (`RefCounted`).
- Die Einreihung nach W3C §2.7.2 und die Fehlerinjektion kommen in Story 005; hier läuft jede Transaktion sofort und gelingt.
- Fixtures unter `tests/fixtures/spielstand/`.
- Abgrenzung: `FakeAdapter` ist der IndexedDB-Fake unter dem `SpeicherAdapter`. `FakeSpeicher`, die Kern-Seite des `SpeicherPort` für die Kern-Tests, baut `production/epics/simulationskern/story-010-fake-speicher.md`; diese Story baut ihn nicht.

---

## Out of Scope

- Story 005: Verzögern, Scheitern, Schweigen, Abbrechen, Halbschreiben, fehlende Datenbank, Einreihung.
- Story 027: `IdbAdapter`.

---

## Files

- `src/spielstand/adapter/speicher_adapter.gd`
- `src/spielstand/adapter/fake_adapter.gd`
- `src/spielstand/adapter/adapter_format.gd` (neu, Hilfsformate)
- `tests/unit/spielstand/spielstand_fake_adapter_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_fake_adapter_test.gd` — must exist and pass

**Status**: [x] `tests/unit/spielstand/spielstand_fake_adapter_test.gd`, 20 Tests, grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` (Gate „bestanden“)
- Unlocks: Story 005, 010, 012, 013, 016, 018, 019, 020, 021, 022 und alle weiteren Stories gegen `FakeAdapter`

---

## Completion Notes

**Completed**: 2026-12-13
- Eigene Entscheidungen: `FakeAdapter` baut nicht auf `FakeSpeicher` auf (anderer Layer: Adapter unter Spielstand, Port-Fake für den Kern; ADR-0002 §1). Neue Datei `adapter_format.gd` für die Byte-Formate, die ADR-0002 offen lässt: Journal-Schlüssel (16 Byte), Antwortformat von `lesen_alle` (Sätze: Art, Schlüssel, Wert; Text vor Einträgen), `loeschen_bis` einschließlich der Grenze. Fehlender Wächter zählt als Generation 0. Unbekannter Store und `loeschen_bis` auf anderem Store als `journal` melden `gescheitert`.
- Offen, aber nicht blockierend: ADR-0002 beschreibt das Antwortformat von `lesen_alle` nicht; Story 026 (Brücke) muss dasselbe Format liefern.
- **Reviewed by**: lead-programmer (/code-review und /story-done nachgeholt nach SKILL.md am 2026-12-13; review_gate skill-gates=skip, kein Engine-Helfer und kein QL-TEST-COVERAGE gestartet). Befund CODE-REVIEW: APPROVED WITH SUGGESTIONS. Criteria 5/5, Test Evidence `tests/unit/spielstand/spielstand_fake_adapter_test.gd`.
- Review `lesen_alle`-Format gegen ADR-0002: vereinbar mit §2 (Textschlüssel `generation`, `zuletzt_aktiv`, `zielzeit` in `klein`, `waechter`, `A`, `B` in `plaetze`, `waechter`/`ersetzen_offen` in `journal` kommen als Art 0, Journal-Einträge als Art 1 in Schlüsselreihenfolge) und trägt Ladeschritt 3 (`klein` lesen). ADVISORY, an Story 026/027: (a) Story 026 AC 3 und 027 nennen das Format nicht; beide brauchen ein Kriterium "liefert `AdapterFormat`-Sätze", am besten ein gemeinsamer Vertragstest gegen `FakeAdapter` und `IdbAdapter`. (b) Story 026 sagt, `lesen_alle` überspringe die Textschlüssel; Story 004 liefert sie getrennt. Das passt nur, wenn "überspringen" heißt "nicht als Eintrag zählen"; die Brücke muss die Textschlüssel trotzdem liefern (Marke `ersetzen_offen` wird beim Laden gebraucht). (c) `AdapterFormat.antwort_lesen` prüft keine Grenzen (`adapter_format.gd:127-145`); ein gekürzter Puffer aus der Brücke führt zu einem Indexfehler. Prüfung und Fehlerweg gehören in Story 026/027, wo unvertrauenswürdige Bytes ankommen. (d) Überschreibungen in `FakeAdapter` haben keine eigenen Doc-Kommentare (erben von `SpeicherAdapter`), ADVISORY.
- ADR-0002-Lücke (nicht angefasst): das Antwortformat von `lesen_alle` und die Länge des Journal-Schlüssels sind nur in `adapter_format.gd` festgehalten; ein ADR-0002-Nachtrag sollte sie übernehmen.
