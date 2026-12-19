# Story 005: Abschnitt zuerst, in der Prüfsumme und bytegleich in Zwischenstand, Fork und Kontrollverlauf

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 1, 6, 8, 9; Edge Case „`spieler_heimathafen` wechselt“; AC-6 Identitätsteil, AC-7, AC-8)
**Requirement**: `TR-identitaet-001`, `TR-identitaet-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei der Anlage der Welt legt `identitaet` als Erstes seinen Abschnitt an, noch vor Investitionen. Danach ändert er sich nie: kein Kommando, kein Zufallszug, kein Ereignis. Er zählt zur Prüfsumme, und Zwischenstand, Prognose-Fork und Kontrollverlauf kopieren ihn bytegleich. Eine spätere Regeldaten-Version mit anderem `spieler_heimathafen` ändert eine bestehende Welt nicht.

**ADR Governing Implementation**: ADR-0005 §1 (Systemordnung, `identitaet` zuerst; `startzustand_anlegen`), §2 (`kopieren`, Abschnitt in Prüfsumme und Wertbaum); ADR-0001 Entscheidungen 4 und 7; ADR-0006 §3 (Forks und Zwischenstände als Zustandskopie); ADR-0008 (gdUnit4 headless, Golden-Run)
**ADR Decision Summary**: Der Kern ruft `startzustand_anlegen` in Systemordnung, `identitaet` steht vorn und wertet als einziges die Gründungsdaten aus. Derselbe Schreibcode bedient Prüfsumme und Wertbaum; Forks und Zwischenstände sind Zustandskopien über `kopieren()`.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0006); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless und deterministisch; keine Zeit- oder Zufallsabhängigkeit im Test.

**Control Manifest Rules (Core)**:
- Required: Phasen der Hooks: bei der Gründung `startzustand_anlegen` in Systemordnung; nur `identitaet` wertet die Gründungsdaten aus, alle anderen lesen den Heimathafen über `identitaet_lesen()`.
- Required: Jedes System schreibt und liest seinen Abschnitt in fester Feldreihenfolge über `AbschnittSchreiber`; derselbe Code schreibt in Prüfsumme und Wertbaum.
- Guardrail: keiner.

---

## Acceptance Criteria

- [ ] **AC-1 Zuerst angelegt (GDD AC-6, Identitätsteil).** Die Gründung mit „Nordlicht“ und `violett` unter `RI-Daten` legt bei +0 den Abschnitt `identitaet` (Version 1) {name „Nordlicht“, hausfarbe „violett“, heimathafen 1} an, bevor ein anderes System seinen Startzustand anlegt (Aufrufprotokoll); die Lesesicht kennt keine Identität für Besitzer 2.
- [ ] **AC-2 Bytegleich (GDD AC-7).** Nach 7 Spieltagen mit Eingriffen ist der Abschnitt in Zwischenstand, Prognose-Fork und Kontrollverlauf bytegleich zu dem bei +0; kein Kommando im Log berührt ihn, und er geht in die Prüfsumme ein (eine Änderung des Namens im Test ändert die Prüfsumme).
- [ ] **AC-3 Regeldaten-Version (GDD AC-8).** Eine Welt, gegründet mit `spieler_heimathafen` 1, hat nach dem Laden mit einer Regeldaten-Version mit `spieler_heimathafen` 3 weiter `heimathafen` 1; eine neue Welt unter dieser Version hat `heimathafen` 3.
- [ ] **AC-4 Name wie eingegeben (GDD AC-22, zweiter Teil).** Die Gründung mit „Nordlicht’s“ (U+2019) unter `RI-Daten` mit `ki_name` „Südkreuz“ ergibt im Abschnitt und in `identitaet_lesen()` „Nordlicht’s“ mit U+2019, nicht mit U+0027; die Vergleichsform landet nie im Zustand.

---

## Implementation Notes

- Vor allem Tests: Der Rahmen (Systemordnung, `kopieren`, Prüfsumme) existiert. Code nur, wenn ein Test eine Lücke zeigt.
- AC-1 nutzt das Aufrufprotokoll des Kerns aus `SZ` (ADR-0005 §8, §14) oder einen Spion-Fachsystem-Fake an späterer Ordnungsstelle.
- AC-2: Fork über `Kern.fork`, Zwischenstand über `Kern.zwischenstand_ablauf`, Kontrollverlauf wie in `tests/unit/wirtschaft/wirtschaft_fork_kontrollverlauf_test.gd`.
- AC-3: Fixture-Regeldaten mit zwei Versionen, nicht die Produktdatei.

---

## Out of Scope

- Investitionen-Teil von GDD AC-6 (Besitzer 1 mit Region 1 und Linie [1, 2], Besitzer 2 mit Heimathafen 5): Übertrag an das Epic Investitionen und Netzstile (Investitionen AC-22) und KI-Reederei; diese Story prüft nur die Identität.
- Story 002: Ladeprüfung des Namens.

---

## Files

- `tests/integration/identitaet/identitaet_gruendung_kopien_test.gd` (neu)
- `tests/unit/identitaet/identitaet_heimathafen_version_test.gd` (neu)
- `src/systeme/identitaet/identitaet.gd` (nur bei Befund)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/identitaet_gruendung_kopien_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: None
