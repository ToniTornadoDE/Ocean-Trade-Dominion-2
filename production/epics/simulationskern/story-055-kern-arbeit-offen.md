# Story 055: Kern meldet `arbeit_offen`

> **Epic**: Simulationskern
> **Status**: In Progress
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14 (TD: Entscheidungen zu AC-B1 und AC-B7, Files-Nachtrag; davor Sprint 16, Bahn K, Teil A: AC-B2 und AC-B8)

## Context

**GDD**: `design/gdd/simulationskern.md` (Zeitscheiben, Host-Eingänge)
**Requirement**: W6 nach ADR-0003 §5 (Ergänzung zu ADR-0001)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Angelegt am 2026-12-14 in der Planung von Sprint 15. Lücke aus `tools/produktion/story_graph.py`: Keine Kern-Story lieferte `arbeit_offen`, deshalb hing `host/story-012` (Leerlaufmodus) am ganzen Epic Simulationskern (Vermerk des technical-director vom 2026-12-14 in host/012). Das Feld `KernStatus.arbeit_offen` existiert (`src/kern/kern_status.gd`), wird aber nirgends gesetzt.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Signatur `arbeit_offen()`, LesesichtPort `kern_status()`); ADR-0003 §5: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Offene Arbeit heißt: Kern im Zustand Nachholen, Nachweis-Vorlauf, laufende Prognose, offener Kontrollverlauf, angemeldeter Ereignisstrom-Abnehmer oder Live mit Rückstand nach der Scheibe. Der Host liest das aus dem Kern-Status und hält dann vollen Takt; Leerlauf gilt nur bei `arbeit_offen == false`.
**ADR Version**: 2026-12-14 (ADR-0001), 2026-12-12 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Required: Mit offener Arbeit (`kern_status().arbeit_offen`) setzt der Host `Engine.max_fps = 0` (Host-Seite: host/012)

---

## Acceptance Criteria

- [x] **AC-1** `Kern.arbeit_offen() -> bool` steht mit der Signatur aus ADR-0001 im Kern. Je Fall aus ADR-0003 §5 belegt ein Test `true`: Nachholen, Nachweis-Vorlauf, laufende Prognose, offener Kontrollverlauf, angemeldeter Ereignisstrom-Abnehmer (Auslegung siehe Implementation Notes) und Live mit Rückstand nach der Scheibe.
- [x] **AC-2** In Live ohne Rückstand, ohne Prognose, ohne Kontrollverlauf und ohne Abnehmer sowie im Zustand Pausiert liefert `arbeit_offen()` `false`.
- [x] **AC-3** `kern_status()` (LesesichtPort) füllt `KernStatus.arbeit_offen` mit demselben Wert wie `arbeit_offen()`; ein Test prüft beide Wege für mindestens einen Fall `true` und einen Fall `false`.
- [x] **AC-4** Der Wert gilt für den Zustand nach der Scheibe: Endet das Nachholen in einem Aufruf von `bild()`, meldet der Kern direkt danach `false`; beginnt ein Nachholen (zum Beispiel nach dem Laden), meldet er direkt danach `true`. So kann der Host in derselben Iteration umschalten (host/012, AC 3).

---
- [ ] **AC-B1** [Form und Schnitt entschieden, siehe „Entscheidung TD 2026-12-14 (AC-B1)“: Kern-Seite hier, Fracht-Seite in fracht/026 AC-B4] (Befund aus fracht/013, Koordinator 2026-12-14) Fachsysteme erhalten nach dem Laden eine Lesesicht auf ihre eingereihten Ereignisse (oder einen Hook mit den geplanten Ereignissen), damit Fracht `_entsteht_s` und die Invariante „genau ein `fracht_entsteht` je Hafen“ wiederherstellen kann; Test mit geladenem Stand.

- Übertrag aus simulationskern/054 (Teil D, 2026-12-14), ohne Checkbox, im gleichen Wortlaut:
  - AC-B2 [UMGESETZT Sprint 16 Teil A, 2026-12-14: `Kern.welt_gruenden` bindet `_gruendung_kern_werte`; drei Tests `test_055_b2_*` in `tests/integration/spielstand/spielstand_kern_neue_welt_test.gd`, dessen `BrueckenPort` jetzt die Version von `kern` kennt. OFFEN: die Produktions-Brücke zum Speicher-Port muss für `kern` ebenfalls `KernAbschnitt.VERSION` liefern (Teil C)] (aus 054 AC-B22, Rest von AC-B13) Der erste Platz einer neuen Welt trägt den Abschnitt `kern` mit Seed und Zufall (`GruendungAblauf.kern_hilfen_setzen`, Haken `kern_werte`, heute ungebunden, weil die `BrueckenPort` in `spielstand_kern_neue_welt_test.gd` für `kern` keine Version kennt). Dazu je ein Test: Gründen, dann Laden zieht denselben Zufall wie der ununterbrochene Lauf; `Kern._auf_laden_bereit` übernimmt Seed und Zufall aus dem `LadeStand`; `Spielstand._kern_uebernehmen` füllt beide Felder.
  - AC-B3 [Sprint 16 Teil B, 2026-12-14, TEILWEISE: Halt für spät abgelegte Aufträge (`KontrollVerwaltung._fensterenden`) und `live_rueckstand_max_s` aus Klasse B (`Kern.klasse_b_uebernehmen`) umgesetzt, je Test in `simulationskern_kern_b3_test.gd`. OFFEN: Test der `Nachholen`-Sicherung am Ereignisrand beim Aufholen in Live; im Kern-Test löste `bild()` den Haken nicht aus (Scheibenbudget und Ereignisrand mit FakeScheibe unklar)] (aus 054 AC-B23, Rest aus Teil B) Ein Kontrollauftrag, den der Nachweis erst nach dem Fensterende ablegt, erhält einen Halt; die `Nachholen`-Sicherung am Ereignisrand (`_sicherung_pruefen`) beim Aufholen in Live ist getestet; der Kern liest `live_rueckstand_max_s` aus Klasse B statt über `rueckstand_max_setzen`.
  - AC-B4 (aus 054 AC-B24, Rest aus Teil C) Ein Fork erbt die Journal-Prüfung (`journal_pruefung_setzen`); AC-B16 ist zusätzlich am echten Kern über die Prüfsumme belegt; liefert `RegelWechsel.schlange_neu` null, meldet der Kern einen Startfehler über den FehlerPort statt still auf die alte Schlange zurückzufallen.
  - AC-B5 (Rest von 054 AC-B15, Teil D) Der Kern schreibt die Fensterdaten des Nachweises (`fensterdaten_lesen`) unter `Kern.FENSTER_SCHLUESSEL` in den Platz, und die Abschnittsmigration (`AbschnittMigration`) führt den Schlüssel bis `LadePipeline.Ergebnis.migration` durch; Test: Sichern, dann Laden meldet einen nur dort stehenden Auftrag als `kontrolle_nicht_ermittelt`.
  - AC-B6 [Teil A umgesetzt 2026-12-14: Behalten nur bei gleichem Verlauf, Tests in `simulationskern_kern_zusammenfuehrung_d_test.gd`] (Review Sprint 15, Kern) `Kern._auf_laden_bereit` behält bei gleichen Regeldaten die alte `KontrollVerwaltung` (`_verwaltung_behalten`, 054 AC-B21). Ihre Zwischenstände halten Forks der Zeitlinie vor dem Laden, ihre `log_starts` zählen Indizes des alten Logs; lädt der Kern einen anderen Stand als den laufenden, rechnet eine Kontrolle aus dem alten Fork gegen den neuen Hauptwert. Gleichzeitig verlangen `weltdaten_regeldatenwechsel_test` (AC-23) und `simulationskern_regeldaten_aenderung_test` (AC-47), dass bei gleichen Regeldaten nichts verworfen und nichts gemeldet wird, und `NachweisPort.fensterdaten_lesen` sagt, kein Zwischenstand überlebe den Neustart. Entscheidung durch technical-director: entweder Behalten nur, wenn Spielzeit und Log-Ende des Standes zum laufenden Verlauf passen (sonst Aufträge mit `zwischenstand_fehlt` beenden und neue Verwaltung), oder die zwei Tests und die Regel in 041/weltdaten/024 ändern. Test: Laden eines anderen Standes im selben Kern lässt keinen alten Zwischenstand zurück.
  - AC-B7 [Entschieden, siehe „Entscheidung TD 2026-12-14 (AC-B7)“: Zufalls-Indexliste in beide Prüfsummen-Sichten, ohne Seed] (Review Sprint 15, Kern) Der Zufallszustand steht seit `KernAbschnitt` Version 3 im Platz, aber nicht in der Prüfsumme (Prüfsummen-Sicht lässt ihn weg). Ein beschädigter oder abgewichener Zufall nach Laden oder Fork fällt der Prüfsumme nicht auf. Klären, ob eine Kurzfassung des Zufalls in die Prüfsummen-Sicht gehört (ADR-0002 §6, Nachtrag von technical-director prüfen); Test: zwei Läufe mit verschiedenem Zufallszustand haben verschiedene Prüfsummen.
  - AC-B8 [UMGESETZT Sprint 16 Teil A, 2026-12-14: `Kern._auf_laden_bereit` in Schritte geteilt (Hilfen `_phasen_pruefen`, `_schlange_fuer_laden`, `_zustand_uebernehmen`, `_nachweis_nach_laden`, `_nach_laden_ableiten`), `GruendungAblauf.welt_gruenden` in `_alte_welt_verwerfen`, `_startzustand_anlegen`, `_abschnitte_sammeln`, `_platz_anlegen`; Verhalten unverändert, belegt durch die bestehenden Lade- und Gründungstests] (Review Sprint 15, Kern) `Kern._auf_laden_bereit` ist mit über 40 Zeilen und Komplexität über 10 schon vor Sprint 15 zu lang (Messung: 52 Zeilen vorher, 56 nachher nach Auszug zweier Helfer). In Schritte teilen (Zustand übernehmen, Maschine bauen, Nachweis, Log, Journal). Ebenso `GruendungAblauf.welt_gruenden` (41 Zeilen).
  - AC-B9 [Teil A: `ZwischenstandAblauf.wiedergeben` meldet für `verworfen` nichts mehr. Teil B 2026-12-14 umgesetzt: `Kern.LOG_VERSION = 2`, `AbschnittMigration._log` liest 1 und 2 (Migration leer), 3 ergibt Bitte aktualisieren, unter 1 scheitert; Tests `tests/unit/spielstand/spielstand_log_version_test.gd` und `test_055_b9_pruefsumme_und_zaehler_nach_sichern_und_laden_wie_im_hauptverlauf` in `spielstand_kern_log_abschnitt_test.gd`. OFFEN: Prüfsummentest mit einem zur Laufzeit verworfenen Kommando (Hauptverlauf = Sichern und Laden = Replay mit `log_voll`, Zähler wie beim Einspielen, Folgekommando behält Log-Index); die Produktions-Brücke zum Speicher-Port setzt die Version 2 für `log` erst, wenn sie in `src/` liegt (heute nur die Test-Ports über `Kern.LOG_VERSION`)] (Review Sprint 15, Kern) Ein verworfenes Journal-Kommando trägt im Log `verworfen` statt zu entfallen. Das Log kennt schon Platzhalter, die einen Index ohne Inhalt halten (`Kommando.platzhalter_neu`); ein Platzhalter an der Stelle würde Story 041 wörtlich erfüllen und das Log-Schema nicht um `verworfen` erweitern. Prüfen, ob ein Replay und der Kontrollverlauf einen Platzhalter an dieser Stelle richtig überspringen; dann `Kommando.verworfen` und den Log-Schlüssel streichen, sonst die Abweichung im ADR-Nachtrag zu Entscheidung 2 bestätigen. Zusätzlich: Das Kommando erhielt vor dem Lauf schon Log-Index und Eingriffs-ID über `kommando_wiedergeben`; prüfen, dass das Verwerfen zur Laufzeit keinen Zähler (Besitz) verschiebt, mit Test an der Prüfsumme.

## Implementation Notes

- „Angemeldeter Ereignisstrom-Abnehmer“ steht so in ADR-0003 §5. Wörtlich gelesen hielte jeder angemeldete Abnehmer den Takt dauerhaft hoch. Vor der Umsetzung klärt technical-director die Auslegung (Empfehlung: Abnehmer angemeldet **und** Puffer nicht leer); die gewählte Auslegung steht als Vermerk in dieser Story.
- **Entscheidung TD 2026-12-14 (V2): Der Fall „angemeldeter Ereignisstrom-Abnehmer“ zählt nur bei angemeldetem Abnehmer **und** nicht leerem Puffer.** Im Code: `_strom != null and _strom.abonniert() and _strom.eintraege() > 0`. `Ereignisstrom.eintraege()` zählt nur die noch nicht entnommenen Einträge (`(_werte.size() - _lesekopf) / WERTE_JE_EINTRAG`); ein voller Puffer (`gegendruck()`) ist darin enthalten.
  - Grund: Der Abnehmer selbst ist keine Rechenarbeit des Kerns. Wartet der Kern beim Nachholen an `t_lauf` oder am Gegendruck, gilt schon der Fall „Nachholen“; einen Rückstand in Live deckt „Live mit Rückstand nach der Scheibe“ ab. Ohne diese Einschränkung hielte ein Zeitraffer, der nach dem Abspielen angemeldet bleibt, den vollen Takt dauerhaft hoch und kostete Akku (KN Regel 16, AC-33). Das Zeichnen der Zeitraffer-Animation ist ein Bedarf der Darstellung und läuft über Render-on-Demand (ADR-0003 §5, ADR-0007), nicht über `arbeit_offen`.
  - Verworfen: (a) wörtlich „angemeldet“, aus dem Grund oben; (b) den Fall ganz streichen, weil der Puffer bei einem Läufer im Leerlauf sonst nur so schnell geleert würde, wie der Host im Leerlauf iteriert.
  - Test (Erweiterung von AC-2, kein neuer Umfang): In Live ohne Rückstand, ohne Prognose und ohne Kontrollverlauf liefert ein angemeldeter Abnehmer mit leerem Puffer `false`; derselbe Abnehmer mit mindestens einem Eintrag liefert `true` (AC-1).
  - Prüfpunkt: Wird `leerlauf_takt_fps` je über 0 gesetzt (ADR-0003 §5, erst nach der Akku-Messung), prüft technical-director erneut, ob der Zeitraffer `t_lauf` im Leerlauf noch schnell genug meldet.
  - Folge, nicht in dieser Story: ADR-0003 §5 („Offene Arbeit“) und der Kommentar an `func arbeit_offen()` in den Key Interfaces von ADR-0001 erhalten einen Klarstellungs-Nachtrag mit dieser Auslegung; Freigabe durch den Nutzer.
- **Entscheidung TD 2026-12-14 (AC-B6): Mittelweg. Der Kern behält die `KontrollVerwaltung` nur, wenn er genau den Stand neu lädt, auf dem er läuft; sonst baut er sie neu.**
  - Bedingung für Behalten, alle vier zugleich: gleiche `regeldaten_version`; `stand.kopf.spielzeit_s` gleich der laufenden Spielzeit; `stand.log_ende` gleich dem laufenden Log-Ende; Prüfsumme über die Fachsystem-Abschnitte des Standes (`stand.abschnitte`) gleich der Prüfsumme über die Abschnitte, die die laufenden Module vor dem Laden schreiben (`abschnitt_schreiben` je Modul aus `module_in_ordnung()`). Beide Seiten nutzen dieselbe Sicht: `LadeStand` trägt keine gespeicherte Prüfsumme, und Abschnitt `kern` (Seed, Zufall) sowie `verwaltung` gehen nicht ein, weil der Stand sie nicht als Fachsystem-Abschnitt führt. Nur dann sind die Zwischenstände Forks derselben Zeitlinie und die `log_starts` Indizes desselben Logs. Spielzeit und Log-Ende allein reichen nicht: Zwei Zeitlinien können beide Werte teilen und sich im Inhalt unterscheiden.
  - Sonst: neue, leere Verwaltung. Die Aufträge der alten Verwaltung meldet der Kern **nicht** einzeln: Sie gehören zur alten Zeitlinie, und `NachweisPort.zuruecksetzen` ersetzt die Fenster des Nachweises ohnehin. Der Kern ruft dafür bei Neubau **immer** `zuruecksetzen(stand.fensterdaten)`, auch mit `null` (älterer Platz ohne Fensterdaten); heute fällt der Aufruf bei `null` weg, und der Nachweis behielte Fenster der alten Zeitlinie, die nie freigegeben würden (Nachweis Regel 7). Danach meldet `_auftraege_nach_laden_melden` jeden Auftrag aus den Fensterdaten mit `zwischenstand_fehlt`, wie es `fensterdaten_lesen` beschreibt. Bei gleichen Regeldaten fällt dabei nie `regeldaten_geaendert`.
  - Prüfung der zwei Tests: Keiner verlangt das Behalten. `weltdaten_regeldatenwechsel_test` (Weltdaten AC-23) liest Zwischenstände und Abdruck aus der Verwaltung, die **vor** dem Laden geholt wurde (lokale Variable `verwaltung`, Kommentar „Der Kern baut beim Laden eine neue Verwaltung“); GDD-Wortlaut AC-23 verlangt nur, dass eine Darstellungsänderung Prüfsumme, Zwischenstände und Version nicht berührt, also kein Verwerfen wegen Regeldaten. Der Stand aus `SzM.stand_aus_r1_m` ist ein anderer als der laufende (eigener `LeserTest` mit zwei Ereignissen); nach dieser Entscheidung baut der Kern dort neu. Der Test bleibt grün, prüft das Behalten aber schon heute nicht. Sobald AC-B5 Zwischenstände und Aufträge im Platz führt, liest der Test die Verwaltung nach dem Laden (`a.kern.kontroll_verwaltung()`); dann belegt er AC-23 am wiederhergestellten Zwischenstand. `simulationskern_regeldaten_aenderung_test` (AC-47 Gegenprobe) lädt `_stand(2)` ohne Fensterdaten mit Aufträgen; „meldet nichts“ hält auch bei Neubau. GDD AC-47 beschreibt nur den Fall geänderter Regeldaten. Beide Tests bleiben unverändert; die Regel in 041, weltdaten/024 und ADR-0002 §9 Schritt 7 bleibt.
  - Betroffene Tests, die das Behalten heute prüfen: `simulationskern_kern_zusammenfuehrung_d_test` (AC-B15 „ein Auftrag der Verwaltung wird nicht verworfen“, `is_same(verwaltung)`, und AC-B21 „Laden, dann Sichern“). Ihr `_stand()` schreibt die Abschnitte der laufenden Module, setzt aber `spielzeit_s = 0` und `log_ende = 4` fest; die Umsetzung prüft, ob das dem laufenden Kern entspricht, und übernimmt sonst Spielzeit und Log-Ende aus ihm. Ihre Aussage bleibt: derselbe Stand verliert keinen Auftrag.
  - Neuer Test (AC-B6 im Wortlaut): Kern läuft mit Zwischenstand und offenem Auftrag weiter, lädt dann einen älteren Stand derselben Welt bei gleichen Regeldaten; danach ist `zwischenstand_anzahl()` 0, kein `log_start` der Verwaltung zeigt über das geladene Log-Ende, und der Nachweis erhielt `zuruecksetzen` mit den Fensterdaten des Standes. Gegenprobe: derselbe Stand neu geladen lässt Verwaltung (`is_same`) und Auftrag stehen.
  - Verworfen: (a) immer behalten, weil Forks der alten Zeitlinie gegen den neuen Hauptwert rechnen und `fensterdaten_lesen` widersprechen; (b) immer neu bauen, weil dann „Laden, dann Sichern“ desselben Standes (054 AC-B21) offene Aufträge und ihr Log verlöre, bis AC-B5 Zwischenstand-Starts und Aufträge im Platz führt. Prüfpunkt: Sobald AC-B5 die Verwaltung aus dem Platz wiederherstellt, prüft technical-director, ob das Behalten ganz entfallen kann.
  - Folge: Der Nachtrag in ADR-0002 („Kontrollverwaltung beim Laden“, Freigabe offen) ist auf diese Bedingung angepasst.
- **Entscheidung TD 2026-12-14 (AC-B9): `Kommando.verworfen` bleibt; kein Platzhalter.**
  - Ein Platzhalter trägt den Index nicht über Sichern und Laden: Er wird nie gespeichert (ADR-0001 Nachtrag Platzhalter-Kommandos), `KommandoLog.ab` bricht am ersten Platzhalter nach dem ersten echten Eintrag ab und schriebe alle Folgeeinträge nicht mehr in den Abschnitt `log`, und `_log_aus_stand_fuellen` füllt Platzhalter nur unter `log_beginn` auf. Nach dem Laden stünden alle Folgeeinträge eine Position zu früh. Das ist genau die Indexverschiebung, die der Verbleib im Log verhindern soll.
  - Ein Platzhalter verliert Zeitstempel, Eingriffs-ID und Nutzdaten. Ein Replay aus dem Log (Golden-Run mit `log_voll`, Zwischenstand-Replay) ruft `kommando_wiedergeben` dann nicht für diesen Eintrag und schiebt die Besitz-Zähler nicht nach (siehe unten); der Replay wiche in der Prüfsumme vom Hauptverlauf ab.
  - Story 041 Entscheidung (4) ist darum nicht wörtlich erfüllt; die Abweichung („kein Log-Eintrag“ entfällt, „kein E“ und Meldung an den Nachweis bleiben) steht im ADR-0001-Nachtrag zu Entscheidung 2 und ist dort jetzt bestätigt.
  - Besitz-Zähler: `KommandoDienst.kommando_wiedergeben` schiebt beim Einspielen den Eingriffszähler (`eingriff_laden`) und die Laufnummern der `neue_quellen` (`zaehler_laden`) vor. Das Verwerfen zur Laufzeit nimmt **nichts** davon zurück. Grund: Alle Journal-Kommandos sind vor dem Lauf eingespielt; spätere haben ihre Nummern schon über dem verworfenen. Ein Zurücknehmen wäre reihenfolgeabhängig und könnte Nummern doppelt vergeben. Die Lücke in den Nummern ist erlaubt (Nummern sind eindeutig, nicht lückenlos). Replay und Laden bilden sie gleich nach: `JournalWiedergabe.anwenden` und `ZwischenstandAblauf.wiedergeben` rufen `kommando_wiedergeben` auch für ein Kommando mit `verworfen`; nur `EreignisLauf._kommando_ausfuehren` lässt die Wirkung aus (Stand 2026-12-14 geprüft). Diese Regel gilt für jeden künftigen Leser. Befund dazu: `ZwischenstandAblauf.wiedergeben` meldet für ein verworfenes Kommando mit Eingriff noch `_besuch.eingriff_merken` und `_fenster.eingriff_melden`; der Hauptverlauf meldet dafür nur `kontrolle_nicht_ermittelt`. Die Umsetzung prüft, ob das Replay hier abweicht, und lässt beide Meldungen bei `verworfen` aus, falls ja.
  - Test an der Prüfsumme (ergänzt AC-B4 Punkt 2): Journal mit einem Spielerkommando mit Eingriff und `neue_quellen`, das unter geänderten Regeldaten zur Laufzeit verworfen wird, gefolgt von einem gültigen. Erwartet: `naechster_eingriff()` und `naechste_laufnummer(...)` gleich wie beim Einspielen; Prüfsumme des Hauptverlaufs gleich der nach Sichern und Laden des Platzes und gleich der eines Replays aus dem Log (`log_voll`); das gültige Folgekommando behält seinen Log-Index.
  - Version des Abschnitts `log`: steigt auf 2. Der Build schreibt immer Version 2 und liest 1 und 2; Version 1 heißt „ohne `quelle` und `verworfen`“, die Migration ist leer. Grund: Ein älterer Build (Service-Worker-Cache, zweiter Tab) läse einen neueren Platz sonst ohne Fehler und führte ein verworfenes Kommando aus; mit Version 2 meldet er „Bitte aktualisieren“ (ADR-0002 §7, §8). Bedingtes Hochzählen nur bei vorhandenen Schlüsseln ist verworfen: zwei Formate je Version sind schwerer zu prüfen als eine feste Nummer. Folge: Golden-Werte, die die Abschnittsversion von `log` enthalten, ändern sich einmal.
  - Folge: ADR-0001-Nachtrag (Freigabe offen) angepasst: Absatz „Format“ entschieden, neuer Absatz zu Platzhalter und Besitz-Zählern.
- **Entscheidung TD 2026-12-14 (AC-B1, Sprint 16 V1): Lesesicht auf die eingereihten Ereignisse, nur beim Laden, über den `Ladekontext`. Die Fracht-Seite liegt in fracht/026 (AC-B4), nicht in dieser Story.**
  - Form: `Ladekontext` (`src/kern/modul/ladekontext.gd`) erhält eine reine Leseabfrage auf die Warteschlange des geladenen Verlaufs, etwa `eingereihte_ereignisse(arten: Array[StringName]) -> Array[Ereignis]`: Kopien der eingereihten Ereignisse der genannten Arten, in Schlüsselordnung der Warteschlange. Kein Schreibzugriff; eine Änderung an der Kopie ändert weder Warteschlange noch Prüfsumme. Das Fachsystem liest sie in `nach_laden(ladekontext)`, das nur beim Laden und nach `ableiten` läuft.
  - Harte Bedingung: Die Sicht zeigt die Warteschlange, mit der der Kern nach dem Laden tatsächlich weiterrechnet, also **nach** der Umrechnung bei Regeldatenwechsel (`kern.gd` ab Z. 1401: bei `gewechselt` ist das nicht `stand.schlange`), nicht den Rohwert aus dem Platz.
  - Grund: Die Warteschlange ist die einzige Quelle der geplanten Ereignisse. Sie steht im Abschnitt `kern` (`KernAbschnitt`, `schlange`) und in der Prüfsumme; `_auf_laden_bereit` stellt sie aus `stand.schlange` wieder her. Fracht leitet `_entsteht_s` daraus ab, statt einen zweiten Bestand zu führen. Der Fork braucht nichts: `Fracht.kopieren` dupliziert `_entsteht_s`, und `nach_laden` läuft beim Fork nicht. Die Lücke besteht nur beim Laden, deshalb gehört die Sicht an den `Ladekontext` und nicht dauerhaft an das `LesesichtRegister`.
  - Verworfen: (a) dauerhafte Lesesicht im `LesesichtRegister`: öffnet die Warteschlange für Lesen während des Laufs, koppelt Fachsysteme an die Ordnung des Kerns und gehört nach ADR-0007 zur Darstellung; (b) Hook, über den der Kern jedem Modul nach dem Laden seine Ereignisse zuschiebt: neue Methode im Vertrag aller neun Fachsysteme für einen Bedarf von einem; (c) `_entsteht_s` im Abschnitt `fracht` speichern: zweiter Bestand neben der Warteschlange, neue Abschnittsversion, und ein Widerspruch zwischen beiden wäre nicht auflösbar.
  - Schnitt: Diese Story liefert die Kern-Seite: Abfrage am `Ladekontext` und Test mit geladenem Stand an einem Stub-Fachsystem (zwei eingereihte Ereignisse verschiedener Art; das Stub sieht in `nach_laden` genau die seiner Art in Schlüsselordnung; Änderung an der Kopie ändert Warteschlange und Prüfsumme nicht; mit gewechselten Regeldaten zeigt die Sicht die umgerechnete Warteschlange). Bahn K braucht `src/systeme/fracht/fracht.gd` nicht. Die Fracht-Seite (`_entsteht_s` wiederherstellen, Invariante „genau ein `fracht_entsteht` je Hafen“, Test mit geladenem Stand) ist fracht/026 AC-B4 und startet nach dieser Kern-Seite.
  - Befund dazu: `geplante_ereignisse()` hat heute keinen Aufrufer in `src/`. Nach dem Laden darf niemand sie erneut einreihen: Die Warteschlange kommt schon aus dem Abschnitt `kern`, ein zweites Einreihen verdoppelte `fracht_entsteht` und `nachfrage_wandel`. Vermerk dazu in fracht/026 (AC-B2).
- **Entscheidung TD 2026-12-14 (AC-B7, Sprint 16 V2): Ja. Der Zufallszustand geht in die Prüfsumme, als Indexliste ohne Seed, in beiden Sichten.**
  - Grund: GDD Simulationskern Regel 26: Zum Simulationszustand gehören die Werte, die aus Startzustand, Seed, Log und Regeldaten folgen. Die letzten Ziehungsindizes je (Quelle, Ereignisart) folgen genau daraus und stehen nicht auf der Liste der Verwaltungsdaten. Sie bestimmen, ob eine spätere Ziehung als Indexverstoß in E zählt. Ohne sie fällt ein beschädigter oder abgewichener Zufall nach Laden oder Fork erst später oder nie auf.
  - Inhalt: genau `ZufallZustand.als_liste()` (Tripel `[quelle, ereignisart, letzter_index, …]`, aufsteigend) als eine Liste, keine eigene Kurzfassung über einen zweiten Hash: ein Algorithmus weniger, und ein abweichendes Wort bleibt im Golden-Run-Vergleich auffindbar. Die Prüfsumme läuft nur im Golden-Run und in Tests, die Länge der Liste kostet im Live-Betrieb nichts.
  - Seed bleibt draußen: Er ist Eingabe wie das Log; im Prognose-Fork ist der wirksame Seed der Ersatz-Seed (`seed_wirksam`), der Wert wäre dort mehrdeutig. Ein falscher Seed zeigt sich in den Folgezuständen.
  - Ort in der Wortfolge, damit beide Sichten dieselbe Regel haben: (1) `Kern.abschnitte_schreiben(false)`: im Abschnitt `kern` an derselben Stelle wie in der Platz-Sicht, nach `laufend`, aber nur die Indexliste ohne führenden Seed (die Platz-Sicht behält `[welt_seed] + als_liste()`). (2) `KernFork.zustand_pruefsumme`: ein eigener Schreiber mit der Indexliste direkt nach dem Besitz-Schreiber, vor den Fachsystemen. Die beiden Sichten bleiben verschiedene Wortfolgen wie heute (der Fork schreibt keinen `KernAbschnitt` und keine Warteschlange); verglichen wird nur Kern mit Kern und Fork mit Fork. Ohne Zufall (vor dem ersten Verlauf) entfällt die Liste in beiden Sichten.
  - Version: `KernAbschnitt.VERSION` bleibt 3, weil das Speicherformat des Platzes gleich bleibt. Die Prüfsummen ändern sich einmal. Befund 2026-12-14: Unter `tests/` steht keine gepinnte Prüfsummen-Konstante; die Tests vergleichen Läufe untereinander. Golden-Run- und Prüfsummen-Referenzen, die außerhalb des Repos liegen, sind nach der Umsetzung neu zu erzeugen.
  - Nicht betroffen: Die Bedingung aus AC-B6 vergleicht nur die Fachsystem-Abschnitte; `kern` geht dort nicht ein.
  - Reihenfolge: AC-B2 vor AC-B7. Solange ein Laden direkt nach der Gründung einen neuen Zufall startet, wird ein Vergleich „Laden gegen ununterbrochenen Lauf“ mit AC-B7 rot. Das ist der Befund aus AC-B2, kein neuer Fehler.
  - Test (AC-B7 im Wortlaut, erweitert): zwei Läufe, die sich nur im Zufallszustand unterscheiden (eine zusätzliche Ziehung für ein neues Paar aus Quelle und Ereignisart), haben verschiedene Prüfsummen, im Kern und im Fork; zwei gleiche Läufe haben gleiche.
  - Folge, nicht in dieser Story: Der Nachtrag in ADR-0002 §6 ist angepasst (Freigabe offen). Der Doc-Kommentar in `src/kern/kern_abschnitt.gd` und an `abschnitte_schreiben` passt Bahn K mit der Umsetzung an. Die Formel-Klarstellung im GDD Simulationskern („Warteschlange und Fehlerzähler gehören dazu“) braucht den Zusatz „und die Indexliste des Zufalls“; das ist eine GDD-Änderung über game-designer und Nutzer, nicht in Sprint 16 durch eine Bahn.
- Die Live-Arbeit (`HauptRechner.hat_arbeit` in Live) liefert simulationskern/054 AC-B12; diese Story nutzt sie.
- Reine Abfrage ohne Nebenwirkung; sie ändert weder Zustand noch Prüfsumme.

---

## Out of Scope

- `Engine.max_fps` und Leerlauf im Host: host/012.
- Messung im Web: host/020.

---

## Files

- `src/kern/kern.gd`
- `src/kern/kern_status.gd`
- `tests/integration/simulationskern/simulationskern_arbeit_offen_test.gd`
- Nachtrag 2026-12-14 (Sprint 16, Übertrag AC-B1 bis AC-B9; Bahn K):
  - `src/kern/gruendung_ablauf.gd`
  - `src/kern/nachholen.gd`
  - `src/kern/kontroll_verwaltung.gd`
  - `src/kern/regel_wechsel.gd`
  - `src/kern/kern_abschnitt.gd`
  - `src/kern/kern_fork.gd` (AC-B4, AC-B7)
  - `src/kern/modul/ladekontext.gd` (AC-B1)
  - `src/spielstand/spielstand.gd`
  - `src/spielstand/abschnitt_migration.gd`
  - Ladepipeline: `src/spielstand/lade_pipeline.gd`
  - Produktions-Brücke zum Speicher-Port (AC-B9): liegt noch nicht in `src/`; den Pfad legt Bahn K bei der Anlage fest
  - Nicht: `src/systeme/fracht/fracht.gd` (Fracht-Seite von AC-B1 in fracht/026 AC-B4)
- Nachtrag Sprint 16 Teil B (AC-B3, teilweise): `src/kern/kern.gd`, `src/kern/kontroll_verwaltung.gd`, `tests/integration/simulationskern/simulationskern_kern_b3_test.gd`
- Nachtrag Sprint 16 Teil A: `src/kern/gruendung_ablauf.gd`, `tests/integration/spielstand/spielstand_kern_neue_welt_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/simulationskern/simulationskern_arbeit_offen_test.gd` — must exist and pass.

**Status**: [x] Teil A: Test liegt und läuft grün (10 Fälle). Teil B: AC-B9 Version 2 grün, Rest offen (AC-B1 bis AC-B8 und der verworfen-Prüfsummentest; kein weiteres offenes Kern-Story im Epic, deshalb bleibt der Übertrag hier). Gesamtsuite 2014 Fälle, Exit 0.

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md` (LesesichtPort, `KernStatus`), `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md` (Planer, Strom), `production/epics/simulationskern/story-054-kern-zusammenfuehrung-rest.md` (Live-Arbeit AC-B12; `kern.gd` seriell)
- Unlocks: `production/epics/host/story-012-leerlaufmodus.md`
- Vermerk 2026-12-14 (producer, Sprint-15-Planung): Angelegt für die Lücke `arbeit_offen` aus dem Story-Graph; die Kante von host/012 ist auf diese Story verengt.
