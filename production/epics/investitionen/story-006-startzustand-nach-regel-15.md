# Story 006: Startzustand nach Regel 15: Heimatregion, Startlinie, Startschiff, Zuteilung

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 10 und 15; Edge Cases „Heimatregion nur ein Hafen“, „kein Heimathafen“; AC-22 für Besitzer 1, AC-23)
**Requirement**: `TR-investitionen-010`, `TR-investitionen-005` (Reihenfolge legt die `quelle`-Werte fest)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Story 001 hat den Startzustand als leere Regionsliste je Besitzer angelegt. Diese Story füllt `startzustand_anlegen` nach Regel 15: Heimatregion erschlossen, dann die Startlinie vom Heimathafen zum nächstgelegenen anderen Hafen der Region auf `start_takt_stufe`, dann ein Küstenfrachter am Heimathafen, der ihr mit der Teilwirkung `schiffszahl_setzen(linie, 1)` zugeteilt wird. Alles läuft in Bereich 1, ohne Kosten und ohne Kommando-Log.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1 Hook `startzustand_anlegen`, §6 Bereich 1, §8 Matrix Investitionen → Liniennetz und → Schiffe mit Nachtrag 2026-12-12); ADR-0001 (Entscheidung 7, Gründung)
**ADR Decision Summary**: Bei der Gründung ruft der Kern `startzustand_anlegen` in Systemordnung; nur `identitaet` wertet die Gründungsdaten aus, Investitionen liest den Heimathafen über `identitaet_lesen()` und ruft die Teilwirkungen von Liniennetz und Schiffe ohne Kommando-Log. Stammobjekte vergibt dort nur `Gruendung.stammobjekt_vergeben(besitzer, bereich)`.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

**Control Manifest Rules (this layer)**:
- Required: Investitionen baut im Hook den Startzustand nach Regel 15 ohne Kommando-Log; Investitionen ruft im Startzustand die Teilwirkung `schiffszahl_setzen(linie, 1)` bei Schiffe.
- Forbidden: Nie APIs anderer Fachsysteme im Konstruktor übergeben; nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt.
- Guardrail: `Gruendung.stammobjekt_vergeben` nur während `startzustand_anlegen`; außerhalb liefert sie `KEINE_QUELLE` und erhöht E.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [~] **AC-22** (Teil „Liefert Reederei-Identität keinen Heimathafen, gilt Hafen 1“ und die Quelle des Heimathafens von Besitzer 1 aus `identitaet_lesen()`: offen, wartet auf den ADR-0005-Nachtrag zur Matrixzeile Investitionen → Identität; bis dahin gilt der Rückfall Hafen 1, der Spion-Test belegt den Lesepfad) GIVEN `IN-Welt` und `IN0`, WHEN eine neue Welt bei +0 entsteht, THEN hat Besitzer 1 Region 1 erschlossen, die Linie [1, 2] auf Stufe 0 (86 400 s) mit `quelle` 12 582 912 und danach genau einen K an Hafen 1 mit `quelle` 12 582 913, der ihr zugeteilt ist, und `kasse` 10 000 000 ohne Kaufzeile. Besitzer 2 (Heimathafen 5, im Test injiziert) hat Region 3, die Linie [5, 6] und einen K an Hafen 5. Keine Eingriffs-ID ist verbraucht, E ist 0, das Stilmaß ist 0 und „zu klein“. Liefert Reederei-Identität keinen Heimathafen, gilt für Besitzer 1 Hafen 1.
- [x] **AC-23** GIVEN `IN-Gleich`, `IN-Gleich-90` beziehungsweise `IN-Solo`, WHEN der Startzustand von Besitzer 1 entsteht, THEN ist die Startlinie [1, 2], [1, 3] beziehungsweise nicht vorhanden. Im letzten Fall liegt der K unzugeteilt an Hafen 1, und E ist 0.

---

## Implementation Notes

*Aus ADR-0005 §1, §6, §8:*

- Reihenfolge je Besitzer fest: Region eintragen, Linie (`LiniennetzApi.linie_anlegen` mit `quelle` aus `stammobjekt_vergeben(besitzer, 1)`), Schiff (`SchiffeApi.schiff_anlegen`), Zuteilung. Besitzer in aufsteigender Reihenfolge.
- Nächster Hafen: kleinste Distanz aus den Weltdaten, bei Gleichstand die kleinere Kennung; hat die Region nur einen Hafen, entsteht keine Linie und keine Zuteilung.
- `SchiffeApi` bietet die Teilwirkung der Zuteilung noch nicht an; schiffe/015 hat sie im System gebaut. Die Story ergänzt in `src/systeme/schiffe/api/schiffe_api.gd` eine abstrakte Methode für die Startzuteilung (Matrixpfad seit dem Nachtrag 2026-12-12). Das ist eine Änderung im Modul Schiffe und braucht die Zustimmung des Schiffe-Verantwortlichen.
- Heimathafen von Besitzer 1 aus `identitaet_lesen()`. Für KI-Besitzer liefert `identitaet` keinen Heimathafen; empfohlen ist, dass der Host dem Konstruktor eine Tabelle Besitzer → Heimathafen aus den KI-Regeldaten übergibt (Muster Besitzerliste aus story-001). Diese Wahl vor dem Bau mit `/story-readiness` bestätigen.
- Die Kasse ändert sich nicht; Wirtschaft legt das Konto selbst an (Systemordnung: Wirtschaft vor Investitionen).

---

## Out of Scope

- KI-Epic: Dass der Heimathafen der KI aus deren Regeldaten kommt (Heimathafen 5, Ersatz 1 bei Kollision), prüft KI-Reederei AC-4; diese Story injiziert den Heimathafen im Test.
- Story 010: Lesesicht mit Stilmaß (hier nur über die Formel aus Story 003 geprüft).

---

## Files

- `src/systeme/investitionen/investitionen.gd` (`startzustand_anlegen`)
- `src/systeme/schiffe/api/schiffe_api.gd` (abstrakte Methode für die Startzuteilung)
- `src/systeme/schiffe/schiffe_system.gd` (Umsetzung der API-Methode)
- `src/host/host.gd` (Heimathäfen der KI an den Konstruktor; ungesicherte Änderungen einer anderen Session beachten)
- `tests/integration/investitionen/investitionen_startzustand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_startzustand_test.gd`

**Status**: [x] `tests/integration/investitionen/investitionen_startzustand_test.gd` (9 Fälle), `investitionen_startzustand_host_test.gd` (echte Systeme)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/investitionen/story-003-formeln-kaufpreis-regionspreis-und-stilmass.md`, `production/epics/investitionen/story-004-doubles-fixtures-und-aufrufprotokoll.md`, `production/epics/identitaet/story-004-lesesicht-hausfarbe-hex-und-heimathafen-text.md`, `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/schiffe/story-010-schiff-anlegen.md`, `production/epics/schiffe/story-015-zuteilen-ueberfuehrung-und-wendehafen.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`
- Unlocks: `production/epics/investitionen/story-007-region-erschliessen.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`

---

## Completion Notes

- `Investitionen.startzustand_anlegen` baut Regel 15 je Besitzer aufsteigend; `startzustand_verwerfen` leert die Regionen. Ohne Regeldaten, Weltdaten oder verdrahtete APIs bleibt es bei leeren Listen (Tests der Hülle).
- `SchiffeApi.startzuteilung_setzen(besitzer, linie, soll)` ist bewusst NICHT `@abstract` (sieben Doubles anderer Epics würden sonst nicht laden); `SchiffeSystem.Aufrufe` leitet an `schiffszahl_teilwirkung`.
- Konstruktor `Investitionen._init(..., heimathaefen)`; `HostSysteme.KI_HEIMATHAEFEN = {2: 5}` als Konstante, bis die KI-Regeldaten `ki_heimathaefen` liefern.
- Heimathafen Besitzer 1: `lesesichten.sicht(&"identitaet") as IdentitaetLesesicht`, Rückfall 1. OFFEN: `Identitaet` hat keinen `lesesicht`-Hook und die Matrix kennt `investitionen>identitaet` nicht; in Produktion greift daher immer der Rückfall 1 (= `spieler_heimathafen` im MVP). Patch: `Identitaet.lesesicht(_register)` gibt `_lesesicht()` zurück.
- Angepasst: `host_startweg_produktion_test.gd` (Flotte 2 K wegen Startschiff), Scan-Ausnahmeliste (`LiniennetzApi` für investitionen).
- Review-Nachbesserung: `SchiffeSystem` und `Liniennetz` überschreiben `startzustand_verwerfen` (Abschnitt auf Anfangszustand). Nicht abgedeckt: Engpass und Fracht (Kai-Zuteilung, Wegplan) haben keinen eigenen Verwerf-Hook für den Startzustand; Hinweis an deren Verantwortliche.
- `KI_HEIMATHAEFEN` bleibt Konstante mit TODO: die Regeldaten haben keinen KI-Abschnitt und keinen Lader; das wäre ein eigener Lader samt Prüfung (KI-Epic). Ersatzhafen nur bei Kollision, im MVP nie.
- AC-22 Stilmaß: nur über `InvestitionenFormeln.hub_pm` (0, „zu klein“) geprüft; die Lesesicht folgt mit Story 010.
- `startzuteilung_setzen` heißt so statt `schiffszahl_setzen` (Matrix), um die Kommandoart nicht zu überladen; der Basis-Stub meldet `push_error`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: startzustand_verwerfen in SchiffeSystem und Liniennetz mit Test, AC-22 um Kasse, Eingriffszähler, Stilmaß und Host-Werte ergänzt, push_error im Basis-Stub, push_warning ohne LiniennetzApi. Offen: Heimathafen von Besitzer 1 aus identitaet_lesen() wartet auf den ADR-0005-Nachtrag zur Matrixzeile Investitionen → Identität (Entscheidung beim Nutzer; bis dahin Rückfall Hafen 1, im MVP korrekt). KI_HEIMATHAEFEN bleibt Host-Konstante bis zum KI-Abschnitt der Regeldaten (KI-Epic). Engpass und Fracht haben keinen eigenen Verwerf-Hook. Eigene Läufe grün: unit und integration investitionen, schiffe, liniennetz, unit simulationskern, integration host, integration identitaet.

## Nachtrag 2026-12-23: Das Startschiff legt bei der Gründung sofort ab

**Entscheidung des Nutzers (2026-12-22):** „Ja, sofort ablegen“. GDDs angepasst: Investitionen Regel 15 und AC-22, Schiffe und Reisen Regeln 2, 5 und 11, AC-15 und AC-35, Liniennetz Regel 8, KI-Reederei Regel 2 und AC-4, Einstieg Regel 7.

**Umsetzung:** `SchiffeApi.startzuteilung_setzen` lässt das Startschiff im Aufbau des Startzustands ablegen, für Spieler und KI. Die Abfahrt läuft über `abfahrt_reservieren` und `SchiffeAbfahrt`, ohne neues Ereignis. Nur die erste Liegezeit entfällt. Keine neuen Regeldaten, keine neue Abschnittsversion, keine ADR-Änderung.

**Belege:**
- `tests/integration/investitionen/investitionen_startschiff_ablegen_test.gd`: fünf Fälle, mit dem alten Code rot.
- Golden Run: Ergebnis vorher und nachher gleich; er nutzt Testsysteme, nicht den Startzustand.
- Bestehender Spielstand (einmaliger Vergleich, nicht im Repo): mit dem alten Code geschrieben, Schiff am Kai. Nach dem Laden im neuen Code und 48 h Spielzeit gleiche Prüfsumme wie im alten Code.
- Ganze Suite (Stand ffac2b8e plus Änderung und Zielhafen-Behebung aus schiffe/030): 7406 von 7406. Betroffene Bereiche auf 07ad98e0: 2537 von 2537.

**Angepasste Erwartungen:** `prognose_messwert_fork_test` (Ablieferungen 1200 s früher, genau die entfallene Liegezeit) und `host_live_uhr_test` (das nächste Ereignis liegt jetzt über 1800 s entfernt, deshalb rückt die Uhr in kleineren Schritten vor).
