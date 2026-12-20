# Story 027: Integration: Neun Tage Abwesenheit und Nachweis-Vorlauf

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, Wartet und Wird gerechnet; Edge Case „neun Tage“; AC-55)
**Requirement**: `TR-nachweis-007` (Kontrollverläufe im Nachweis-Vorlauf, Rest neben Live); `TR-nachweis-004` (Hauptwert an der Grenze, auch mitten im Nachholen; zweites Öffnen ändert ihn nicht)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach langer Abwesenheit endet das Fenster an `fenster_max_s`; der Hauptwert wird im Nachholen gesichert, die Aufträge sind fällig und rechnen im Nachweis-Vorlauf mit eigenem Budget (`nachweis_vorlauf_us`). Die Kern-Seite (Vorlauf, Sichern an der Grenze) prüfen simulationskern/040 und Kern AC-70; diese Story prüft, was der Nachweis daraus zeigt.

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (Scheibenbudget, Drosselung); ADR-0006: Prognose- und Nachweis-Pipeline (§1 Planer, §3 Fälligkeit und Sichern im Nachholen); ADR-0001: Simulationskern (Entscheidung 3, Nachweis-Vorlauf)
**ADR Decision Summary**: Fällige Aufträge rechnen im Nachholen im Nachweis-Vorlauf, der Rest neben Live; neben einer laufenden Prognose mindestens `kontroll_anteil_min`. Bei Drosselung ruhen sie ohne Versuchsverbrauch. Der Hauptwert wird innerhalb der Scheibe gesichert und nie überschrieben.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fake-Budget nach ADR-0008 (`FakeScheibe`, ereigniszählend); echte Rechenzeiten erst an Prüfpunkt A.

**Control Manifest Rules (Feature)**:
- Required: Planer verteilt je Bild Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Prognose, Kontrollverläufe (ADR-0006 §1).
- Forbidden: Ein gesicherter Hauptwert wird nie überschrieben.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-55), auf diese Story zugeschnitten:*

- [x] **AC-1 Fertig im Vorlauf (GDD AC-55, erster Teil).** GIVEN E1, 9 Tage Abwesenheit und ein Fake-Budget, bei dem die Kontrollverläufe im Nachweis-Vorlauf fertig werden, WHEN die App geöffnet wird, THEN rechnen die Kontrollverläufe im Zustand Nachholen, im ersten Snapshot in Live steht der Eintrag auf Bereit, die Lesesicht zeigt Fensterlänge 172 800 s mit dem Zusatz „Fenster 48 h“, und „Nachweis wird gerechnet“ erscheint nicht.
- [x] **AC-2 Rest neben Live (GDD AC-55, zweiter Teil).** GIVEN dieselbe Lage, aber ein Fake-Budget, bei dem `nachweis_vorlauf_us` vor dem Ende der Verläufe verbraucht ist, THEN steht der Eintrag beim Übergang nach Live auf „Wird gerechnet“ und wird neben Live mit demselben `ergebnis_BE` fertig wie in AC-1.
- [x] **AC-3 Zweites Öffnen.** Ein zweites Öffnen nach AC-1 oder AC-2 ändert keinen Wert des Eintrags.

---

## Implementation Notes

- AC-2 braucht den Zustand „Wird gerechnet“ (Story 018, offener Punkt zur Quelle).
- Testaufbau mit `EchterKernAufbau`, Fake-Speicher und `FakeScheibe`; die Abwesenheit entsteht über die Zielzeit des Öffnens.

---

## Out of Scope

- Zeitgrenze des Vorlaufs (Kern, ADR-0001 AC-Vorschlag „Vorlauf“); Sichern an der Grenze (Kern AC-70).

---

## Files

- `tests/integration/nachweis/nachweis_vorlauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_vorlauf_test.gd` — must exist and pass

**Status**: [x] Created, 3 Tests grün (etwa 30 s Laufzeit)

---

## Completion Notes

- Tests (`tests/integration/nachweis/nachweis_vorlauf_test.gd`): AC-1 `test_ac1_kontrolle_rechnet_im_nachholen_und_ist_in_live_bereit` (inkl. zweites Öffnen), AC-2 `test_ac2_kleines_kontingent_laesst_rest_neben_live_rechnen_mit_gleichem_ergebnis`, AC-3 `test_ac3_zweites_oeffnen_nach_rest_neben_live_aendert_keinen_wert` (zweites Öffnen nach AC-1 steckt im AC-1-Test).
- Aufbau: echter Kern über `EchterKernAufbau`, Öffnen wie im Host (Tab verstecken, Uhr 9 Tage vor, Tab zeigen, Bilder). Kontingent über Klasse B `nachweis_vorlauf_us`: 2 000 000 (beide Verläufe im Vorlauf) und 1 (nach dem ersten Verlauf verbraucht; die FakeScheibe des Aufbaus zählt 100 µs je Verlauf).
- Abweichung: Das Fenster enthält zwei Eingriffe (E1 Takt, E2 Schiffszahl), also drei Kontrollaufträge (E1, E2, Verlauf ohne alle). Das Budget des Vorlaufs gilt nur zwischen Verläufen (`src/kern/nachweis_vorlauf.gd:67-70`); ein begonnener Verlauf läuft ganz. Ein Rest neben Live braucht daher mindestens zwei fällige Verläufe. Mit nur E1 (k = 1, GDD AC-57) gibt es nur einen Verlauf, und der läuft immer im Vorlauf.
- Fall 2 belegt: Bei Kontingent 1 ist im Vorlauf genau der Verlauf von E1 fertig, offen bleiben E2 und der Verlauf ohne alle (`offene_in_reihenfolge()` = [2, 0]). Der Nachweis gibt die Ergebnisse eines Fensters erst frei, wenn alle Verläufe fertig sind (GDD Regel 7); beim Übergang nach Live ist daher kein Eintrag Bereit, obwohl der Verlauf von E1 schon steht.
- Vorschlag an den Koordinator (GDD nicht geändert): GDD AC-55 sollte „mindestens zwei fällige Verläufe im Fenster“ präzisieren.
- Echter Kern hat die Fenstergrenze `fenster_max_s` = 172 800 s; die Lesesicht zeigt `laenge_s` 172 800.

---

## Dependencies

- Depends on: `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`, `production/epics/simulationskern/story-040-nachweis-vorlauf-und-fensterende.md`
- Unlocks: None
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Fall 2 gegen den Code erklärt und belegt (im Vorlauf ist genau E1 fertig, das Budget gilt nur zwischen Verläufen, offen bleiben E2 und der Verlauf ohne alle, freigegeben wird erst mit allen Verläufen), Totcode entfernt, E2 im Nachholen beobachtet, Konstante statt Literal. Offen: GDD AC-55 sollte mindestens zwei fällige Verläufe im Fenster verlangen (Vorschlag an den Nutzer). Eigener Lauf grün: nachweis_vorlauf_test (3 Fälle).
