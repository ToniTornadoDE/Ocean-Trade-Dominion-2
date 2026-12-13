# Story 001: Wertbaum-Kodierer

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26, Regel 7); die Kodierregeln stehen in `design/gdd/spielstand.md` Regel 5
**Requirement**: `TR-kern-001` (ganzzahlig, deterministisch); mitgedeckt `TR-kern-011` (Speichern mit Plätzen), Gegenstück im Spielstand-Epic: `TR-spielstand-002` und `TR-spielstand-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Wertbaum-Kodierer ist die Basis für Prüfsumme, Regeldaten-Abdruck und Spielstand. Er liegt in `src/gemeinsam/wertbaum/` und hängt von keinem anderen Modul ab. Diese Story baut nur den Kodierer und den Dekodierer für den Wertbaum aus fünf Arten, nicht den Platz-Kopf `LWSS` (das ist Sache des Spielstand-Epics).

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§7)
**ADR Decision Summary**: Der Wertbaum hat fünf Arten (0 Ganzzahl, 1 Text, 2 Bytes, 3 Liste, 4 Tabelle) mit Typmarke; Tabellen haben nur Ganzzahl- oder nur Text-Schlüssel und sind sortiert. Fließkomma und gemischte Schlüssel lassen das Kodieren scheitern. Der Kodierer liegt in `src/gemeinsam/wertbaum/`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Packed-Array-Elementschreiben ohne Setter (4.7) darf keine Zustandsänderung verlieren. `int` ist im Web-Build 64 Bit breit (Spike 1); kein Bit darf über 2^53 verloren gehen. Kein `float`, kein `to_int()` auf Text.

**Control Manifest Rules (this layer)**:
- Required: Wertbaum aus fünf Arten; der Kodierer hängt von keinem anderen Modul ab (ADR-0002 §7)
- Required: Ein Fließkommawert oder gemischte Tabellenschlüssel lassen das Kodieren scheitern; System und Schlüssel werden protokolliert
- Forbidden: `Dictionary`-Iteration im Kern; Fließkomma im Zustand

---

## Acceptance Criteria

*Aus `design/gdd/spielstand.md` (Kodierung des Wertbaums), eingegrenzt auf den Kodierer; der Platz-Kopf gehört zum Spielstand-Epic:*

- [x] **Spielstand AC-01** GIVEN die Tabelle {"b": 2^62+1, "a": −1}, WHEN sie kodiert und wieder dekodiert wird, THEN steht "a" vor "b", 2^62+1 steht als Typmarke `00` und `01 00 00 00 00 00 00 40` und kommt bitgleich zurück, und −1 steht als `00` und achtmal `FF`.
- [x] **Spielstand AC-02** GIVEN derselbe Wertbaum mit umgekehrter Einfügefolge von Tabellenpaaren, WHEN kodiert wird, THEN sind beide Blöcke byteweise gleich.
- [x] **Spielstand AC-04 (Kodierer-Teil)** GIVEN ein Wertbaum mit einer Tabelle aus Ganzzahl- und Text-Schlüsseln beziehungsweise mit einem Fließkommawert, WHEN kodiert wird, THEN scheitert das Kodieren, und der Fehler nennt den betroffenen Schlüssel.

---

## Implementation Notes

*Aus ADR-0002 §7:*

- Typmarke 1 Byte: 0 Ganzzahl (int64, 8 Byte Little Endian), 1 Text (Länge, dann UTF-8), 2 Bytes (Länge, dann Inhalt), 3 Liste (Anzahl, dann die Werte), 4 Tabelle (Anzahl, dann Paare aus Schlüssel und Wert). Längen und Anzahlen sind int64 in 8 Byte.
- Tabellenschlüssel: Ganzzahlen aufsteigend mit Vorzeichen, Texte nach UTF-8-Bytes. Der Kodierer sortiert selbst, nicht der Aufrufer.
- Das Scheitern ist ein Rückgabewert (Fehler mit Pfad), kein Absturz. Die Meldung „nicht gesichert“ und das Protokoll gehören dem Spielstand.
- Dasselbe Modul liefert später die kanonische Kodierung für den Prüfsummen-Eingang (Story 014) und den Regeldaten-Abdruck.
- **Überschneidung mit dem Spielstand-Epic:** ADR-0002 nennt den Kodierer als ersten Bauschritt des Spielstands. Diese Story ist die einzige, die ihn baut; die Spielstand-Stories verweisen darauf.

---

## Out of Scope

- Story 014: Prüfsumme über die kanonische Kodierung
- Spielstand-Epic: Platz-Kopf `LWSS`, Abschnittsreihenfolge, Datenprüfsumme, Export `LWEX`

---

## Files

- `src/gemeinsam/wertbaum/wertbaum_kodierer.gd`
- `src/gemeinsam/wertbaum/wertbaum_dekodierer.gd`
- `tests/unit/simulationskern/simulationskern_wertbaum_kodierer_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_wertbaum_kodierer_test.gd` — must exist and pass

**Status**: [x] Created, 15 Tests, bestanden

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/simulationskern/story-014-pruefsumme.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: alle Kriterien bestanden, keine zurückgestellt
**Deviations**: Advisory: `_schreibe_tabelle` (src/gemeinsam/wertbaum/wertbaum_kodierer.gd) liegt mit rund 38 Zeilen und geschätzt 11 Verzweigungen an der Grenze von 40 Zeilen und Komplexität 10; bei der nächsten Änderung in Schlüsselsammlung und Schreiben teilen.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_wertbaum_kodierer_test.gd` (15 Tests, bestanden); Suite `bash tools/ci/run-tests.sh` Exit 0, 297 Tests
**Reviewed by**: self, no independent review (/code-review manuell durchgeführt: APPROVED WITH SUGGESTIONS)

## Calls beyond the design
- `MAX_TIEFE` = 64 als Schutz vor Stapelüberlauf (`wertbaum_kodierer.gd`); GDD und ADR nennen keine Grenze. · kept 2026-12-13
- Fehlertext und Pfadformat (`$["a"][2]`, Text `Pfad: Ursache`) sind frei gewählt; bei gemischten Schlüsseln wird der erste Text-Schlüssel in Byte-Reihenfolge genannt (`wertbaum_kodierer.gd`). · kept 2026-12-13
