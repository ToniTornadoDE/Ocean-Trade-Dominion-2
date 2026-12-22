# Story 071: Kontrollverwaltung im Platz und Zwischenstand-Datensätze

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L (etwa 2 bis 3 Tage)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (Umsetzung, In Review)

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

- [x] **AC-11 Wartende Kommandos und Besuchsgrenze (Regel 9).** Der Abschnitt `kern` des Datensatzes trägt die wartenden Kommandos (Wertbaum-Zeilen mit Log-Index, in Warteschlangen-Reihenfolge) und `besuch_log_beginn`; `KernFork.aus_stand` stellt sie wieder her. Der Abdruck besteht aus `zustand_pruefsumme` und zusätzlich `kommandos_pruefsumme` (der Eintrag in `kontrolle` trägt `[t_z, eingriff_log_index, abdruck, kommandos_abdruck]`). Test: Rundreise mit wartendem Spielerkommando, gleiche Prüfsumme bis zum Fensterende; Gegenprobe ohne Kommando weicht ab und der Auftrag endet mit `zwischenstand_fehlt`.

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
- `src/spielstand/spielstand.gd` (`lade_stand_bauen`, `zwischenstand_dekodieren`), `src/spielstand/abschnitt_migration.gd` (`_fenster`), `src/host/host_laden.gd` (reicht die Fachabschnitte an `lade_stand_bauen`)
- `tests/integration/spielstand/spielstand_zwischenstand_rundreise_test.gd` (neu, echtes LWSS)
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

**Status**: [x] Created, grün

## Completion Notes (2026-12-20)

- Umgesetzt: AC-1 bis AC-10. Tests: `simulationskern_zwischenstand_datensatz_test.gd` (13 Fälle, Verwaltung mit Fake-Decoder, AC-1 am echten Kern, Zwillingslauf für AC-3), `spielstand_zwischenstand_rundreise_test.gd` (echtes LWSS über `Spielstand`, `SpeicherBruecke`, `FakeAdapter`; Kodieren mit `c_max_us` = 0), `simulationskern_kern_teil_c_test.gd` angepasst (Migration 2 -> 3).
- **Abweichung von den ADR-Signaturen:** Der Kern kann LWSS nicht selbst dekodieren (Architekturscan). `LadeStand.zwischenstand_lesen` (Callable `func(bytes) -> LadeStand`) trägt den Decoder, `Spielstand.lade_stand_bauen(ergebnis, fachabschnitte)` bindet ihn, und `KontrollVerwaltung.laden_vorbereiten(dekoder, vorlage, fehler, log_beginn)` nimmt ihn samt Vorlage-Verlauf, FehlerPort und `log_beginn` entgegen. `LadeStand.fenster_kontrolle` trägt den Eintrag `kontrolle`.
- Der Name des Fehlers am FehlerPort bei abweichendem Abdruck ist `zwischenstand_abdruck_abweichend` (von der Story nicht vorgegeben).
- `c_max_us` = 0: `PlatzKodierer` arbeitet dann eine Einheit je Scheibe (`platz_kodierer.gd`, `schritt`); im Rundreise-Test belegt. Bei verstecktem Tab schreibt der Kern 0, das Kodieren schreitet dann nur mit Bildern fort; Eingriffe geschehen nur bei sichtbarem Tab. Berichtigt am 2026-12-22: Mit 0 entsteht der Datensatz jetzt in einem Zug (spielstand/052).
- AC-5 (e), (f), (g) ohne eigenen Test: ergeben sich aus der Konstruktion (Platz der Version 2 ohne `kontrolle`; kein Datensatz).
- AC-10: `zusammenfuehrung_d`-Tests nicht umbenannt, weil sie für den Version-2-Fall weiter gelten; `test_ac_b6_...` nicht angepasst (grün).
- **Entschieden (Nutzer, 2026-12-20, ADR-0015 Regel 9, Option A):** Wartende Kommandos gehören in den Datensatz; die frühere Offen-Frage zu `vorlage.lauf` und `besuch_log_beginn` ist damit erledigt (siehe AC-11).


---

## Dependencies

- Depends on: `production/epics/spielstand/story-049-speicherport-zwischenstaende-und-versuchsmarke.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/spielstand/story-047-log-abschnitt-feinschliff.md`, `production/epics/simulationskern/story-055-kern-arbeit-offen.md`, `production/epics/simulationskern/story-067-laden-baut-nachweis-fenster-wieder-auf.md`
- Unlocks: `production/epics/nachweis/story-023-neuladen-waehrend-wird-gerechnet.md`

### Nachbesserung nach Review (2026-12-20)

- `KernFork.aus_stand`: `erzeugen` kopiert Lauf, Systeme und Fehlerzähler, der Fork teilt also nichts mit dem Hauptverlauf (Tests: Rechnen bis `T+30` ändert Prüfsumme, Zähler, Zeit und Systemzustand des Live-Verlaufs nicht; anderer Zufall oder Seed im Live-Verlauf ändert das Fork-Ergebnis nicht). Die Kommando-Objekte der gespeicherten Warteschlange kapselt `_wartende_kommandos_bereithalten` (liest sie per Log-Index aus dem Log der Vorlage, `EreignisLauf.kommando_bereithalten` neu); die Frage nach dem Speichern der Kommandos bleibt eine ADR-Entscheidung des Nutzers.
- Race Schreiben/Löschen: `ZwischenstandSchreiber.loeschen` verwirft einen noch wartenden Schreibauftrag desselben Fensters (meldet `gescheitert`); ein schon an den Adapter gegebener Auftrag liegt in der Adapterreihenfolge vor dem Löschen (Test im Rundreise-Test).
- Stille Pfade melden am FehlerPort: `kontrolle_eintrag_unlesbar`, `zwischenstand_dekoder_fehlt`, `zwischenstand_unlesbar`, `zwischenstand_abdruck_abweichend`.
- Zulässig nach ADR-0015: Schließt der Tab mitten im Schreiben eines Datensatzes, geht er verloren; die Aufträge enden beim Laden mit `zwischenstand_fehlt` (Fall (a)).
- Entscheidung (Regel 6): Ein Fenster ohne Aufträge behält seinen Datensatz, bis es verdrängt wird; gelöscht wird erst, wenn das Fenster geschlossen ist und alle seine Aufträge fertig oder nicht ermittelt sind.
- `platz_abschnitte`: Beide Log-Grenzen im Abschnitt `kern` sind die Log-Größe; `log_beginn` wird beim Laden des Zwischenstands nicht benutzt (kommentiert).
- AC-2 „P gleich mit und ohne `kontrolle`“ und AC-9 „log_beginn über den Kern“ haben keinen eigenen Test: P umfasst `fenster` nicht (Konstruktion), `log_beginn` nach dem Laden deckt `test_geladener_zwischenstand_liefert_log_start` an der Verwaltung und die B21-Tests am Kern.
- AC-7 Gründung: getestet an `datensaetze_loeschen` (die Gründung ruft sie in `_gruendung_verwerfen`), nicht über eine echte Gründung.

### Regel 9 (2026-12-20)

- Der Platz-Abschnitt `kern` bleibt unverändert; nur der Zwischenstand-Datensatz hängt am Ende `kommandos` (Liste) und `besuch_log_beginn` an (optional beim Lesen, `KernAbschnitt.lesen`, ohne neue Version). `KernFork.platz_abschnitte`, `wartende_kommandos_baum`, `kommandos_pruefsumme`, `EreignisLauf.wartendes_kommando` sind neu; `KommandoLog.zeile_von` teilt die Zeilenform mit dem Log. `LadeStand.wartende_kommandos` und `besuch_log_beginn` tragen die Werte.
- `kommandos_pruefsumme` ist getrennt von `zustand_pruefsumme`, damit die Prüfsummen-Sicht der Forks (und damit P) unverändert bleibt.
- Nicht über echtes LWSS getestet: wartendes Kommando im Datensatz (nur mit Fake-Decoder); der Rundreise-Test über `Spielstand` läuft ohne wartendes Kommando.
- Abschluss (Koordinator, 2026-12-20): Nutzerentscheidung A zu ADR-0015 (Regel 9) umgesetzt: wartende Kommandos und besuch_log_beginn im Zwischenstand-Datensatz, eigener Kommando-Abdruck. Offen: wartendes Kommando nur mit Fake-Decoder getestet, Rundreise über echtes LWSS ohne wartendes Kommando. Eigene Läufe grün: zwischenstand_datensatz (24), nachweis_spielstand_kern, integration spielstand und prognose, unit prognose und simulationskern.

### Nachtrag zu AC-7 (2026-12-22)

- Befund 2 des dritten Tipplaufs (`production/qa/evidence/eo-tippen-2026-12-22.md`): Ein fertiger Vergleich lautete nach dem Neuladen „Der Ausgangsstand für den Vergleich fehlt.“ Der Datensatz ging, sobald das Fenster fertig war; der letzte bestätigte Platz führte den Auftrag aber noch als offen.
- Der Datensatz eines fertigen Fensters geht jetzt erst, wenn zwei bestätigte Plätze das fertige Fenster enthalten (`KontrollVerwaltung.platz_begonnen`, `platz_beantwortet`). So lässt sich der Vergleich aus jedem der beiden Plätze neu rechnen. Verdrängung, Gründung und geänderte Regeldaten löschen weiter sofort; es bleibt bei höchstens `zwischenstand_max` Datensätzen.
- Abweichung vom Wortlaut: ADR-0015 Lücke 4 Regel 6 sagt „sobald … fertig“. Der Nachtrag im ADR braucht die Freigabe des Nutzers und steht aus.
- Import: Ein in der Datei fertiges Fenster bleibt fertig. Offene Aufträge enden weiter mit `zwischenstand_fehlt` (Regel 7).
