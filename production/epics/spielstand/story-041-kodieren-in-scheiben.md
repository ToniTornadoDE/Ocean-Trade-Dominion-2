# Story 041: Kodieren in Scheiben (nur bei Überschreiten von `c_max_us`)

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (Schätzung unsicher; Auslöser ist das Ergebnis aus Story 040)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10)
**ADR Decision Summary**: Liegt das Maximum der Kodierdauer über `c_max_us`, gilt der Ausweichweg: Zustandskopie am Ereignisrand, Kodieren in Scheiben aus dem Restbudget nach Live und vor Prognose. Quellen werden am selben Ereignisrand tief kopiert.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scheiben über `ScheibenPort`; `thread_support=false`, also keine Threads.

**Control Manifest Rules (Foundation)**:
- Required: Der Spielstand kodiert am Ereignisrand und misst die Dauer mit `ScheibenPort.messen_us()`; bei Überschreitung gilt der Ausweichweg.
- Guardrail: Kein Ereignis über `c_max_us` 2 000 µs.

---

## Acceptance Criteria

*Quelle: ADR-0002 §10 und GDD Open Questions (Kodierdauer; „liegt sie über `c_max_us`, Kodieren in Scheiben“); das GDD hat kein eigenes AC außer AC-42.*

- [x] **Nur wenn Story 040 ein Maximum über `c_max_us` zeigt:** Das Kodieren eines Platzes in Scheiben liefert denselben Block wie das Kodieren in einem Zug (byteweise gleich `platz_st.bin` und mit echten Systemen).
- [x] Keine Scheibe überschreitet `c_max_us`; die Zustandskopie entsteht am Ereignisrand, die Quellen werden am selben Rand tief kopiert.
- [x] Zeigt Story 040 kein Überschreiten, wird diese Story mit dem Vermerk „nicht nötig“ und dem Messwert geschlossen; sie ändert dann keinen Code.

---

## Implementation Notes

- **Auslöser erfüllt (headless):** Story 040 maß die Kodierdauer mit Median 6 504 bis 6 744,5 µs und Maximum 8 204 bis 16 598 µs, `c_max_us` = 2 000 µs (`assets/data/regeldaten/kern_klasse_b.json`; `production/qa/evidence/spielstand-messung-platzschreiben.md`). Das ist ein Debug-Bau auf dem Desktop und nach ADR-0008 §7 kein Urteil; der Gerätewert ist nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Die Story wird deshalb umgesetzt (AC 3 trifft nicht zu).
- Bedingte Story: vor dem Start Story 040 lesen. Die Schätzung M gilt für den Fall, dass sie gebraucht wird, und überschreitet die 4-h-Vorgabe; `/dev-story` teilt sie dann.

---

## Out of Scope

- Story 040: Messung.

---

## Files

- `src/spielstand/platz_kodierer.gd` (neu)
- `src/spielstand/platz_schreiber.gd` (geändert: `schreiben_in_scheiben`, `scheibe`, `kodiert`)
- `src/spielstand/platz_format.gd` (geändert: `abschnitt_anhaengen`, `block_ohne_pruefsumme`, von `bauen` getrennt)
- `tests/unit/spielstand/spielstand_kodieren_scheiben_test.gd` (neu, 18 Tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_kodieren_scheiben_test.gd` — must exist and pass (nur im Auslösefall)

**Status**: [x] Created, 18 Tests grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-040-messung-platzschreiben.md`
- Unlocks: None

---

## Completion Notes

- Stand 2026-12-19 (Bahn S): `PlatzKodierer` baut den Block in Scheiben (iterativer Wertbaum-Kodierer mit explizitem Stapel, Zusammensetzen, Prüfsumme in Blöcken von 64 Wörtern) und liefert byteweise dasselbe wie `PlatzFormat.bauen` (`platz_st.bin`, echte Systeme über `EchterKernAufbau`, verschachtelte Werte, Fehlerfall mit gleichem Abschnitt, Pfad und Text). Die Quellen werden im Konstruktor tief kopiert (Ereignisrand); die Sicherungszeit und die Kopffelder gelten ab dann.
- Budget: Eine Scheibe endet, sobald `ScheibenPort.messen_us()` seit ihrem Beginn das Budget erreicht (mindestens eine Einheit). Der Aufrufer übergibt `c_max_us` aus den Daten (Klasse B); es gibt keine Konstante im Code. Der Test prüft die Grenze in der virtuellen Zeit der `FakeScheibe` (je Einheit 100 µs): `groesste_scheibe_us <= c_max_us`, mehrere Scheiben, identische Zahlen in zwei Läufen. Die Wanduhr dient nicht als Urteil.
- `PlatzSchreiber.schreiben_in_scheiben` hält `schreibt()` wahr und weist jedes weitere Platzschreiben mit -1 ab, bis der Platz bestätigt oder gescheitert ist; die Frist (`nicht_gesichert`) zählt ab dem Aufruf. `scheibe(scheiben, budget_us)` sendet den fertigen Block an den Adapter; ein Kodierfehler meldet `gescheitert`.
- Grenzen: Eine Einheit ist ein Knoten des Wertbaums; ein sehr langer Text oder Bytes-Wert und das Sortieren der Schlüssel einer großen Tabelle sind unteilbar und können eine Scheibe über ihr Budget heben. Der Gerätewert ist nicht gemessen.
- **Offen:** Die Verdrahtung ist nicht gebaut. Der Kern (`src/kern`, andere Bahn) muss `scheibe(...)` „nach Live und vor Prognose“ aus dem Restbudget rufen und am Ereignisrand `schreiben_in_scheiben` statt `schreiben` wählen, und `SpeicherBruecke.platz_schreiben` muss den Weg anbieten. Ohne diese Folgestory läuft der Spielstand weiter im Einzug. /code-review und /story-done stehen aus.
- Nachbesserung nach Review (CHANGES REQUESTED): Der Konstruktor von `PlatzKodierer` nimmt `c_max_us` und deckelt jedes Budget (`mini(budget_us, c_max_us)`); bei Budget ≤ 0 läuft genau eine Einheit je Scheibe (Entscheidung: gegen Stillstand; beide Fälle getestet). Jede Einheit ist begrenzt (`KOSTEN_JE_EINHEIT_MAX` = Teilstück 4 096 Byte + 1): Text und Bytes in Teilstücken, Tabellen sammeln und sortieren ihre Schlüssel in Stücken von 256 (Bottom-up-Mergesort), Schlüssel und Wert sind getrennte Einheiten, der Block entsteht aus Kopf und Abschnittsteilen in Teilstücken, die Prüfsumme läuft ohne Kopie des Blocks über den Block (Prüfsummenfeld als Null). Test zählt die Kosten je Einheit (`groesste_einheit_kosten`) mit 60 000-Zeichen-Text, 70 000-Byte-Wert und Tabellen mit 3 000 Schlüsseln. Bewusste Ausnahmen: der Fehlerpfad kodiert den Abschnitt noch einmal in einem Zug (nur für Pfad und Text), und ein einzelner Schlüsseltext wird für den Vergleich ganz gelesen.
- Zu GDD Regel 8 (Journal-Eintrag öffnet sich während des Kodierens): konsistent. Snapshot, Kopffelder und `log_ende` stammen zusammen vom Ereignisrand des Aufrufs von `schreiben_in_scheiben`. Ein Eintrag, der sich danach öffnet, hat einen Log-Index ab diesem `log_ende`, liegt also hinter dem Platz und bleibt nach Regel 9 im Store, bis ein späterer Platz ihn enthält; die Wiedergabe beim Laden spielt ihn nach. Ein offener Eintrag vor dem Beginn verhindert den Start (`eintrag_offen`). Kein Widerspruch.
- `scheibe()` meldet `gescheitert`, wenn der Schreiber nach dem Kodieren gesperrt ist, und sendet nichts. `PlatzFormat.bauen` nutzt jetzt `block_ohne_pruefsumme` (eine Quelle für den Block; der Golden-Test sichert es ab). Hinweis: Die Unit-Tests lesen die goldene Datei und die Klasse-B-Daten über Datei-I/O, wie bestehende Tests; kein Umbau.

Abschluss (Koordinator, 2026-12-19): Auslöser erfüllt (Story 040: headless Maximum 8,2 bis 16,6 ms gegen `c_max_us` 2000 µs, Debug-Bau). Unabhängiges Review CHANGES REQUESTED; behoben: Budget auf `c_max_us` gedeckelt, Einheiten begrenzt (Teilstücke 4096 Byte, Mergesort in Stücken, Prüfsumme ohne Blockkopie) mit Kostengrenze je Einheit im Test, Sperre vor dem Senden, Tiefe 64/65 und Fehlerfälle gleich dem Einzug. Nachlauf: 18 Fälle grün, tests/unit/spielstand (23 Suiten) und tests/integration/spielstand (24 Suiten) grün. Offen als Folgearbeit: Verdrahtung im Kern (`schreiben_in_scheiben` am Ereignisrand, `scheibe(...)` nach Live und vor Prognose) und `SpeicherBruecke.platz_schreiben`; bis dahin ändert sich im laufenden Spiel nichts. Gerätewert: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
