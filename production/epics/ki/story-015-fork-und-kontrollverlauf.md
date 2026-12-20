# Story 015: KI im Prognose-Fork und im Kontrollverlauf

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L (1 bis 2 Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 3, 9; Edge Case „Kontrollverlauf oder Fork“; AC-34 Z.518, AC-35 Z.519, AC-36 Z.520)
**Requirement**: `TR-ki-003`, `TR-ki-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

In Forks und Kontrollverläufen werden KI-Kommandos neu berechnet, nicht aus dem Log gelesen. Die KI verdrahtet sich dazu im Hook `fork_verdrahten(port)` auf den `KommandoPort` des Forks (`KernFork` ruft ihn, `src/kern/kern_fork.gd`). Fehlt im Kontrollverlauf ein Eingriff des Spielers, kann die KI anders handeln; das gehört zum Ergebnis.

**ADR Governing Implementation**: ADR-0005 (§1 Hook `fork_verdrahten`, Nachtrag 2026-12-13; §7); ADR-0001 (Fork, Kontrollverlauf, Regel 17)
**ADR Decision Summary**: Ein Kommandos sendendes System verdrahtet sich im Fork auf dessen Port; der Hauptverlauf ruft den Hook nie. Kontrollverläufe übernehmen Spielerkommandos aus dem Log und rechnen KI-Kommandos neu.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `kopieren()` mit tiefer Kopie (`duplicate(true)`/`duplicate_deep()`); kein Referenzzyklus zwischen Fork und KI (simulationskern/068); typisierte Überschreibung von `fork_verdrahten` mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: `fork_verdrahten(port)`: ein Kommandos sendendes System (KI) verdrahtet sich auf den Port des Forks; der Hauptverlauf ruft den Hook nie — Z.313.
- Required: Kontrollverlauf: wiederholte Prüfung ohne E — Z.348.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-34** (Z.518; erfüllt Kern AC-34) GIVEN `KI-Kette` live bei +3000, WHEN ein Fork bis +18 000 rechnet und verworfen wird, THEN enthält der Fork dieselben fünf KI-Kommandos wie AC-15; ein zweiter Fork mit demselben Startzustand und Seed ergibt dieselben; Log-Länge, Ereignisstrom und E des Hauptverlaufs bleiben unverändert.
- [ ] **AC-35** (Z.519, Integration; erfüllt Kern AC-35/AC-36 und Nachweis AC-58; vorläufig: Fixture `KV-1`) GIVEN `KI-Welt` mit Region 4 bei +3600, Seam `kasse` 20 000 000 bei +3700, Welt-Ladung 140 TEU an 7 mit Ziel 5, Eingriff X von Besitzer 1 (ID 1) bei +4000, der im Hauptverlauf bis +7000 genau 40 dieser TEU laden lässt, keinen Erklärwert über `ursache_min_pm`, WHEN der Kontrollverlauf ohne X rechnet, THEN ist im Hauptverlauf `offen(7)` bei +7200 100 und die KI gibt `region_erschliessen(5)`; im Kontrollverlauf ist `offen(7)` 140 und die KI gibt `linie_kaufen([5, 7], 0)`; je Sekunde laufen neu berechnete KI-Kommandos vor übernommenen Spielerkommandos; E bleibt unverändert; der Nachweis hat `ursache` 0, der Satz nennt nur das Was.
- [ ] **AC-36** (Z.520; erfüllt Kern AC-55) GIVEN `KI-Kette` und `schiff_kaufen(1, K)` von Besitzer 1 bei +3000 (`quelle` 8 388 608), WHEN ein Kontrollverlauf ohne dieses Kommando rechnet, THEN haben die KI-Objekte in beiden Verläufen dieselbe `quelle` (Schiff 20 971 522, Linie 20 971 523, Schiff 20 971 524); die KI zieht in beiden keinen Zufall.

---

## Implementation Notes

- `KiReederei.fork_verdrahten(port)` speichert den Fork-Port; im Hauptverlauf bleibt der Port aus der Gründung.
- AC-35 hängt am Fixture `KV-1` (vorläufig im GDD) und am Nachweis-Epic; den Nachweis-Teil („`ursache` 0“) mit dem vorhandenen Nachweis prüfen.

---

## Out of Scope

- Darstellung des Nachweis-Satzes (Presentation).

---

## Open Points

- **AC-35 vorläufig:** Fixture `KV-1` ist im GDD als vorläufig markiert; weicht es ab, Kriterium mit `qa-lead` klären, nicht still anpassen.

---

## Files

- `src/systeme/ki/ki_reederei.gd` (ändern: `fork_verdrahten`, `kopieren`)
- `tests/integration/ki/ki_fork_test.gd` (neu), `tests/integration/ki/ki_kontrollverlauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_fork_test.gd`, `tests/integration/ki/ki_kontrollverlauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-014-determinismus-live-und-nachholen.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`, `production/epics/simulationskern/story-068-kernfork-ohne-referenzzyklus.md`, `production/epics/investitionen/story-016-kontrollverlauf-ohne-kauf.md`
- Unlocks: `production/epics/ki/story-016-ereignisstrom-fuer-das-logbuch.md`
