# Story 012: KI-Käufe am Sekundenende und Kaufzeitpunkt ohne Kaufenster

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 1, 3, 5; Edge Cases „Geld“; AC-10 erster Teil, AC-12)
**Requirement**: `TR-investitionen-004`, `TR-investitionen-003`, `TR-investitionen-012` (Spielerkäufe nur in Live)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Gekauft wird jederzeit, solange der Kern ein Spielerkommando annimmt; für die KI in jedem rechnenden Zustand. KI-Kommandos sind nach der Prüfung angenommen und wirken am Ende der Sekunde in Phase 255; scheitert die wiederholte Prüfung, bleibt E unverändert. Die Stichtagssekunde zeigt, dass der Stichtag in Phase 50 vor der Kaufwirkung bucht. Die Kern-Warteschlange je Sekunde besteht schon (Kommando-Dienst, Phase 255); diese Story prüft das Verhalten der Kaufkommandos darin.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Anwendung in Phase 255, §5 `ki_zug` in Phase 60, §7 Sender); ADR-0001 (Kern nimmt Spielerkommandos nur in Live an)
**ADR Decision Summary**: Die KI sendet im `ki_zug` höchstens ein Kommando ohne Journal; es wirkt in Phase 255. Scheitert die wiederholte Prüfung, gilt Investitionen Regel 3: Spieler im Hauptverlauf E+1, KI ohne E.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Phase 255 ist für Kommandos reserviert; der Kern nimmt Spielerkommandos nur im Zustand Live an.
- Forbidden: Nie Godot-Signale, `call_deferred` oder einen Ereignisbus in den Fachsystemen.
- Guardrail: Fehlerzähler E nur über `Kern.fehler_melden`.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-10** (erster Teil) GIVEN Besitzer 2 mit `kasse` 10 000 000, WHEN das `KI-Double` fehlerhaft zwei `schiff_kaufen(5, K)` in der Sekunde +3600 gibt, THEN werden beide nach der Prüfung angenommen. Am Ende der Sekunde wirkt nur der erste: 1 neues Schiff, `kasse` 2 800 000. Der zweite bleibt ohne Wirkung, E bleibt unverändert (KI-Kommando), und `kasse` wird nie negativ.
- [x] **AC-12** GIVEN `kasse` 7 300 000 bei +0 und 1 K, WHEN der Spieler `schiff_kaufen(1, K)` in +21 599 beziehungsweise in der Stichtagssekunde +21 600 gibt, THEN wird er in +21 599 angenommen. In +21 600 lautet die Ablehnung `kasse_reicht_nicht`, weil der Stichtag zuerst `betrieb` 200 000 bucht und `kasse` 7 100 000 ist. Je in einem eigenen Lauf ab +0: In +1 wird `schiff_kaufen(1, K)` angenommen. In +43 200 ist `kasse` 7 100 000, also reicht sie nicht für K; `kai_kaufen(2, 2)` für 3 000 000 wird dort angenommen, danach ist `kasse` 4 100 000. Es gibt kein Kaufenster. GIVEN der Kern in Nachholen beziehungsweise Pausiert, THEN lehnt er Spielerkäufe mit seinem Grund ohne Vormerkung ab, und das `KI-Double` kauft in Nachholen.

---

## Implementation Notes

*Aus ADR-0005 §4, §5, §7:*

- Der Test läuft mit echtem Kern und echter Wirtschaft (Stichtag aus wirtschaft/014 und wirtschaft/018), Schiffe als `SR-Double` oder echt.
- Die Unterscheidung Spieler/KI beim Scheitern der wiederholten Prüfung kommt aus dem Kaufrahmen von Story 005; hier wird sie mit zwei KI-Kommandos derselben Sekunde gezeigt.
- Der zweite Teil von AC-10 (echte KI gibt höchstens ein Kaufkommando je Sekunde) gehört zu KI-Reederei AC-39 im KI-Epic.

---

## Out of Scope

- KI-Epic: Kaufentscheidungen der KI, höchstens ein Kommando je Zug (AC-10 zweiter Teil, KI AC-39).
- Presentation-Epic der Entscheidungs-Oberfläche: gesperrte Kaufknöpfe in Nachholen und Pausiert (AC-36).

---

## Files

- `tests/integration/investitionen/investitionen_kaufzeitpunkt_test.gd` (neu; Koordinator 2026-12-20: Integration statt Unit, weil echte Systeme und Regeldaten-Datei)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/investitionen/investitionen_kaufzeitpunkt_test.gd` — must exist and pass

**Status**: [x] Created, Integrationstest grün

---

## Dependencies

- Depends on: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`, `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: `production/epics/investitionen/story-017-determinismus-live-nachholen-laden.md`

---

## Completion Notes

- Test: `tests/integration/investitionen/investitionen_kaufzeitpunkt_test.gd`. Echte Produktionssysteme aus `HostSysteme`, echter `KommandoDienst` mit `KernZustand`, echter `EreignisLauf`; kein voller `Kern` (der Dienst prüft Zustand selbst). Kassen-Ausgangswert 7 300 000 über `WirtschaftSeams`.
- AC-10 (erster Teil): `test_ac10_ki_gibt_zwei_kaeufe_in_einer_sekunde_nur_der_erste_wirkt`, `test_ac10_kasse_bleibt_in_den_folgesekunden_unveraendert_und_nie_negativ`.
- AC-12: `test_ac12_plus_21599_...`, `test_ac12_plus_1_...`, `test_ac12_plus_43200_...`, `test_ac12_es_gibt_kein_kaufenster_...`, `test_ac12_nachholen_und_pausiert_...`, `test_ac12_ki_kauft_in_nachholen`.
- Review 2026-12-20: Test nach tests/integration verschoben, Rückkehr nach Live (`zeigen()`, `uhr_erreicht()`) geprüft, KI-Pausiert-Zweig entfernt, Läufe aufgeteilt.
- Keine Befunde im Produktcode.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Test liegt unter tests/integration (echte Systeme und Regeldaten-Datei), Rückkehr nach Live geprüft, erzwungener Pausiert-Zweig der KI gestrichen, Kaufmarken in allen Läufen geprüft, Herleitungen kommentiert, Läufe getrennt. Offen: Obergrenze ein Kauf je Sekunde der echten KI (KI AC-39). Eigener Lauf grün: investitionen_kaufzeitpunkt_test (11 Fälle).
