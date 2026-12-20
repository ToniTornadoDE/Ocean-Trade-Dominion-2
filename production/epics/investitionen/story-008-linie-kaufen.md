# Story 008: Kommando `linie_kaufen` mit Kaufpreis in den Nutzdaten

> **Epic**: Investitionen und Netzstile
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 2 bis 4, 7; Kommandotabelle Zeile `linie_kaufen`; AC-8, AC-11, Zeilen `linie_kaufen` mit `preis_abweichend` in AC-27)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-002`, `TR-investitionen-003`, `TR-investitionen-005`, `TR-investitionen-006`, `TR-investitionen-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`linie_kaufen` hängt die Teilprüfung und Teilwirkung `linie_anlegen` von Liniennetz in den Kaufrahmen aus Story 005. Neu sind der Kaufpreis in den Nutzdaten mit dem Grund `preis_abweichend` zwischen den Gründen von Liniennetz und denen von `kauf_pruefen` sowie die Eingriffs-ID: Das Kommando trägt eine, Kaufzeile und neue Linie speichern sie nicht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Prüfung, Kaufpreis in den Nutzdaten Z.133, §6 `quelle`, §8 Investitionen → Liniennetz); ADR-0001 (Entscheidung 5, Eingriffs-IDs); ADR-0002 (§9 Schritt 11)
**ADR Decision Summary**: Der Kaufpreis steht in den Nutzdaten, damit ein Kommando aus dem Journal nach einem Regeldatenwechsel nie einen anderen Preis bucht, als der Nachweis abgelegt hat. Die Eingriffs-ID vergibt der Kern; sie steht nur in Kommando, Log und Nachweis-Eintrag.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13; ADR-0002 2026-12-16

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

**Control Manifest Rules (this layer)**:
- Required: Neue IDs im Kommando nur über `stammobjekte_neu`, `neue_quellen` und `eingriff_anfordern`; Besitzer 1 vergibt in Bereich 0.
- Forbidden: Kein Fachsystem trägt, kopiert oder gibt Tags zurück; `kommando_pruefen` bleibt wirkungsfrei auch für die Teilprüfung von Liniennetz.
- Guardrail: Prüfkette mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-8** GIVEN `kasse` 10 000 000, WHEN `linie_kaufen([1, 2, 3], 0)` mit Eingriffs-ID a angenommen ist, THEN lautet das Aufrufprotokoll der Wirkung: Ziel-Prüfung, `kauf_pruefen(1, 2 000 000)`, `kauf_buchen(1, 2 000 000, linie, –)`, dann die Teilwirkung `linie_anlegen` mit denselben Nutzdaten und der vorgemerkten `quelle`. `kasse` ist in derselben Sekunde 8 000 000.
- [ ] **AC-11** GIVEN den Startzustand der Besitzer 1 und 2 und `kasse` 20 000 000, WHEN Besitzer 1 nacheinander `linie_kaufen([2, 1], 0)` (abgelehnt, `linie_doppelt`), `schiff_kaufen(1, K)` und `linie_kaufen([1, 2, 3, 4], 0)` gibt und Besitzer 2 `schiff_kaufen(5, K)`, THEN hat das Schiff von Besitzer 1 die `quelle` 8 388 608, die Linie von Besitzer 1 8 388 609 und das Schiff von Besitzer 2 20 971 522. Jede steht in den Nutzdaten ihres Log-Eintrags. Die Ablehnung verbraucht keinen Zähler. `region_erschliessen` und `kai_kaufen` vergeben keine `quelle`.
- [ ] **AC-27** (Zeilen `linie_kaufen` mit Kaufpreis) GIVEN [1, 3] bei erschlossener Region 2, WHEN `linie_kaufen` mit Kaufpreis 1 999 999 statt 2 000 000 und `kasse` 0 läuft, THEN lautet der Grund `preis_abweichend`; mit richtigem Kaufpreis und `kasse` 1 999 999 lautet er `kasse_reicht_nicht`. Die Ablehnung lässt Log, P, E, Kasse und Zähler unverändert.

---

## Implementation Notes

*Aus ADR-0005 §4, §6 und ADR-0001 Entscheidung 5:*

- Reihenfolge in der Prüfung dieses Systems: eigene Nutzdaten, `LiniennetzApi.linie_anlegen_pruefen(besitzer, haefen, stufe)` mit dessen Gründen (`haefen_zahl`, `hafen_unbekannt`, `linie_doppelt`, `linien_max`, `takt_ungueltig` …), dann `preis_abweichend` (Kaufpreis ≠ `kaufpreis_von(linie)`), dann `kauf_pruefen`.
- Die Wirkung wiederholt den Vergleich mit dem Kaufpreis; gebucht wird der Preis aus den Nutzdaten nur, wenn er gleich `kaufpreis_von(linie)` ist.
- Die Eingriffs-ID fordert der Sender über `eingriff_anfordern` an (nur Spielerkommandos); die KI sendet mit Eingriffs-ID 0 (Manifest „Sender“). Das System selbst speichert keine ID.
- „erschlossen“ prüft dieses Kommando nicht (Regel 11); das macht `kauf_vorpruefen` in Story 010.
- Ab dieser Story meldet `kommandoarten()` zusätzlich `linie_kaufen` an (Nummer 40).

---

## Out of Scope

- Story 011: Zähler der Eingriffs-IDs über alle Kaufarten und Kontingent (AC-14, AC-16).
- Story 013: übrige Zeilen von AC-27 mit echten Teilprüfungen.
- Story 015: Integration mit echtem Liniennetz (AC-29).

---

## Files

- `src/systeme/investitionen/investitionen.gd` (Kommandoart, Prüfung, Anwendung)
- `tests/unit/investitionen/investitionen_linie_kaufen_test.gd` (neu)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (erwartete Liste von `kommandoarten()` um `linie_kaufen` erweitern)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_linie_kaufen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`, `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`, `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`
- Unlocks: `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`
