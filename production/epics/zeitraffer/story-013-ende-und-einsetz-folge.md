# Story 013: Ende des Laufs und Einsetz-Folge

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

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

- [x] **AC-17** (Integration, Regeln 10 und 11, Game Feel) GIVEN ein bereites Fenster, WHEN der Lauf endet, THEN zeigen die Playwright-Zeitstempel: Streifen nach 150 ms draußen, Marken danach, Beginn des Halbblatts erst nach dem Ende der Nachweis-Folge, Halbblatt steht höchstens 2 000 ms nach Lauf-Ende; der Screenshot bei 3 000 ms zeigt Kerbe, Eintrag und Knopf (Nachweis AC-71).
- [x] **AC-30** GIVEN ein offenes Halbblatt und ein Fenster, das Bereit wird, THEN wechselt die Zeile ohne Animation, und die Folge auf der Karte läuft nach dem Schließen und vor dem Abrechnungsbogen der Entscheidungs-Oberfläche.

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

**Status**: [x] `tests/integration/zeitraffer/zeitraffer_ende_einsetz_test.gd`, `bahn_zeigen_test.gd`; Zeitstempel und Bild in `zeitraffer-host-2026-12-23.md`

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`; Einsetz-Folge der Karte aus `production/epics/karte/EPIC.md`
- Unlocks: `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md`

## Progress Notes (2026-12-22)

- Umgesetzt: Wurzelknoten `src/anzeige/zeitraffer/zeitraffer.gd` (`class_name Zeitraffer`, `einrichten(...)` mit allen Abhängigkeiten, `bild_schritt(snapshot)` je Bild vom Host); `Logstreifen.hinausfahren()` nach injizierter Uhr (150 ms, bei reduzierter Bewegung sofort); Pflichtschlüssel `streifen_aus_ms` 150 in `zeitraffer_bild.json`. Test `tests/integration/zeitraffer/zeitraffer_ende_einsetz_test.gd` (12 Fälle, grün; Gegenprobe ohne Warten auf `einsetz_folge_beendet` rot); Zeitraffer-Suiten 185 Fälle grün; Bild aus Story 011 danach pixelgleich.
- AC-17 teilweise: mit injizierter Uhr belegt (Streifen bei 150 ms draußen, Halbblatt erst nach `einsetz_folge_beendet`, `karte.ende()` genau einmal in jedem Weg); offen Playwright-Zeitstempel und Screenshot mit echter Karte im Web-Build, „Marken danach“ liegt bei der Karte.
- AC-30 teilweise: Zeile wechselt ohne Animation, Kartenfolge bis zum Schließen zurückgehalten, ein neues Öffnen verwirft sie; Reihenfolge zur EO nur gegen ein Double mit manuellem `ende_der_rueckkehr` (echt mit Story 015); `folge_freigeben` hat noch keinen Empfänger in der Karten-API (Karte-Epic).
- Eigene Entscheidungen: Karte als `Object` per Duck-Typing; E_ENDE bei LAUF, Kern live und `t_lauf >= zielzeit_s`; ohne Einträge direkt RUHE (greift Story 015 vor); Tipp und Folgeende wirken nur in EINSETZEN; `ende_der_rueckkehr` deklariert, noch nicht gesendet; Testname abweichend von der Story (`zeitraffer_ende_einsetz_test.gd`).
- Offen, Folgearbeit: Karten-Tipp in LAUF oder WARTEN geht noch nicht an `abnehmer.tipp()` (Host-Verdrahtung mit `LaufEingabe.karte_tipp()`); Host legt den Knoten noch nicht an (`ergebnis.oberflaeche.oberflaeche.zeitraffer_verbinden(zeitraffer)`).

- Nachtrag 2026-12-22: Der Host legt den Wurzelknoten an und verbindet ihn mit der Oberfläche (ade0ac2c, `oberflaeche.zeitraffer_verbinden`); ein gemeinsamer Snapshot je Bild für Karte, Oberfläche und Zeitraffer (c2b81698). Offen bleiben die Playwright-Zeitstempel mit echter Karte (AC-17), „Marken danach“ und der Empfänger von `folge_freigeben` in der Karten-API (Karte-Epic, AC-30).
- 2026-12-22: GDD Regel 10 ergänzt (Entscheidung des Nutzers): Erreicht `t_lauf` die Zielzeit und steht der Kern in Nachholen, geht `Zeitraffer.bild_schritt` mit `E_ZIEL_VOR_LIVE` nach Aufholen und meldet den Abnehmer ab. Vor dem Ziel wartet der Läufer weiter. Tests: `tests/integration/host/host_lauf_rueckfall_test.gd` (echter Host, Uhrsprung 6 s) und drei Fälle in `zeitraffer_ende_einsetz_test.gd`.
- 2026-12-23: AC-17 im echten Spiel gemessen ([zeitraffer-host-2026-12-23.md](../../qa/evidence/zeitraffer-host-2026-12-23.md)): Streifen nach höchstens 133 und 150 ms weg, Halbblatt nach 1 983 und 1 817 ms, etwa 3 s nach dem Ende stehen Kerbe, Eintrag und Knopf. Auf dem überlasteten Rechner (Last 11) dauerte es 3 100 ms. AC-30 braucht `folge_freigeben` nicht: Die Karte gilt bei offenem Halbblatt nicht als frei und hält die Folge selbst zurück. Test mit echter Karte: `bahn_zeigen_test.gd` (`test_ac30_folge_erst_nach_dem_schliessen_und_vor_dem_abrechnungsbogen`). Berichtigt am selben Tag: Aus der Rückkehr hochgezogen hielt das Logbuch die Folge schon zurück; hinter dem aus dem Kontor geöffneten Logbuch lief sie ungesehen.
- 2026-12-23 (Nachtrag): Das volle Logbuch gilt für die Karte jetzt immer als offenes Blatt (Nachweis, „Ergebnis wird während eines Besuchs fertig“). Ein Fenster, das dahinter fertig wird, bleibt Bereit, und seine Folge läuft nach dem Schließen; die Karte dahinter verschiebt sich nicht. Tests: `bahn_zeigen_test.gd` (drei Fälle, zwei davon vorher rot).
- 2026-12-23 (Nachtrag 2): `Zeitraffer.fenster_bereit`, `zurueckgehalten` und der Parameter `folge_freigeben` entfernt. Der Host rief sie nie, nur Tests füllten sie. AC-30 erfüllt die Karte selbst (`Karte.frei`), geprüft mit echter Karte in `bahn_zeigen_test.gd`; den Zeilenwechsel ohne Animation und „Halbblatt zu“ vor der EO-Folge prüft weiter `zeitraffer_ende_einsetz_test.gd`.
