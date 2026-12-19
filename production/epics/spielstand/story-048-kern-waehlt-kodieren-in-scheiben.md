# Story 048: Kern wählt das Kodieren in Scheiben

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (angelegt durch den Koordinator als Folgearbeit aus Story 041)

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 8 und 10)
**Requirement**: `TR-spielstand-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10)
**ADR Decision Summary**: Liegt das Maximum der Kodierdauer über `c_max_us`, gilt der Ausweichweg: Zustandskopie am Ereignisrand, Kodieren in Scheiben aus dem Restbudget nach Live und vor Prognose.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scheiben über `ScheibenPort`; `thread_support=false`, also keine Threads.

Story 041 hat `PlatzKodierer`, `PlatzSchreiber.schreiben_in_scheiben` und `PlatzSchreiber.scheibe` gebaut (e9bdb1fa). Heute ruft der Kern am Ereignisrand weiter `SpeicherBruecke.platz_schreiben` (`src/kern/laden.gd`), das in einem Zug kodiert. Im laufenden Spiel ändert sich daher noch nichts. Story 040 hat headless ein Maximum über `c_max_us` gemessen, der Ausweichweg ist also ausgelöst.

**Control Manifest Rules (Foundation)**:
- Required: Der Spielstand kodiert am Ereignisrand; bei Überschreitung gilt der Ausweichweg.
- Guardrail: Kein Ereignis über `c_max_us` 2 000 µs.

---

## Acceptance Criteria

- [x] **AC-1 Weg am Ereignisrand.** Am Ereignisrand übergibt der Kern Abschnitte, Kopf und `log_ende` an `SpeicherBruecke`; die Brücke startet `PlatzSchreiber.schreiben_in_scheiben` mit `c_max_us` aus `assets/data/regeldaten/kern_klasse_b.json`. Ein Integrationstest mit echten Systemen zeigt, dass der Platz byteweise gleich dem Weg in einem Zug ankommt.
- [x] **AC-2 Scheiben aus dem Restbudget.** Der Kern ruft `scheibe(...)` je Rahmen nach Live und vor der Prognose mit dem Restbudget; keine Scheibe überschreitet `c_max_us` (Fake-Scheibe, virtuelle Zeit). Ein laufendes Kodieren sperrt ein zweites Platzschreiben wie bisher.
- [x] **AC-3 Determinismus.** Golden-Runs und der Determinismus-Test des Kerns bleiben grün; die Prüfsumme ändert sich nicht.

---

## Completion Notes (In Review)

- **Verdrahtung**: `SpeicherPort` hat drei Standardmethoden (`platz_schreiben_in_scheiben`, `kodieren_offen`, `kodieren_scheibe`); der Standard schreibt in einem Zug, bestehende Fakes bleiben unverändert. `SpeicherBruecke` überschreibt sie (`PlatzSchreiber.schreiben_in_scheiben` und `scheibe`). `Laden.platz_sichern` nimmt `c_max_us` (0 = ein Zug). Der Kern liest `c_max_us` aus Klasse B (`Kern.c_max_us()`), gibt es nur bei sichtbarem Tab weiter und lässt über den neuen `KodierRechner` im `RechenPlaner` je Durchlauf nach dem Hauptverlauf und vor der Prognose das Restbudget kodieren (auch im Nachholen). `arbeit_offen` zählt ein offenes Kodieren mit.
- **Host**: kein Aufruf nötig. Der Rahmen-Takt liegt im Kern (`Kern.bild()` ruft den Planer); der Host ruft `bild()` schon je Bild.
- **Anteil (Review)**: Der Kodierer behält `kodier_anteil` (Klasse B, Standard und Wert 25, gültig 1 bis 100) des Durchlaufbudgets zurück, in Live und im Nachholen. Der Hauptverlauf rechnet mit dem Rest, der Kodierer erhält höchstens den Anteil, die Prognose den Rest. So verhungert weder das Kodieren (Stillstand im Nachholen, falsches „Nicht gesichert“) noch die Prognose. GDD simulationskern Regel 25 und AC-52 sind ergänzt.
- **Verstecken (Entscheidung des Nutzers nach Empfehlung)**: Ein versteckter Tab bekommt keine Bilder. Der Kern verwirft ein offenes Kodieren (`PlatzSchreiber.kodieren_verwerfen`) und schreibt den aktuellen Stand in einem Zug; das ist eine Ausnahme von `c_max_us` (ADR-0002 §10). Verworfen statt zu Ende geführt, weil der aktuelle Stand sonst veraltet hinausginge und die Variante ohne Schleife und ohne Obergrenze auskommt. Blockiert ein offener Journal-Eintrag oder eine Sperre das Schreiben, bleibt das Kodieren offen (ein neuer Platz würde ohnehin abgelehnt) und läuft nach dem Zeigen weiter. `KODIEREN_SCHEIBEN_MAX` ist entfernt.
- **Befund zu `nicht_gesichert`**: `PlatzSchreiber.nicht_gesichert()` (Wanduhr, `platz_frist_ms`) fließt nur in `Spielstand.status()` (Hinweisband) und in den Abbruch der Gründung (`gruendung.gd:67`, kein Scheibenweg). Die Ablehnung von Spielerkommandos mit `nicht_gesichert` kommt aus der Journal-Antwort (`JournalWeg`, `KommandoDienst`), nicht daraus; ein offenes Kodieren blockiert das Journal nicht. AC-3 (Determinismus) bleibt unberührt.
- **Weitere Änderungen**: `_nachholen_ende_sichern` überspringt ein Schreiben, solange ein Platz läuft (wie `_nachhol_haken`). Der Port-Standard warnt einmal bei `c_max_us > 0`. `PlatzSchreiber.groesste_scheibe_us()` macht die Scheibengrenze am Kodierer prüfbar.
- **Test Evidence**: `tests/unit/simulationskern/simulationskern_kodieren_scheiben_test.gd`, `tests/unit/spielstand/spielstand_bruecke_scheiben_test.gd`, `tests/integration/spielstand/spielstand_kern_kodieren_scheiben_test.gd` (Rot-Probe zum Stillstand: mit Anteil 0 scheitert der Test, mit 25 läuft er).

## Implementation Notes

- `SpeicherBruecke.klein_schreiben` liefert heute -1 (`zuletzt_aktiv` wird nicht geschrieben). Nicht Teil dieser Story; nur vermerken, falls es den Weg berührt.
- Der Weg in einem Zug bleibt als Rückfall bestehen, bis Gerätewerte vorliegen.

---

## Out of Scope

- Gerätemessung auf dem iPhone.
- Änderungen an `PlatzKodierer` selbst.

---

## Dependencies

- spielstand/041 (Complete)

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (Stillstand im Nachholen mit falschem Band „Nicht gesichert“, Prognose verhungert, unbeschränkter Verstecken-Pfad mit Obergrenze 100 000); behoben: reservierter `kodier_anteil` (25 %, Klasse B, vorläufig) in Live und Nachholen, Rangfolge in Regel 25 und AC-52 der Kern-GDD, Verstecken verwirft ein offenes Kodieren und schreibt in einem Zug (Ausnahme in ADR-0002 §10 nach der Empfehlung, Messwert Story 040), Obergrenze entfernt; Stillstand-Test mit Anteil 0 rot gesehen. `nicht_gesichert` berührt die Kommandoannahme nicht. Nachlauf: volle Suite grün (432 Suiten, exit 0). Offen: Gerätewerte für `kodier_anteil` und Scheibenkosten. Status Complete.
