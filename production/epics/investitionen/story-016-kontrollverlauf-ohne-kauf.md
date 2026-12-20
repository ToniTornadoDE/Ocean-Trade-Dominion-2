# Story 016: Kontrollverlauf ohne Kauf und abgelehnte Käufe im Kontrollverlauf

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 3, 7, 8, 11; Edge Cases „Nachweis und Kontrollverlauf“; AC-32, AC-33)
**Requirement**: `TR-investitionen-003`, `TR-investitionen-006`, `TR-investitionen-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Kontrollverlauf rechnet ohne einen Eingriff. Fehlt ein Linien- oder Kaikauf, entfallen Kaufzeile und Netzänderung, und die Kasse der Kontrolle ist genau um den Preis höher. Fehlt eine Maßnahme und reicht dort die Kasse für einen späteren geloggten Kauf nicht, lehnt der Kern den Kauf schon in der Prüfung ab, ohne E. Weil „erschlossen“ nur vorgeprüft wird, läuft eine geloggte Linie auch ohne die Erschließung im Kontrollverlauf.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Kontrollverläufe, Entscheidung 5); ADR-0006 (§3 Kontrollaufträge); ADR-0005 (§4 Ablehnung im Kontrollverlauf ohne E)
**ADR Decision Summary**: Der Kontrollverlauf startet aus dem Zwischenstand und rechnet ohne den Eingriff; ein geloggtes Kommando, dessen Prüfung dort scheitert, wird abgelehnt, und E bleibt gleich. Stabile Kennungen sichern, dass Stammobjekte in beiden Verläufen dieselbe `quelle` haben.
**ADR Version**: ADR-0001 2026-12-13; ADR-0006 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Kontrollaufträge je Fenster: je Investition mit Platz ein Verlauf ohne sie.
- Forbidden: Ein Kontrollrechner rechnet nie über seine `HaltMarke` hinaus; der Nachweis schätzt nie einen Wert.
- Guardrail: Kontrollverlauf über 48 h wartet auf Messung A (ADR-0006 Performance Implications).

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-32** GIVEN Szenario `IN` ohne KI, WHEN ein Kontrollverlauf ohne `linie_kaufen` von +7200 bis +86 400 rechnet, THEN ist seine `kasse` um genau 2 000 000 höher als im Hauptverlauf, die Linie [1, 3] fehlt dort, das Schiff aus Tag 2 hat in beiden Verläufen dieselbe `quelle`, und E bleibt unverändert. Ohne `kai_kaufen` von +10 800 ist die Differenz 3 000 000. `region_erschliessen` und `schiff_kaufen` werden in keinem Kontrollverlauf weggelassen.
- [x] **AC-33** GIVEN `kasse` 6 150 000 bei +0, eine Maßnahme des `MA-Double` mit ID m bei +60 und das `FA-Double`, das nur bei wirksamer Maßnahme 400 TEU 1→2 abliefert (2 100 000), WHEN bei +25 200 `region_erschliessen(2)` und bei +28 800 `linie_kaufen([1, 3], 0)` geloggt sind und der Kontrollverlauf ohne m rechnet, THEN ist im Hauptverlauf `kasse` nach dem Stichtag 8 050 000 und nach beiden Käufen 50 000. Im Kontrollverlauf ist `kasse` 5 950 000, `region_erschliessen` wird mit `kasse_reicht_nicht` abgelehnt, E bleibt unverändert, und `linie_kaufen` läuft trotzdem: Die Linie [1, 3] entsteht ohne erschlossene Region 2, `kasse` ist 3 950 000.

---

## Implementation Notes

*Aus ADR-0001, ADR-0006 §3 und ADR-0005 §4:*

- Kontrollverlauf und stabile Kennungen gibt es schon (simulationskern/033, simulationskern/034); die Story prüft das Verhalten der Kaufkommandos darin und ergänzt in Investitionen nur, was dafür fehlt.
- Der Nachweis selbst (Messwerte, Ergebnis je Eingriff) gehört dem Nachweis-Epic; hier zählen nur Kasse, Netz, `quelle` und E der Verläufe.

---

## Out of Scope

- Nachweis-Epic: Messwerte und Ergebnis je Eingriff, „Einmalig gezahlt“.
- Story 011: Kontingent `investitionen_nachweis_max` (AC-16).

---

## Files

- `tests/integration/investitionen/investitionen_kontrollverlauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_kontrollverlauf_test.gd`

**Status**: [x] Erstellt, 8 Tests grün (`tests/integration/investitionen/investitionen_kontrollverlauf_test.gd`)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: None

---

## Completion Notes

- Test: `tests/integration/investitionen/investitionen_kontrollverlauf_test.gd` (8 Fälle). AC-32: je ein Fork vor `linie_kaufen` (+7200), Differenz Kasse 2 000 000 (Linie) und 3 000 000 (Kai), Linie [1, 3] fehlt, Schiff Tag 2 gleiche `quelle`, E gleich, Region und Schiff ohne Eingriffs-ID und in beiden Verläufen wirksam. AC-33: Hauptverlauf 8 050 000 / 50 000; Fork ohne m: `kasse_reicht_nicht` für die Region (abgelehnter Log-Index 1), E gleich, Linie läuft, Kasse 3 950 000; Gegenprobe mit m im Fork liefert 2 100 000 und nimmt die Region an.
- Aufbau: echte Systeme aus `HostSysteme` mit `IN-Welt`, echter `KommandoDienst`, echte `KernFork` und `Kontrollverlauf` (Nachweis `null`). Kein voller Kern, darum kein `kontroll_grenzen_setzen` (der Nachweis gehört dem Nachweis-Epic).
- Abweichung: Startkasse für AC-32 auf 40 000 000 gesetzt (die Kaufsummen übersteigen 10 Mio.); nur Unterschiede zählen.
- Fixture-Fehler behoben (`tests/support/investitionen/in_szenario.gd`): `spieler_kommandos()` baute `linie_kaufen` ohne `stammobjekte_neu`. Die Prüfung nahm das Kommando an, die Anwendung scheiterte (E +1, Log-Eintrag bleibt, keine Buchung, keine Linie). Jetzt nutzt sie `Investitionen.linie_nutzdaten`/`kai_nutzdaten`; die `NUTZ_*`-Konstanten sind String wie in der Hülle. Test: `test_szenario_spieler_kommandos_werden_angenommen_und_buchen_je_kauf`.
- AC-33 nutzt ein eigenes Double statt des `FA-Doubles` aus Wirtschaft. Planer und `HaltMarke` mit Kontingenten werden hier nicht geübt (siehe AC-16 in `investitionen_eingriffs_ids_test`).
- `FA-Double` überschreibt `kopieren()` nicht; der Test nutzt eine eigene Klasse `MassnahmeMitLieferung` (MA und FA in einem, Stelle `fracht`, weil die API-Matrix `fracht>wirtschaft` nur dort erlaubt).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Fixture-Fehler in in_szenario.gd (linie_kaufen ohne stammobjekte_neu, angenommen, aber in der Anwendung gescheitert), neuer Test schickt die Spielerkommandos des Szenarios durch den Dienst und prüft die Buchung je Kauf, Abweichungen (eigenes Double statt FA-Double, Planer und HaltMarke nicht geübt) vermerkt. Offen (Befund Produktcode): Die Prüfung nimmt linie_kaufen ohne stammobjekte_neu an, die Anwendung scheitert danach. Eigener Lauf grün: investitionen_kontrollverlauf_test (8 Fälle).
