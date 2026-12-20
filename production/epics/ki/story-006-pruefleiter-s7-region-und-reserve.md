# Story 006: Prüfleiter-Gerüst, S7 Region und Reserve

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L (1 bis 2 Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 4, 5 S7, 8; Formel „Reserve“ Z.139–155; Edge Case „Heimatregion des Spielers leer“; AC-8 Z.480, AC-9 Z.481, AC-49 Z.531)
**Requirement**: `TR-ki-004`, `TR-ki-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Zug geht S1 bis S8 durch; greift eine Stufe, baut sie ihr Kommando, ruft bei Käufen `kauf_vorpruefen` und dann `kommando_pruefen`. Besteht beides, sendet der Zug das Kommando (Eingriffs-ID 0, ohne Journal) und endet; sonst geht er weiter. Diese Story baut das Gerüst mit leeren Stufen S1 bis S6 und S8 und füllt S7 und die Reserve. S7 ist der erste Zug jeder Partie.

**ADR Governing Implementation**: ADR-0005 (§4 Kommandos, §7 Sender und `kauf_vorpruefen`); ADR-0001 (Ganzzahl, `rund_div`)
**ADR Decision Summary**: Die KI sendet im `ki_zug` höchstens ein Kommando über den `KommandoPort` des eigenen Verlaufs, ohne Journal, mit Eingriffs-ID 0; `kauf_vorpruefen` ist eine wirkungsfreie Abfrage, höchstens viermal je Zug.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`, kein `float`; Geld als Rohzahl; typisierte Rückgaben mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet im `ki_zug` höchstens ein Kommando, Besitzer 2 bis 4, Eingriffs-ID 0, ohne Journal — Z.351.
- Required: `kauf_vorpruefen` höchstens viermal je Zug — Z.353.
- Forbidden: kein Zufall, keine Fließkommazahl im Fachsystem (Architektur-Scan).

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-8** (Z.480) GIVEN `KI-Welt` ohne Ladung, WHEN der Zug +3600 läuft, THEN gibt er `region_erschliessen(4)`; S1 bis S6 greifen nicht; Bedingung 6 000 000 + 1 600 000 ≤ 10 000 000; das Aufrufprotokoll zeigt genau 1 `kauf_vorpruefen` und 1 `kommando_pruefen`; am Sekundenende ist `kasse` 4 000 000. Region 1 (150 sm) wird als Heimatregion von Besitzer 1 übergangen; Region 5 verliert den Gleichstand bei 220 sm durch die größere Kennung.
- [x] **AC-9** (Z.481) GIVEN `KI-Welt` ohne Ladung und einen Seam, der die `kasse` von Besitzer 2 bei +100 auf 200 000 000 setzt, WHEN die Züge +3600 bis +21 600 laufen, THEN geben sie nacheinander `region_erschliessen` für 4, 5, 2, 6 und 1 zu 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600; bei +18 000 ist `kasse` 65 782 400; der Zug +21 600 gibt kein Kommando.
- [x] **AC-49** (Z.531) GIVEN `KI-Welt` ohne Ladung und ein Double der Lesesicht `identitaet_lesen()`, das für Besitzer 1 `heimatregion` leer liefert, WHEN der Zug +3600 läuft, THEN gibt er `region_erschliessen(1)` (150 sm, nicht mehr übergangen); am Sekundenende ist `kasse` 4 000 000; das Leseprotokoll zeigt für Besitzer 1 nur den Zugriff auf `heimatregion`.

---

## Implementation Notes

- `ki_reserve = ki_reserve_tage · Σ_c n_c · betriebskosten_tag_c` mit der Flotte vor dem Kauf. Die Formel entsteht hier, weil S7 sie braucht; ihr Kriterium AC-21 prüft story-007 zusammen mit der S4-Grenze.
- S7: Region mit dem kürzesten Abstand ihres nächsten Hafens zum Hub; Heimatregion von Besitzer 1 zuletzt (entfällt, wenn leer); Gleichstand kleinere Kennung; Bedingung `kasse ≥ region_preis(n) + ki_reserve`. Hub nach Regel 6 (ohne Linien außer der Startlinie: Heimathafen).
- Kommandos bauen wie Investitionen (`region_erschliessen` über die Nutzdaten der Investitionen); der Zug merkt sich für S8 den ersten Kauf, der nur an der Kasse scheiterte (Ausbau in story-009).
- Aufrufprotokoll je Zug aus story-002.

---

## Out of Scope

- S1, S4 (story-007), S6 (story-008), S8 (story-009), S2, S3, S5 (story-010).

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (neu), `src/systeme/ki/ki_formeln.gd` (neu: `ki_reserve`)
- `src/systeme/ki/ki_reederei.gd` (ändern: Leiter im Zug, Senden über den `KommandoPort`)
- `tests/unit/ki/ki_s7_region_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s7_region_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ki/ki_s7_region_test.gd` (11 Fälle), dazu `tests/integration/ki/ki_s7_region_kern_test.gd` (3 Fälle: Kassenstände am Sekundenende brauchen den echten Kern)

---

## Dependencies

- Depends on: `production/epics/ki/story-005-lesezugriffe-und-lagebild.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-012-ki-kaeufe-und-kaufzeitpunkt.md`
- Unlocks: `production/epics/ki/story-007-s1-zuteilen-s4-schiff-und-klasse.md`

---

## Completion Notes

- Neu: `ki_pruefleiter.gd` (Leiter, nur S7 gefüllt; `erster_kassenmangel` für S8 in story-009), `ki_formeln.gd` (`ki_reserve`). `KiReederei` bekommt `welt: WeltLeser` als dritten Konstruktorparameter, `kommando_port_setzen(port)` und `fork_verdrahten(port)`; der Zug sendet höchstens ein Kommando (ID 0, ohne Journal). Test-Seam `aufruf_beobachter`.
- Nutzdaten von `region_erschliessen` als Wörterbuch `{"region": n}` mit eigenen Konstanten (kein Klassenbezug, Scan grün).
- Fremde Datei: `src/host/host_systeme.gd`, eine Zeile (`welt` an `KiReederei.new`), zwingend für die Weltdaten.
- Offen: Der Hauptverlauf bekommt den `KommandoPort` noch nicht vom Host (`kommando_port_setzen` muss nach dem Bau des Kerns gerufen werden; Kern/Host sind fremde Bahnen). Ohne Aufruf sendet die KI im echten Spiel nichts. Die Integrationstests rufen es selbst.
- AC-49 im Kern: Register-Wrapper ersetzt nur die Sicht `identitaet` (Heimatregion 0).
- Das Lagebild brauchte nichts Neues; Hub/Distanz/Betriebskosten kommen aus den Weltdaten.
- Abschluss (Koordinator, 2026-12-20): Review (cavecrew-reviewer): 0 blocker, 2 major, 7 minor; majors (fail-open Vorprüfung, Fork-Test) und 6 minor behoben, Fund 'Sendeergebnis zählen' bewusst nicht umgesetzt (GDD Regel 10: ohne Wirkung, ohne Fehlerzähler). Host bindet die KI über eine Port-Quelle (kern.kommando_dienst), damit Gründung und Laden den neuen Dienst nutzen; Ladefall ohne eigenen Test. Eigene Läufe grün: unit/integration ki, integration host, einstieg, spielstand, prognose, nachweis, investitionen, ereignisse, simulationskern, unit simulationskern.
