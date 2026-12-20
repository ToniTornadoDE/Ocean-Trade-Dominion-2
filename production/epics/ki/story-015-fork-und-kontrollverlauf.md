# Story 015: KI im Prognose-Fork und im Kontrollverlauf

> **Epic**: KI-Reederei
> **Status**: Complete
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

- [x] **AC-34** (Z.518; erfüllt Kern AC-34) GIVEN `KI-Kette` live bei +3000, WHEN ein Fork bis +18 000 rechnet und verworfen wird, THEN enthält der Fork dieselben fünf KI-Kommandos wie AC-15; ein zweiter Fork mit demselben Startzustand und Seed ergibt dieselben; Log-Länge, Ereignisstrom und E des Hauptverlaufs bleiben unverändert.
- [x] **AC-35** (Z.519, Integration; erfüllt Kern AC-35/AC-36 und Nachweis AC-58; vorläufig: Fixture `KV-1`) GIVEN `KI-Welt` mit Region 4 bei +3600, Seam `kasse` 20 000 000 bei +3700, Welt-Ladung 140 TEU an 7 mit Ziel 5, Eingriff X von Besitzer 1 (ID 1) bei +4000, der im Hauptverlauf bis +7000 genau 40 dieser TEU laden lässt, keinen Erklärwert über `ursache_min_pm`, WHEN der Kontrollverlauf ohne X rechnet, THEN ist im Hauptverlauf `offen(7)` bei +7200 100 und die KI gibt `region_erschliessen(5)`; im Kontrollverlauf ist `offen(7)` 140 und die KI gibt `linie_kaufen([5, 7], 0)`; je Sekunde laufen neu berechnete KI-Kommandos vor übernommenen Spielerkommandos; E bleibt unverändert; der Nachweis hat `ursache` 0, der Satz nennt nur das Was.
- [x] **AC-36** (Z.520; erfüllt Kern AC-55) GIVEN `KI-Kette` und `schiff_kaufen(1, K)` von Besitzer 1 bei +3000 (`quelle` 8 388 608), WHEN ein Kontrollverlauf ohne dieses Kommando rechnet, THEN haben die KI-Objekte in beiden Verläufen dieselbe `quelle` (Schiff 20 971 522, Linie 20 971 523, Schiff 20 971 524); die KI zieht in beiden keinen Zufall.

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

- `src/systeme/ki/ki_reederei.gd` (unverändert: `fork_verdrahten` und `kopieren` aus ki/001-014 genügten)
- `tests/fixtures/ki-reederei/ki_szenarien.gd` (Fixture `kv_1()`, `LINIE_SPIELER`)
- `tests/integration/ki/ki_fork_test.gd` (neu), `tests/integration/ki/ki_kontrollverlauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_fork_test.gd`, `tests/integration/ki/ki_kontrollverlauf_test.gd` — must exist and pass

**Status**: [x] Erstellt und grün: `ki_fork_test.gd` (5 Fälle), `ki_kontrollverlauf_test.gd` (5 Fälle)

---

## Dependencies

- Depends on: `production/epics/ki/story-014-determinismus-live-und-nachholen.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`, `production/epics/simulationskern/story-068-kernfork-ohne-referenzzyklus.md`, `production/epics/investitionen/story-016-kontrollverlauf-ohne-kauf.md`
- Unlocks: `production/epics/ki/story-016-ereignisstrom-fuer-das-logbuch.md`

---

## Completion Notes

**Belege**
- AC-34: `ki_fork_test.gd`. Fork bei +3000 bis +18 000 hat die fünf KI-Kommandos von AC-15 (Art, ID 0, `quelle`); zwei Forks gleich, auch unter anderem Ersatz-Seed; Hauptverlauf (Log-Länge, Ereignisstrom, E, P, Spielzeit) unverändert; danach liefert der Hauptverlauf selbst dieselben fünf. Gegenläufe: Hauptverlauf-Größen ändern sich beim eigenen Rechnen; anderer Startzustand gibt andere Kommandos; Seed wirkt bei `aufkommen` -1; Port-Test (Kopie ist ein anderes Objekt, Fork-Kommando nur im Fork-Log).
- AC-35: `ki_kontrollverlauf_test.gd`. Echter Kern, echter `KernFork`/`Kontrollverlauf`, echter Nachweis über den Planer. Haupt `offen(7)` 100 und `region_erschliessen(5)`; Kontrolle `offen(7)` 140 und `linie_kaufen([5,7],0)`; Kontrolle gleich Referenzlauf ohne X (Gegenlauf: Hauptlauf mit X anders); KI-Kommando vor übernommenem Spielerkommando je Sekunde (Gegenlauf: mit X im Fork-Log); E/Log/P des Hauptverlaufs unverändert; Nachweis-Eintrag fertig, `ursache` 0, Satz nur das Was.
- AC-36: gleiche Test-Datei. Beide Verläufe haben die KI-`quelle` 20 971 522/523/524, Spieler-`quelle` 8 388 608 nur im Hauptverlauf, kein Zufall der KI (Gegenlauf: manuelle Ziehung wäre sichtbar).

**Abweichungen vom GDD (dem Nutzer gesammelt vorzulegen)**
- AC-35 / `KV-1`: Das Laden von 40 TEU durch ein Schiff von Besitzer 1 ist der Seam bei +5000 (Welt-Ladung an 7 auf 100), der nur im Hauptverlauf läuft und für die Wirkung von X steht. X ist ein echtes `takt_setzen` (Eingriff ID 1, +4000). Region 4 baut die KI selbst bei +3600. Der Koordinator hat den Seam als Ersatzwirkung akzeptiert.
- AC-35: Zusätzlich sendet Besitzer 1 bei +7200 `region_erschliessen(2)` (ID 0), um die Reihenfolge je Sekunde zu belegen.
- AC-36: Das `schiff_kaufen` trägt die Eingriffs-Anforderung (hat dadurch eine ID und kann weggelassen werden; ID 0 übernimmt der Kontrollverlauf immer). Kasse reichte ohne Seam.

**Schwäche**
- AC-35 `ursache` 0 ist trivial: `ergebnis` ist 0, weil bei `aufkommen` 0 die Startlinie von Besitzer 1 keine Fracht trägt. Der Satz-Gegenlauf zeigt nur, dass ein Warum den Satz ändern würde, nicht dass der Nachweis bei echtem Erklärwert ungleich 0 liefert. Ein Fall mit `ursache` ungleich 0 im echten Kern ist nicht gebaut.
- Abschluss (Koordinator, 2026-12-20): kein src-Code geändert, nur Tests und Testgerüst; Review entfallen. AC-34, AC-35, AC-36 im echten Kern mit Gegenläufen belegt. AC-35: Seam für die Ladewirkung von X vom Koordinator als Ersatz akzeptiert, Abweichung vom vorläufigen KV-1 liegt beim Nutzer; ursache 0 im Nachweis-Teil ist trivial (ergebnis 0). Eigene Läufe grün: 14 Ordner.
