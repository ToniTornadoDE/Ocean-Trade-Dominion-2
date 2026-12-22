# Story 010: Prüfketten wirkungsfrei am Kern, Annahme und Phase 255

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Kommandos, letzter Absatz; Edge Cases „takt_setzen und Reservierung in derselben Sekunde“)
**Requirement**: `TR-liniennetz-004`, `TR-liniennetz-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Stories 006, 008 und 009 testen die Ketten einzeln. Diese Story prüft sie am echten Kern: `kommando_pruefen` darf nichts verändern, ein angenommenes Kommando wirkt erst in Phase 255 am Ende der Sekunde, und KI-Kommandos folgen demselben Weg wie Spielerkommandos. Das Gebot „höchstens ein Kaufkommando je KI-Besitzer und Sekunde“ ist Sache der KI-Reederei; hier wird nur gezeigt, dass das Liniennetz zwei Kommandos der Sekunde gegen den Zustand prüft, der nach der Phase 255 des ersten gilt, und nicht verhindert, was die KI vermeiden muss.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §5, §7)
**ADR Decision Summary**: `kommando_pruefen` ist wirkungsfrei; Phase 255 ist für Kommandos reserviert; Spielerkommandos nimmt der Kern nur in Live an, KI-Kommandos tragen die Eingriffs-ID 0 und gehen ohne Journal.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Test läuft headless im Testgerüst des Epics `simulationskern` (gdUnit4, Fake-Journal).

**Control Manifest Rules (this layer)**:
- Required: Ein Testbau-Test vergleicht die Prüfsumme samt Zählern vor und nach jedem `kommando_pruefen`
- Required: Phase 255 für Kommandos
- Forbidden: Kein Fachsystem sendet Kommandos außer den in ADR-0005 §7 genannten Sendern

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] GIVEN jeder Grund der drei Ketten (Stories 006, 008, 009) und je ein gültiges Kommando, WHEN `kommando_pruefen` des Kerns aufgerufen wird, THEN sind Prüfsumme P, Fehlerzähler E, Zufallsindex und Log-Länge davor und danach gleich.
- [x] GIVEN ein angenommenes `takt_setzen` in Sekunde s, WHEN s läuft, THEN wirkt es nach allen Ereignissen der Sekunde (Phase 255); ein Reservierungsaufruf derselben Sekunde sieht noch den alten Takt (Grundlage von AC-45).
- [x] GIVEN ein KI-Kommando (Besitzer 2, ID 0), WHEN es geprüft und angenommen wird, THEN gilt dieselbe Kette wie beim Spieler und es entsteht kein Journal-Eintrag.
- [x] GIVEN zwei Kommandos desselben Besitzers in einer Sekunde, die denselben Zustand voraussetzen, WHEN beide angenommen sind und das zweite in Phase 255 erneut geprüft wird, THEN lehnt die wiederholte Prüfung das zweite ab, wenn es dann verletzt ist (E+1 für den Spieler, kein E für die KI); das GDD-Gebot der KI (ein Kaufkommando je Sekunde) wird in der KI-Epic abgenommen.

---

## Implementation Notes

*Aus ADR-0005 §4 und §7:*

- Das Testgerüst liefert den Prüfsummen-Vergleich; die Story ergänzt eine Liste aller Gründe und Fälle aus den Ketten als Daten, damit ein neuer Grund automatisch im Test erscheint.
- Die wiederholte Prüfung in `kommando_anwenden` ist Pflicht (ADR-0005 §4, „Anwendung“) und wird hier einmal je Kommandoart belegt.
- Journal und Log erwarten die Kommandoart als Namen (`takt_setzen`, `linie_aufloesen`); der Test prüft, dass das Liniennetz keine Nummer an Journal oder Log liefert.

---

## Out of Scope

- AC-92 und die KI-Abnahme des „ein Kaufkommando je Sekunde“: Epic KI-Reederei
- Stories 006, 008, 009: die Ketten selbst

---

## Files

- `src/kern/kern.gd` (unverändert, nicht nötig)
- `src/systeme/liniennetz/liniennetz.gd`
- `tests/integration/liniennetz/liniennetz_kommandos_am_kern_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_kommandos_am_kern_test.gd` — must exist and pass

**Status**: [x] Created, 10 Testfälle grün (Gesamtsuite 1552 Fälle, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`, `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md`, `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`, `production/epics/simulationskern/story-014-pruefsumme.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`, `production/epics/simulationskern/story-019-zustandsmaschine-und-annahmeregeln.md` (Testgerüst, Prüfsumme, Kommando-Annahme und Phase 255, Annahme nach Zustand)
- Unlocks: `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die AC brauchen Testgerüst (011), Prüfsumme samt Zählern (014), Annahme und Phase 255 (018) und die Annahme nur in Live (019). Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Gesamtsuite `bash tools/ci/run-tests.sh`: 1552 Fälle, 0 Fehler, Exit 0.

**Belege je AC** (`tests/integration/liniennetz/liniennetz_kommandos_am_kern_test.gd`):
- AC-1: `test_ac1_kommando_pruefen_aendert_nichts`, `test_ac1_abgelehntes_senden_aendert_nichts`, `test_alle_gruende_der_ketten_haben_einen_fall` (Gründe aus `GRUENDE` der Ketten als Daten). Verglichen werden Prüfsumme über alle Abschnitte samt `kern` (mit E), E, Log-Länge, Eingriffs-Zähler, Journal-Aufrufe.
- AC-2: `test_ac2_takt_setzen_wirkt_erst_in_phase_255`, `test_ac2_linie_aufloesen_wirkt_in_phase_255`.
- AC-3: `test_ac3_ki_kommando_gleiche_kette_ohne_journal`.
- AC-4: `test_ac4_zweites_kommando_des_spielers_zaehlt_e`, `test_ac4_zweimal_aufloesen_je_art_belegt` (beide in einem Fork), `test_ac4_zweites_kommando_der_ki_zaehlt_kein_e`, `test_ac4_zweites_kommando_des_spielers_wird_live_abgelehnt`, `test_ac4_zweites_aufloesen_wird_live_abgelehnt`.
  - Hinweis 2026-12-22: Seit Story simulationskern/077 (c841c909) rechnet der Dienst die laufende Sekunde zu Ende, bevor er ein Spielerkommando prüft. Live wirkt das erste Kommando daher schon, und das zweite derselben Sekunde wird beim Senden mit seinem Grund abgelehnt (GDD Simulationskern Regel 13, AC-21). E bleibt dabei gleich. Zwei angenommene Kommandos gegen denselben Zustand gibt es weiter in Forks und bei der KI; dort zählt die wiederholte Prüfung in Phase 255 wie im Kriterium beschrieben.
- Namen statt Nummern: `test_kommandos_tragen_namen_nicht_nummern`.

**Entscheidungen**:
- Nutzdaten-Schlüssel `linie` und `stufe` (Text, Ganzzahl) als `Liniennetz.NUTZ_LINIE` und `NUTZ_STUFE`. Fehlender oder nicht ganzzahliger Wert wird zu Linie 0 und Stufe -1, die Kette lehnt dann mit ihrem Grund ab.
- Fremde Art in `kommando_pruefen`: Grund `nicht_umgesetzt`.
- `kommando_anwenden` zählt einen Fehlschlag der wiederholten Prüfung nur beim Spieler in E (`fehler_melden`); KI-Kommando bleibt still (AC-4).
- Minimalwirkung in `kommando_anwenden`, damit AC-2 am Kern belegbar ist: `takt_setzen` setzt `takt_stufe`, `linie_aufloesen` setzt Status Aufgelöst. Fenster leeren, `takt_seit`, `takt_geaendert`, `linie_aufgeloest`-Meldung und Neuplanung bleiben Stories 014 und 018.
- Zufallsindex entfällt: der Kern hat keinen eigenen Zufallszustand (spielstand/030).

**Offen**: Die Reihenfolge Reservierung gegen Kommando derselben Sekunde (AC-45) ist erst mit Story 011 und 016 prüfbar, `abfahrt_reservieren` ist noch ein Rumpf.

**Unabhängiges Review 2026-12-14 (lead-programmer)**: Code-Review APPROVED, story-done COMPLETE WITH NOTES. `kommando_pruefen` liest nur Nutzdaten und ruft die reinen Ketten (`LinienSuche`, `TaktSetzenPruefung`, `LinieAufloesenPruefung`); kein `fehler_melden`, kein Schreibzugriff: wirkungsfrei. `kommando_anwenden` prüft erneut, setzt bei Erfolg nur `takt_stufe` bzw. Status Aufgelöst und zählt nur den Spieler in E; `zustand().linie()` ist nach erfolgreicher Prüfung nie null. Anmerkung: Der Fehlerschlüssel für `anwenden_ohne_pruefung` ist jetzt die Linie statt des Besitzers (vorher `kommando.besitzer`); das ändert die Protokollzeile des ersten Fehlers, nicht E.
