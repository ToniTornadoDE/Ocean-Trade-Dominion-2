# Story 010: Folge nach dem Zeitraffer, Logbuch-Eintrag und Dispo-Band

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 18, 22; Zustand Folge; AC-22, AC-25, AC-47)
**Requirement**: `TR-oberflaeche-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Meldet Zeitraffer, Rückkehr, Logbuch (16) „Ende der Rückkehr“, öffnet die Oberfläche die Folge: Nachweis-Folge, falls ein Nachweis bereit ist, dann Abrechnungsbogen, falls ein Stichtag lag, dann Brennpunktliste, falls Brennpunkte offen sind. Vom Beginn des Laufs bis zum Ende ist die Leiste verdeckt. Das Dispo-Band steht im Kopf von Kontor und Bogen.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Ruf-Schnittstellen); ADR-0009: Web-Plattform-Bündel (§5 Systemgeste Zurück, für AC-47)
**ADR Decision Summary**: 16 meldet der EO nur „Ende der Rückkehr“ und ruft keine ihrer Oberflächen selbst; die EO entscheidet die Folge. Die Systemgeste Zurück wird abgefangen und nie als Seitenwechsel ausgeführt.
**ADR Version**: ADR-0007 2026-12-11; ADR-0009 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Systemgeste im Web nur über den Weg aus ADR-0009 §5 (kein `JavaScriptBridge` in der Darstellung).

**Control Manifest Rules (this layer)**:
- Required: Leiste und Sheets im Lauf aus (`EingabeSperre`, Vorrang Lauf).
- Forbidden: Referenz von 16 auf Oberflächen der EO.
- Guardrail: Dispo-Band nie über der Karte.

---

## Acceptance Criteria

- [ ] **AC-22** (Regel 18) **GIVEN** `FAKE_16` meldet „Ende der Rückkehr“, seit dem letzten Besuch lag ein Stichtag, und 2 Brennpunkte sind offen, **WHEN** die Folge läuft, **THEN** öffnet zuerst der Abrechnungsbogen mit „Weiter“, nach „Weiter“ die Brennpunktliste. Ohne Stichtag öffnet direkt die Liste; ohne Stichtag und ohne offene Brennpunkte bleibt Ruhe. Vom Beginn des Laufs bis „Ende der Rückkehr“ ist die Leiste verdeckt. Der Eintrag „Logbuch“ im Kontor ersetzt den Stapel: Der Stapel ist weg, das Blatt von 16 ist offen, und `FAKE_16` protokolliert „Logbuch öffnen“ (KO9). **GIVEN** zusätzlich ein Nachweis, der bei offenem Halbblatt Bereit wurde, **WHEN** „Ende der Rückkehr“ kommt, **THEN** öffnet der Abrechnungsbogen erst nach Halten plus Obergrenze des Schließens ab dem Wechsel nach Gesehen. Mit einem Tipp auf die Karte öffnet er sofort nach dem Schlussbild.
- [ ] **AC-25** (Regel 22) **GIVEN** `FAKE_LS` mit Kasse unter null, **WHEN** Kontor und Bogen öffnen, **THEN** steht das Dispo-Band in beiden Köpfen und nirgends über der Karte.
- [ ] **AC-47** (Regel 18, UR18) **GIVEN** der Abrechnungsbogen in der Folge mit 2 offenen Brennpunkten im Web-Build, **WHEN** die Systemgeste Zurück kommt, **THEN** wirkt sie wie „Weiter“: Der Bogen schließt, die Brennpunktliste öffnet, und die Seite lädt nicht neu und wird nicht verlassen. Ohne offene Brennpunkte bleibt danach Ruhe. Das ist die Ausnahme zu AC-30, wo die Geste in Ebene 1 wie Schließen wirkt und die Folge beendet (Regel 18; UX-Spec `kontor.md`, KZ4, Entscheidung des Nutzers 2026-12-09).

---

## Implementation Notes

- Folge als kleine Zustandsmaschine (Ruhe → Folge → Ruhe) nach States and Transitions des GDD.
- „Seit dem letzten Besuch lag ein Stichtag“: aus `neu_ab_s` und der Lesesicht von Wirtschaft (Zeitraffer bietet `neu_ab_s` und `kasse_neu_ab` als Lesung an, zeitraffer/Story mit Besuchsgrenze).
- **Offener Punkt:** Der Nachweis-Teil von AC-22 braucht „Halten plus Obergrenze des Schließens“. ADR-0013 nennt als Empfänger von `NachweisSchliesszeiten` bisher nur Einstieg und Karte. Vor `/story-readiness` klären: entweder die EO als Empfänger in ADR-0013 nachtragen (Host übergibt das Wertobjekt beim Aufbau), oder die EO wartet auf die Meldung „Ende der Einsetz-Folge“ der Karte. Bis dahin läuft der Test mit einem Fake-Wertobjekt.
- AC-47 läuft im Web-Build mit Playwright; Abfangen der Geste aus Story 019.

---

## Out of Scope

- Story 014: Inhalt des Abrechnungsbogens (Wirtschaft AC-48 bis AC-56)
- Story 019: Systemgeste in Ebene 1, 2 und Ruhe (AC-30)
- Epic Zeitraffer: Lauf, Halbblatt und Meldung „Ende der Rückkehr“

---

## Files

- `src/anzeige/oberflaeche/folge.gd` (neu), `src/anzeige/oberflaeche/oberflaeche.gd`
- `tests/integration/entscheidungs_oberflaeche/folge_nach_zeitraffer_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/folge_nach_zeitraffer_test.gd` mit `FAKE_16`, grün; AC-47 zusätzlich im Web-Build (Playwright), Protokoll in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`, `production/epics/entscheidung/story-019-querformat-und-systemgeste.md` (Abfangen der Systemgeste für AC-47); anderes Epic: `production/epics/zeitraffer/story-015-ende-der-rueckkehr-an-die-entscheidungs-oberflaeche.md` (bis dahin `FAKE_16`)
- Unlocks: `production/epics/entscheidung/story-014-abrechnungsbogen-und-kontor.md`
