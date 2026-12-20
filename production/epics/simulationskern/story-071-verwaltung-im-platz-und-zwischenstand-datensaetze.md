# Story 071: Kontrollverwaltung im Platz und Zwischenstand-Datensätze

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L (etwa 2 bis 3 Tage)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 4)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 26, Edge Case Z.428, AC-17, AC-72), `design/gdd/spielstand.md` (Regel 14), `design/gdd/nachweis.md` (Edge Case „Tab während eines Kontrollverlaufs geschlossen“, AC-53)
**Requirement**: `TR-nachweis-008` (Neustart ab Zwischenstand; Zwischenstände und Versuchszähler persistiert)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Heute baut der Kern nach jedem Laden eines anderen Standes eine leere `KontrollVerwaltung` und beendet jeden Auftrag aus den Fensterdaten mit `zwischenstand_fehlt` (simulationskern/054 AC-B15). Nach ADR-0015 Lücke 4 (Option 4a) schreibt der Kern jeden Zwischenstand einmal als Datensatz, führt Aufträge, Versuchszähler und Halte im Abschnitt `fenster` (Version 3, Eintrag `kontrolle`) und baut die Verwaltung beim Laden daraus wieder auf. Diese Story setzt die Regeln 1, 2 und 4 bis 8 aus ADR-0015 Lücke 4 um; Regel 3 (Versuch bestätigt zählen) ist Story 072.

**Prüfung der Blockaden aus dem Auftrag (2026-12-20):** ADR-0015 („Depends On“) nennt zwei Voraussetzungen für 4a. Beide sind erfüllt, die Story ist deshalb Ready und nicht Blocked:
- **Formel `log_beginn` (Spielstand Regel 14):** umgesetzt in spielstand/047 AC-B1 (Complete) und zusammengeführt in simulationskern/054 AC-B21 (`KernAbschnitt.log_beginn_berechnen`). Vorläufig ist daran nur die Klemme auf den geladenen `log_beginn`, weil eine leere Verwaltung nach dem Laden die Starts der Aufträge nicht kennt. Diese Story liefert die geladenen `log_starts` (ADR-0015: „Löst nebenbei AC-B21“), die Klemme greift danach nur noch für Plätze der Version 2. Der Satz „heute noch VORLÄUFIG“ in ADR-0015 beschreibt diesen Rest.
- **simulationskern/055 AC-B7 (Zufallszustand in der Prüfsummen-Sicht):** umgesetzt in Sprint 16 Teil D (Story Complete). `abdruck` = `KernFork.zustand_pruefsumme()` deckt den Zufall damit ab. Der Rückfall „`ZufallZustand.als_liste()` zusätzlich speichern und vergleichen“ aus ADR-0015 Regel 4 gilt nur, solange AC-B7 fehlt, und entfällt.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 4 = 4a, Regeln 1, 2, 4 bis 8; Schnittstelle `KernFork.aus_stand`, `KontrollVerwaltung.verwaltung_lesen`/`verwaltung_laden`); ADR-0002: Spielstand und Speicher-Port (§7, §9, Nachtrag „Kontrollverwaltung beim Laden“ in der Fassung vom 2026-12-20); ADR-0001: Simulationskern (Entscheidungen 3 und 4)
**ADR Decision Summary**: Ein Zwischenstand wird beim Anlegen einmal im Platzformat geschrieben und nie mit einem Platz neu kodiert. `fenster.kontrolle` trägt je Zwischenstand `[t_z, eingriff_log_index, abdruck]`, je Auftrag `[t_z, eingriff_id, versuche, status, halt_t_s, halt_vor_log_index]` und die Fensterenden. Beim Laden baut der Kern die Verwaltung daraus, dekodiert einen Zwischenstand erst bei Fälligkeit und prüft ihn gegen `abdruck`. `zwischenstand_fehlt` gilt nur bei fehlendem, beschädigtem oder abweichendem Datensatz, bei `log_beginn` > `eingriff_log_index`, bei Plätzen der Version 2, für verdrängte Zwischenstände und nach einem Import.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-20 (Nachträge in ADR-0001 und ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine Engine-API nach dem Stichtag. Headless mit Fake-Speicher; Größe der Datensätze bis 2 × 442 KB (Spike), mit vollen Fachsystemen geschätzt bis 2 × 1,8 MB.

**Control Manifest Rules (Foundation, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Ein geladener Zwischenstand wird vor seiner ersten Nutzung gegen `abdruck` geprüft; bei Abweichung gilt `zwischenstand_fehlt`, nie eine Schätzung.
- Required: Ein Zwischenstand-Datensatz wird genau einmal geschrieben und nie mit einem Platz neu kodiert.
- Forbidden: Ein geladener Zwischenstand wird nie genutzt, wenn `log_beginn` größer ist als sein `eingriff_log_index`. Zwischenstände, Aufträge und Versuchszähler gehen nicht in die Prüfsumme P ein.

---

## Acceptance Criteria

- [ ] **AC-1 Datensatz schreiben (Regel 1).** GIVEN der erste Eingriff eines Besuchs, WHEN der Kern den Zwischenstand anlegt, THEN kodiert er den eingefrorenen Fork im Platzformat (Abschnitte der Fachsysteme und `kern`, ohne Eigenabschnitte und ohne `fenster`) und ruft genau einmal `zwischenstand_schreiben_in_scheiben`. Das Eingriffs-Kommando wartet nicht auf die Bestätigung. Über drei folgende Plätze bleibt es bei genau einem Schreibaufruf je Zwischenstand.
- [ ] **AC-2 `fenster` Version 3 (Regel 2).** Ein geschriebener Platz trägt im Abschnitt `fenster` den Eintrag `kontrolle` mit den Zwischenständen, Aufträgen und Fensterenden in der Form aus ADR-0015 (−1 ohne Halt). Die Prüfsumme P ist mit und ohne `kontrolle` gleich (Kern AC-17). Ein Platz der Version 2 lädt über die Migration 2 → 3 mit leerem `kontrolle` wie heute; die Tests zu simulationskern/054 AC-B15 in `simulationskern_kern_zusammenfuehrung_d_test.gd` gelten weiter für Version 2 und werden so umbenannt.
- [ ] **AC-3 Rundreise und Determinismus.** GIVEN ein Zwischenstand, WHEN er als Bytes geschrieben, geladen und mit `KernFork.aus_stand` gebaut wird, THEN ist `zustand_pruefsumme` des Forks gleich dem gespeicherten `abdruck`, und der Kontrollverlauf daraus liefert dasselbe Ergebnis wie ohne Neuladen. Der Fork nimmt den Zufallszustand aus dem Datensatz: Ein laufender Kern mit anderem Zufall ändert das Ergebnis nicht.
- [ ] **AC-4 Laden mit Datensatz (Regel 4).** GIVEN ein Platz mit `kontrolle`, ein gültiger Datensatz und ein offener Auftrag, WHEN der Stand geladen wird, THEN bleibt der Auftrag offen, der Datensatz wird erst dekodiert, wenn der erste Auftrag seines Fensters fällig ist, und der Kontrollverlauf rechnet ab dem geladenen Zwischenstand. `versuche` ist das Maximum aus Platz und `klein`-Marke, wenn die Marke denselben Auftrag nennt.
- [ ] **AC-5 `zwischenstand_fehlt` nur in den Fällen aus Regel 4 und 7.** Die offenen Aufträge eines Fensters enden mit `kontrolle_nicht_ermittelt(…, &"zwischenstand_fehlt")` genau dann, wenn (a) der Datensatz fehlt, (b) er beschädigt ist, (c) `zustand_pruefsumme` von `abdruck` abweicht (zählt zusätzlich am `FehlerPort`), (d) `log_beginn` des geladenen Platzes größer ist als `eingriff_log_index`, (e) der Platz die Version 2 hat und der Auftrag nur in `fensterdaten.auftraege` steht, (f) der Zwischenstand verdrängt war (simulationskern/067 „Grenzfall“) oder (g) der Stand aus einem Import (LWEX) kommt. Je Fall ein Test; in allen anderen Fällen bleibt der Auftrag offen.
- [ ] **AC-6 Vorrang der Wiedergabe (Regel 5).** GIVEN ein Platz älter als der Besuch, WHEN die Wiedergabe in Schritt 11 den Zwischenstand neu anlegt (Kern AC-72), THEN gilt dieser, ein gleichnamiger Datensatz wird ignoriert und mit dem neuen überschrieben.
- [ ] **AC-7 Löschen (Regel 6).** Der Kern löscht einen Datensatz, sobald sein Zwischenstand verdrängt ist oder alle Aufträge seines Fensters fertig oder endgültig „nicht ermittelt“ sind, bei der Gründung einer neuen Welt und beim Laden mit anderer `regeldaten_version` (Grund dort weiter `regeldaten_geaendert`). Höchstens `zwischenstand_max` = 2 Datensätze liegen gleichzeitig vor.
- [ ] **AC-8 `kontrolle_gestartet` nach dem Laden (Regel 8).** GIVEN ein offener Auftrag mit `versuche` > 0 im geladenen Stand, WHEN `verwaltung_laden` fertig ist, THEN ruft der Kern für ihn genau einmal `kontrolle_gestartet(t_z, eingriff_id, versuche)`; für Aufträge mit `versuche` = 0 kommt kein Aufruf.
- [ ] **AC-9 `log_beginn` nach dem Laden.** GIVEN ein geladener Platz mit offenem Auftrag (`log_start` 4), WHEN danach ein Platz geschrieben und wieder geladen wird, THEN ist `log_beginn` 4 und der Auftrag behält sein Log. Die Tests zu AC-B21 bleiben grün.
- [ ] **AC-10 Gleicher Stand und Kommentar.** Der Behalten-Weg (`Kern._verwaltung_behalten`, gleicher Stand) bleibt unverändert. Der Doc-Kommentar von `NachweisPort.fensterdaten_lesen` verliert den Satz über `zwischenstand_fehlt` nach jedem Laden; der Kern meldet aus `auftraege` nur noch Aufträge, die in `fenster.kontrolle` fehlen. `test_ac_b6_anderer_stand_baut_verwaltung_neu_ohne_alte_zwischenstaende` erwartet „Verwaltung aus dem Platz“ statt „leere Verwaltung“.

---

## Implementation Notes

- Signaturen wörtlich aus ADR-0015, Lücke 4, Abschnitt „Schnittstelle“ (`KernFork.aus_stand`, `KontrollVerwaltung._init` mit `speicher`, `verwaltung_lesen`, `verwaltung_laden`).
- Heute baut `Kern._verlauf_bauen` Forks mit dem Zufall des laufenden Kerns (ADR-0002 Nachtrag 2026-12-14); für einen geladenen Zwischenstand ist das ausgeschlossen (AC-3).
- Folgen für bestehende Tests laut ADR-0015 Lücke 4: `simulationskern_kern_zusammenfuehrung_d_test.gd` (Z.158, Z.174, Z.185, Z.218 umbenennen; Z.241 anpassen), `simulationskern_kern_teil_c_test.gd` (Z.239, Z.256, Z.265: Migration 2 → 3 ergänzen, Test für Version 2 bleibt).
- Die Versuchsmarke selbst schreibt Story 072; diese Story liest sie nur aus `LadeStand.kontroll_versuch`.

---

## Out of Scope

- spielstand/049: Methoden am `SpeicherPort` und Felder im `LadeStand`.
- Story 072: Versuch bestätigt zählen (Regel 3).
- Nachweis 022 und 023: Zustand „Wird gerechnet“ in den Fensterdaten des Nachweises und die Nachweis-Seite nach dem Laden.
- Messung von Größe und Schreibdauer an Prüfpunkt A.

---

## Files

- `src/kern/kontroll_verwaltung.gd`
- `src/kern/kern.gd` (`_fenster_abschnitt_anhaengen`, `_nachweis_nach_laden`, `_auftraege_nach_laden_melden`, `_log_beginn_bestimmen`, `_besuch_verdrahten`)
- `src/kern/zwischenstand_ablauf.gd` (`_zwischenstand_anlegen`)
- `src/kern/kern_fork.gd` (`aus_stand`)
- `src/kern/lade_stand.gd`, `src/kern/laden.gd`
- `src/kern/ports/nachweis_port.gd` (Kommentar zu `fensterdaten_lesen`)
- Migration des Abschnitts `fenster` (`AbschnittMigration._fenster`)
- `tests/integration/simulationskern/simulationskern_zwischenstand_datensatz_test.gd` (neu)
- `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_d_test.gd`, `tests/integration/simulationskern/simulationskern_kern_teil_c_test.gd` (angepasst)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_zwischenstand_datensatz_test.gd` und die angepassten Tests aus „Files“ — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-049-speicherport-zwischenstaende-und-versuchsmarke.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/spielstand/story-047-log-abschnitt-feinschliff.md`, `production/epics/simulationskern/story-055-kern-arbeit-offen.md`, `production/epics/simulationskern/story-067-laden-baut-nachweis-fenster-wieder-auf.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`
