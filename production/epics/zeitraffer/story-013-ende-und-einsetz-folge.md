# Story 013: Ende des Laufs und Einsetz-Folge

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 10 und 11, Zustand Einsetzen, Game Feel, Edge Case „Fenster wird bei offenem Halbblatt Bereit“)
**Requirement**: `TR-zeitraffer-001`, `TR-zeitraffer-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Lauf endet, wenn `t_lauf` die Zielzeit erreicht und der Kern Live meldet. Das System meldet der Karte „Ende“, der Streifen fährt in 150 ms hinaus, die Karte setzt Marken und Frachtpunkte ein und spielt die Nachweis-Folge; danach meldet sie „Ende der Einsetz-Folge“, und das Halbblatt fährt hoch. Auch ohne Lauf (nach Aufholen oder ohne Lauf) geht „Ende“ an die Karte, sobald der Kern Live meldet. Die Einsetz-Folge selbst gehört der Karte.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, §2 Nachtrag 2026-12-20)
**ADR Decision Summary**: Live liest der Zeitraffer aus `kern_status()`. Die Karte meldet den Beginn der Schließ-Folge mit `Host.nachweis_folge_begonnen(t_z)`; der Zeitraffer berührt den Nachweis nicht selbst. Der Zeitraffer sendet kein Kommando.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Tween` für das Hinausfahren; reduzierte Bewegung ohne Animation. Zeitmessung über injizierte Zeitquelle.

**Control Manifest Rules (this layer)**:
- Required: Kern-Status über `LesesichtPort.kern_status()`.
- Forbidden: Die Karte hält nie eine Referenz auf den Nachweis; der Zeitraffer ebenso wenig für die Folge.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-17** (Integration, Regeln 10 und 11, Game Feel) GIVEN ein bereites Fenster, WHEN der Lauf endet, THEN zeigen die Playwright-Zeitstempel: Streifen nach 150 ms draußen, Marken danach, Beginn des Halbblatts erst nach dem Ende der Nachweis-Folge, Halbblatt steht höchstens 2 000 ms nach Lauf-Ende; der Screenshot bei 3 000 ms zeigt Kerbe, Eintrag und Knopf (Nachweis AC-71).
- [ ] **AC-30** GIVEN ein offenes Halbblatt und ein Fenster, das Bereit wird, THEN wechselt die Zeile ohne Animation, und die Folge auf der Karte läuft nach dem Schließen und vor dem Abrechnungsbogen der Entscheidungs-Oberfläche.

---

## Implementation Notes

*Derived from ADR-0007 §2/§3:*

- Ruf „Ende“ an die Karte in jedem Fall (Lauf, Aufholen, kein Lauf), sobald Live; danach wartet das System auf „Ende der Einsetz-Folge“ der Karte. Ein Tipp auf die Karte während der Folge zeigt das Schlussbild; das Halbblatt folgt direkt.
- Halbblatt-Oberkante meldet das Halbblatt (Story 014) an die Karte für den Auto-Versatz.
- AC-30: Die Zeile im Halbblatt wechselt ohne Animation; die Kartenfolge des Fensters bleibt bis zum Schließen zurückgehalten, dann läuft sie vor dem ersten Schritt der EO-Folge (EO Regel 18; Nachweis AC-56). Integrationstest gegen ein Double der EO.
- Karte und EO haben noch keine Stories (`production/epics/karte/EPIC.md`, EO-Epic). Bis dahin gegen Doubles mit den Meldungen „Ende“, „Ende der Einsetz-Folge“, „Tipp im Lauf“; AC-17 schließt mit der echten Karte im Web-Build und dem Playwright-Plugin.

---

## Out of Scope

- Story 011: Streifen im Lauf.
- Story 014: Inhalt und Größe des Halbblatts.
- Story 015: Meldung „Ende der Rückkehr“.

---

## Files

- `src/anzeige/zeitraffer/zeitraffer.gd` (neu: Ablauf Ende und Einsetzen)
- `tests/integration/zeitraffer/ende_und_einsetzen_test.gd` (neu, mit Doubles von Karte und EO)
- `production/qa/evidence/zr-ende-3000ms.png` (Beleg AC-17)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/ende_und_einsetzen_test.gd` — must exist and pass; dazu Playwright-Zeitstempel und Screenshot für AC-17

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`; Einsetz-Folge der Karte aus `production/epics/karte/EPIC.md`
- Unlocks: `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md`
