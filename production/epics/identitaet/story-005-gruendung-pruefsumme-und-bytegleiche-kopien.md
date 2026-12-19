# Story 005: Abschnitt zuerst, in der Prüfsumme und bytegleich in Zwischenstand, Fork und Kontrollverlauf

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 1, 6, 8, 9; Edge Case „`spieler_heimathafen` wechselt“; AC-6 Identitätsteil, AC-7, AC-8)
**Requirement**: `TR-identitaet-001`, `TR-identitaet-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei der Anlage der Welt legt `identitaet` als Erstes seinen Abschnitt an, noch vor Investitionen. Danach ändert er sich nie: kein Kommando, kein Zufallszug, kein Ereignis. Er zählt zur Prüfsumme, und Zwischenstand, Prognose-Fork und Kontrollverlauf kopieren ihn bytegleich. Eine spätere Regeldaten-Version mit anderem `spieler_heimathafen` ändert eine bestehende Welt nicht.

**ADR Governing Implementation**: ADR-0005 §1 (Systemordnung, `identitaet` zuerst; `startzustand_anlegen`), §2 (`kopieren`, Abschnitt in Prüfsumme und Wertbaum); ADR-0001 Entscheidungen 4 und 7; ADR-0006 §3 (Forks und Zwischenstände als Zustandskopie); ADR-0008 (gdUnit4 headless, Golden-Run)
**ADR Decision Summary**: Der Kern ruft `startzustand_anlegen` in Systemordnung, `identitaet` steht vorn und wertet als einziges die Gründungsdaten aus. Derselbe Schreibcode bedient Prüfsumme und Wertbaum; Forks und Zwischenstände sind Zustandskopien über `kopieren()`.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0006); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless und deterministisch; keine Zeit- oder Zufallsabhängigkeit im Test.

**Control Manifest Rules (Core)**:
- Required: Phasen der Hooks: bei der Gründung `startzustand_anlegen` in Systemordnung; nur `identitaet` wertet die Gründungsdaten aus, alle anderen lesen den Heimathafen über `identitaet_lesen()`.
- Required: Jedes System schreibt und liest seinen Abschnitt in fester Feldreihenfolge über `AbschnittSchreiber`; derselbe Code schreibt in Prüfsumme und Wertbaum.
- Guardrail: keiner.

---

## Acceptance Criteria

- [x] **AC-1 Zuerst angelegt (GDD AC-6, Identitätsteil).** Die Gründung mit „Nordlicht“ und `violett` unter `RI-Daten` legt bei +0 den Abschnitt `identitaet` (Version 1) {name „Nordlicht“, hausfarbe „violett“, heimathafen 1} an, bevor ein anderes System seinen Startzustand anlegt (Aufrufprotokoll); die Lesesicht kennt keine Identität für Besitzer 2.
- [x] **AC-2 Bytegleich (GDD AC-7).** Nach 7 Spieltagen mit Eingriffen ist der Abschnitt in Zwischenstand, Prognose-Fork und Kontrollverlauf bytegleich zu dem bei +0; kein Kommando im Log berührt ihn, und er geht in die Prüfsumme ein (eine Änderung des Namens im Test ändert die Prüfsumme).
- [x] **AC-3 Regeldaten-Version (GDD AC-8).** Eine Welt, gegründet mit `spieler_heimathafen` 1, hat nach dem Laden mit einer Regeldaten-Version mit `spieler_heimathafen` 3 weiter `heimathafen` 1; eine neue Welt unter dieser Version hat `heimathafen` 3.
- [x] **AC-4 Name wie eingegeben (GDD AC-22, zweiter Teil).** Die Gründung mit „Nordlicht’s“ (U+2019) unter `RI-Daten` mit `ki_name` „Südkreuz“ ergibt im Abschnitt und in `identitaet_lesen()` „Nordlicht’s“ mit U+2019, nicht mit U+0027; die Vergleichsform landet nie im Zustand.

---

## Implementation Notes

- Vor allem Tests: Der Rahmen (Systemordnung, `kopieren`, Prüfsumme) existiert. Code nur, wenn ein Test eine Lücke zeigt.
- AC-1 nutzt das Aufrufprotokoll des Kerns aus `SZ` (ADR-0005 §8, §14) oder einen Spion-Fachsystem-Fake an späterer Ordnungsstelle.
- AC-2: Fork über `Kern.fork`, Zwischenstand über `Kern.zwischenstand_ablauf`, Kontrollverlauf wie in `tests/unit/wirtschaft/wirtschaft_fork_kontrollverlauf_test.gd`.
- AC-3: Fixture-Regeldaten mit zwei Versionen, nicht die Produktdatei.

---

## Out of Scope

- Investitionen-Teil von GDD AC-6 (Besitzer 1 mit Region 1 und Linie [1, 2], Besitzer 2 mit Heimathafen 5): Übertrag an das Epic Investitionen und Netzstile (Investitionen AC-22) und KI-Reederei; diese Story prüft nur die Identität.
- Story 002: Ladeprüfung des Namens.

---

## Files

- `tests/integration/identitaet/identitaet_gruendung_kopien_test.gd` (neu)
- `tests/unit/identitaet/identitaet_heimathafen_version_test.gd` (entfällt: AC-3 liegt im Integrationstest)
- `src/systeme/identitaet/identitaet.gd` (nur bei Befund)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/identitaet_gruendung_kopien_test.gd` — must exist and pass

**Status**: [x] `tests/integration/identitaet/identitaet_gruendung_kopien_test.gd`, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: None

---

## Completion Notes

- Keine Änderung an `identitaet.gd` nötig: Systemordnung, `kopieren`, Prüfsumme und Gründung tragen alle vier ACs. Die Tests laufen gegen den echten Kern (`welt_gruenden`), Fachsysteme außer Identität sind Testsysteme; `liniennetz` und `investitionen` sind Spione, die beim Anlegen festhalten, dass Identität schon angelegt war (AC-1).
- AC-2: Zwischenstand aus `KontrollVerwaltung` (nach einem Eingriff über `zwischenstand_ablauf().senden`), Prognose-Fork und Kontrollverlauf (`Kontrollverlauf.rechnen` bis +7 Tage) tragen denselben Abschnitt bytegleich wie bei +0. Abweichung: Die 7 Spieltage rechnen die Forks, nicht der Hauptverlauf. Die Prüfsumme über alle Fachsysteme gleicht nach dem Eingriff nicht mehr, weil das Testsystem `wirtschaft` das Kommando zählt; deshalb vergleicht der Test den Abschnitt `identitaet` bytegleich und belegt die Prüfsummenwirkung durch die Namensänderung (Summe ändert sich, zurückgesetzt gleich).
- AC-3: Statt zweier Regeldaten-Dateien zwei `IdentitaetRegeldaten` im Test (`spieler_heimathafen` 1 und 3); die Datei `identitaet_heimathafen_version_test.gd` entfällt.
- AC-1, Teil „keine Identität für Besitzer 2“: `identitaet_lesen()` hat keinen Besitzerparameter und liefert nur Besitzer 1.
- Rot-Proben (Mutation von `identitaet.gd`, danach wiederhergestellt): `kopieren` ohne Namen, AC-2 rot; Gründung ersetzt U+2019 durch U+0027, AC-4 rot; Laden nimmt `spieler_heimathafen` aus den Regeldaten, AC-3 rot; `abschnitt_schreiben` ohne Namen, AC-1 rot. Die Reihenfolge-Prüfung in AC-1 (Spione) ist nicht mutiert worden.
- Die Prüfsumme ändert sich durch diese Story nicht gewollt oder ungewollt: kein Produktionscode geändert, Golden-Run grün.

Abschluss (Koordinator, 2026-12-19): Review-Fixes eingearbeitet. Nachlauf Koordinator: volle Suite grün (3893 Tests, 0 Fehler). Status Complete.
