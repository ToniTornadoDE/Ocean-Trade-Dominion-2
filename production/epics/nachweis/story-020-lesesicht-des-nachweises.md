# Story 020: Lesesicht des Nachweises im Snapshot

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst; umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Interactions with Other Systems, Zeilen Karte, Zeitraffer/Logbuch, Test-Messung; UI Requirements, Reihenfolge in der Liste; Regel 7; AC-33 Lesen, AC-44 Markierung, AC-47 Bahn)
**Requirement**: `TR-nachweis-012` (Lesesicht für Karte, Rückkehr-Ansicht, Logbuch und Test-Messung; nach dem Laden ohne Rechnung verfügbar)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Karte, Rückkehr-Ansicht, Logbuch und Test-Messung lesen den Nachweis nur über seine Lesesicht im Snapshot. Vorbild ist die Prognose: `KernLesesichtPort.prognose_lesen(snapshot)` holt `prognose.lesesicht()` und stempelt sie. Diese Story baut die Lesesicht des Nachweises und den Zugang über den `LesesichtPort`.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 3: Kerbe nur auf Gesehen); ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Zeilen Karte, Zeitraffer/Logbuch, Test-Messung); ADR-0007: Darstellung (Lesesichten als einziger Leseweg, Snapshot je Bild); ADR-0006: Prognose- und Nachweis-Pipeline (Diagramm: Ergebnisse je Fenster → Nachweis-Lesesicht)
**ADR Decision Summary**: Die Darstellung liest Spielzustand nur über Snapshots und Lesesichten; Lesesichten enthalten nur Werte oder tiefe Kopien, und Lesen ändert nichts. Die Test-Messung liest die Nachweis-Lesesicht und schreibt nichts.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesicht nach dem Vertrag aus ADR-0005 (`Lesesicht`, `LesesichtPort`); Stempel mit Snapshot-ID und Spielzeit.

**Control Manifest Rules (Core / Presentation)**:
- Required: Lesesicht enthält nur Werte oder tiefe Kopien; Lesen ändert Prüfsumme und Fehlerzähler nicht.
- Required: Die Darstellung liest nur über `LesesichtPort` (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (TR-nachweis-012, AC-33, AC-44, AC-47, UI Requirements), auf diese Story zugeschnitten:*

- [x] **AC-1 Inhalt und Reihenfolge.** Die Lesesicht liefert die gehaltenen Fenster nach Beginn (älteres zuerst) mit Beginn und Länge, je Fenster die Einträge in Log-Reihenfolge mit Zustand, Stufe, Satz (bzw. Bausteinen), Betrag, Vergleich, Bahn und Kerbe, „aufgelöst“, „Einmalig gezahlt“ und Grund bei „nicht ermittelt“, und den Rest-Eintrag immer zuletzt. Ein Fenster, das noch rechnet, erscheint nur mit Beginn und Zustand.
- [x] **AC-2 Atomar und ohne Rechnung (GDD AC-33; TR-nachweis-012).** Vor der Freigabe eines Fensters zeigt die Lesesicht für keinen Eingriff Stufe, Betrag oder Satz; nach der Freigabe alle im selben Snapshot. Nach dem Laden eines Spielstands liegen fertige Fenster ohne neue Rechnung vor.
- [x] **AC-3 Test-Messung (GDD AC-44; Interactions).** Je Eingriff liefert die Lesesicht `sp`, `se`, `vergleich` und `abstand`; ein Eingriff mit `vergleich` = 9 ist als „nicht für die Trefferquote“ markiert und trägt kein `abstand`.
- [x] **AC-4 Zugang und keine Wirkung.** `KernLesesichtPort` liefert die Lesesicht des Nachweises gestempelt mit Snapshot-ID und Spielzeit, ohne angemeldeten Nachweis `null`. Zweimaliges Lesen liefert gleiche Werte, und Prüfsumme und Fehlerzähler bleiben gleich. Die Lesesicht meldet für einen Eintrag ohne Bahn (Kaikauf, aufgelöste Linie aus GDD AC-47) keine Kerbe.
- [x] **AC-5 Kerbe nur auf Gesehen (ADR-0015 Lücke 3; GDD Regel 13).** Die Lesesicht meldet die Kerbe eines Eintrags mit Bahn nur im Zustand Gesehen; auf Bereit und Im Logbuch meldet sie keine Kerbe.

---

## Implementation Notes

- Vorbild: `src/kern/kern_lesesicht_port.gd` (`prognose_lesen`), `src/systeme/prognose/prognose_lesesicht.gd`. Der Zugang am `LesesichtPort` ändert Dateien des Kerns (wie bei der Prognose); `/story-readiness` prüft, ob das in dieser Story oder in einer Folgestory des Epics Simulationskern geschieht.
- Die Kerbe bleibt bis zum Ende des Besuchs, in dem der Nachweis zuerst erschien (Regel 13). Nach ADR-0015 meldet die Lesesicht sie nur auf Gesehen (AC-5); den Zustand Gesehen liefert Story 019, deshalb hängt diese Story an 019.
- Die Felder für Satz und Bausteine füllt Story 016 (blockiert über Story 007); die Lesesicht führt sie von Anfang an, damit diese Story nicht auf 016 wartet.
- Die Lesesicht enthält keine Zahlen, die die Darstellung umrechnen müsste, außer dem Betrag als Rohzahl mit `skala_geld`.

---

## Out of Scope

- Story 021: `verdraengt_bei_naechstem_eingriff`.
- Zeichnen von Liste und Karte (Presentation-Epics, noch ohne Epic).

---

## Files

- `src/systeme/nachweis/nachweis_lesesicht.gd` (neu)
- `src/kern/kern_lesesicht_port.gd`, `src/kern/ports/lesesicht_port.gd`
- `src/systeme/nachweis/nachweis.gd` (`lesesicht()`, `skala_geld_quelle_setzen`, `fenster_beginne`)
- `src/host/host.gd` (Bindung von `skala_geld`)
- `tests/integration/nachweis/nachweis_lesesicht_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_lesesicht_test.gd` — must exist and pass

**Status**: [x] `tests/integration/nachweis/nachweis_lesesicht_test.gd` (8 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`
- Unlocks: `production/epics/nachweis/story-021-lesesicht-verdraengt-bei-naechstem-eingriff.md`, `production/epics/nachweis/story-026-integration-neuer-besuch-und-verdraengung.md`

---

## Completion Notes

- `NachweisLesesicht.bauen(nachweis)`: Fenster nach `t_z`, Zeilen als Kopien, Rest zuletzt, `zusammen` getrennt. Ergebnisse liegen nur bei `freigegeben` und `fertig` frei; sonst nur Beginn und Zustand. `satz` bleibt leer (Story 016); Bausteine sind `art`, `ziel`, `alter_wert`, `neuer_wert`, `ursache`, `beitraege`.
- `skala_geld` ist kein Literal mehr: `Nachweis.skala_geld_quelle_setzen(Callable)`; der Host (`src/host/host.gd`, `_nachweis_skala_geld_lesen`) liest den Wert aus `befund.wirtschaft_regeldaten`. Fehlt die Quelle oder der Wert, trägt die Sicht 0 und der FehlerPort hört einmal `nachweis_skala_geld_fehlt`. Der Test liest den Wert aus der Regeldatendatei.
- „Aufgelöst“ = ein `linie_aufloesen` mit gleichem Ziel im selben Fenster, unabhängig von der Reihenfolge (GDD AC-47); dann keine Bahn und keine Kerbe. Die Zeile von `linie_aufloesen` selbst gilt als aufgelöst und hat keine Bahn (die Linie besteht nicht mehr).
- AC-36: Getestet sind alle fünf Gründe (drei Kerngründe über `kontrolle_nicht_ermittelt`, `wert_ungueltig`, `grenze_erreicht`). Der „verdrängte Auftrag“ erreicht den Nachweis als dieselbe Meldung `zwischenstand_fehlt`; die Verdrängung selbst erzeugt der Kern (nicht in dieser Story).
- Fenster ohne Eintrag: Der Zwischenstand allein öffnet kein Fenster (es entsteht mit dem ersten Eingriff). Nach dem Laden kann eines ohne Einträge vorkommen; `Nachweis.fenster_beginne()` zählt alle Fenster auf, die Sicht zeigt sie mit Beginn und Zustand.
- Lesend geprüft: `fenster_zu`, `ruecknahme_von`, `eintraege` (Kopie der Liste), `fenster_beginne` und `skala_geld_lesen` ändern nichts.
- Zugang: `LesesichtPort.nachweis_lesen` (Standard null) und `KernLesesichtPort.nachweis_lesen`. Weil `kern.gd` gesperrt war (Bahn 071), liest der Port `_nachweis` per `Object.get(&"_nachweis")` und ruft `lesesicht` per Duck-Typing. SCHULD (auch als Kommentar im Code): Sauberer Nachtrag nach 071: `Kern.nachweis_angemeldet() -> NachweisPort` bzw. `NachweisPort.lesesicht()` (Standard null), dann entfällt die Reflexion.
- Offen: Host und Darstellung müssen `nachweis_lesen` noch aufrufen (Presentation-Epics).
- Fremde Rotfälle (nicht aus dieser Story): `zz_probe2_test`, `nachweis_regeldaten_geaendert_test`, `nachweis_eingriffe_echt_test`, `simulationskern_regeldaten_aenderung_test`, `wirkung_alter_wert_test`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: skala_geld kommt über eine Quelle aus den Regeldaten der Wirtschaft (Host bindet sie, Fehler über den FehlerPort), Test liest den Wert aus der Datendatei, aufgelöst unabhängig von der Reihenfolge, alle fünf Gründe getestet, Reinheit der Lesezugriffe geprüft. Schuld: KernLesesichtPort liest den Nachweis per Reflexion; Getter nachweis_angemeldet() in kern.gd nach simulationskern/071. Offen: Ladefall eines Fensters ohne Einträge ohne eigenen Test; Host und Darstellung rufen nachweis_lesen noch nicht auf. Eigene Läufe grün: nachweis_lesesicht_test (15), unit nachweis, unit simulationskern, integration host.
