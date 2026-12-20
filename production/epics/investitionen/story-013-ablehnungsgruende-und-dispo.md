# Story 013: Ablehnungsgründe aller Kaufkommandos mit echten Teilprüfungen und Dispo

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regel 2; Kommandotabelle; Edge Cases „Geld“ und „Ziel und Grenzen“; AC-27, AC-13 Dispo-Teil)
**Requirement**: `TR-investitionen-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Kaufstories haben ihre Prüfkette jeweils mit Doubles gebaut. Diese Story prüft die vollständige Tabelle der Ablehnungsgründe aus AC-27 mit den echten Teilprüfungen von Schiffe, Liniennetz und Engpass und mit der echten Wirtschaft, einschließlich der Zeile für `kauf_vorpruefen`. Dazu kommt der Dispo-Fall: Mit `kasse` −1 scheitert jedes der vier Kommandos an `kasse_reicht_nicht`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Prüfreihenfolge und Wirkungsfreiheit)
**ADR Decision Summary**: `kommando_pruefen` läuft in der Reihenfolge Kern-Zustand, Prüfung des besitzenden Systems nach der GDD-Tabelle, `quelle_erschoepft`; es ist wirkungsfrei, auch für Teilprüfungen anderer Systeme. Ein Testbau-Test vergleicht die Prüfsumme samt Zählern vor und nach jedem Aufruf.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Jede Prüfkette hat einen Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.
- Forbidden: `kommando_pruefen` ändert nie Zustand, Zähler, Zufallsindex oder Fehlerzähler.
- Guardrail: Prüfsumme samt Zählern vor und nach jedem `kommando_pruefen` gleich.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [x] **AC-27** GIVEN den Startzustand mit den echten Teilprüfungen der Zielsysteme und `kasse` 10 000 000, wo die Tabelle nichts anderes nennt, WHEN das Kommando beziehungsweise die Vorprüfung läuft, THEN gilt die Ergebnisspalte der Tabelle in AC-27 des GDD für alle Zeilen von `schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen` und `kauf_vorpruefen`. Jede Ablehnung lässt Log, P, E, Kasse und Zähler unverändert. `kais_unveraendert` (durch `kein_rueckbau` verdeckt), `betrag_ungueltig` und `kein_konto` sind über diese Kommandos unerreichbar.
- [x] **AC-13** (Dispo-Teil) GIVEN `kasse` −1 (Dispo), WHEN jedes der vier Kaufkommandos mit sonst gültigen Nutzdaten geprüft wird, THEN scheitert es an `kasse_reicht_nicht`, und Schiffe, Linien und Kais bleiben unverändert.

---

## Implementation Notes

*Aus ADR-0005 §4:*

- Wo die Tabelle keinen Kaufpreis nennt, tragen die Nutzdaten den aktuellen Preis. Die beiden Zeilen mit `preis_abweichend` und `kasse` 0 zeigen, dass dieser Grund vor `kasse_reicht_nicht` geprüft wird.
- Für jede Kette zusätzlich ein Fall mit zwei Verstößen (z. B. unbekannter Hafen und `kasse` 0), damit der erste Grund sichtbar gewinnt.
- Der Vorher-Nachher-Vergleich der Prüfsumme samt Zählern läuft im Testbau um jeden Aufruf.

---

## Out of Scope

- Stories 005, 007, 008, 009: Bau der einzelnen Prüfketten mit Doubles.

---

## Files

- `tests/integration/investitionen/investitionen_ablehnungsgruende_test.gd` (neu; Koordinator 2026-12-20: Integration statt Unit, weil echte Systeme und Regeldaten-Datei)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/investitionen/investitionen_ablehnungsgruende_test.gd` — must exist and pass (Koordinator 2026-12-20: Integration statt Unit, weil echte Systeme und Regeldaten-Datei)

**Status**: [x] `tests/integration/investitionen/investitionen_ablehnungsgruende_test.gd` (Koordinator 2026-12-20: Integration statt Unit, weil echte Systeme und Regeldaten-Datei)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-009-kai-kaufen.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md`
- Unlocks: None

---

## Completion Notes

- Test mit den echten Systemen aus `HostSysteme` (Hülle, Wirtschaft, Schiffe, Liniennetz, Fracht, Engpass) und dem `ApiRegister`; kein Kern, kein Dienst, keine Dateien. Die Prüfsumme P (`Pruefsumme.ueber_abschnitte` über alle Systemabschnitte), der Fehlerzähler E und die Kasse werden vor und nach jeder Ablehnung verglichen. Das Kommando-Log gibt es ohne Dienst nicht; die Prüfung berührt es nie.
- AC-27: alle Zeilen der Tabelle (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen` über Liniennetz, `kauf_vorpruefen`), je Kette ein Fall mit zwei Verstößen, `flotte_max` mit 150 echten Schiffen, `linien_max` mit 12 echten Linien. Preise, `flotte_max`, `linien_max`, Häfen je Linie und Taktstufen kommen aus den Regeldaten `IN-Welt`. `kais_unveraendert`, `betrag_ungueltig` und `kein_konto` sind über alle Kommandos bei Kasse 10 000 000, 0 und -1 und für Besitzer 1 und 2 nicht erreichbar.
- AC-13 Dispo: `kasse` -1, alle vier Kaufkommandos lehnen mit `kasse_reicht_nicht` ab; auch `kommando_anwenden` ändert P und Kasse nicht (E zählt je Spielerkommando).
- Gegenprobe: Mutation einer erwarteten Grundangabe ließ den Test rot werden (2 Fehlschläge), danach zurückgesetzt.
- Review-Nachtrag: Datei nach `tests/integration/` verschoben. `linie_aufloesen`: die Kette von Liniennetz hat neben `linie_unbekannt` noch `nicht_besitzer` und `linie_aufgeloest`; beide sind mit Fällen mit zwei Verstößen belegt (die AC-27-Tabelle nennt nur `linie_unbekannt`). `region_erschliessen` hat einen benannten Fall mit zwei Verstößen. Literale 5 und 4 und die Startkasse kommen aus den Regeldaten. Log: ohne Dienst nicht geprüft (Lücke bleibt; die Prüfung berührt das Log nie).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Test liegt unter tests/integration (echte Systeme und Regeldaten-Datei), Kette linie_aufloesen mit allen drei Gründen des Liniennetzes und zwei Verstößen, benannter Region-Fall, Werte aus den Regeldaten. Offen: Log nicht über einen Dienst geprüft (die Prüfung berührt es nicht). Eigener Lauf grün: investitionen_ablehnungsgruende_test.
