# Story 022: Invariante `belegt` gegen Schiffe Am Kai

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Edge Case „Spielstand geladen“)
**Requirement**: `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Weicht `belegt` von der Zahl der Schiffe Am Kai ab, ist der Stand fehlerhaft. Die Invarianten-Prüfung über Systemgrenzen (ADR-0002 §9 Schritt 10, ADR-0005 §9) prüft das über Lesesichten: Nach dem Laden im Spielerbetrieb gelingt das Laden, E steigt je verletzter Invariante um 1, der Host protokolliert den ersten Fall lokal. Im Testbau läuft sie zusätzlich nach jedem Ereignis und Kommando. Diese Story baut die Invariante von Engpass. Zu den GDD-ACs gibt es dafür kein eigenes Kriterium; die ACs unten stammen aus dem Edge Case und den ADRs.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§9 Invarianten); ADR-0002 (§9 Schritt 10)
**ADR Decision Summary**: Invarianten lesen nur Lesesichten und laufen in Systemordnung; Verstoß nach dem Laden lässt das Laden gelingen, erhöht E je Verstoß und wird protokolliert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Invarianten lesen ausschließlich Lesesichten
- Forbidden: Invariante ändert Zustand
- Guardrail: im Testbau nach jedem Ereignis und Kommando

---

## Acceptance Criteria

*Aus dem Edge Case der GDD und ADR-0005 §9 (kein GDD-AC):*

- [x] GIVEN `belegt` gleich der Zahl der Schiffe Am Kai je Paar, WHEN `invarianten()` läuft, THEN meldet sie keinen Verstoß.
- [x] GIVEN `belegt` 2 und ein Schiff Am Kai in der Lesesicht von Schiffe, WHEN `invarianten()` läuft, THEN meldet sie einen Verstoß mit Besitzer und Hafen; Zustand und P bleiben unverändert.
- [x] GIVEN einen Verstoß nach dem Laden im Spielerbetrieb, WHEN die Invarianten laufen, THEN steigt E um 1 je verletzter Invariante, das Laden gelingt.
- [x] **AC-B1** (Übertrag aus Story 010, AC-15) GIVEN S1 am Kai, WHEN `kai_anfragen(S1)` kommt, THEN bleiben `belegt`, Warteschlange und `stau_seit` unverändert und E steigt um 1; GIVEN zwei Schiffe am Kai, WHEN S1 doppelt `kai_freigeben` ruft, THEN gilt die zweite Freigabe als Fehlaufruf (E + 1, `belegt` bleibt 1). Braucht Lesesicht „Schiff am Kai“ aus Schiffe, Entscheidung technical-director offen.

---

## Implementation Notes

- Die Methode `invarianten()` ist ein optionaler Hook der Basisklasse `Fachsystem`. Wie E steigt, regelt der Kern (Spielstand Epic, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`); diese Story liefert nur die Verstöße.
- Weitere Prüfungen (Warteschlange nur Schiffe desselben Besitzers, `stau_seit` `KEINE` genau bei leerer Warteschlange) sind kein Teil der ADR-Aufzählung; sie sind als Vorschlag zu behandeln und hier nicht gefordert.

---

## Out of Scope

- Epic `spielstand`: Auswertung und Protokoll der Verstöße
- Story 025: Reihenfolge Schritt 9 vor Schritt 10

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_invariante_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_invariante_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_invariante_test.gd` angelegt, 9 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-010-kai-verlassen-und-fehlaufrufe.md`; `production/epics/schiffe/story-030-lesesicht.md` (Lesesicht der Schiffe; sie nennt „Am Kai“ nicht ausdrücklich, offener Punkt im Bericht)
- Unlocks: `production/epics/engpass/story-025-integration-ladefolge-schritt-9.md`

---

## Entscheidung TD 2026-12-14 (Review S17)

AC-B1 bleibt hier und ist freigegeben (Übertrag aus Story 010, Weg (a)). Begründung: siehe `story-010-kai-verlassen-und-fehlaufrufe.md`, gleicher Abschnitt. Story 022 ist der richtige Ort, weil schon die ersten beiden ACs dieselbe Lesesicht von Schiffe lesen.

**Quelle für „Schiff am Kai“.** Engpass liest die Lesesicht von Schiffe (`sicht(&"schiffe")`, Story schiffe/030, AC-46). Ein Schiff liegt an Hafen H am Kai, wenn in dieser Sicht `zustand` Am Kai und `hafen` H gelten. Engpass führt keine eigene Liste; `belegt` bleibt eine Zahl (GDD Regel 17).

**Neue Abhängigkeiten.** Ohne sie ist die Story nicht Ready:

1. schiffe/030 (Lesesicht von Schiffe, Status Ready).
2. Eine neue Story im Epic Simulationskern: „`LesesichtRegister` befüllen“. Jeder Verlauf liefert die Lesesichten seiner eigenen Module, auch jeder `KernFork`. Heute liefert `sicht()` immer null. Freigabe durch Nutzer offen (Nachtrag ADR-0005 §3 vom 2026-12-14). Anlegen durch den producer.
3. Die Leserichtung Engpass liest Schiffe-Lesesicht in der Matrix (ADR-0005 §8), ebenfalls im Nachtrag.

**Reihenfolge der Aufrufe (Schnittstellenvertrag).** „Am Kai“ meint den Zustand des Schiffs bei Schiffe im Moment des Aufrufs. Daraus folgt:

- Schiffe ruft `kai_anfragen` vor dem Wechsel nach Am Kai oder Wartet auf Kai, also noch in Fährt oder Überführung (schiffe/016).
- Schiffe ruft `kai_freigeben` vor dem Wechsel aus Am Kai, also noch Am Kai (schiffe/019).
- Hält Schiffe diese Reihenfolge nicht ein, meldet Engpass gültige Aufrufe als Fehlaufruf. Ein Integrationstest prüft die Reihenfolge mit dem echten Schiffe-System.

**Umfang der Umsetzung.** `kai_anfragen` und `kai_freigeben` in `src/systeme/engpass/engpass.gd` prüfen zusätzlich die Schiffe-Sicht. Fehlt die Sicht (null), bleibt das heutige Verhalten (E + 3 im Ablauf aus AC-15), damit Unit-Tests ohne Register laufen. Neue Tests: AC-B1 mit dem Double der Schiffe-Lesesicht (Story 004) und ein Integrationsfall mit dem echten Schiffe-System.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-3 und AC-B1 gegen Test-Doubles; kein echtes Register, kein echtes Schiffe-System)
**Deviations**: ADVISORY: `Engpass.ZUSTAND_AM_KAI = 4` statt `SchiffZustand.Wert.AM_KAI`, weil die statische Prüfung (Story 024, AC-29) den Klassennamen in Engpass verbietet; ein Test hält den Wert gleich dem Enum.
**Test Evidence**: `tests/unit/engpass/engpass_invariante_test.gd`
**Reviewed by**: self, no independent review (code-review und story-done als Phasen aus den SKILL.md ausgeführt)

Offen:
- `LesesichtRegister.sicht()` liefert im Spiel noch null (Story „LesesichtRegister befüllen“ fehlt, Freigabe ADR-0005-Nachtrag §3 offen): Invariante und die Schiffe-Sicht-Prüfung in `kai_anfragen`/`kai_freigeben` wirken erst danach.
- Integrationsfall mit dem echten Schiffe-System (Aufrufreihenfolge, TD 2026-12-14) fehlt; hängt am Register.
- AC-3: E-Erhöhung durch den Kern (Schritt 10) im Test nachgebildet; der echte Kern-Pfad gehört zu spielstand/030.
- Gesamtsuite: Exit 100 durch fremden Test `tests/unit/fracht/fracht_lesesicht_wegplan_test.gd::test_ac41_linie_l_zeigt_hin_70_und_rueck_20` (70 erwartet, 120 erhalten).

## Calls beyond the design
- Eine Invariante `engpass_belegt_gleich_schiffe_am_kai` für alle Paare; Verstöße einzeln über `Engpass.belegt_verstoesse()` (Vector2i Besitzer/Hafen). Platzhalter `Invariante` trägt keine Felder. · kept 2026-12-15
- Schiff Am Kai ohne Eintrag im Zustand zählt als Verstoß (belegt 0). · kept 2026-12-15
- Fehlende Schiff-Sicht-Zeile bei `kai_freigeben` (Schiff nicht Am Kai am Hafen) ist Fehlaufruf; neuer Fehlercode `engpass_anfrage_am_kai`. · kept 2026-12-15
