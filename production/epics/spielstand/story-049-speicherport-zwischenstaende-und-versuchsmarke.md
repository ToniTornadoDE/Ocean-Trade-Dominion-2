# Story 049: `SpeicherPort` mit Zwischenstand-Datensätzen und Versuchsmarke

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 3)

## Context

**GDD**: `design/gdd/spielstand.md` (Stores `plaetze` und `klein`, Ladefolge), `design/gdd/simulationskern.md` (Regel 26, AC-17), `design/gdd/nachweis.md` (AC-53)
**Requirement**: `TR-nachweis-008` (Zwischenstände und Versuchszähler persistiert)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach ADR-0015 Lücke 4 (Option 4a) schreibt der Kern jeden Zwischenstand einmal als eigenen Datensatz im Platzformat unter `zwischenstand/<t_z>` in den Store `plaetze` und die Marke des laufenden Versuchs in `klein`. Diese Story baut die Speicher-Seite: drei neue Methoden am `SpeicherPort` im Fake-Adapter und im IndexedDB-Adapter sowie zwei neue Felder im `LadeStand`. Die Nutzung durch den Kern folgt in den Stories simulationskern/071 und 072.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 4 = 4a, Regeln 1, 3 und 4; Schnittstelle `SpeicherPort`, `LadeStand`); ADR-0002: Spielstand und Speicher-Port (§4 Wächter, §7 Platzformat, §9 Ladefolge, §10 Kodieren in Scheiben)
**ADR Decision Summary**: Neue Methoden `zwischenstand_schreiben_in_scheiben(t_z, abschnitte, kopf, c_max_us)`, `zwischenstand_loeschen(t_z)` und `kontroll_versuch_schreiben(t_z, eingriff_id, versuche)`, alle mit Standardrumpf statt `@abstract` (17 Implementierungen, davon nur Fake und Brücke fachlich betroffen). Der `LadeStand` trägt `zwischenstaende` (t_z → Bytes, Datenprüfsumme geprüft) und `kontroll_versuch` ([t_z, eingriff_id, versuche], leer ohne Marke).
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-20 (Nachtrag in ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: IndexedDB über die JavaScript-Brücke im Web-Build; headless mit Fake-Speicher. Größe und Schreibdauer eines Datensatzes im Web werden an Prüfpunkt A gemessen (Messliste), nicht in dieser Story.

**Control Manifest Rules (Foundation, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Der Zwischenstand-Datensatz wird mit Wächterprüfung in derselben Transaktion geschrieben (ADR-0002 §4).
- Required: Die neuen Methoden am `SpeicherPort` haben einen Standardrumpf ohne Wirkung (Rückgabe −1), damit kein bestehendes Double bricht.

---

## Acceptance Criteria

- [ ] **AC-1 Standardrumpf.** `SpeicherPort` hat die drei Methoden aus ADR-0015 mit Doc-Kommentar und Standardrumpf (Rückgabe −1, keine Wirkung). Alle bestehenden Implementierungen in `tests/` kompilieren ohne Änderung, und die Suiten `tests/unit/spielstand`, `tests/integration/spielstand`, `tests/unit/simulationskern` und `tests/integration/simulationskern` sind grün.
- [ ] **AC-2 Schreiben im Fake.** GIVEN ein Fake-Speicher mit eigenem Wächter, WHEN `zwischenstand_schreiben_in_scheiben(7200, abschnitte, kopf, c_max_us)` läuft, THEN liegt danach im Store `plaetze` ein Datensatz unter `zwischenstand/7200` im Platzformat, das Ergebnis kommt über das Signal mit `ok`, und das Kodieren verteilt sich wie bei `platz_schreiben_in_scheiben` auf Scheiben von höchstens `c_max_us` (gilt für die `SpeicherBruecke`; der `FakeSpeicher` kodiert ohne Scheiben und ignoriert `c_max_us`). Die Plätze A und B bleiben unverändert.
- [ ] **AC-3 Wächter.** GIVEN ein fremder Wächter im Speicher, WHEN ein Zwischenstand geschrieben wird, THEN scheitert das Schreiben mit dem Ergebnis des Wächterfalls, und kein Datensatz wird angelegt.
- [ ] **AC-4 Laden.** GIVEN zwei geschriebene Datensätze und eine Marke in `klein`, WHEN der Stand geladen wird, THEN trägt `LadeStand.zwischenstaende` beide als `PackedByteArray` unter ihrem `t_z`, gelesen in derselben Lesetransaktion wie die Plätze (Store `plaetze`; die Marke steht im Store `klein` und kommt aus dem nachfolgenden Lesen von `klein` der Ladepipeline, ADR-0002 §9 Schritt 3; höchstens `zwischenstand_max` = 2 Datensätze, die jüngsten), und `LadeStand.kontroll_versuch` ist `[t_z, eingriff_id, versuche]`. Ein Datensatz mit falscher Datenprüfsumme fehlt im Dictionary; ohne Marke ist `kontroll_versuch` leer.
- [ ] **AC-5 Versuchsmarke.** `kontroll_versuch_schreiben(t_z, eingriff_id, versuche)` schreibt einen Satz mit drei Werten in einer Transaktion nach `klein` und meldet `ok`; eine zweite Marke ersetzt die erste.
- [ ] **AC-6 Löschen.** `zwischenstand_loeschen(t_z)` entfernt den Datensatz; ohne Datensatz bleibt der Speicher unverändert, und das Ergebnis ist `ok`.
- [ ] **AC-7 IndexedDB.** Der IndexedDB-Adapter und `speicher_bruecke.gd` erfüllen AC-2 bis AC-6 mit derselben Semantik; ein Web-Test in `tests/web/` schreibt und lädt die Marke und schreibt, lädt und löscht den Datensatz.

---

## Implementation Notes

- Abschnitte und Kopf des Datensatzes wie bei `platz_schreiben`, ohne Eigenabschnitte (`einstieg`, `logbuch`, `messung`) und ohne Abschnitt `fenster`; welche Abschnitte der Kern übergibt, entscheidet Story simulationskern/071.
- Die Methoden liegen in `src/kern/ports/speicher_port.gd`, weil der Port dort definiert ist (ADR-0002 Key Interfaces); die Umsetzungen liegen in `src/spielstand/` und `tests/support/fakes/`.
- Datensätze `zwischenstand/<t_z>` dürfen die Platzwahl A/B (ADR-0002 §6) nicht beeinflussen: `lade_stand_bauen` filtert sie bei der Wahl des Platzes heraus.

---

## Out of Scope

- simulationskern/071: Kodieren des Zwischenstands, `fenster.kontrolle`, Nutzung der geladenen Datensätze.
- simulationskern/072: Wann die Versuchsmarke geschrieben wird.
- Messung von Größe und Schreibdauer an Prüfpunkt A.

---

## Files

- `src/kern/ports/speicher_port.gd`
- `src/kern/lade_stand.gd`
- `src/spielstand/speicher_bruecke.gd`, IndexedDB-Adapter und `lade_stand_bauen` in `src/spielstand/`
- `tests/support/fakes/fake_speicher.gd`
- `tests/integration/spielstand/spielstand_zwischenstand_datensatz_test.gd` (neu)
- `tests/web/spielstand_web_speicher_test.gd` (erweitert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_zwischenstand_datensatz_test.gd` und der erweiterte Web-Test — must exist and pass

**Status**: [x] Integrationstest grün; Web-Test geschrieben, Browserlauf offen (Koordinator)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-048-kern-waehlt-kodieren-in-scheiben.md`
- Unlocks: `production/epics/simulationskern/story-071-verwaltung-im-platz-und-zwischenstand-datensaetze.md`, `production/epics/simulationskern/story-072-versuch-bestaetigt-zaehlen.md`

---

## Completion Notes (2026-12-20, Umsetzung)

- Neu: `src/spielstand/zwischenstand_schreiber.gd` (Datensatz in Scheiben, Löschen, Marke als 24 Byte unter `kontroll_versuch` in `klein`), `SpeicherAdapter.loeschen` (Fake, IdbAdapter, `idb_bruecke.js`), Port-Standardrümpfe (-1), `LadeStand.zwischenstaende`/`kontroll_versuch`, Pipeline liest beides in den bestehenden Lesetransaktionen, `FakeSpeicher` mit den drei Methoden.
- Entscheidung: `SpeicherAdapter.loeschen` ist `@abstract` (nur zwei Implementierungen); `SpeicherBruecke.kodieren_scheibe` bedient erst den Platz, dann wartende Zwischenstände; `kodieren_offen` ist für beide wahr. `kodieren_verwerfen` betrifft nur den Platz.
- Der Datensatz trägt `sicherungsnummer` 0; die Platzwahl liest nur `A` und `B`.
- AC-7: Browserlauf mit `?szene=spielstand_speicher` offen (Zeilen `zwischenstand_*=1`).
- Kein /code-review und kein /story-done gelaufen; Status daher höchstens In Review.
- Review-Nachbesserung: `kodieren_offen()` wird von `Kern._planer_hat_arbeit` und `KodierRechner.hat_arbeit` nur als "Arbeit offen" gelesen; ein wartender Zwischenstand blockiert den Platz-Pfad nicht (der `PlatzSchreiber` prüft sich selbst) und braucht die Erweiterung, sonst bekäme er nie eine Scheibe. Kein Patch an kern.gd nötig. Der Platz wird vor Zwischenständen bedient.
- Obergrenze: `LadePipeline.zwischenstand_max_setzen` (Standard 2, jüngste bleiben); der Host sollte den Regeldatenwert setzen (offen, Host-Seite).
- Marke wird nicht in der Transaktion der Datensätze gelesen, sondern im folgenden Lesen von `klein`; AC-4 entsprechend angepasst.
- Web-Test setzt die Marke nach der Phase per `loeschen` auf `klein` zurück.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (AC-2/AC-7-Wortlaut, t_z-Guard, Obergrenze beim Laden, Schreiber-Verbindung, AC-4-Transaktion, Aufräumen im Web-Test); behoben. Browser-Lauf vom Koordinator (Testbau, Chromium): production/qa/evidence/spielstand-049-evidence.md, urteil=GEMESSEN. Volle Suite (suite-8): 4249 Fälle, 0 Fehler, Exit 0.
- Nachtrag 2026-12-23: `kontroll_versuche_schreiben` ersetzt `kontroll_versuch_schreiben` und schreibt die ganze Liste, je Auftrag 24 Byte. Eine leere Liste löscht den Eintrag. Ein alter Eintrag mit 24 Byte bleibt lesbar.
