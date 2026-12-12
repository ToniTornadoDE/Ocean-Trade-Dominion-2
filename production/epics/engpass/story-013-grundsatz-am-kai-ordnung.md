# Story 013: Grundsatz Am Kai: Ordnungen `zuerst_da`, `dichter_takt`, `wenig_arbeit`

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 7 und 8, Tabelle Fach Am Kai; Edge Cases „Takt wechselt“, „Lösch-Menge 0“, „gleiche Schlüssel“; AC-16)
**Requirement**: `TR-engpass-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Warteschlange speichert keine Reihenfolge; der Grundsatz Am Kai ordnet bei jeder Zuweisung mit dem dann gültigen Wert neu. `zuerst_da`: früheste `anfrage_t`, dann kleinere `quelle`. `dichter_takt`: kleineres `takt_h` der Linie des Schiffs (Lesesicht Liniennetz), dann `anfrage_t`, dann `quelle`. `wenig_arbeit`: kleinere Lösch-Menge (Summe der Posten mit Ausstiegshafen hier), dann `anfrage_t`, dann `quelle`; die Lademenge zählt nicht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2, §3, §8)
**ADR Decision Summary**: Abgeleitetes wird bei jeder Zuweisung neu berechnet, nicht gespeichert; Engpass liest `takt_h` aus der Liniennetz-Lesesicht und Posten, Linie und `quelle` aus der Schiffe-Lesesicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: jede Ordnung endet mit `quelle`; Sortierung ohne Zufall und ohne Abhängigkeit von der Einfügefolge
- Forbidden: Ordnung im Zustand speichern; Fließkomma
- Guardrail: kein `sort_custom` mit instabilem Vergleich ohne `quelle` als Schlüssel

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-16** GIVEN Hafen 2 mit 1 Kai, wartend S1 (`anfrage_t` T, `takt_h` 24, Lösch-Menge 120), S2 (T + 100, 6, 0), S3 (T + 50, 6, 40), WHEN in T + 1000, T + 2000, T + 3000 freigegeben wird, THEN ist die Folge bei `zuerst_da` S1, S3, S2, bei `dichter_takt` S3, S2, S1, bei `wenig_arbeit` S2, S3, S1.
- [ ] GIVEN zwei Wartende mit gleicher `anfrage_t` (und, bei den anderen Wahlen, gleichem Schlüssel), WHEN zugewiesen wird, THEN geht die kleinere `quelle` vor, unabhängig von der Einfügefolge.
- [ ] GIVEN `dichter_takt` und eine Linie, deren Takt wechselt, während ihre Schiffe warten, WHEN zugewiesen wird, THEN zählt `takt_h` im Moment der Zuweisung; ein leer überführtes Schiff hat Lösch-Menge 0 und geht bei `wenig_arbeit` zuerst.

---

## Implementation Notes

- Klasse `EngpassOrdnung` mit einer Vergleichsfunktion je Wahl; die Naht `naechstes_schiff` aus Story 009 ruft sie. Die Alterssicherung (Story 014) steht davor.
- Auswahl des Minimums statt Voll-Sortierung genügt (Warteschlangen sind klein); der Schlüssel ist ein Tupel aus ganzen Zahlen.
- `takt_h` und Lösch-Menge kommen über die Lesesichten (im Test über `SR-Double`, Story 004).

---

## Out of Scope

- Story 014: Alterssicherung
- Story 016: Wechsel des Grundsatzes

---

## Files

- `src/systeme/engpass/engpass_ordnung.gd`
- `tests/unit/engpass/engpass_ordnung_am_kai_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_ordnung_am_kai_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-009-kai-freigeben-und-zuweisen.md`, `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md`
- Unlocks: `production/epics/engpass/story-014-alterssicherung.md`, `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`
