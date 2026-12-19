# Epic: Liniennetz und Takt

> **Layer**: Core
> **GDD**: design/gdd/liniennetz-und-takt.md
> **Architecture Module**: `src/systeme/liniennetz/` (Core-Fachsystem Liniennetz)
> **Status**: Ready
> **Stories**: 28 Stories (27 Ready, 1 Blocked) — siehe Tabelle `## Stories`

## Overview

Dieses Epic baut unter `src/systeme/liniennetz/` das Fachsystem, das die Linien jeder Reederei als Zustandsabschnitt `liniennetz` im Simulationskern hält. Eine Linie ist ein Stammobjekt mit unveränderlicher Hafenfolge und einem Takt als Stufen-Index; eine Abfahrt ist ein Bewegungsobjekt, dessen Kennung aus der `quelle` der Linie und einem Zähler entsteht. Das System besitzt die Kommandoarten `takt_setzen` und `linie_aufloesen`, prüft sie wirkungsfrei und führt sie aus, liefert `linie_anlegen` als Teilwirkung von `linie_kaufen` und beantwortet Schiffe und Reisen synchron über `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu` und `abfahrt_storniert`, wann ein Schiff abfahren darf. Es hat keine eigenen Ereignisarten und keine Zufallsziehungen, rechnet nur mit 64-Bit-Ganzzahlen und stellt die Lesesicht je Linie mit `lage` und `bedarf_vorschau` bereit; es meldet sich über den Modulvertrag `Fachsystem` beim Kern an (ADR-0005). TR-liniennetz-012 (Tippantwort ≤ 100 ms vom Bedienelement, ohne auf den Kern zu warten) ist in ein späteres Presentation-Epic ausgelagert, weil die Antwort laut GDD vom Bedienelement kommt und die Anforderung nur durch ADR-0007 §5 und die Sonde aus ADR-0008 §7 gedeckt ist.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Eingriffs-IDs stehen nur in Kommando, Log und Nachweis-Eintrag, nie in der Linie (Entscheidung 5); Bewegungsobjekte ohne Liste offener Abfahrten (Entscheidung 1); Ganzzahl-Pflicht im Kern. Deckt TR-liniennetz-001, -007 und -009. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitt je System mit Schlüssel und Version im Format `LWSS`. Deckt TR-liniennetz-002. Accepted mit Klausel „WebKit-Rollback-Test“. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | `takt_stufen_s`, `haefen_je_linie_max`, `linien_max`, `abstaende_fenster` und `lage_schwelle_pm` stehen als Klasse-A-Werte in den Regeldaten und werden beim Laden geprüft. Deckt TR-liniennetz-010. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe zwischen Core-Systemen, Phase 255 für Kommandos, Scheibengrenze `c_max_us`. Gilt für alle Core-Epics und deckt TR-liniennetz-001 bis -009. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Test-Seams, Golden-Run und Sonden für die Scheibenzeit. Deckt TR-liniennetz-011 (Nachhol-Budget). | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-liniennetz-001 | Linie ist Stammobjekt mit fester Feldliste (`quelle`, `besitzer`, `haefen`, `takt_stufe`, `takt_seit`, `status`, `letzte_abfahrt`/`letzte_gefahren`/`abstaende` je Richtung, `zaehler_abfahrt`) (LN:29). Die Linie speichert keine Eingriffs-ID und keine Tag-Liste; die IDs von `linie_kaufen`, `takt_setzen` und `linie_aufloesen` stehen nur in Kommando, Log und Nachweis-Eintrag (LN:29, LN:52, LN:93; ADR-0001 Entscheidung 5). Hafenfolge unveränderlich (LN:33). | ADR-0001 Entscheidung 5; ADR-0005 §2 ✅ (Modulvertrag; nur der Tag-Teil ist überholt, ADR-0005 §10) |
| TR-liniennetz-002 | Zustandsschlüssel `liniennetz` Version 1, Linien aufsteigend nach `quelle`, Felder in Reihenfolge von Regel 1; gesamter Zustand unter dem Schlüssel (Fork kopiert alles) (LN:94-95, AC-58 LN:523). Gespeichert wird der Stufen-Index, nicht die Sekunden (LN:243). | ADR-0002 ✅ |
| TR-liniennetz-003 | Synchrone Aufruf-API für Schiffe und Reisen: `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu(linie,richtung,n)`, `abfahrt_storniert(linie,richtung,n)`; Rückgabe ist nur die Zeit mit der Kennung der Abfahrt bzw. die Zeiten, ohne Tag-Liste; im selben Ereignis/Kommando (LN:39, LN:215, LN:220, LN:269). Fehlaufrufe: Zustand bleibt, Fehlerzähler +1 (LN:213). | ADR-0005 ✅ |
| TR-liniennetz-004 | Kommandos `takt_setzen`, `linie_aufloesen` (eigene), `linie_anlegen` nur als Teilprüfung/-wirkung von `linie_kaufen`; feste Ablehnungsgründe in Tabellenreihenfolge; Prüfung wirkungsfrei, auch über `kommando_pruefen` (LN:49-55). | ADR-0005 ✅ |
| TR-liniennetz-005 | KI-Kommandos werden nach Prüfung angenommen, wirken am Ende der Sekunde (Phase 255); KI gibt höchstens ein Kaufkommando je Besitzer und Sekunde, damit `linien_max`/`linie_doppelt` nicht gegen denselben Zustand prüfen (LN:55, LN:221). | ADR-0005 ✅ |
| TR-liniennetz-006 | Keine eigenen Ereignisarten, keine Zufallsziehungen, alle Zeiten Sekunden `skala` 1, `KEINE` = −1 (LN:88-90, LN:103). Meldungen `takt_geaendert`, `linie_angelegt`, `linie_aufgeloest` sind direkte Aufrufe, keine Ereignisart (LN:283). | ADR-0005 ✅ |
| TR-liniennetz-007 | Abfahrt ist Bewegungsobjekt mit Kennung aus `quelle` der Linie + Zähler `abfahrt` (2^32 je Linie); keine Liste offener Abfahrten im Zustand (LN:40, LN:92, LN:214). | ADR-0001 Entscheidung 1; ADR-0005 §2, §6 ✅ (Modulvertrag) |
| TR-liniennetz-008 | Lesesicht je Linie (`takt_h`, `abfahrten_je_tag`, `ist_abstand_h`, `lage`, `lage_grund`, `frei_ab`, `schiffe_bedarf`, `schiffe_bedarf_je_stufe`) und `bedarf_vorschau(haefen)` ohne Zustandsänderung; `lage` wird gelesen, nicht gespeichert; Eingabe `schiffe_zugeteilt` kommt aus Schiffe (LN:64, LN:97, LN:144). | ADR-0005 ✅ |
| TR-liniennetz-009 | 64-Bit-Ganzzahlarithmetik ohne Division in `lage` (größtes Produkt ≈ 5,2·10^13) (LN:148). | ADR-0001 Constraints; ADR-0005 §3 ✅ (Modulvertrag) |
| TR-liniennetz-010 | Regeldaten Klasse A: `takt_stufen_s` (jede Stufe teilt 86400), `haefen_je_linie_max` 4, `linien_max` 12, `abstaende_fenster`, `lage_schwelle_pm` (LN:96, LN:114, LN:127, LN:201). | ADR-0004 ✅ |
| TR-liniennetz-011 | Nachhol-Budget: 48 h Nachholen mit `SZ`-Dichte und echten Systemen unter `nachhol_budget_us` 2 000 000 auf iPhone 18 Pro (AC-66, LN:536). Kein Budget je `abfahrt_reservieren`; Kern nennt nur Mittel 38 µs je Ereignis über alle Systeme (LN:533). Aufruf berührt konstant viele Felder (AC-65, LN:535). | ADR-0008 ✅ |

Abdeckung: 11 von 11 Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11). Ausgelagert in ein späteres Presentation-Epic: TR-liniennetz-012.

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **K1, Kommandoart in Journal und Log — erledigt (2026-12-12):** Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (ADR-0002, ADR-0005 Abschnitt 4, Control Manifest).
- **I11, Zeitpunkt des Stromeintrags eines KI-Kommandos:** gehört nicht in dieses Epic, sondern in das spätere Epic KI-Reederei bzw. Zeitraffer (ADR-0007 §3); Liniennetz liefert nur die `quelle` der neuen Linie über `linie_anlegen`.
- **Budget je `abfahrt_reservieren`** (GDD Open Questions, Frist „vor `/create-architecture`“): Die GDD-Zeile ist formal noch offen. `docs/architecture/architecture.md` (Open Questions, Zeile „Ereignisbudget je System“) hat die Frage nach der Nutzerentscheidung vom 2026-11-24 so beantwortet, dass es keine Aufteilung der 38 µs je System gibt und die betroffene Story den Anteil über ihre Abnahmekriterien misst. Die GDD-Zeile sollte beim nächsten Nachzug geschlossen werden.
- **Machbarkeit gegen Godot 4.7.2** (GDD Open Questions, Frist „vor `/create-architecture`“): Die Frage nennt `docs/engine-reference/godot/modules/scripting.md` als fehlend; die Datei fehlt weiterhin. Die Stories dieses Epics stützen sich für GDScript 4.5 bis 4.7 deshalb auf `docs/engine-reference/godot/current-best-practices.md` und die Engine-Abschnitte von ADR-0005.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Regeldaten Klasse A des Liniennetzes prüfen | Logic | Ready | ADR-0004 |
| 002 | Taktstufen und Planungsformeln | Logic | Ready | ADR-0004 |
| 003 | Zustandsklasse der Linie und tiefe Kopie | Logic | Ready | ADR-0005 |
| 004 | Zustandsabschnitt schreiben und lesen | Integration | Ready | ADR-0002 |
| 005 | Modulhülle `Liniennetz`, `LiniennetzApi` und Anmeldung beim Kern | Integration | Ready | ADR-0005 |
| 006 | Prüfkette von `linie_anlegen` | Logic | Ready | ADR-0005 |
| 007 | Wirkung von `linie_anlegen` und Vergabe der `quelle` | Integration | Ready | ADR-0005 |
| 008 | Prüfkette von `takt_setzen` | Logic | Ready | ADR-0005 |
| 009 | Prüfkette von `linie_aufloesen` | Logic | Ready | ADR-0005 |
| 010 | Prüfketten wirkungsfrei am Kern, Annahme und Phase 255 | Integration | Ready | ADR-0005 |
| 011 | `abfahrt_reservieren`: Abfahrtszeit je Richtung | Logic | Ready | ADR-0005 |
| 012 | Kennung der Abfahrt und Fehlaufrufe von `abfahrt_reservieren` | Logic | Ready | ADR-0001 |
| 013 | `abfahrt_erfolgt` und das Fenster `abstaende` | Logic | Ready | ADR-0005 |
| 014 | Wirkung von `takt_setzen` | Integration | Ready | ADR-0005 |
| 015 | `abfahrten_neu` beim Taktwechsel | Integration | Ready | ADR-0005 |
| 016 | Taktwechsel in derselben Sekunde und Aufrufreihenfolge | Integration | Ready | ADR-0005 |
| 017 | `abfahrt_storniert` | Integration | Ready | ADR-0005 |
| 018 | Wirkung von `linie_aufloesen` | Integration | Ready | ADR-0005 |
| 019 | `lage`: Fenster- und Frühurteil | Logic | Ready | ADR-0005 |
| 020 | `lage`: Stillstand, `ohne_schiffe` und `lage_grund` | Logic | Complete | ADR-0005 |
| 021 | `schiffe_bedarf` und `bedarf_vorschau` | Logic | Ready | ADR-0005 |
| 022 | Lesesicht je Linie | Logic | Ready | ADR-0005 |
| 023 | Konstante Kosten von Reservierung und `abfahrt_erfolgt` | Logic | Ready | ADR-0008 |
| 024 | `SR-Double` und Szenario `LT` | Integration | Ready | ADR-0008 |
| 025 | Determinismus von `LT`: live, Nachholen, Kontrollverlauf und Fork | Integration | Ready | ADR-0001 |
| 026 | Log-Wiedergabe: entfernter Hafen und fehlender Kauf | Integration | Ready | ADR-0002 |
| 027 | Architektur-Scan des Systems | Logic | Ready | ADR-0005 |
| 028 | Nachhol-Budget: 48 Stunden mit echten Systemen messen | Integration | Complete | ADR-0008 |
| 029 | Linie-Enums in `LiniennetzApi` bzw. Lesesicht | Logic | Complete | ADR-0005 |
| 030 | `LinienSicht`-Taktdaten für die Takt-Teile der Brennpunkte (B29) | Integration | Complete | ADR-0005 |

Alle Stories sind mit S (bis 4 h) geschätzt. Story 028 ist blockiert, bis die echten Fachsysteme des Epics `schiffe` stehen; ein Grund auf ADR-Ebene besteht nicht, alle fünf governing ADRs sind Accepted.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/liniennetz-und-takt.md verified, except those of the outsourced TR-liniennetz-012, which the Presentation epic verifies
- Logic and Integration stories have passing tests in the test root (`tests/unit/liniennetz/`, `tests/integration/liniennetz/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
