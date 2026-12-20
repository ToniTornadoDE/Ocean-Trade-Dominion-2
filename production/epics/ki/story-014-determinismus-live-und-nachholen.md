# Story 014: Determinismus: zweimal gleich, Live gleich Nachholen

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 9; Edge Case „Nachholen viele Tage“; AC-30 Z.514, AC-31 Z.515)
**Requirement**: `TR-ki-005`, `TR-ki-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die KI zieht keinen Zufall und rechnet nur in Ganzzahl; gleicher Zustand ergibt dasselbe Kommando. Sie wächst in der Abwesenheit wie in der Anwesenheit (Säule 4). Diese Story beweist es über 8 Tage `KI-Lauf`: zweimal gleich, live gleich nachgeholt, auch mit Tab-Schließen.

**ADR Governing Implementation**: ADR-0001 (Determinismus, Nachholen in Scheiben); ADR-0008 (Golden-Run, Zufallsprotokoll); ADR-0005 (§7)
**ADR Decision Summary**: Der Kern rechnet in Nachholen wie live; der Golden-Run vergleicht Log und Prüfsumme bitgleich.
**ADR Version**: ADR-0001 2026-12-13; ADR-0008 2026-12-07; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless; keine Wanduhr im Test (Uhr über `UhrPort`).

**Control Manifest Rules (Core Layer)**:
- Required: kein Zufall außer über `zufall_wert`, keine Fließkommazahl im Simulationspfad (Architektur-Scan).
- Required: KI-Kommandos werden in jedem rechnenden Zustand angenommen — Z.351.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-30** (Z.514) GIVEN `KI-Lauf`, WHEN er zweimal läuft, THEN ergeben beide dieselbe Folge von KI-Kommandos (Zeitstempel, Art, Nutzdaten, Log-Index) und dasselbe P; das Zufallsprotokoll zählt während aller 192 `ki_zug` 0 Aufrufe; der letzte Zufallsindex bleibt für jede Ereignisart mit Quelle `q(K2)` bei −1.
- [x] **AC-31** (Z.515, Integration) GIVEN `KI-Lauf`, WHEN er einmal live bis +691 200 läuft und einmal ab einem Spielstand bei +0 per Nachholen in Zeitscheiben, THEN enthalten beide genau 192 Züge (+3600 bis +691 200), dieselbe KI-Kommandofolge und dasselbe P; dasselbe gilt für eine dritte Variante mit Tab-Schließen bei +100 000 und +400 000.

---

## Implementation Notes

- Tab-Schließen nach dem Muster der Investitionen-Story 017 (Speichern, neuer Kern, Laden, Nachholen).
- **Folgeauftrag außerhalb dieses Epics:** `ereignisse/story-014` AC-17 lief mit dem KI-Stub (Deviation ADVISORY). Nach dieser Story mit echter KI erneut ausführen; das ist ein Ereignisse-AC, kein KI-AC, und wird hier nur als Freigabe genannt.

---

## Out of Scope

- Fork und Kontrollverlauf (story-015); Messung `ki_zug_us` (story-018).

---

## Files

- `tests/integration/ki/ki_determinismus_test.gd` (neu)
- `tests/fixtures/ki-reederei/ki_szenarien.gd` (geändert: `aufbauen(s, gruenden, uhr_start_s)`, neu `aus_stand_laden`, Port-Bindung wie im Host)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_determinismus_test.gd` — must exist and pass

**Status**: [x] Created, 6 Fälle, grün

---

## Dependencies

- Depends on: `production/epics/ki/story-013-kommandoweg-ohne-journal-und-log-reihenfolge.md`, `production/epics/investitionen/story-017-determinismus-live-nachholen-laden.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`
- Unlocks: `production/epics/ki/story-015-fork-und-kontrollverlauf.md`; Wiederholung von AC-17 in `production/epics/ereignisse/story-014-integration-unabhaengigkeit-und-determinismus.md`


---

## Completion Notes

- **AC-30**: `test_ac30_ki_lauf_zweimal_gleich_ohne_zufall_der_ki` (192 Züge je Lauf, gleiche KI-Kommandos mit Log-Index, gleiches P, E 0; `ZufallZustand` ohne Eintrag mit Kontoquelle von Besitzer 2, `ki_zug` bei -1, Zustand sonst nicht leer). Gegenläufe: `test_ac30_gegenlauf_abweichung_wird_erkannt` (anderer Weltseed ändert P, Seam-Kasse ändert KI-Folge), `test_ac30_gegenlauf_zufallsziehung_der_ki_wird_erkannt` (eine Ziehung auf der KI-Quelle kippt die Prüfung), `test_ac30_ki_hat_keine_zufallsquelle` (kein Einhängepunkt, kein Zufall im Quelltext von `src/systeme/ki/`).
- **AC-31**: `test_ac31_live_gleich_nachholen_ab_stand_bei_0` (Live in 5-s-Schritten gegen Stand bei +0, geladen und in einem Sprung nachgeholt: 192 Züge, gleiche Folge, gleiches P) und `test_ac31_tab_schliessen_bei_100000_und_400000_ergibt_dasselbe` (Speichern, neuer Kern, Laden, Nachholen von 60 000 s und 150 000 s; 17 und 41 Züge in den Lücken, insgesamt 192).
- Lücke aus ki/013 geschlossen: `Szenarien.aus_stand_laden` und `aufbauen(s, false)` (Welt ungegründet, Zustand Laden).
- Fixture bindet die Port-Quelle der KI wie `Host._ki_port_binden` (sonst blieb die KI in `HostStart`-Aufbauten stumm; ohne diese Bindung wären die Vergleiche leer gewesen). Bestehende Tests setzen weiter den festen Port.
- Zugzähler über `KiReederei.lage_beobachter`. Kein Nicht-Determinismus im KI-Code gefunden. Folgeauftrag ereignisse/014 AC-17 (echte KI) bleibt beim Koordinator.
- Abschluss (Koordinator, 2026-12-20): kein src-Code geändert, nur Tests und Testgerüst; Review entfallen. AC-30 und AC-31 im echten Kern mit Gegenläufen belegt, kein Nicht-Determinismus in der KI. Das Testgerüst kann jetzt ungegründet bleiben und aus einem Stand laden; damit ist AC-32 aus ki/013 nachgetragen. Offen außerhalb des Epics: ereignisse/014 AC-17 mit echter KI. Eigene Läufe grün: 14 Ordner.
