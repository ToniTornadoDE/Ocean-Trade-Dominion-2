# Story 013: Formel `erklaerwert_rang`

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 9; Formel `erklaerwert_rang`; Edge Cases „`gew_wz_pm` auf 0“, „`schiff_kaufen` scheitert im Kontrollverlauf“; AC-19 bis AC-26)
**Requirement**: `TR-nachweis-011` (Ganzzahl, deterministisch). Eine eigene TR-ID für die Formel gibt es im Register nicht; der Satz, den sie speist, gehört zu `TR-nachweis-012`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Satz nennt das Warum: den Erklärwert mit der größten Bedeutung, sofern er dasselbe Vorzeichen wie das Ergebnis hat und mindestens `ursache_min_pm` davon erreicht. Die Formel wiegt Δteu mit dem mittleren Erlös je TEU, Δwartezeit mit den mittleren Betriebskosten je Schiff und Tag und Δwartend mit dem mittleren Erlös. Die Betriebskosten selbst sind keine Ursache.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fließkomma-Scan, deterministische Tests); ADR-0005: Fachsystem-Modulvertrag (§7 Lesewege: Schiffe für `n_c`, Wirtschaft für `erloes_grund`)
**ADR Decision Summary**: Reine Ganzzahl-Rechnung, Division nur über `rund_div`; die Eingaben kommen über die erlaubten Lesewege des Nachweises.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Größtes Produkt `|Δws| · bk` ≤ 1,73 · 10^17 < 2^63 bei höchstens 1 000 Schiffen und 172 800 s; geteilt wird vor der Gewichtung.

**Control Manifest Rules (Feature / Global)**:
- Forbidden: Fließkomma; Division außer `rund_div` und `ab_div`.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-19 bis AC-26), auf diese Story zugeschnitten:*

- [x] **AC-1 Beispiel und Wartezeit (GDD AC-19, AC-20).** GIVEN die Werte aus GDD AC-6 und drei K im Hauptverlauf am Fensterende, THEN ist m = 5 250, bk = 800 000, c_teu = +630 000, c_wt = −10 500 und `ursache` = 1; mit Δws = +7 200 und `gew_wz_pm` 1000 ist c_wz = −66 667 und `ursache` bleibt 1. GIVEN Δws = −14 400, `ergebnis` = +200 000, `basis` = 1 000 000, Δteu = +2 bei m = 5 000 und Δbetrieb = 0, THEN ist c_wz = +133 333 und `ursache` = 2.
- [x] **AC-2 Gewicht 0 und wartende Fracht (GDD AC-21, AC-22).** GIVEN `gew_wz_pm` = 0 und die Werte aus AC-1, THEN ist c_wz = 0 und die Rangfolge arbeitet mit zwei Werten. GIVEN `ergebnis` = +300 000, `basis` = 500 000, erl_H + erl_X = 1 050 000 bei 200 TEU, Δteu = +19, Δw = −40, THEN ist c_teu = +99 750, c_wt = +105 000 und `ursache` = 3.
- [x] **AC-3 Mindestanteil und Gleichstand (GDD AC-23, AC-24).** GIVEN `ergebnis` = +100 000, `basis` = 1 000 000, m = 5 000, Δteu = +4, sonst 0, THEN ist c_teu = 20 000 und `ursache` = 1; mit `ursache_min_pm` = 201 ist `ursache` = 0. GIVEN m = 5 000, `ergebnis` = +100 000, Δteu = +10 und Δw = −20, THEN ist c_teu = c_wt = +50 000 und `ursache` = 1 (kleinerer Index).
- [x] **AC-4 Keine Ursache und Nenner 0 (GDD AC-25, AC-26).** GIVEN `ergebnis` = +100 000 bei Ebene 2 und alle c_v ≤ 0, THEN ist `ursache` = 0; bei Ebene 0 ist `ursache` = 0, auch wenn ein c_v das Mindestmaß erreicht. GIVEN teu_H + teu_X = 0, THEN ist m = `erloes_grund` = 2 000; GIVEN Σ n_c = 0, THEN ist bk = 0 und c_wz = 0 ohne Division durch null.

---

## Implementation Notes

- `n_c` je Klasse im Hauptverlauf am Fensterende liest der Nachweis über die Schiffe-Lesesicht (`flotte(besitzer)`); `betriebskosten_tag` je Klasse aus den Regeldaten (Weltdaten); `erloes_grund` aus Wirtschaft. Die Werte am Fensterende hält der Nachweis beim Sichern des Hauptwerts (Story 008), weil die Formel sie erst beim Fertigstellen braucht.
- Gewichte und `ursache_min_pm` kommen aus Story 004, nicht als Konstanten.
- Beim Rest ist der verglichene Verlauf OhneAlle (Regel 11).

---

## Out of Scope

- Story 014: ungültiger Erklärwert setzt nur dessen c_v auf 0.
- Story 016: Text des Warum.

---

## Files

- `src/systeme/nachweis/formeln/nachweis_erklaerwert.gd` (neu)
- `tests/unit/nachweis/nachweis_erklaerwert_rang_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_erklaerwert_rang_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_erklaerwert_rang_test.gd` angelegt, grün (tests/unit/nachweis 6 Suiten, tests/unit/simulationskern 39 Suiten inkl. Architektur-Scans und fehler_melden, 0 Failures)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-004-stellschrauben-klasse-b.md`, `production/epics/nachweis/story-010-formeln-fenster-delta-und-basis.md`
- Unlocks: `production/epics/nachweis/story-014-wert-gueltig.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`

- Hinweis (nachweis/004): `Nachweis.stellschrauben()` und `schwellen_lesen()` werden in dieser Story zum ersten Mal genutzt; bis dahin gibt es nur die Übergabe und ihre Tests.

---

## Completion Notes

**Fertig**: AC-1 bis AC-4 mit Tests in `nachweis_erklaerwert_rang_test.gd` (10 Fälle grün).

**Dateien**: `src/systeme/nachweis/formeln/nachweis_erklaerwert.gd` (`NachweisErklaerwert.mittlerer_erloes_je_teu`, `mittlere_betriebskosten`, `beitraege`, `ursache`), Test. Beide neu.

**Entscheidungen**:
- Reine Funktionen mit Parametern; `gew_wz_pm`, `gew_wt_pm`, `ursache_min_pm`, `erloes_grund`, `n_c` und `betriebskosten_tag` kommen vom Aufrufer. `beitraege` liefert `[c_teu, c_wz, c_wt]`, `ursache` den Rang 1 bis 3 (0 = keine).
- `ursache` bekommt `stufe_idx` des Ergebnisses; bei 0 (Ebene 0) und bei `ergebnis` 0 gilt 0.
- `|ergebnis|` und `|c_v|` sind auf `NachweisBasis.DECKEL` begrenzt: `ursache_min_pm · |ergebnis|` liefe bei ±2^61 und 500 sonst über 2^63. Das ändert kein Ergebnis, weil `c_v` höchstens etwa 5 · 10^11 erreicht.

**Offen**: Verdrahtung in `nachweis.gd` (Lesen von `stellschrauben()` und `schwellen_lesen()`, `n_c` aus der Schiffe-Lesesicht, `erloes_grund` aus Wirtschaft, Sichern der Werte am Fensterende nach Story 008) bleibt für Story 015. Ungültige Erklärwerte setzt Story 014 auf `c_v` = 0.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE (nur ADVISORY: Überlaufschutz von erl_h + erl_x und der Eingänge hängt an den Aufrufern, Obergrenze von c_v nicht geprüft, ungleich lange Arrays in mittlere_betriebskosten ungetestet). Eigene Läufe grün: nachweis_erklaerwert_rang_test (10), unit simulationskern (Scans). Verdrahtung in nachweis.gd folgt mit Story 015.
