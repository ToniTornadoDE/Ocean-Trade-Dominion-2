# Technische Anforderungen: vorläufige Baseline

> **Status:** Vorläufig. Alle TR-IDs tragen den Zusatz „provisional“; `/architecture-review` vergibt die endgültigen IDs und füllt `docs/architecture/tr-registry.yaml`.
> **Stand:** 2026-11-23, erstellt für `/create-architecture` aus den 20 Approved-MVP-GDDs in `design/gdd/` und den Spike-Notizen in `prototypes/`.
> **Gehört zu:** `docs/architecture/architecture.md` (Abschnitt „Technical Requirements Baseline“).
> **Nachgepflegt:** 2026-12-06 auf den Stand nach dff2672 (Folge-Änderungen der ADR-0001 bis ADR-0008). Zeilenverweise in den TR-Tabellen folgen dem neuen Stand der GDDs, einschließlich der Ergänzungen vom selben Tag (AC-27 und UI zu `preis_abweichend` in Investitionen, Ort der N18-Warnung in EO und Nachweis); die Abschnitte „Widersprüche und offene Punkte“ und „Spike-Befunde“ sind nicht nachgepflegt und behalten den Zeilenstand vom 2026-11-23.

Die Tabellen wurden je GDD-Gruppe von einem Lese-Agenten erstellt. Zeilenverweise sind stichprobenartig geprüft, nicht vollständig. Abschnitt „Widersprüche“ je Gruppe hält Punkte fest, die die Architektur entscheidet oder als GDD-Folge-Änderung ausweist; der Stand der Entscheidung steht in `architecture.md`, nicht hier.

**Entscheidung vom 2026-11-23:** Die Kausal-Tag-Listen entfallen im MVP (siehe ADR-0001). Die Folge-Änderungen in den GDDs sind mit Commit dff2672 gemacht, und die TRs dieser Datei sind am 2026-12-06 entsprechend nachgepflegt: Die Eingriffs-ID steht nur noch in Kommando, Log und Nachweis-Eintrag und wird bei der Annahmeprüfung in `kommando_senden` vergeben. Die Einzelheiten stehen im „Änderungsprotokoll 2026-12-06“ am Ende.

## Teil A: Fundament (Weltdaten, Liniennetz, Fracht, Schiffe, Engpass, Wirtschaft, Spielstand)

Quelle: die sieben Approved-GDDs in `design/gdd/`. Zeilenangaben als `Datei:Zeile` (Kurzform: WD = weltdaten.md, LN = liniennetz-und-takt.md, FN = fracht-und-nachfrage.md, SR = schiffe-und-reisen.md, EG = engpass-und-grundsaetze.md, WA = wirtschaft-und-abrechnung.md, SP = spielstand.md). Formeln nur als Struktur. Kern-Regeln (Regel 5, 9, 15, 16, 25, 26 usw.) stehen in `simulationskern.md` und wurden hier **nicht** gelesen; sie werden nur zitiert, wie die sieben GDDs sie nennen.


| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-weltdaten-001 (provisional) | weltdaten | Weltdaten zerfallen in **Regeldaten** (Klasse A des Kerns, Teil von Version und Abdruck) und **Darstellungsdaten** (nicht in Prüfsumme, nicht in Regeldaten-Version). Zwei getrennte Datenpfade (WD:27, WD:52). | Data |
| TR-weltdaten-002 (provisional) | weltdaten | Weltdaten sind zur Laufzeit unveränderlich; Leser liefert Kopien/Readonly-Werte, Änderung einer Rückgabe ändert den Katalog nicht (WD:28, AC-19 WD:389). Architektur-Scan: Fachsysteme schreiben nie hinein (WD:408). | Core |
| TR-weltdaten-003 (provisional) | weltdaten | Stabile ganzzahlige Kennungen ab 1 für Region, Hafen, Schiffsklasse; nie wiederverwendet; Bauwerkzeug führt Liste aller je vergebenen Kennungen (WD:33, AC-12 WD:377). Abfrage `hat_kennung(art, id)` für alle Fachsysteme (WD:33, WD:113). | Data |
| TR-weltdaten-004 (provisional) | weltdaten | Geordnete Durchläufe: Listen aufsteigend nach Kennung, Distanzen nach (`hafen_a`,`hafen_b`); Lader sortiert, Dateireihenfolge bedeutungslos; ungeordnete Container im Kern verboten (WD:34, AC-13 WD:383). | Core |
| TR-weltdaten-005 (provisional) | weltdaten | Alle Regeldaten-Zahlen sind Ganzzahlen mit fester Einheit/`skala`; 65.0 gilt als 65, 65.5 ungültig, nie runden oder klemmen (WD:38, WD:246, AC-14/15 WD:384-385). Entschieden in ADR-0004: Jeder Zahlenwert steht als JSON-String und wird von einem eigenen Ganzzahl-Parser ohne Fließkomma gelesen; `65.5` ergibt `nicht_ganzzahlig` (WD:417). | Data |
| TR-weltdaten-006 (provisional) | weltdaten | Lade-Prüfung in fester Reihenfolge mit Fehlerarten `abdruck` … `distanz_tabelle`; ein Verstoß → kein Regeldaten-Objekt, Spiel startet nicht, beide Spielstandplätze bytegleich, Export bleibt erreichbar (WD:51, WD:244, AC-22 WD:397). | Data |
| TR-weltdaten-007 (provisional) | weltdaten | Jeder Abschnitt der Regeldaten trägt einen eigenen Abdruck: SHA-256 über die kanonische Kodierung des Abschnitts nach Normalisierung (Zahlen-Strings zu Ganzzahlen, Listen sortiert), als 64 Hex-Zeichen in Kleinbuchstaben. Der Build speichert je `regeldaten_version` die Abdrücke aller Abschnitte und bricht bei Inhaltsänderung ohne Versionssprung ab; der Lader rechnet und prüft sie mit demselben Code. Der Abdruck des Abschnitts `welt` deckt die Weltdaten, die Phasen des Kerns deckt der Abschnitt `kern` (WD:52, WD:59, AC-11 WD:376, AC-21 WD:391; ADR-0004 Abschnitt 3, WD:416). | Data |
| TR-weltdaten-008 (provisional) | weltdaten | Bauwerkzeug (offline) prüft Toleranzband, Dreiecksregel, Land-Kollision, Knick, Hafenabstand, Referenzraum 390 × 844 dp; diese Prüfungen laufen nie auf dem Gerät (WD:47, WD:230-240, WD:262). Entschieden in ADR-0004: Das Bauwerkzeug ist headless GDScript unter `tools/weltdaten/`, der Testpfad ist `tests/unit/weltdaten_bau/` (WD:362, WD:416). | Data |
| TR-weltdaten-009 (provisional) | weltdaten | Fehlerhafte Darstellungsdaten blockieren die Simulation nicht: Leser liefert leere Bogenliste (= Gerade), Paar in `darstellungsfehler`, Protokolleintrag; Prüfsumme unverändert (WD:247, AC-27 WD:403). Fehlender Text → „Hafen 3“, nie roher Schlüssel (WD:248). | Rendering |
| TR-weltdaten-010 (provisional) | weltdaten | Namen nur als `name_key` (`[a-z][a-z0-9_.]*`); Texte gehören nicht zu Regeldaten/Abdruck; neue Sprachfassung braucht keine neue Version (WD:39, WD:248). | Data |
| TR-weltdaten-011 (provisional) | weltdaten | Laufzeit der Regeldaten-Prüfung zählt zur Startzeit (WD:319); ADR-0004 Abschnitt 8 setzt das Budget vorläufig auf ≤ 100 ms. MVP-Umfang 6/12/66/2 (WD:29, AC-28 WD:404), Wachstum auf 25 Häfen/300 Distanzen vorgesehen (WD:262). | Platform/Web |
| TR-weltdaten-012 (provisional) | weltdaten | Entfernte Kennung im Zustand eines Fachsystems → dieses System meldet „Migration gescheitert“ (kein Teil-Laden); entfernte Kennung in geloggtem Kommando → Kommando verworfen, Eingriff „nicht ermittelt (Regeländerung)“, E unverändert (WD:252-253, AC-25/29 WD:400-401). | Save/Load |
| TR-liniennetz-001 (provisional) | liniennetz | Linie ist Stammobjekt mit fester Feldliste (`quelle`, `besitzer`, `haefen`, `takt_stufe`, `takt_seit`, `status`, `letzte_abfahrt`/`letzte_gefahren`/`abstaende` je Richtung, `zaehler_abfahrt`) (LN:29). Die Linie speichert keine Eingriffs-ID und keine Tag-Liste; die IDs von `linie_kaufen`, `takt_setzen` und `linie_aufloesen` stehen nur in Kommando, Log und Nachweis-Eintrag (LN:29, LN:52, LN:93; ADR-0001 Entscheidung 5). Hafenfolge unveränderlich (LN:33). | Core |
| TR-liniennetz-002 (provisional) | liniennetz | Zustandsschlüssel `liniennetz` Version 1, Linien aufsteigend nach `quelle`, Felder in Reihenfolge von Regel 1; gesamter Zustand unter dem Schlüssel (Fork kopiert alles) (LN:94-95, AC-58 LN:521). Gespeichert wird der Stufen-**Index**, nicht die Sekunden (LN:243). | Save/Load |
| TR-liniennetz-003 (provisional) | liniennetz | Synchrone Aufruf-API für Schiffe und Reisen: `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu(linie,richtung,n)`, `abfahrt_storniert(linie,richtung,n)`; Rückgabe ist nur die Zeit mit der Kennung der Abfahrt bzw. die Zeiten, ohne Tag-Liste; im selben Ereignis/Kommando (LN:39, LN:215, LN:220, LN:269). Fehlaufrufe: Zustand bleibt, Fehlerzähler +1 (LN:213). | Core |
| TR-liniennetz-004 (provisional) | liniennetz | Kommandos `takt_setzen`, `linie_aufloesen` (eigene), `linie_anlegen` nur als Teilprüfung/-wirkung von `linie_kaufen`; feste Ablehnungsgründe in Tabellenreihenfolge; Prüfung wirkungsfrei, auch über `kommando_pruefen` (LN:49-55). | Core |
| TR-liniennetz-005 (provisional) | liniennetz | KI-Kommandos werden nach Prüfung angenommen, wirken am Ende der Sekunde (Phase 255); KI gibt höchstens ein Kaufkommando je Besitzer und Sekunde, damit `linien_max`/`linie_doppelt` nicht gegen denselben Zustand prüfen (LN:55, LN:221). | Core |
| TR-liniennetz-006 (provisional) | liniennetz | Keine eigenen Ereignisarten, keine Zufallsziehungen, alle Zeiten Sekunden `skala` 1, `KEINE` = −1 (LN:88-90, LN:103). Meldungen `takt_geaendert`, `linie_angelegt`, `linie_aufgeloest` sind **direkte Aufrufe**, keine Ereignisart (LN:283). | Core |
| TR-liniennetz-007 (provisional) | liniennetz | Abfahrt ist Bewegungsobjekt mit Kennung aus `quelle` der Linie + Zähler `abfahrt` (2^32 je Linie); keine Liste offener Abfahrten im Zustand (LN:40, LN:92, LN:214). | Core |
| TR-liniennetz-008 (provisional) | liniennetz | Lesesicht je Linie (`takt_h`, `abfahrten_je_tag`, `ist_abstand_h`, `lage`, `lage_grund`, `frei_ab`, `schiffe_bedarf`, `schiffe_bedarf_je_stufe`) und `bedarf_vorschau(haefen)` ohne Zustandsänderung; `lage` wird gelesen, nicht gespeichert; Eingabe `schiffe_zugeteilt` kommt aus Schiffe (LN:64, LN:97, LN:144). | UI |
| TR-liniennetz-009 (provisional) | liniennetz | 64-Bit-Ganzzahlarithmetik ohne Division in `lage` (größtes Produkt ≈ 5,2·10^13) (LN:148). | Core |
| TR-liniennetz-010 (provisional) | liniennetz | Regeldaten Klasse A: `takt_stufen_s` (jede Stufe teilt 86400), `haefen_je_linie_max` 4, `linien_max` 12, `abstaende_fenster`, `lage_schwelle_pm` (LN:96, LN:114, LN:127, LN:201). | Data |
| TR-liniennetz-011 (provisional) | liniennetz | Nachhol-Budget: 48 h Nachholen mit `SZ`-Dichte und echten Systemen unter `nachhol_budget_us` 2 000 000 auf iPhone 18 Pro (AC-66, LN:534). Kein Budget je `abfahrt_reservieren`; Kern nennt nur Mittel 38 µs je Ereignis über alle Systeme (LN:531). Aufruf berührt konstant viele Felder (AC-65, LN:533). | Platform/Web |
| TR-liniennetz-012 (provisional) | liniennetz | Tippantwort ≤ 100 ms vom Bedienelement, ohne auf den Kern zu warten (LN:330, AC-74 LN:545). | UI |
| TR-fracht-001 (provisional) | fracht | Ladung ist Bewegungsobjekt (Kennung = `quelle` Ursprungshafen + Zähler; Felder `herkunft`, `ziel`, `menge`, `besitzer`, `hafen`, `warten_seit`, `lade_hafen`, ohne Tag-Liste); Häfen sind Stammobjekte der Welt (Besitzer 0) (FN:30). Beim Teilen bekommt der fahrende Teil nur eine neue Kennung (FN:37, FN:222). | Core |
| TR-fracht-002 (provisional) | fracht | Ereignisse `fracht_entsteht` (Phase 10, genau eins je Hafen mit `aufkommen` > 0) und `nachfrage_wandel` (Phase 5, 00:00 Weltzeit, je Spieltag einzeln nachgeholt) (FN:31, FN:34, FN:212). | Core |
| TR-fracht-003 (provisional) | fracht | Zufall nur über `zufall_wert(welt_seed, quelle_hafen, art, index)` mit Index 3n/3n+1/3n+2; Index steigt auch ohne Ladung; Start über Art `fracht_start` Index 0 (FN:31, FN:69). Stub muss reihenfolgeunabhängig sein (FN:375). | Core |
| TR-fracht-004 (provisional) | fracht | Ganzzahl-Determinismus: `rund_div` überall, `ab_div` nur an drei benannten Stellen, `zufall_bereich(w,n) = (w·n) >> 32`, kein Fließkomma, alle Listen nach Kennung/Schlüssel geordnet (FN:40, FN:69). | Core |
| TR-fracht-005 (provisional) | fracht | Zustand `fracht` Version 1: Gewichte, Faktoren, wartende und fahrende Ladungen, Zähler und Index je Hafen, Menge bedienter Linien, TEU-Zähler (gesamt je Besitzer, heute je Besitzer und Zielhafen) (FN:41). | Save/Load |
| TR-fracht-006 (provisional) | fracht | Wegplan je Besitzer ist **abgeleiteter Cache außerhalb des Zustands**; wird nach Laden vor dem ersten Ereignis neu gerechnet und sonst nur, wenn sich die Menge aktiver und bedienter Linien ändert (genau einmal je Kommando) (FN:36, FN:41, FN:241, FN:267). Im Ladeablauf ist das Schritt 8, nach der Übernahme durch den Kern und vor der Kai-Zuweisung von Engpass (SP:49; ADR-0002 Abschnitt 9). Test-Seam `wegplan_rechnungen` (FN:376). | Core |
| TR-fracht-007 (provisional) | fracht | Synchrone API für Schiffe: `ladung_holen(hafen,linie,richtung,frei)`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient(linie,bedient)`; Posten = Kennung, Menge, Ausstiegshafen, ohne Tag-Liste; holt vorher `lade_regeln(besitzer,hafen)` bei Engpass (FN:37-43, FN:61-63, FN:257). | Core |
| TR-fracht-008 (provisional) | fracht | Meldet `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` ohne Tags synchron an Wirtschaft (FN:38, FN:62, FN:258). Nimmt `nachfrage_faktor(hafen, faktor_pm, dauer_s)` von Ereignisse (klein) an; Ende beim Lesen geprüft, kein Ereignis (FN:64, FN:158). | Core |
| TR-fracht-009 (provisional) | fracht | Lesesicht Regel 14: wartende TEU je Hafen (Welt/je Besitzer/je Ziel), erste Linie des Wegplans je (Besitzer, Hafen, Ziel), wartende TEU je Linie/Richtung, Weg ja/nein, abgelieferte TEU (FN:42). | UI |
| TR-fracht-010 (provisional) | fracht | Ereignisbudget: `fracht_ereignisse_tag` ≤ 12·86400/`T_min_s`+1 (Start ≈ 130/Tag, max. 577); Anteil am gemeinsamen Budget 7800/Tag (Fracht, KI, Abrechnung, Ereignisse) (FN:173-183, FN:279). Messung offen (FN:637). | Core |
| TR-fracht-011 (provisional) | fracht | Tipp auf Hafen/Linie → Panel ≤ 100 ms bis zum ersten Frame, gemessen auf dem iPhone 18 Pro (FN:332, AC-68 FN:619). | UI |
| TR-fracht-012 (provisional) | fracht | Fork der Prognose/Nachweis muss `fracht` vollständig mitführen (FN:264); Speichern/Laden in frischer Instanz liefert identischen Verlauf (AC-45 FN:543); fehlender/unbekannter Abschnitt nach Spielstand Regel 12 (AC-47 FN:545). | Save/Load |
| TR-schiffe-001 (provisional) | schiffe | Schiff ist Stammobjekt mit Feldern (`quelle`, `besitzer`, `klasse`, `linie`, `hafen`, `richtung`, `abschnitt`, `zustand`, `t_start`, `t_ankunft`, `t_abfahrt`, `planungsnummer`, `ausscheidend`, Posten), ohne Tag-Liste; Reise ist Bewegungsobjekt mit Zähler je Schiff, eine Überführung ist eine Reise mit eigenem Zählerwert (SR:33, SR:50, SR:113). Ein Posten besteht aus Kennung, Menge und Ausstiegshafen (SR:58). | Core |
| TR-schiffe-002 (provisional) | schiffe | Zustandsmaschine mit sechs Zuständen (Unzugeteilt, Überführung, Fährt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt) (SR:77-84). | Core |
| TR-schiffe-003 (provisional) | schiffe | Ereignisarten `liegezeit_ende` (Phase 20), `abfahrt` (Phase 30), `ankunft` (Phase 40); keine Zufallsziehungen (SR:110-111). Veraltete Ereignisse über `planungsnummer` verworfen, kein Fehler (SR:51-52, SR:264) – Kern braucht kein Löschen geplanter Ereignisse. | Core |
| TR-schiffe-004 (provisional) | schiffe | Kommandos `schiffszahl_setzen` (eigen) und `schiff_anlegen` (Teil von `schiff_kaufen`), Ablehnungsgründe in Reihenfolge, keine Teilzuteilung (SR:68-73). Startzustand ruft Teilwirkungen ohne Kommando-Log (SR:34). | Core |
| TR-schiffe-005 (provisional) | schiffe | Zustandsschlüssel `schiffe` Version 1, Schiffe aufsteigend nach `quelle`, inkl. Zähler `wartezeit_kai_s` je Besitzer (`wz_summe`, `wz_n`, `wz_t`, int64, monoton) in der Prüfsumme (SR:64, SR:114, AC-45 SR:684, AC-63 SR:729). | Save/Load |
| TR-schiffe-006 (provisional) | schiffe | Burst-Grenze des Kerns 7000 Ereignisse je Spielsekunde; Überschuss (größte `quelle`) nach t+1, E steigt (AC-59/60 SR:725-726). Ein Schiff erzeugt ≤ 2 Ereignisse je Sekunde (SR:204). | Core |
| TR-schiffe-007 (provisional) | schiffe | Gerätebudget iPhone 18 Pro/Safari: 7000 Ereignisse in ≤ 1000 ms Wanduhr, Kern bleibt Live, Rückstand < `live_rueckstand_max_s` 5, ≤ 3 Bildintervalle ≥ 33 ms (AC-61 SR:727). Schwellen sind Vorschlag. | Platform/Web |
| TR-schiffe-008 (provisional) | schiffe | Render-Budget: 150 eigene fahrende Rümpfe mit Heckwelle ≥ 3564 Bilder/60 s, ≤ 36 Intervalle ≥ 33 ms, +≤ 1 Draw-Call, auch mit laufender Prognose bei vollem `scheiben_budget_us` (AC-62 SR:728). | Rendering |
| TR-schiffe-009 (provisional) | schiffe | `flotte_max` 150 je Besitzer ist aus Ereignisbudget abgeleitet (`flotte_grenze` = `ereignisse_pro_tag`·`anteil_schiffe_pm`/(1000·`besitzer_anz`·`e_schiff_max`); Platzhalter 26 000, Anteil 700 ‰) (SR:184-202, SR:315-316). | Core |
| TR-schiffe-010 (provisional) | schiffe | Lesesicht je Schiff, je Linie (`schiffe_zugeteilt`), je Besitzer (Flotte je Klasse, `wartezeit_kai_s(t)`), `zuteilung_vorschau(linie, soll)` ohne Zustandsänderung (SR:116). | UI |
| TR-schiffe-011 (provisional) | schiffe | Neue Regeldaten wirken erst ab nächster Reise/Liegezeit; geplante Ereignisse bleiben (SR:268); `kapazitaet` kann unter Ladung fallen (SR:269). | Save/Load |
| TR-schiffe-012 (provisional) | schiffe | Tippantwort ≤ 100 ms ohne Kommando; Karte ändert sich erst nach Journal-Bestätigung (SR:391, AC-58 SR:721). | UI |
| TR-engpass-001 (provisional) | engpass | Kaikapazität je (Besitzer 1–255, Hafen) **ohne eigene `quelle`**; Kern Regel 16 nennt diese Ausnahme inzwischen selbst (EG:28, EG:318). Zustand hält `kais` nur bei Abweichung von `start_kais` (EG:28). | Core |
| TR-engpass-002 (provisional) | engpass | Synchrone API: `kai_anfragen` (→ `am_kai`/`warten`), `kai_freigeben`, `kai_verlassen`; Rückruf `kai_zugewiesen(schiff)` an Schiffe im selben Schritt, Zuweisung Schiff für Schiff (EG:30-32, EG:110). Fehlaufrufe: nichts ändert sich, Kern-Fehlerzähler +1 (EG:285). | Core |
| TR-engpass-003 (provisional) | engpass | Warteschlange speichert keine Reihenfolge; Ordnung wird bei jeder Zuweisung aus Grundsatz + Alterssicherung + `quelle` berechnet (EG:50). | Core |
| TR-engpass-004 (provisional) | engpass | `lade_regeln(besitzer, hafen)` liefert Wahl Beim Laden, Höchstmenge, `umstieg_grenze_teu`; Bremse prüft bei jedem Aufruf die aktuelle Kette, kein gespeicherter Bremszustand (EG:57, EG:300). | Core |
| TR-engpass-005 (provisional) | engpass | Keine Ereignisse, keine Zufallsziehungen, `rund_div`, kein Fließkomma; einzige `ab_div`-Ausnahme `kais_noetig` (EG:75, EG:121). | Core |
| TR-engpass-006 (provisional) | engpass | Zustandsschlüssel `engpass` Version 1: abweichende `kais`, `belegt`, Warteschlangen mit `anfrage_t`, `stau_seit`, Grundsätze je Besitzer; Paare nach (Besitzer, Hafen), Warteschlangen nach `quelle`; bitgleich unabhängig von Einfügefolge (EG:76, AC-31 EG:588). Beim Laden nichts neu berechnet (EG:309). | Save/Load |
| TR-engpass-007 (provisional) | engpass | Kommandos `grundsatz_setzen` (eigen) und `kais_setzen` (nur Teil von `kai_kaufen`), Ablehnungsgründe in Reihenfolge (EG:80-85). | Core |
| TR-engpass-008 (provisional) | engpass | Engpass ist gelesen, nicht gespeichert; Lesesicht je (Besitzer, Hafen) und je Besitzer höchstens `engpass_max` 3 nach Schwere plus Gesamtzahl; je Linie wartende Schiffe (EG:61, EG:73-74). Lesesicht im Zeitraffer liefert Stand zur gelesenen Zeit (EG:308). | UI |
| TR-engpass-009 (provisional) | engpass | Steigt `start_kais` durch neue Regeldaten, weist Engpass beim Laden nach Regel 4 zu: nach der Übernahme des Spielstands und dem Neubau des Fracht-Wegplans, vor der Invarianten-Prüfung und bevor die Journal-Einträge wirken (Schritt 9 der Ladefolge); je zugewiesenem Schiff im selben Schritt Rückruf `kai_zugewiesen` in Schiffe (EG:280; SP:49; ADR-0002 Abschnitt 9). Regeldaten außerhalb des Bereichs sind ungültig: Das Spiel startet nicht, beide Plätze bleiben unberührt, einen Rückfall auf alte Regeldaten gibt es nicht (EG:121; ADR-0004 Abschnitt 5). | Save/Load |
| TR-engpass-010 (provisional) | engpass | Tippantwort ≤ 100 ms, Wahl ändert nur Anzeige (EG:396, AC-39 EG:602). | UI |
| TR-wirtschaft-001 (provisional) | wirtschaft | Konto je Besitzer ≥ 1 als Stammobjekt mit `quelle` = besitzer · 2^23 + (2^23 − 1), der reservierten letzten Laufnummer (16 777 215 für Besitzer 1, 25 165 823 für Besitzer 2); kein Zähler vergibt sie, das Konto verschiebt keine andere `quelle` (WA:37; Kern Regel 16; ADR-0005 Abschnitt 6). Hauptbuch-Zeile als Bewegungsobjekt ohne Tag-Liste und ohne `tags_gekappt`; höchstens eine Zeile je Periode und Art, sechs Arten (WA:37, WA:65). | Core |
| TR-wirtschaft-002 (provisional) | wirtschaft | Geld int64 mit `skala_geld` 100; Sättigung bei ±(2^63−1) mit Fehlerzähler; Lade-Wertebereiche garantieren überlauffreie Formeln (größtes Produkt ≈ 4·10^18) (WA:110-112, WA:215). | Core |
| TR-wirtschaft-003 (provisional) | wirtschaft | Ereignis `stichtag` Phase 50, je Konto genau eins, 06:00/18:00 Weltzeit, Reihenfolge nach `quelle`; feste Schrittfolge Betrieb–Saldo–Zinsen–Tilgung–Hauptbuch–Neue Periode (WA:54-60, WA:278). | Core |
| TR-wirtschaft-004 (provisional) | wirtschaft | Stichtag läuft identisch in Live, Nachholen, Fork, Kontrollverlauf; nach 101 Tagen 202 Stichtage je Konto nachzuholen (WA:61, WA:279). Kein Budget dafür (WA:808). | Core |
| TR-wirtschaft-005 (provisional) | wirtschaft | Synchrone API: `kauf_pruefen(besitzer, betrag)` (reine Prüfung) und `kauf_buchen(besitzer, betrag, art, klasse)` ohne Tags (Wirkung); `erloes_je_teu(herkunft, ziel)` reine Funktion ohne Fehlerzähler (WA:45, WA:49). Den gezahlten Kaufpreis für den Nachweis liefert das Kommando, nicht das Hauptbuch (WA:17). | Core |
| TR-wirtschaft-006 (provisional) | wirtschaft | Kommandos `kredit_aufnehmen`, `kredit_tilgen` mit Ablehnungsgründen in Reihenfolge; Käufe sind keine Wirtschafts-Kommandos (WA:71-76). | Core |
| TR-wirtschaft-007 (provisional) | wirtschaft | Zustand `wirtschaft` Version 1: je Konto `kasse`, `schuld`, laufende Periode, Kaufmarken, Hauptbuch der letzten `perioden_max` Perioden, Summe seit Spielbeginn, Index nächster Stichtag; alles in Prüfsumme; beim Laden nichts neu gerechnet (WA:66, WA:308). Größe: bis `perioden_max`·6 Zeilen + 6 Summen je Konto (WA:267, WA:361). | Save/Load |
| TR-wirtschaft-008 (provisional) | wirtschaft | Betriebskosten lesen Flotte je Klasse aus der Lesesicht Schiffe am Stichtag; Kaufmarken müssen dazu passen, sonst `sekunden_c` = 0 + Fehlerzähler (WA:55, WA:195, WA:306). | Core |
| TR-wirtschaft-009 (provisional) | wirtschaft | Lesesicht je Konto (Kasse, Schuld, Rahmen, Dispo, laufende Periode, aufgelaufene Betriebskosten, nächster Stichtag, Hauptbuch, Summen, Kaufbarkeit je Klasse) für UI, Prognose, Nachweis (WA:67). Stichtage erscheinen im Ereignisstrom (WA:100, WA:338). | UI |
| TR-wirtschaft-010 (provisional) | wirtschaft | Tippantwort ≤ 100 ms (WA:392, AC WA:786). | UI |
| TR-spielstand-001 (provisional) | spielstand | Eigene IndexedDB-Datenbank (getrennt von Godots `/userfs`) mit drei Stores `klein`, `journal`, `plaetze`; Zugriff über `JavaScriptBridge`; Fake-Speicher mit gleicher Schnittstelle headless/Tests (SP:28, SP:270-271, AC-38 SP:452). Speicherweg als ADR offen (SP:478). | Platform/Web |
| TR-spielstand-002 (provisional) | spielstand | Kanonisches Binärformat: Kopf `LWSS` + 10 int64-LE-Felder (84 Byte), Abschnitte nach UTF-8-Byte-Schlüssel; Wertbaum aus 5 Typen (int64, Text, Bytes, Liste, Tabelle), Tabellen nur Int- oder nur Text-Schlüssel, sortiert; Fließkomma/gemischte Schlüssel → Kodieren scheitert (SP:33-34, AC-01..04 SP:383-386). | Save/Load |
| TR-spielstand-003 (provisional) | spielstand | Bytegleicher Block für gleichen Zustand auf jedem Gerät, kein Bitverlust über 2^53 (SP:34, AC-02 SP:384, AC-38 SP:452). | Save/Load |
| TR-spielstand-004 (provisional) | spielstand | Reservierte Eigenabschnitte `log`, `verwaltung` (mit `prognose`), `messung`, `einstieg`, `logbuch`; Build scheitert, wenn ein System einen davon anmeldet; diese außer `log`-Inhalt nicht in der Simulations-Prüfsumme, aber in der Datenprüfsumme (SP:35, AC-05 SP:387, AC-13 SP:406). | Save/Load |
| TR-spielstand-005 (provisional) | spielstand | Sicherungspunkte: Nachholen alle `nachhol_sicherung_s` + Ende; Live bei sichtbarem Tab nach `platz_takt_s` (120) oder `journal_platz_max` (8); Zusatzversuch beim Verstecken; nur am Ereignisrand, kein offener Journal-Eintrag, höchstens eine Platztransaktion (SP:39-43, SP:113). | Save/Load |
| TR-spielstand-006 (provisional) | spielstand | Bestätigt nur bei `oncomplete`; Frist `platz_frist_ms` 5000 nur sichtbare Zeit → „nicht gesichert“, Transaktion bleibt offen, keine zweite (SP:29, SP:45, SP:173-181). | Platform/Web |
| TR-spielstand-007 (provisional) | spielstand | Generations-Wächter: jede Transaktion liest zuerst Wächterkopie/Generationseintrag im eigenen Store; höher → Abbruch ohne Schreiben, Zustand Gesperrt „woanders geöffnet“; Beanspruchen ist die einzige Mehr-Store-Transaktion (SP:28-29, AC-44 SP:447). | Platform/Web |
| TR-spielstand-008 (provisional) | spielstand | Ladepipeline in fester Reihenfolge (ADR-0002 Abschnitt 9): (1) Lader der Weltdaten prüft Regeldaten Klasse A und B gemeinsam, bei ungültiger Klasse A Ende ohne Schreiben, auch ohne Generation → (2) Generation beanspruchen → (3) beide Plätze lesen, Kennung/Format/Länge/Datenprüfsumme prüfen, Wahl (Sicherungsnummer, Generation, Platz A) → (4) Formatmigration → (5) Abschnitte auf Kopie prüfen/migrieren → (6) Journal lesen und anhängen, noch ohne Wirkung → (7) Kern übernimmt → (8) Fracht-Wegplan neu → (9) Engpass-Kaizuweisung bei gestiegenem `start_kais` → (10) Invarianten-Prüfung über Systemgrenzen → (11) Nachholen; erst jetzt wirken die Journal-Einträge an Log-Index und Zeitstempel (SP:49, SP:58, AC-45 SP:448). Ein Abschnitt scheitert → alles scheitert (SP:57). | Save/Load |
| TR-spielstand-009 (provisional) | spielstand | Migration je Abschnitt Schritt für Schritt; neuere Version oder unbekannter Schlüssel → „Bitte aktualisieren“; fehlender Systemabschnitt nur mit ausdrücklicher Migration; Formatversion getrennt von Schema-Version und zuerst migriert (SP:51-57, SP:239-240, AC-23/25 SP:419, SP:430). | Save/Load |
| TR-spielstand-010 (provisional) | spielstand | Datenprüfsumme über ganzen Block (Prüfsummenfeld als Null, Längenwort vorangestellt), gleiche Rechnung wie Kern-`pruefsumme`, aber eigener Wert; deckt auch halb geschriebene Plätze (SP:143-156, SP:227). | Save/Load |
| TR-spielstand-011 (provisional) | spielstand | Log im Spielerbetrieb ab `log_beginn` gekürzt, `log_voll` für Golden-Run/CI; Log nicht in Simulations-Prüfsumme (SP:62, SP:128-141). | Save/Load |
| TR-spielstand-012 (provisional) | spielstand | Export `LWEX` aus gespeicherten Bytes (nicht laufendem Kern, ohne Regeldaten, ohne Warten auf offene Transaktion), als Datei `linienwerk-JJJJ-MM-TT.lws` und Base64-Text; Rohexport ohne gültigen Platz (SP:66, AC-27 SP:432-436). | Save/Load |
| TR-spielstand-013 (provisional) | spielstand | Import: prüfen, auf Kopie laden, Vergleich, Ersetzen mit neuer Generation, zwei bestätigte Plätze, eine Journal-Transaktion, Neuladen (SP:67-68, AC-31 SP:440). | Save/Load |
| TR-spielstand-014 (provisional) | spielstand | Tab/App-Erkennung über `display-mode: standalone`, `persist()` bis true in der App, Band „Probe im Browser“ im Tab; `navigator.storage.estimate` für Speicherbedarf (SP:72, SP:198-208, SP:273). | Platform/Web |
| TR-spielstand-015 (provisional) | spielstand | Kodieren eines Platzes läuft im Hauptthread am Ereignisrand; Dauer Messgröße; über `c_max_us` des Kerns → Kodieren in Scheiben (SP:312, SP:469, AC-42 SP:459). Eingriff wartet nur auf Journal (Mittel 2,44 ms) (SP:313). | Platform/Web |

Anzahl: weltdaten 12, liniennetz 12, fracht 12, schiffe 12, engpass 10, wirtschaft 10, spielstand 15 = **83 TRs**.

---


### Widersprüche und offene Punkte (Fundament)

> Stand 2026-11-23, nicht nachgepflegt. Den aktuellen Stand je Punkt führt `docs/architecture/architecture-review-2026-12-06.md`, Abschnitt „Stand der Baseline-Widersprüche“.

1. **Fork und Fracht-Wegplan.** Wegplan liegt außerhalb des Zustands und wird nach dem Laden neu gerechnet (FN:41, FN:241). Fracht muss im Fork mitlaufen (FN:264); Liniennetz/Schiffe betonen „nichts außerhalb des Schlüssels“ (LN:95, SR:115). Kein GDD sagt, ob ein Fork den Wegplan-Cache kopiert oder neu rechnet. Wirkung: Fork-Kosten auf dem iPhone, Fork-API (Hook „nach Fork/Laden“).
2. **„Signale“ sind synchrone Aufrufe.** `takt_geaendert` ist direkter Aufruf, keine Ereignisart (LN:284). Fracht verlangt bei `linie_aufgeloest` + `linie_bedient(nein)` im selben Kommando genau eine Neuberechnung, unabhängig von der Reihenfolge (FN:36). Engpass ruft `kai_zugewiesen` mitten in `kai_freigeben` (EG:31). Wirkung: Systemkopplung über deterministische direkte Aufrufe; Godot-Signale mit Verbindungsreihenfolge sind ein Determinismusrisiko (abgeleitet). Re-Entranz (Schiffe → Engpass → Schiffe) muss erlaubt und definiert sein.
3. **Post-Load-Reihenfolge nicht zentral definiert.** Weltdaten-Lader zuerst (SP:49), `hat_kennung` in Migrationen (WD:252), Wegplan vor erstem Ereignis (FN:241), Kai-Zuweisung bei gestiegenem `start_kais` beim Laden der Regeldaten (EG:280, mit Rückruf in Schiffe). Wirkung: Architektur braucht eine definierte Post-Load-Phase mit fester Systemreihenfolge.
4. **Redundanter abgeleiteter Zustand.** Fracht hält die Menge bedienter Linien (FN:41, FN:43), Schiffe besitzt `schiffe_zugeteilt` (SR:39). Engpass `belegt` muss gleich Schiffe „Am Kai“ sein, sonst „fehlerhaft, Prüfsummen-Regeln des Kerns“ (EG:309). Wirtschaft-Kaufmarken müssen zur Flotte passen (WA:195). Wirkung: Invarianten-Prüfung (Debug/CI) über Systemgrenzen nötig.
5. **Engpass: Kern-Status veraltet.** EG:28 und EG:318 nennen den Kern „In Review“ und die Abweichung „Kai ohne `quelle`“ als „zu bestätigen“; EG:498 und FN:379 sagen, alle MVP-GDDs inkl. Kern sind Approved. Wirkung: Ob Kaikapazität ohne Stammobjekt-`quelle` vom Kern bestätigt ist, muss die Architektur (Objekt-ID-Schema) klären.
6. **Engpass: veraltete Nachzug-Vermerke.** EG:320-322 nennen Nachzüge in Liniennetz/Fracht/Schiffe als offen; diese sind ausgeführt (LN:271, FN:37, SR:96; EG:619 „Erledigt am 2026-11-13“). Nur Dokumentpflege, aber Verwechslungsgefahr bei der Schnittstellendefinition.
7. **Spielstand: veraltete Bidirektionalität.** SP:302 und SP:479 sagen, Fracht, Schiffe, Engpass, Weltdaten nennen Spielstand nicht; Fracht (FN:265), Schiffe (SR:301) und Engpass (EG:336) tun es inzwischen. Nur Weltdaten nennt Spielstand weiterhin nicht in Dependencies (WD:268-283; nur Cross-Ref WD:343).
8. **Weltdaten: veraltete offene Querverweise.** WD:255/WD:345 („laufende Reise bei geänderter Distanz – muss Schiffe festlegen“, „offen“) ist durch SR:268 beantwortet. WD:341 „offen“ für Kennungsprüfung je System.
9. **Datenformat und Ganzzahl-Unterscheidung offen.** Format, Ladeweg, Abdruck-Verfahren, Bauwerkzeug offen (WD:415); ob 65 vs. 65.0 im Format unterscheidbar ist bzw. Godot-JSON alles als Fließkomma liefert (WD:416). Wirkung: direkter Einfluss auf Determinismus und Lader-Design; Spike vor ADR.
10. **Kein Start-Budget für Regeldaten-Prüfung** (WD:318). ADR muss Zahl setzen.
11. **Ereignisbudget nur Platzhalter.** `ereignisse_pro_tag` 26 000 (SR:197, LN:196); daraus `flotte_max` 150 (SR:315), Fracht-Anteil 7800 (FN:182, FN:637); Messung offen (SR:739). Mittelwert 38 µs/Ereignis ohne Aufteilung je System; Liniennetz verlangt die Aufteilung „vor `/create-architecture`“ (LN:533, LN:587).
12. **Schwellen AC-61/62 nur Vorschlag;** Grenze `scheiben_budget_us` + `c_max_us` unter Messschwelle 10 ms, nicht prüfbar (SR:728). Budgetwerte selbst stehen in `simulationskern.md` (nicht gelesen; `scheiben_budget_us` 8 667 laut prognose.md:274).
13. **Kodieren des Platzes im Hauptthread, Dauer unbekannt;** ggf. in Scheiben (SP:312, SP:469); `platz_bytes`, Schreibdauer, `k_schreiben`, Wiedergabezeit je Journal-Eintrag Messgrößen (SP:468-470). Wirkung: Zeitscheiben-Architektur muss auch Kodieren umfassen können; `platz_frist_ms` hängt daran.
14. **Kein Budget für nachgeholte Stichtage** (WA:812; 202 Stichtage je Konto nach 101 Tagen, WA:279).
15. **WebKit-Konformität (Rollback §2.7.1, Einreihung §2.7.2, hängende Transaktion beim Beanspruchen)** NOT SOURCEABLE (SP:227, SP:230, SP:476). Einfrieren unter iOS ohne `freeze` kann die Frist verfälschen (SP:232, SP:474).
16. **Journal ohne harte Grenze** bei dauerhaft scheiterndem Platzschreiben (SP:226, SP:471); Speichermangel erst am Scheitern erkannt, keine Vorabprüfung (SP:225, SP:472).
17. **Godot-4.7.2-Machbarkeit ungeprüft;** `docs/engine-reference/godot/modules/scripting.md` fehlt (LN:588). Base64-Auffüllung in Godot NOT SOURCEABLE (SP:193, SP:477).
18. **Kleine Textabweichung Wirtschaft:** WA:100 „liefert `kasse_neu_ab`“ vs. WA:339 „liefert `neu_ab_s` und `kasse_neu_ab`“ (Regel 18a Zeitraffer). Schnittstelle zum Zeitraffer beim Entwurf eindeutig machen.
19. **KI-Zug in Phase 60** wird nur in WA:296 erwähnt (Stichtag Phase 50 vor KI-Zug Phase 60), während LN:55 KI-Kommandos „am Ende der Sekunde“ (Phase 255) wirken lässt. Kein Widerspruch im engeren Sinn, aber Phasenplan (5/10/20/30/40/50/60/255) gehört zentral in die Architektur; Quelle ist der Kern.

## Teil B: Entscheiden (Brennpunkte, Prognose, Nachweis, Investitionen, KI-Reederei, Ereignisse)

Kürzel: BM = Brennpunkte und Maßnahmen, PG = Prognose, NW = Nachweis, IN = Investitionen und Netzstile, KI = KI-Reederei, EV = Ereignisse (klein), Kern = Simulationskern. „CPU“ = reine Rechenzeit, „Wand“ = Wanduhrzeit bei Scheibenbetrieb (8 667 µs Budget je 16 667-µs-Bild, also Wand ≈ 1,9 × CPU, wenn ein Rechner das ganze Scheibenbudget bekommt).


### Brennpunkte und Maßnahmen (`brennpunkte-und-massnahmen.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-brennpunkte-001 (provisional) | BM | Eine Maßnahme ist genau ein Spielerkommando `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` mit eigener Eingriffs-ID ≠ 0; kein Bündel, keine eigene Markierung im Kern (Z.31). Brennpunkte erzeugt die Maßnahmen nur als fertige Kommandos (Kandidaten) und sendet nie; die Entscheidungs-Oberfläche sendet den bestätigten Kandidaten über `KommandoPort`, und der Kern vergibt die Eingriffs-ID bei der Annahmeprüfung in `kommando_senden` (Z.33, Z.96, Z.106; Kern Regeln 11, 15; ADR-0005 Abschnitt 7). | Core |
| TR-brennpunkte-002 (provisional) | BM | Angeboten wird nur, was `kommando_pruefen` annimmt; der Aufruf ist wirkungsfrei (keine Vormerkung, kein Zähler, kein Log, kein Journal). Bis zu 3 Brennpunkte × 3 Maßnahmen = 9 Prüfaufrufe je Lesung (Z.33, Z.53; Kern Z.59). | Core |
| TR-brennpunkte-003 (provisional) | BM | Die Brennpunktliste ist eine ungespeicherte Lesesicht je Besitzer, berechnet aus Lesesichten von Engpass, Liniennetz, Schiffe und Fracht; deterministisch (Ganzzahl, `rund_div`, Ordnung nach Kennung/`quelle`), höchstens `brennpunkt_max` (3) mit fester Sortierung (Z.38–48, Z.64, Z.67). | Core |
| TR-brennpunkte-004 (provisional) | BM | „Bearbeitet“ wird aus dem Log des laufenden Besuchs gelesen, nicht gespeichert; der Kern liefert die angenommenen Spielerkommandos seit dem Öffnen und die Besuchsgrenze über die Log-Lesesicht (Z.65, Z.96; Kern Z.106). Auch `kai_kaufen`/`linie_kaufen` am Ort zählen. | Core |
| TR-brennpunkte-005 (provisional) | BM | Hinweis „Ohne eigenen Nachweis“: Die Oberfläche braucht die Zahl der Maßnahmen im laufenden Fenster gegen `eingriffe_nachweis_max` (3); Investitionen mit ID zählen getrennt (Z.34, Z.259). | Core |
| TR-brennpunkte-006 (provisional) | BM | Bestätigen nur im Kernzustand Live; in Nachholen, Pausiert und während des Zeitraffers gesperrt mit Grund „Netz holt auf“. Zwischenzustand „Wird gesichert“ bis zur Journal-Bestätigung; zweites Kommando → `wartet_auf_sicherung`; Scheitern → `nicht_gesichert` ohne ID (Z.88, Z.252–254, AC-26 Z.611, AC-27 Z.612). | Core |
| TR-brennpunkte-007 (provisional) | BM | Kandidaten für die Prognose sind fertige Kommandos mit absolutem Zielwert (höchstens `massnahmen_je_brennpunkt` = 3, gesperrte nicht); beim Bestätigen prüft das besitzende System neu (`*_unveraendert` → Katalog neu lesen) (Z.53, Z.66, Z.251). | Core |
| TR-brennpunkte-008 (provisional) | BM | Kein eigener Zustandsschlüssel, keine Zufallsziehung, keine Ereignisse → kein Spielstand-Abschnitt (Z.67, Z.291). | Save/Load |
| TR-brennpunkte-009 (provisional) | BM | Die Oberfläche übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenommenen Maßnahme; die Lesesicht selbst ist immer aktuell (Z.233). Erstes Bild des Sheets ≤ 100 ms nach dem Tipp (AC Z.625). | UI |
| TR-brennpunkte-010 (provisional) | BM | Alle Stellschrauben sind Klasse B und stehen in der Klasse-B-Datei; eine Änderung erhöht die Regeldaten-Version nicht und verwirft keine Zwischenstände (Z.308; ADR-0004). Der Lader prüft `frachtberg_pm` ≤ 2000 und `brennpunkt_max` ≤ `engpass_max` gemeinsam mit Klasse A: Verletzt nur die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag entsteht und das Spiel startet; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht (Z.321; ADR-0004 Abschnitt 6). | Data |

### Prognose (`prognose.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-prognose-001 (provisional) | PG | Ein Lauf legt vom selben Stand einen Basis-Fork und je Kandidat einen Kandidaten-Fork an (n ≤ 3 → 4 Forks); das Kandidatenkommando wirkt im Fork in der Startsekunde als Prognose-Kommando über die Fork-Schnittstelle (Z.43; Kern Z.58, Z.82). | Core |
| TR-prognose-002 (provisional) | PG | Fork mit Ersatz-Seed: `prognose_seed` aus `zufall_wert(welt_seed, start_s, ART_PROGNOSE_SEED = 65535, log_laenge)` als reine Funktion, ohne Änderung von Zufallsindex oder Fehlerzähler; alle Forks eines Laufs teilen den Seed (Z.44, Formel Z.114–131; Kern Z.82; AC-8 bis AC-10 Z.476–478). | Core |
| TR-prognose-003 (provisional) | PG | Forks rechnen reihum Messpunkt für Messpunkt (3 600 / 14 400 / 43 200 / 86 400 / 172 800 s); kein Fork erreicht Messpunkt j+1, solange ein anderer j nicht erreicht hat (Z.49, AC-19 Z.490). Der Scheduler muss Forks also auf Zielzeit-Barrieren anhalten können. | Core |
| TR-prognose-004 (provisional) | PG | Messwert ist das Betriebsergebnis aus der Lesesicht von Wirtschaft im Fork (`wert_kumuliert`), gelesen nach allen Ereignissen der Messsekunde (Z.48, Z.104, AC-15 Z.486). | Data |
| TR-prognose-005 (provisional) | PG | Höchstens ein sichtbarer Lauf; Verwerfen beim Wechsel oder Schließen der Oberfläche, bei Pausiert und beim Rückfall von Live nach Nachholen wegen Rückstand, jeweils mit allen Abschlüssen (diese enden als „Abgelegt unvollständig“). Nach einem Rückfall bei offener Oberfläche bleiben die Kandidaten erhalten, und der Lauf geht nach Wartet (Z.42, Z.56, Z.84–85, Z.95, Z.329, AC-28 Z.505). | Core |
| TR-prognose-006 (provisional) | PG | Abschluss: Nach Annahme einer Maßnahme mit eigenem Nachweis rechnen Kandidaten- und Basis-Fork bis 48 h weiter; höchstens `abschluesse_max` = 3 gleichzeitig, Überlauf beendet den ältesten. Gleichzeitig bis zu 4 + 2 · 3 = 10 Zustandskopien (Z.61, Edge Cases Z.327, OQ 14 Z.597). | Core |
| TR-prognose-007 (provisional) | PG | Scheduling: Die Prognose rechnet nur in Live im vom Kern zugeteilten Budget, nach den Live-Ereignissen; intern zuerst Abschlüsse (älteste Eingriffs-ID zuerst), dann der sichtbare Lauf. Bis zur Erstanzeige des sichtbaren Laufs bekommt sie das ganze Restbudget; danach erhalten offene Kontrollaufträge mindestens `kontroll_anteil_min` (Klasse B, vorläufig 25 %) des Restbudgets (Z.57, Z.93, AC-29 Z.506, AC-52 Z.554; Kern Regel 25). Die Scheduler-Schnittstelle ist durch ADR-0006 Abschnitt 1 beantwortet (OQ 8 Z.591). | Core |
| TR-prognose-008 (provisional) | PG | Zeitbudget sichtbarer Lauf (4 Forks): erste Stufe < `prognose_erstanzeige_us` 100 ms (nur mit Spike-Werten erreichbar: 83 ms Wand; Platzhalter 0,40 s Wand); fertig nach ≤ 15,5 s Wand (Platzhalter, 8,04 s CPU) bzw. 3,2 s Wand (Spike); „wird gerechnet“ erst ab 150 ms; Abschluss je ≤ 7,7 s; Live verliert keinen Frame (Z.52, Z.282–285, AC-47 Z.543). | Platform/Web |
| TR-prognose-009 (provisional) | PG | Liefert eine Oberfläche Kandidaten außerhalb von Live (Laden, Nachholen), startet kein Fork; Zustand Wartet, Start beim Wechsel auf Live mit dessen Startsekunde (Z.80–81, AC-30 Z.507). Der Kern muss Zustandswechsel signalisieren. | Core |
| TR-prognose-010 (provisional) | PG | Ablage je Eingriffs-ID unter Schlüssel `prognose` mit eigener Version in den Verwaltungsdaten, außerhalb der Prüfsumme; `ablage_max` 256 × 89 Byte binär (≈ 22,8 KB; als Text ≈ 80 KB), Überlaufregel fest (Z.62–70, Formel Z.287–302, AC-36/37 Z.516–517). | Save/Load |
| TR-prognose-011 (provisional) | PG | Nach dem Laden gibt es weder Lauf noch Abschluss; vorher laufende Abschlüsse sind „unvollständig“ (Z.72, AC-38 Z.518). Forks werden nie persistiert. | Save/Load |
| TR-prognose-012 (provisional) | PG | Keine Wirkung nach außen: Log, Journal, Ereignisstrom, ID-Zähler, E und P des Hauptverlaufs unverändert, auch wenn E im Fork steigt (Z.72, AC-39 Z.519; Kern AC-34). | Core |
| TR-prognose-013 (provisional) | PG | Lesesichten: Stufe, „lohnt ab“, Laufzustand je Kandidat für die Oberflächen; stehende Strichelung je Eingriff nach `strich_m` für die Karte (Z.71, Z.102–107, AC-26 Z.500, AC-51 Z.553). | UI |
| TR-prognose-014 (provisional) | PG | Alle Stellschrauben der Prognose sind Klasse B (Z.368). Ladeprüfung gemeinsam mit Klasse A: Schwellen streng steigend, `messpunkte_s` 2 bis 5 Punkte, letzter = `horizont_s` = `fenster_max_s`, `abschluesse_max` 1–6 und ≥ `eingriffe_nachweis_max` (INV-3), je Messpunkt ein Sprachschlüssel, `vorlauf_s` aus Ereignisse > `horizont_s` (INV-2). Verletzt die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt und die Vorgaben gelten; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht (Z.394, AC-23 Z.497, AC-50 Z.549; ADR-0004 Abschnitte 5 und 6). | Data |

### Nachweis (`nachweis.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-nachweis-001 (provisional) | NW | Bei Annahme jedes Spielerkommandos mit ID ≠ 0 entsteht ein Eintrag (ID, Art, Ziel, alt/neu, gezahlter Betrag bei Kauf, `t_i`, `erl_ti`); KI-Kommandos und ID 0 nie. Den gezahlten Betrag übernimmt der Nachweis bei der Annahme aus dem Kommando, nicht aus dem Hauptbuch (Z.55, AC-29 Z.668, AC-31 Z.670, AC-49 Z.695; ADR-0006). Der Annahme-Pfad muss diese Daten liefern. | Core |
| TR-nachweis-002 (provisional) | NW | Je Fenster ein Kontrollverlauf je Eingriff in zwei getrennten Kontingenten (`eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2), Plätze in Log-Reihenfolge, plus ab k ≥ 2 ein Verlauf „ohne alle“: höchstens 6 Verläufe je Fenster (Z.40; Kern Z.69, Z.506; AC-75 Z.684). | Core |
| TR-nachweis-003 (provisional) | NW | Fünf Messwerte je Verlauf am Zwischenstand `t_z` und am Fensterende `t_ende` sekundengenau lesbar (kumulierte Erlöse, TEU, Betrieb inkl. laufender Periode; `wartezeit_kai_s`; Bestand `fracht_wartend_teu`), nur Besitzer 1 (Z.44–50, Formel Z.103, AC-4/5 Z.587–588). | Data |
| TR-nachweis-004 (provisional) | NW | Der Hauptwert wird am Fensterende gesichert (Zielzeit des Öffnens, Grenze `fenster_max_s` oder vor einem neuen Eingriff), auch mitten im Nachholen; ein zweites Öffnen ändert ihn nicht (Z.250, AC-55 Z.701; Kern Z.68, AC-70 Z.638). | Core |
| TR-nachweis-005 (provisional) | NW | Die Ergebnisse eines Fensters werden atomar sichtbar, erst wenn alle Verläufe fertig oder endgültig „nicht ermittelt“ sind (Z.56, AC-33 Z.672). | Core |
| TR-nachweis-006 (provisional) | NW | Zustandsautomat je Eintrag Offen → Wartet → Wird gerechnet → Bereit → Gesehen → Im Logbuch → Verworfen; „Wird gerechnet“ übersteht Neuladen (Z.70–81, AC-38 Z.677, AC-53 Z.699). | Save/Load |
| TR-nachweis-007 (provisional) | NW | Kontrollverläufe rechnen nacheinander, nie parallel, das älteste Fenster zuerst. Fällige Aufträge rechnen im Nachholen im Nachweis-Vorlauf (Anteil `vorlauf_anteil` des Budgets, je Öffnen höchstens `nachweis_vorlauf_us`), der Rest neben Live, neben einer laufenden Prognose mit mindestens `kontroll_anteil_min` des Restbudgets. Bei `gedrosselt` ruhen sie ohne Versuchsverbrauch. Ein noch rechnendes Fenster rechnet im neuen Besuch zuerst weiter, während der neue Besuch ein neues Fenster öffnet (Z.75–76, Z.250, Z.252, AC-54 Z.700, AC-55 Z.701; Kern Regel 25, Z.426; ADR-0001 Entscheidung 3, ADR-0006). | Core |
| TR-nachweis-008 (provisional) | NW | Nach Tab-Schließen startet ein Verlauf neu ab seinem Zwischenstand, höchstens `kontroll_versuche_max` (3) Mal, danach „Versuche erschöpft“ (Z.254, AC-53; Kern Z.400). Zwischenstände und Versuchszähler müssen persistiert sein. | Save/Load |
| TR-nachweis-009 (provisional) | NW | „Nicht ermittelt“ mit genau fünf Gründen (Grenze, Zwischenstand fehlt inkl. Verdrängung durch einen dritten Zwischenstand über `zwischenstand_max`, Versuche erschöpft, Regeln geändert, Wert ungültig); nie geschätzt (Z.61, AC-36 Z.675). | Core |
| TR-nachweis-010 (provisional) | NW | Persistenz der Einträge in `verwaltung`, außerhalb der Prüfsumme; `nachweis_fenster_max` 21 Fenster, ≤ 1 536 Byte je Fenster (≈ 32 KB) (Z.303, Z.308, AC-37 Z.676, AC-52 Z.698). | Save/Load |
| TR-nachweis-011 (provisional) | NW | Determinismus: nur Ganzzahl, 0 Fließkomma-Typen und -Literale im Quelltext (Architektur-Scan); Schwellen beim Fertigstellen festgeschrieben (AC-48 Z.691, AC-45 Z.688). | Core |
| TR-nachweis-012 (provisional) | NW | Lesesicht für Karte, Rückkehr-Ansicht, Logbuch und Test-Messung: Fenster nach Beginn, Einträge in Log-Reihenfolge, Zustand, Stufe, Satz, Betrag, Vergleich, Bahn/Kerbe, „aufgelöst“ (Z.93–94, Z.465–468, AC-66/67 Z.723–724). Muss nach dem Laden ohne Rechnung verfügbar sein (AC-71). | UI |
| TR-nachweis-013 (provisional) | NW | Rendering-Budget der Schließ-Folge: Halten 400 ms, Versatz 150 ms je Bahn, ab Schritt 2 ≤ 1 000 ms (1 Fenster) bzw. ≤ 1 600 ms (2 Fenster), ab dem 3. Fenster 0 ms; Nachweislinie spätestens 3 000 ms nach Ende des Zeitraffers im Bild (Z.372–374, AC-71 Z.727, AC-74 Z.729). | Rendering |
| TR-nachweis-014 (provisional) | NW | Nachweis-Stellschrauben stehen in einer Klasse-B-Datei außerhalb der Regeldaten-Version; eine Änderung verwirft keine Zwischenstände (Z.303, AC-59 Z.705). | Data |
| TR-nachweis-015 (provisional) | NW | Beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID und rechnet `sp` neu aus `delta` und `erl(Basis)`; fehlt der Messpunkt → „ohne Prognose“ (Z.55, AC-18 Z.648, AC-32 Z.671). | Data |
| TR-nachweis-016 (provisional) | NW | Verdrängung: Es gibt höchstens `zwischenstand_max` (2) Zwischenstände. Legt ein Eingriff einen dritten an, verdrängt er den des ältesten Fensters; alle offenen Aufträge dieses Fensters werden „nicht ermittelt (Zwischenstand fehlt)“, fertige behalten ihr Ergebnis, und das Fenster wird atomar freigegeben. Der neue Eingriff wird normal angenommen, das Planen nie gesperrt (Z.252–254, AC-54 Z.700, AC-76 Z.708; ADR-0006, ADR-0001 Entscheidung 3). | Core |
| TR-nachweis-017 (provisional) | NW | Der Kern bietet die Lesesicht `verdraengt_bei_naechstem_eingriff` mit dem betroffenen Fenster; die Entscheidungs-Oberfläche zeigt damit vor dem Bestätigen den Hinweis „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ Der Hinweis sperrt nichts und kostet keinen Tipp; im Sheet mit Primärknopf steht er als unterste Lesezeile des Kopfs über `daumen_oben`, im Bestätigungsstreifen als Zeile seines Texts (Entscheidung des Nutzers nach Mockup, 2026-12-06; EO Regel 10 L76). Bei nur einem offenen Fenster meldet die Lesesicht nichts (Z.508, AC-77 Z.709; ADR-0001, ADR-0006). | UI |

### Investitionen und Netzstile (`investitionen-und-netzstile.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-investitionen-001 (provisional) | IN | Vier Kaufkommandos (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`) über die gemeinsame Kommandoschnittstelle, gleich für Spieler und KI (Z.33, Tabelle Z.73–79). | Core |
| TR-investitionen-002 (provisional) | IN | Prüfreihenfolge Nutzdaten → Zielsystem → `kauf_pruefen`, erster Grund gilt; Ausnahme `kai_kaufen` (`hafen_unbekannt` zuerst); bei `linie_kaufen` und `kai_kaufen` steht `preis_abweichend` zwischen den Gründen des Zielsystems und denen von `kauf_pruefen`; über `kommando_pruefen` einzeln aufrufbar (Z.34, Z.76–77). Der Kern muss die Prüfung an das besitzende System delegieren, das Teilprüfungen anderer Systeme verkettet. | Core |
| TR-investitionen-003 (provisional) | IN | Wirkung wiederholt die ganze Prüfung; Buchung (`kauf_buchen`) und Teilwirkung des Zielsystems atomar im selben Schritt; Scheitern: Spieler im Hauptverlauf E+1, KI ohne E; im Kontrollverlauf Ablehnung schon in der Prüfung ohne E (Z.35, Z.250, AC-33 Z.538). | Core |
| TR-investitionen-004 (provisional) | IN | KI-Kommandos sind direkt nach der Prüfung angenommen, wirken aber erst am Ende der Sekunde; höchstens ein Kaufkommando je KI-Besitzer und Sekunde (Z.33, AC-10 Z.468; Kern Z.58). Der Kern braucht eine Kommando-Warteschlange je Sekunde mit Anwendung nach den Ereignissen. | Core |
| TR-investitionen-005 (provisional) | IN | Die Prüfung merkt die `quelle` neuer Stammobjekte vor und schreibt sie in die Nutzdaten (Spieler Bereich 0, KI Bereich 1) (Z.36, AC-11 Z.469; Kern Z.64). | Core |
| TR-investitionen-006 (provisional) | IN | Eingriffs-IDs: `linie_kaufen`, `kai_kaufen`, `linie_aufloesen` ja (Kontingent `investitionen_nachweis_max`), `schiff_kaufen`, `region_erschliessen` ID 0. Die ID steht nur in Kommando, Log und Nachweis-Eintrag; Kaufzeile und neue Linie speichern sie nicht (Z.42–43, AC-14 Z.475; ADR-0001 Entscheidung 5). | Core |
| TR-investitionen-007 (provisional) | IN | **Entfallen (dff2672):** Tag-Listen, `tags_je_objekt_max`, `tags_gekappt` und `eingriff_anlegen` gibt es im MVP nicht mehr (Z.42, AC-14 Z.475; ADR-0001 Entscheidung 5); wo die IDs stehen, sagt jetzt TR-investitionen-006. Bisheriger Text: Tags: Die Kaufzeile trägt die IDs als Tag-Liste (sortiert, ≤ `tags_je_objekt_max` 4, sonst `tags_gekappt`); die neue Linie hat `eingriff_anlegen` = ID und Tag-Liste [ID] (Z.42, AC-14 Z.475). | Core |
| TR-investitionen-008 (provisional) | IN | `kauf_vorpruefen(besitzer, kommando)` als eigene Vorprüfung (erschlossen) außerhalb der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf laufen, auch wenn dort eine Erschließung fehlt (Z.49). | Core |
| TR-investitionen-009 (provisional) | IN | Zustand `investitionen` v1 (sortierte Regionslisten je Besitzer), in der Prüfsumme (Z.68). | Save/Load |
| TR-investitionen-010 (provisional) | IN | Startzustand je Besitzer ohne Kommando-Log in Bereich 1 und in fester Reihenfolge (Linie, dann Schiff, dann Zuteilung), nach `identitaet` (Z.59; Kern Z.83). | Core |
| TR-investitionen-011 (provisional) | IN | Lesesicht je Besitzer: Regionen, `erschlossen(hafen)`, Preise, Deckung durch die Kasse, Stilmaß (Stilmaß nicht in der Prüfsumme) (Z.64, Z.69). | UI |
| TR-investitionen-012 (provisional) | IN | Determinismus: 0 Zufall, 0 Ereignisse; live, in einem Stück nachgeholt und nach Speichern/Laden bitgleiche P, Log und `investitionen` (AC-34 Z.539). Spielerkäufe nur in Live, Knöpfe sonst gesperrt (Z.236, AC-36 Z.547). | Core |
| TR-investitionen-013 (provisional) | IN | Preise und Grenzen in Regeldaten Klasse A, `kaufpreis` aus den Weltdaten; Ladeprüfung inkl. Kreuzprüfungen, Smoke-Check bricht den Bau ab (Z.110, AC-35 Z.543). | Data |
| TR-investitionen-014 (provisional) | IN | `linie_kaufen` und `kai_kaufen` tragen den Kaufpreis in den Nutzdaten. Prüfung und wiederholte Prüfung in der Wirkung vergleichen ihn mit `kaufpreis_von(linie)` bzw. `kaufpreis_von(kai, hafen, zahl)`; bei Abweichung lautet die Ablehnung `preis_abweichend`. So bucht ein Kommando aus dem Journal nach einem Regeldatenwechsel nie einen anderen Preis, als der Nachweis aus dem Kommando abgelegt hat (Z.76–77; AC-27 Z.517 und Z.522; UI Requirements Z.365; Nachweis Z.55). `schiff_kaufen` und `region_erschliessen` brauchen den Preis nicht in den Nutzdaten. | Core |

### KI-Reederei (`ki-reederei.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-ki-001 (provisional) | KI | Besitzer 2 im MVP, Besitzer 2–4 in Stufe 1; Konto und Startzustand bei der Weltanlage (Z.31–32). | Core |
| TR-ki-002 (provisional) | KI | Eigenes Ereignis `ki_zug` mit Ereignisart-ID 30 und Phase 60 (nach Stichtag 50, vor Kommandos 255), Quelle = `quelle` des KI-Kontos (für Besitzer 2: 2 · 2^23 + (2^23 − 1) = 25 165 823), Takt `ki_takt_s` 3 600 s, erster Zug auf der nächsten vollen Stunde (Z.36, Formel Z.105–119, Z.444). OQ 1 ist durch ADR-0005 beantwortet (Z.552). | Core |
| TR-ki-003 (provisional) | KI | Der Zug läuft in Nachholen, Live, jedem Fork und jedem Kontrollverlauf; in Forks und Kontrollverläufen werden KI-Kommandos neu berechnet, nicht aus dem Log gelesen (Z.36, Z.69, Z.330; Kern Z.68). | Core |
| TR-ki-004 (provisional) | KI | Höchstens ein Kommando je Zug mit Eingriffs-ID 0, ohne Tag-Liste; je Zug ≤ 8 `kommando_pruefen` und ≤ 4 `kauf_vorpruefen` (Z.37–38, AC-41 Z.528, AC-44 Z.535). | Core |
| TR-ki-005 (provisional) | KI | Kein Zufall, nur Ganzzahl; gleicher Zustand → gleiches Kommando, auch im Prognose-Fork (Z.66–69, AC-30 Z.514, AC-34 Z.518). | Core |
| TR-ki-006 (provisional) | KI | KI-Kommandos werden ohne Journal direkt nach der Prüfung angenommen, stehen im Log vor Spielerkommandos derselben Sekunde und wirken am Sekundenende mit erneuter Prüfung ohne Fehlerzähler (Z.70; Kern Z.56, Z.58). | Core |
| TR-ki-007 (provisional) | KI | Zustand `ki` v1 nur `grundsatz_seit` je Besitzer, in der Prüfsumme; fehlender Schlüssel → Migration auf Startzustand, nie nachträgliche KI (Z.71, Z.309, AC-43 Z.530). | Save/Load |
| TR-ki-008 (provisional) | KI | Pro Zug Lesezugriff auf Lesesichten von Liniennetz, Schiffe, Fracht (Welt-Ladung je Hafenpaar), Engpass, Wirtschaft, Investitionen und `identitaet_lesen()` (nur `heimatregion` von Besitzer 1); nie Brennpunkte, Prognose, Nachweis, Ereignis-Lesesicht oder Anwesenheit (Z.62, Z.86–96, AC-42 Z.529). | Data |
| TR-ki-009 (provisional) | KI | Budget `ki_zug_us`: Planwert ≤ 380 µs (p99) auf dem Referenzgerät, Summe 72 960 µs für 8 Tage Nachholen (9 ‰); ein p99 zwischen 380 µs und `c_max_us` ist im Messbau eine Warnung, ein Zug über `c_max_us` lässt den Messbau durchfallen und ist ein Befund für `technical-director`. Die KI teilt ihren Zug nicht und verteilt ihre Arbeit über `ki_takt_s` (Z.269, Z.279–284, AC-45 Z.536, Z.560; ADR-0005). | Platform/Web |
| TR-ki-010 (provisional) | KI | Regeldaten Klasse A (alle Verhaltenswerte), nur `ki_zug_us` und `ki_name` Klasse B; Ladeprüfung Heimathafen/Ersatzhafen (Z.101, Z.306–308, Z.414, AC-6 Z.463). Eigener Abschnitt Tuning Knobs fehlt, Werte stehen in den Formulas. | Data |
| TR-ki-011 (provisional) | KI | `linie_kaufen` und `region_erschliessen` der KI erscheinen im Ereignisstrom für das Logbuch (Z.364, AC-48 Z.542). | UI |

### Ereignisse (klein) (`ereignisse.md`)

| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-ereignisse-001 (provisional) | EV | Ein Stammobjekt „Weltplan“ (Besitzer 0, Bereich 1) nach den Häfen; seine `quelle` ist Quelle aller Ereignisse und Ziehungen des Systems (Z.25). | Core |
| TR-ereignisse-002 (provisional) | EV | Drei Ereignisarten `ereignis_planen` (Phase 3), `ereignis_beginn`, `ereignis_ende` (Phase 4), Phasen aus der Regeldatei; Ereignisse tragen keine Tag-Liste (Z.26, AC-9 Z.359). | Core |
| TR-ereignisse-003 (provisional) | EV | Fünf Ziehungen je Planung über `zufall_wert`/`zufall_bereich` mit Index `8·k + i`, streng steigend je Quelle und Ereignisart; Ziehungen laufen auch ohne freien Hafen (Z.27, Formel Z.70–84). | Core |
| TR-ereignisse-004 (provisional) | EV | Unabhängig von Spieler- und KI-Kommandos: Kontrollverläufe (Welt-Seed) sehen dieselben Ereignisse; einzige Ausnahme ist eine Verschiebung durch `ereignisse_je_sekunde_max` (Z.34, Z.208, Z.215, AC-25 Z.409). | Core |
| TR-ereignisse-005 (provisional) | EV | `vorlauf_s` (176 400, Klasse A) > `horizont_s` (172 800, Klasse B) als Querprüfung von Klasse A gegen Klasse B (INV-2): Verletzt `vorlauf_s` sie schon gegen die Vorgabe von `horizont_s`, sind die Regeldaten ungültig und das Spiel startet nicht; verletzt erst die aktive Klasse-B-Datei sie, wird diese ganz abgelehnt, die Vorgaben gelten, ein Protokolleintrag entsteht und das Spiel startet. Ein Prognose-Fork zieht nur Ereignisse jenseits seines Horizonts (Z.30, Z.186, Z.188–195, AC-26 Z.410; ADR-0004 Abschnitte 5 und 6). | Data |
| TR-ereignisse-006 (provisional) | EV | Beginn ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)` bei Fracht und Nachfrage; Ablehnung → sofort Beendet, eigener Fehlerzähler +1 (Z.31, Z.210). | Core |
| TR-ereignisse-007 (provisional) | EV | Zustand `ereignisse` v1 (Weltplan-`quelle`, k, nächste Planung, Ereignisliste, eigener Fehlerzähler F), in der Prüfsumme; Aufräumen nur in `ereignis_planen` (Z.32, Z.36, AC-28 Z.412). | Save/Load |
| TR-ereignisse-008 (provisional) | EV | Lesesicht (Angekündigt, Aktiv, Beendet bis `nachlauf_s`) auch im Fork; die KI liest sie nicht (Z.37). | UI |
| TR-ereignisse-009 (provisional) | EV | Alle drei Ereignisarten im Ereignisstrom für Zeitraffer und Logbuch (Z.38, Z.247). | Core |
| TR-ereignisse-010 (provisional) | EV | Kosten etwa 3 Kern-Ereignisse und 15 Ziehungen je Spieltag, vernachlässigbar gegen 26 000 Ereignisse je Tag (Z.197). | Platform/Web |
| TR-ereignisse-011 (provisional) | EV | Test-Seams im Kern: `ereignisse_setzen(...)`, Lesezugriff auf k, F und den Terminkalender, Schalter „`ereignis_planen` aus“ nur im Test-Fork, einstellbare Höchstzahl je Sekunde (Z.321, AC-26, AC-30). | Core |
| TR-ereignisse-012 (provisional) | EV | Nachholen in einem Aufruf ergibt dieselbe P, denselben Abschnitt und denselben Ereignisstrom wie Sekunde-für-Sekunde-Rechnen; Laden in frische Instanz identisch (AC-18 Z.368, AC-27 Z.411, AC-28 Z.412). | Save/Load |

---


### Widersprüche und offene Punkte (Entscheiden)

> Stand 2026-11-23, nicht nachgepflegt. Den aktuellen Stand je Punkt führt `docs/architecture/architecture-review-2026-12-06.md`, Abschnitt „Stand der Baseline-Widersprüche“.

**W1 (zentral): Kontrollverläufe nur neben Live gegen Erwartungen an den Zeitpunkt des Nachweises.**
Kern Z.97: „Forks und Kontrollverläufe laufen nur neben Live.“ Kern Regel 25 (Z.82) sagt dasselbe („neben Live“), nennt in der Rangfolge aber nur „Live-Ereignisse → Prognose → Kontrollverläufe“ und lässt offen, ob Nachholscheiben mitzählen. Kern Z.498 sagt, die Verläufe „verzögern das Öffnen nicht, nur das Erscheinen des Nachweises“; Z.422 sagt, der älteste Auftrag „setzt beim nächsten Besuch fort“.
Folge: Ein Fenster, das während einer langen Abwesenheit (NW Z.250, AC-55) oder durch das Öffnen selbst endet, startet seine Verläufe erst nach dem Nachholen. Sein Nachweis erscheint also mitten im Besuch (Zustand Bereit → Gesehen bei freier Karte, NW Z.77), nie im Drei-Sekunden-Blick. AC-71 bleibt erfüllbar, weil es ein schon bereites Fenster voraussetzt. Entscheidung für die Architektur: (a) bei Z.97 bleiben und den späten Nachweis als Verhalten festschreiben, oder (b) Kontrollverläufe auch in Nachholscheiben zulassen (Änderung von Kern Z.97, Freigabe nötig). Größenordnung bei (a): 6 Verläufe über 8 h Fenster mit Spike-Dichte ≈ 0,8 s Wand; über 48 h mit Platzhalterdichte ≈ 23 s Wand, länger bei laufender Prognose.

**W2: Fortsetzen oder Neustart nach Besuchsende?**
Kern Z.422 „setzt beim nächsten Besuch fort“ gegen Kern Z.398 und NW Z.253: Nach Tab-Schließen beginnt der Verlauf neu ab dem Zwischenstand und verbraucht einen Versuch. Nur das Verstecken (Pausiert) behält den Fortschritt im Speicher (Kern Z.394). Auf iPhone Safari werden versteckte Tabs häufig verworfen; drei kurze Besuche, in denen ein Verlauf nicht fertig wird, ergeben „Versuche erschöpft“. Offen: ob Fortschritt eines Kontrollverlaufs checkpointbar ist (Scheibengrenze speichern) und ob ein normales Besuchsende als Versuch zählt.

**W3: Kosten je Kontrollverlauf im Kern dreifach verschieden.**
Kern Z.476: „die zwei Verläufe mehr kosten hochgerechnet rund 840 ms über 48 Stunden“ (≈ 420 ms je Verlauf, Spike-Dichte `q_ns` 2 407). Kern Z.498: „6 Verläufe … je 2 Sekunden und 3 Versuchen ergeben im schlimmsten Fall 72 Sekunden“ (Platzhalter `q_ns` 11 574, CPU). Kern Z.477 / AC-54 Z.652: gemessen 1 683 ms über 48 h mit 3 Eingriffen und künstlichen Ereignissen. KI Z.281 rechnet 1 999 987 µs je Fork oder Verlauf. Für die Architektur je Budget eine Einheit (CPU/Wand) und eine Grundlage (Platzhalter/Spike/Messung) festlegen.

**W4: Unteilbarer KI-Zug gegen Scheibengrenze.**
Kern Z.485: `c_max_us` 2 000 µs, eine Scheibe dauert höchstens Budget + `c_max_us` (Kern AC-52 Z.649, Z.511). KI Z.284: erst über 3 800 µs je Zug ist es ein Befund. Ein `ki_zug` ist ein Ereignis; ein Zug zwischen 2 000 und 3 800 µs bricht die Scheibengarantie des Kerns, bevor die KI-Schwelle anschlägt. Schwellen angleichen (KI-Befund ≤ `c_max_us`) oder den Zug teilbar machen.

**W5: Erstanzeige der Prognose bei laufenden Abschlüssen.**
PG Regel 11 (Z.57) und AC-47 (Z.543): Laufende Abschlüsse rechnen vor dem sichtbaren Lauf, „jeder Abschluss ist vor der ersten Stufe des sichtbaren Laufs am Horizont“, je bis 7,7 s. Das 100-ms-Ziel gilt nur „ohne laufende Abschlüsse“. Mit 3 Abschlüssen steht „wird gerechnet“ bis etwa 20 s. Dazu BM Z.322: „unter 100 ms auf günstigem Gerät“, während PG und Kern das Referenzgerät iPhone 18 Pro nennen (Kern Z.646). Scheduler-Schnittstelle offen (PG OQ 8 Z.590).

**W6: Speicher für Zustandskopien nicht beziffert.**
PG OQ 14 (Z.596) zählt nur 4 + 2 · `abschluesse_max` = 10 Fork-Kopien. Dazu kommen: der Live-Zustand, 2 persistierte Zwischenstände (Kern Z.83, Z.473), Arbeitskopien der Kontrollverläufe (bis 6 je Fenster; der Kern sagt nicht, ob sie parallel oder nacheinander laufen) und der Puffer des Ereignisstroms (`puffer_max` 65 536, Kern Z.486). Zwischenstände liegen in beiden abwechselnden Spielstandplätzen. Größe je Kopie und Heap-Grenze von iPhone Safari offen. Betrifft Save/Load (IndexedDB-Größe, Schreibdauer der Spielstandplätze, Wiedergabezeit beim Laden, weil ein fehlender Zwischenstand aus der Marke `zwischenstand_hier` neu entsteht, Kern Z.68, AC-72 Z.631; das Journal trägt nur die Marke, die 2-s-Frist `journal_frist_ms` ist davon nicht betroffen) und Platform/Web.

**W7: Verhalten bei Live → Nachholen wegen Rückstand.**
Kern Z.92: Live wechselt nach Nachholen, wenn der Rückstand > `live_rueckstand_max_s` (5 s) ist. PG Regel 10 (Z.56) verwirft Forks nur bei Pausiert; der Zustand Wartet (Z.81) gilt nur für Läufe ohne Forks. Unklar, ob laufende Forks, Abschlüsse und Kontrollverläufe in diesem Fall anhalten oder verworfen werden. Der Scheduler braucht eine Regel.

**W8: Klasse der Brennpunkt-Stellschrauben.**
BM Z.308: alle Stellschrauben Klasse A, „weil die KI-Reederei die Lesesicht nutzen und damit Kommandos auslösen kann“. KI Z.62, Z.105 und Z.360 sowie BM Z.264 und Z.288: Die KI nutzt die Lesesicht nicht. Als Klasse A verwirft eine Änderung von `brennpunkt_max` unnötig Zwischenstände (Kern Z.406). Vorschlag für die Architektur: Klasse B; GDD-Nachzug mit Freigabe.

**W9: Kreuzprüfungen über Datenklassen hinweg.**
EV Ladeprüfung 1 (Z.188–189): `vorlauf_s` (Regeldatei, Klasse A) > `horizont_s`. Kern Z.488: `horizont_s` ist Klasse B und muss gleich `fenster_max_s` (Klasse B, Z.477) bleiben (PG Z.394). PG: `abschluesse_max` ≥ `eingriffe_nachweis_max` (Klasse B, Kern Z.475). Eine Änderung in einer Klasse-B-Datei kann eine Invariante der Klasse A brechen, ohne dass die Regeldaten-Version steigt. Der Lader muss beide Dateien gemeinsam prüfen; offen, was dann gilt (Laden scheitert oder B-Datei wird abgewiesen). Ebenso NW OQ 15 (Z.757): ungültige Nachweis-Datendatei. PG nennt die Klasse seiner Stellschrauben nicht ausdrücklich (Z.366ff).

**W10: Eigener Fehlerzähler der Ereignisse gegen den Kern-Fehlerzähler.**
Kern Regel 7 (Z.49) und Z.426: ein Fehlerzähler im Zustand, jeder Wert über 0 lässt Golden-Run und CI scheitern. EV Z.31, Z.36, Z.205, Z.210: ein eigener Zähler F im Abschnitt `ereignisse`. Offen: Zählt F zusätzlich in E, und prüft die CI auch F?

**W11: Kern-Schnittstellentabelle unvollständig (Kern Z.446–456).**
- Z.446 (Zeile mit Ereignisse) nennt „Zeit, Terminkalender, Zufall, Eingriffs-IDs, Besitzer, Snapshot“. Ereignisse nutzt zusätzlich Fork, Ereignisstrom, Nachholen, `zufall_bereich`, `ab_div` und Test-Seams (EV Z.235, Z.321). Investitionen nutzt zusätzlich die `quelle`-Vormerkung und den Startzustand in Bereich 1 (IN Z.271).
- Z.448 (KI) nennt nur „Kommando-Schnittstelle, Besitzer, Snapshot“. Die KI plant aber das Ereignis `ki_zug` (Terminkalender, Ereignisart, Phase 60) und hat den Zustandsschlüssel `ki` (KI Z.36, Z.71, Z.341). Die Ereignisart-ID von `ki_zug` und die `quelle` des KI-Kontos sind offen (KI OQ 1 Z.552). Die Architektur braucht eine Registry der Ereignisart-IDs (65535 ist für `ART_PROGNOSE_SEED` reserviert).
- Z.449 (Prognose) nennt nur „Fork, auf Wunsch mit Ersatz-Seed“. Die Prognose braucht dazu Scheibenbudget, Signal Pausiert bzw. den Zustandswechsel und den Verwaltungsabschnitt `prognose` (PG Z.343).
- Z.450 (Nachweis) nennt `verwaltung` und den Zwischenstand nicht, obwohl NW Z.277 beides verlangt.
- Z.456 ist nur die Zeile „Gemeinsame Welt (Full Vision) | geteilte Welt, Besitzer | offen“. Keine MVP-Wirkung über die Bitbreite des Besitzers (0–255) hinaus. KI Z.361 nennt eine harte Abhängigkeit „KI-Besitzer neben menschlichen Spielern“. Da die KI die Besitzer 2–4 fest belegt (KI Z.31), muss die Besitzer-Vergabe für spätere menschliche Spieler das berücksichtigen.

**W12: Preis je Kauf für die Nachweiskarte.**
NW Regel 6 (Z.55) und OQ 8 (Z.741): Der gezahlte Betrag muss je Eingriff lesbar sein. Das Hauptbuch fasst alle Käufe einer Periode in einer Zeile `kauf` zusammen, mit höchstens 4 Tags (IN AC-14 Z.474, IN OQ Z.551). Das Annahme-Ergebnis des Kerns (oder ein Ereignis an den Nachweis) muss den Preis mitliefern.

**W13: Messung des Kaufpreises im Kontrollverlauf.**
IN Z.249: „Das Ergebnis des Kaufs enthält also seinen Preis.“ NW Regel 3 (Z.45) und Z.262: Der Preis zählt nicht zum Messwert und steht nur als „Einmalig gezahlt“. IN verweist selbst auf den Nachweis. Keine Architektur-Folge außer: Der Preis wirkt im Kontrollverlauf über die Kasse (spätere Käufe können dort scheitern, NW Z.266).

**W14 (kein Widerspruch, nur Schnittstelle):** BM zählt Maßnahmen „im laufenden Fenster“ (Z.34, Z.259) aus dem „Log des laufenden Besuchs“ (Z.96). Das ist exakt, weil ein neuer Eingriff in einem späteren Besuch ein offenes Fenster sofort schließt (Kern Z.68; BM Z.259). Der Kern muss dafür die Besuchsgrenze liefern.

**W15: Persistenz der Kontrollaufträge gegen Prüfsumme und Regeldatenwechsel.**
Kern Z.406: Bei neuen Regeldaten werden Zwischenstände und offene Verläufe verworfen. Ein Deploy mit neuer Regeldaten-Version macht so alle offenen Nachweise „nicht ermittelt (Regeländerung)“. Für die Architektur: Release-Taktung und Klasse-A-/B-Trennung bewusst halten (siehe W8, W9).

## Teil C: Anzeige und Rand (Karte, Zeitraffer, Entscheidungs-Oberfläche, Identität, Einstieg, Test-Messung)

Kürzel: KN = `karte-und-netzdarstellung.md`, ZR = `zeitraffer-rueckkehr-logbuch.md`, EO = `entscheidungs-oberflaeche.md`, RI = `reederei-identitaet.md`, EI = `einstieg.md`, TM = `test-messung.md`, SK = `simulationskern.md` (nur zum Abgleich gelesen).


| Req ID | GDD | Requirement | Domain |
| ---- | ---- | ---- | ---- |
| TR-karte-001 (provisional) | KN L30, AC-12 L540 | Die Karte liest nur Lesesichten von Weltdaten, Liniennetz, Schiffe, Engpass, Fracht, Brennpunkte, Prognose, Nachweis, Ereignisse und Identität. Sie schreibt nie, sendet kein Kommando und ändert die Prüfsumme nicht. Test: 1000 Bilder plus Tipps ergeben ein leeres Kommando-Log. | Core |
| TR-karte-002 (provisional) | KN L31, AC-13 L541 | Ein Bild, ein Snapshot: Alle Ebenen eines Bildes tragen dieselbe Snapshot-Kennung. Nur fahrende Rümpfe werden zwischen zwei Snapshots interpoliert (`rumpf_ort`, Bogenlänge, L64). | Core |
| TR-karte-003 (provisional) | KN L80, `bildrate` L264–278, AC-8 L536, AC-33 L573 | Render-on-Demand: Neu gezeichnet wird nur bei neuem Snapshot, Übergang oder Ziehen. Im Leerlauf gilt `welle_fps` 10 bei eigenem fahrendem Rumpf im Bild, sonst `rumpf_fps` 1, ohne Bewegung 0. Am Gerät: 10 ± 1 Bilder/s, ohne eigenen Rumpf ≤ 1. | Rendering |
| TR-karte-004 (provisional) | KN L75, L340, AC-11 L539 | Touch: Nur der erste Finger zählt. Seine Touch-ID wird beim Aufsetzen gemerkt, denn iOS liefert IDs ≠ 0. Ein Tipp liegt unter 12 dp und 500 ms. Ziehen geht nur in der Nahsicht, 1:1 ohne Nachlauf. Pinch, Doppeltipp und Langdruck sind ohne Wirkung. Gesperrte Ränder: 20 dp seitlich, 24 dp plus Safe Area oben. | Input |
| TR-karte-005 (provisional) | KN L340, L494, AC-35 L575, OQ-4 L595 | Im Web-Export sind Browser-Zoom, Doppeltipp-Zoom, Pull-to-Refresh und Zurück-Wischen technisch gesperrt. Die Seite zoomt nicht und lädt nicht neu. Ein ADR ist vor `/create-epics` gefordert. | Platform/Web |
| TR-karte-006 (provisional) | KN L66, L396, L414, AC-14 L542, AC-34 L574, AC-44 L584, OQ-1 L592 | Die Platzwahl (12 Sektoren je Hafen, Dichte-Stufe) läuft nur bei geänderter Geometrie, nie je Bild und nie beim Ziehen. Ein Lauf darf über mehrere Bilder gehen: Je Bild rechnet die Karte ganze Häfen, bis `platzwahl_bild_us` (Klasse B, Platzhalter 4 000 µs) verbraucht ist, meldet jeden Schritt im Bild davor beim Host an, und der Host kürzt die Rechenscheibe des Kerns um denselben Betrag, nie unter `budget_min_us`. Bis zum Ende zeichnet sie den alten Snapshot mit der alten Platzwahl; das Ergebnis gleicht einem Lauf am Stück. Die Summe ≤ 16 ms je Lauf ist geschätzt und wird beim Bau der Karte gemessen (ADR-0003, ADR-0007 Abschnitt 6). | Rendering |
| TR-karte-007 (provisional) | KN AC-33 L573, AC-34 L574, AC-39 L579 | Bildrate: Beim Ziehen in der Nahsicht ≥ 55 FPS, höchstens ein Bild Versatz zum Finger. Die Treffer-Meldung an 17 steht im selben Bild wie das Ende des Tipps. Referenz: iPhone 18 Pro im Safari-Tab. | Rendering |
| TR-karte-008 (provisional) | KN L125–127, L487–489 | Schnittstellen: Ruf-Eingänge Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Sheet-Oberkante (von 17), Lauf, `t_lauf`, Ende und Halbblatt-Oberkante (von 16), Einstieg und Welt (von 19). Ausgänge: Treffer (Art, Kennung, Bildpunkt), Ausschnitt-Zustand, Element-Rechtecke in Bildschirm-dp (auch für Rumpf und Frachtpunkte), „Tipp im Lauf“, „Ende der Einsetz-Folge“. | UI |
| TR-karte-009 (provisional) | KN L333, AC-21 L552, L140 | Ändern sich Bildmaß, Drehung, Browserleiste oder Safe Area, werden `massstab_ue` und Platzwahl ohne Übergang neu gerechnet. Die Formel braucht `safe_o` und `safe_u` vom Host. | Platform/Web |
| TR-karte-010 (provisional) | KN L320, L350 | Im versteckten Tab zeichnet die Karte nichts. Bei der Rückkehr und bei einem Snapshot, der in der Zeit zurückspringt, erscheint das neue Bild ohne Übergang. | Rendering |
| TR-karte-011 (provisional) | KN L80, L351, AC-24 L558 | Reduzierte Bewegung schaltet die Heckwelle und alle Übergänge ab; es erscheint nur das Schlussbild. Ein Umschalten wirkt sofort beziehungsweise ab dem nächsten Übergang. | UI |
| TR-karte-012 (provisional) | KN L43–62, AC-15 L543 | Feste Ebenenfolge 1 bis 14. Innerhalb einer Ebene ist nach `quelle` sortiert, damit nichts flackert. Die Zeichenliste ist für Tests lesbar. | Rendering |
| TR-zeitraffer-001 (provisional) | ZR L32, L92, AC-1 L407, AC-2 L408 | Ein Lauf beginnt nur auf das Kern-Signal „Öffnen“ (Pause ≥ `besuch_pause_s`), das 16 über `LesesichtPort.kern_status()` liest. Bei einer neuen Welt gibt es keinen Lauf und keine Rückkehr-Ansicht. | Core |
| TR-zeitraffer-002 (provisional) | ZR L20, L37–38, L40, L92, L269, F2 L127–140, AC-6 L412; SK Regel 24 L81, AC-80 L648 | 16 meldet sich über `EreignisstromPort.abonnieren()` als Abnehmer an, meldet `t_lauf` je Bild mit `t_lauf_melden(t_lauf)` und entnimmt Ereignisse im Pull-Verfahren mit `entnehmen(max_n)` je Bild, nicht über ein Signal je Ereignis. Der Kern rechnet dann höchstens eine Scheibe über den zuletzt gemeldeten `t_lauf`; er hängt nicht von 16 ab, jeder Abnehmer kann `t_lauf` melden. Prüfsumme und Zusammenfassungen bleiben gleich (ADR-0007 Abschnitt 3). Der Wert von `max_n` ist offen. | Core |
| TR-zeitraffer-003 (provisional) | ZR F1 L111–123, F6 L195–203, AC-3 L409 | Die Laufdauer `lauf_ms` liegt bei 2000 bis 5000 ms Wanduhr (Art Bible: höchstens 5 s). `zeitraffer_us` = `lauf_ms`·1000 geht an den Kern, 0 heißt Überspringen. | Core |
| TR-zeitraffer-004 (provisional) | ZR F2 L139 | Das Produkt `abw_s · e_ms` braucht 64-Bit-Ganzzahl (bis 4,3·10¹⁰). Alle Formeln nutzen ganzzahlig `rund_div` und `ab_div`. | Core |
| TR-zeitraffer-005 (provisional) | ZR L39, F5 L180–189, AC-7 L413 | Fehlt die Scheibe, hält der Läufer, und nach 600 ms erscheint „Netz holt auf …“. Ab etwa 2,6 Tagen Abwesenheit tritt das auf, bei 100 Tagen sind es rund 187 s Halt. | Core |
| TR-zeitraffer-006 (provisional) | ZR L41, AC-12 L421 | Ein Tipp beendet den Lauf sofort: Abmelden mit `EreignisstromPort.abmelden()`, Puffer leer, Grenze `t_lauf` entfällt, Zustand Aufholen bis Live. | Core |
| TR-zeitraffer-007 (provisional) | ZR L64–70, F7 L209–224, AC-11 L417, AC-38 L459 | Der Spielstand-Abschnitt `logbuch` hält höchstens 128 Zeilen zu 16 B plus 32 B (`gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen`, `kasse_neu_ab`) plus ein Kennzeichen „verworfen“. Er liegt außerhalb der Prüfsumme des Simulationszustands, aber in der Datenprüfsumme des Platzes. Headless gibt es ihn nicht. | Save/Load |
| TR-zeitraffer-008 (provisional) | ZR L64, AC-13 L422 | Die Logbuch-Zeilen kommen aus den Kern-Zusammenfassungen, unabhängig vom Puffer. Zuschauen und Überspringen ergeben ein byte-gleiches `logbuch`. | Data |
| TR-zeitraffer-009 (provisional) | ZR AC-35 L456, OQ-8 L474 | Kein Bild des Laufs dauert länger als 33 ms (14 h Abwesenheit, Referenzgerät). Das Kriterium ist vorläufig bis zum Zeitraffer-Spike; `wand_pct` ist dort zu messen. | Rendering |
| TR-zeitraffer-010 (provisional) | ZR L245–246, AC-22 L434, AC-28 L446 | Sichtbarkeit: Ist der Tab im Lauf kürzer als `besuch_pause_s` versteckt, ruhen Lauf-Uhr und Rechnen. Ist er länger versteckt, beginnt ein neues „Öffnen“ einen neuen Lauf ab `t_lauf`, und `gesehen_bis_s` rückt nicht vor. | Platform/Web |
| TR-zeitraffer-011 (provisional) | ZR L375, OQ-5 L471, AC-15 L424 | Reduzierte Bewegung kommt aus der Systemeinstellung (`prefers-reduced-motion`) oder einer Spiel-Option. Dann gibt es keinen Lauf und keinen Streifen. Ob der Web-Build die Einstellung liest, ist offen. | Platform/Web |
| TR-zeitraffer-012 (provisional) | ZR L372–374, AC-34 L455 | Zugänglichkeit: Der Lauf-Satz wird genau einmal über eine Live-Region (`accessibility_live`, Godot 4.7) angesagt. Leertaste und Escape beenden den Lauf, Escape schließt Halbblatt und Logbuch. | UI |
| TR-oberflaeche-001 (provisional) | EO L19, L145, L353; SK L464 | 17 liest keinen Kernzustand direkt, nur Lesesichten über `LesesichtPort`, dazu den Kern-Status mit Zustand und Grund über `kern_status()`. Kommandos prüft und sendet 17 über `KommandoPort` (`kommando_pruefen`, `kommando_senden`, Antwort); 17 ist die einzige Darstellungskomponente mit Zugriff auf diesen Port (ADR-0001 Entscheidung 2, ADR-0007 Abschnitt 2). | Core |
| TR-oberflaeche-002 (provisional) | EO L75, AC-14 L536 | Jedes Maßnahmen-Feld wird beim Öffnen und bei jedem neuen Snapshot mit `KommandoPort.kommando_pruefen` geprüft, bei unveränderter Snapshot-ID nicht erneut; jeder Kauf mit `kauf_vorpruefen`. Beides wirkt nicht auf den Zustand und vergibt keine Eingriffs-ID (SK Regel 14 L59; ADR-0007 Abschnitt 2). | Core |
| TR-oberflaeche-003 (provisional) | EO L77–81, AC-16 L538, OQ-10 L595 | 17 sendet über `KommandoPort.kommando_senden`; dort vergibt der Kern bei der Annahmeprüfung die Eingriffs-ID. Danach nimmt 17 keine Eingabe an, bis der Kern das Journal bestätigt (IndexedDB `oncomplete`) oder `nicht_gesichert` meldet. Es ist immer nur ein Kommando unterwegs. Nach `sichern_verzug_ms` 100 ms erscheint „Wird gesichert“. | Save/Load |
| TR-oberflaeche-004 (provisional) | EO L82, AC-17 L539 | 17 liest Zustand und Grund des Kerns über `LesesichtPort.kern_status()`, nicht über den Spielstand. Ist der Kern nicht Live, sind alle Primärknöpfe gesperrt („Netz holt auf“), und Ansehen bleibt möglich. Nach der Rückkehr zu Live wird neu geprüft. Meldungen des Spielstands wie „Nicht gesichert“ liest 17 über dessen Lesesicht. | Core |
| TR-oberflaeche-005 (provisional) | EO L87–88, AC-19 L541 | Prognose-Steuerung: 17 liefert Kandidaten (≤ 3) und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“. Ein Lauf wird beim Schließen oder Überdecken verworfen und nur bei geänderter Kandidatenliste neu gestartet. | Core |
| TR-oberflaeche-006 (provisional) | EO L44, L108, AC-11 L533, AC-24 L546 | Der Sheet-Stapel hat höchstens 2 Ebenen und rückt nach. Bei jedem Öffnen, Wechsel, Höhenwechsel und Schließen geht die Oberkante `sheet_oben` an die Karte. | UI |
| TR-oberflaeche-007 (provisional) | EO OQ-1 L586, AC-1 L520 | Der Web-Export muss die Safe-Area-Maße von iOS Safari und der Home-Screen-App liefern (`safe_o`, `safe_u`). Ohne sie stimmen `leiste_gesamt`, `daumen_oben` und `massstab_ue` nicht. Ein ADR ist gefordert. | Platform/Web |
| TR-oberflaeche-008 (provisional) | EO L322, AC-30 L555, OQ-2 L587 | Die Systemgeste Zurück wird abgefangen: in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in Ruhe ohne Wirkung. Die Seite wird nie verlassen oder neu geladen. Ein ADR ist gefordert. | Platform/Web |
| TR-oberflaeche-009 (provisional) | EO L83, AC-18 L540 | Keine Bildschirmtastatur außer bei „Import als Text“. Beträge gehen über Stufen-Chips, Häfen über die Karte (siehe Widerspruch W4). | Input |
| TR-oberflaeche-010 (provisional) | EO L434–435, AC-40 L574 | Eine Wahl ist im nächsten Bild sichtbar (≤ 16 ms bei 60 Hz). Ein Sheet beginnt ≤ 33 ms nach dem Kartentreffer und fährt in 200 ms ein. Der Griff folgt dem Finger 1:1. | Rendering |
| TR-oberflaeche-011 (provisional) | EO L114, AC-26 L548 | Im Querformat liegt ein Vollbild-Hinweis über allem, und es gibt keine Eingabe. Sheets und Wahl bleiben erhalten, die Simulation läuft weiter. | Platform/Web |
| TR-oberflaeche-012 (provisional) | EO L472, L594 (OQ-9) | Alle Texte laufen über Sprachschlüssel der besitzenden Systeme, die eigenen mit Präfix `eo_`. Ob der getrennte Touch-Fokus (Dual-Focus, Godot 4.6) Druckzustand und Wahl wie beschrieben zeigt, ist offen. | UI |
| TR-identitaet-001 (provisional) | RI L49–50; SK Regel 26 L83 | Bei der Anlage einer Welt entsteht als Erstes der Abschnitt `identitaet` (v1: `name`, `hausfarbe`, `heimathafen`), noch vor dem Startzustand von Investitionen. Er ändert sich nie und zählt zur Prüfsumme des Simulationszustands. | Save/Load |
| TR-identitaet-002 (provisional) | RI L51, AC-9 L242 | Die Lesesicht `identitaet_lesen()` liefert `name`, `hausfarbe_schluessel`, `hausfarbe_hex`, `heimathafen`, `heimatregion`. Sie gibt keine veränderbare Referenz heraus. | Data |
| TR-identitaet-003 (provisional) | RI L39, L151, AC-10 L243 | Die Hausfarbe wird als Schlüssel gespeichert. Den Hex-Wert liefern die Darstellungsdaten. Ist der Schlüssel unbekannt, gilt Minze `#40D0B0`, und der Zustand bleibt unverändert. | Data |
| TR-identitaet-004 (provisional) | RI L50, AC-7 L250 | Abschnitt und Lesesicht laufen headless und deterministisch. Zwischenstand, Prognose-Fork und Kontrollverlauf kopieren den Abschnitt byte-gleich. | Core |
| TR-identitaet-005 (provisional) | RI L78, AC-17 L258, OQ-1 L268 | Texteingabe im Godot-Web-Build auf iPhone und Android: Tastatur, Umlaute und das automatische `’` von iOS. Das ist ungeprüft. Der Rückweg ist ein HTML-Eingabefeld über `JavaScriptBridge`. Ein Spike ist vor dem Bau gefordert. | Input |
| TR-identitaet-006 (provisional) | RI L90–98, L108, L122 | Die Namensformeln brauchen Unicode-Kategorien (L*, U+0000 bis U+017F), NFC-Normalisierung und Casefolding. Ob GDScript oder die Engine das liefern, nennt das GDD nicht (siehe O10). | Data |
| TR-identitaet-007 (provisional) | RI L41–45, L140–141, AC-13 L251 | Gründung: Erst die Bestätigung beansprucht eine neue Generation und schreibt den Startzustand in beide Plätze. Ein Doppeltipp ist gesperrt, es entsteht genau eine Welt. Scheitert das Schreiben, gilt der Zustand „Schreiben gescheitert“ bis zum Neuladen. | Save/Load |
| TR-identitaet-008 (provisional) | RI L149–150, AC-11 L244 | Ladeprüfung: Fehlt `identitaet`, ist der Name leer oder länger als 32 Codepunkte, scheitert das Laden. Für `identitaet` gibt es keine Migration. | Save/Load |
| TR-identitaet-009 (provisional) | RI L144, L205 | Bei offener Bildschirmtastatur rückt das Blatt darüber, und „Reederei gründen“ bleibt sichtbar. Dafür braucht es die Tastaturhöhe bzw. das Visual Viewport vom Host. | Platform/Web |
| TR-einstieg-001 (provisional) | EI L32, AC-1 L293 | Der Ladebildschirm steht bis zum Ladeergebnis von Spielstand: statisch, ohne Bewegung, ohne Bedienelement. Eine Ladezeit-Vorgabe fehlt (siehe O12). | UI |
| TR-einstieg-002 (provisional) | EI L35–46, AC-2 L294 | Die Verteilung auf genau einen Bildschirm folgt dem Ladeergebnis L1 bis L10 und dem Kontext Tab oder App. | Core |
| TR-einstieg-003 (provisional) | EI L39, L50, AC-3 L295, OQ-1 L339 | Der Host erkennt Tab gegenüber Home-Screen-App (Spike 3: `display-mode: standalone`, `navigator.standalone`) und iOS gegenüber anderen Systemen für den Text der Anleitung. Für die iOS-Erkennung ist ein ADR gefordert, und der User-Agent ist eingefroren (Spike 1 L37). | Platform/Web |
| TR-einstieg-004 (provisional) | EI L50; Spike 3 L72–75 | Installation: Die Anleitung hat keinen Install-Knopf, weil iOS keine Aufforderung bietet. Ein Web-Manifest mit `display: standalone` genügt. Die App startet mit leerem Speicher, daher ist der Umzug nur über Export und Import möglich (Link „Spielstand importieren“, L136). | Platform/Web |
| TR-einstieg-005 (provisional) | EI L46, L138 | Fehlt IndexedDB (privates Fenster): Zustand „Ohne Speicher“, Dialog und Hinweisband, kein Gründungsblatt. | Save/Load |
| TR-einstieg-006 (provisional) | EI L95, AC-12 L313 | Der Abschnitt `einstieg` (v1, `teil1_fertig`, `teil2_fertig`) liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme. Er reist mit Export und Import und wird in die neue Welt übernommen. Fehlt er, gilt false, false. | Save/Load |
| TR-einstieg-007 (provisional) | EI L58, AC-11 L309, AC-22 L329 | Einstieg sendet keine Kommandos und liest nur Lesesichten. Ein Lauf mit Einstieg und einer ohne ergeben dieselbe Prüfsumme und dasselbe Log. | Core |
| TR-einstieg-008 (provisional) | EI L58, AC-5 L300; EO L129–131 | Solange ein Schritt steht, wirken nur die Knöpfe der Textkarte. Karte, Leiste und Sheets nehmen nichts an, der Querformat-Hinweis liegt darüber. Das verlangt eine zentrale Eingabe-Sperre über 15 und 17. | Input |
| TR-einstieg-009 (provisional) | EI L80–82, AC-9 L307 | Teil 2 startet nach einer Bedingung über 17, 16, Nachweis, Kern Live und Brennpunkte, geprüft zu vier Ereigniszeitpunkten. Die Wartezeit liest Einstieg aus der Regeldatei des Nachweises (`schliessen_halten_ms`, `schliessen_max_ms`). | Core |
| TR-einstieg-010 (provisional) | EI L260 | Der Text skaliert mit der Systemschrift bis 200 %. Die Textkarte wächst nach oben, die Knöpfe bleiben unter `daumen_oben`. | UI |
| TR-messung-001 (provisional) | TM L28, AC-1 L343, AC-2 L344 | Die Messung läuft nur auf der Host-Seite. Sie schreibt nie in Simulationszustand, Log oder Journal und vergibt keine Kommandos. Ein Architektur-Scan findet 0 Aufrufe von `KommandoPort` oder von Kern-Schreibern; Aufrufe von `LesesichtPort.log_lesen` sind erlaubt und zählen als Lesen (ADR-0007 Abschnitt 4). | Core |
| TR-messung-002 (provisional) | TM L28, L242–244, AC-22 L371 | Host-Eingänge: Wanduhr UTC, Zeitzonen-Offset (Web: `Date.getTimezoneOffset`, Vorzeichen umgekehrt, fehlt er, gilt 0) und Build-Kennung. Der Kern sieht keine Wanduhr. | Platform/Web |
| TR-messung-003 (provisional) | TM L33–47, AC-4 L346, AC-26 L373, AC-27 L375 | Ein Besuchssatz entsteht bei einem von drei Auslösern (Öffnen, Live nach neuer Welt, Import ohne Öffnen). Er wird vor dem Sicherungspunkt am Ende des Nachholens angehängt, nicht erst beim Verstecken. | Save/Load |
| TR-messung-004 (provisional) | TM L65, `messung_groesse` L160–175, AC-9 L351, AC-13 L355 | Der Abschnitt `messung` (v1) hat höchstens 14 072 B binär. Er liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme, reist mit `LWEX` und wird bei neuer Welt übernommen (L206). | Save/Load |
| TR-messung-005 (provisional) | TM L29 | Die Schalter (`messung_aktiv`, `*_max`, `test_tage`) sind Klasse-B-Daten außerhalb der Regeldaten-Version. Ein Umschalten ändert weder Version noch Zwischenstände. | Data |
| TR-messung-006 (provisional) | TM L52–61, L89–93 | Lesezugriffe: die Nachweis-Lesesicht bei Bereit, die Prognose-Ablage („vollständig“ je Eingriffs-ID), Investitionen (`hub_pm`, Regionen) und Käufe nach `t_i` für Status 3 über `LesesichtPort.log_lesen(ab_index, max_n)`, die Kopien der Log-Einträge mit Spielzeit liefert (ADR-0007 Abschnitt 4). | Data |
| TR-messung-007 (provisional) | TM L72, L181–195, L304–318, AC-24 L380 | „Messung teilen“ erzeugt kompaktes JSON `LWME` v1 (≤ 37 612 B beim Start), mit „Als Text kopieren“ (Zwischenablage) und „Datei teilen“ (`.json`). Große Ganzzahlen dürfen dabei nicht als Float verloren gehen (Spike 1 L32). | Platform/Web |
| TR-messung-008 (provisional) | TM AC-25 L384 | Budget auf dem Referenzgerät: Teilen ≤ 100 ms, Übernahme eines Fensters mit 3 Eingriffen ≤ 1 ms (Maximum aus 20 Läufen). | Core |
| TR-messung-009 (provisional) | TM L66, OQ-7 L399 | Der Export-Build muss eine Versionskennung (≤ 32 B) setzen, die das Spiel zur Laufzeit lesen kann. | Platform/Web |
| TR-messung-010 (provisional) | TM L71, AC-23 L379 | Das Spiel zeigt aus der Messung nichts an: keinen Tageszähler, keine Quote, kein Prozent, keine Serie. Ein Schlüssel-Scan der Texttabelle prüft das. | UI |
| TR-messung-011 (provisional) | TM L210 | Versionierung: Ist die Version von `messung` höher als die des Builds, heißt es „Bitte aktualisieren“. Ist sie kleiner, laufen die Migrationen der Messung. | Save/Load |

Zählung: karte 12, zeitraffer 12, oberflaeche 12, identitaet 9, einstieg 10, messung 11 (66 gesamt).

---


### Spike-Befunde

### netz-web-spike-2026-11-08 (Karte, Web-Tauglichkeit)

- Gerät: iPhone im Safari-Tab, Modell nicht angegeben (L13). Die Angabe „iOS 18.7“ stammt laut Spike 1 L37 aus dem eingefrorenen User-Agent.
- Start 2650 ms beim ersten Aufruf, 784 ms aus dem Cache (L17). `index.wasm` hat 39,5 MB, 9 MB mit gzip (L25).
- Ziehen mit 60 FPS. Im Leerlauf 2 Bilder/s mit `run/low_processor_mode=true` (L22–23, L31). Stufe-1-Dichte: 25 Häfen, 12 Linien.
- 2 Minuten und ein App-Wechsel ohne Kontextverlust (L21).
- Befunde: HTTPS ist Pflicht (Secure Context, L29). iOS-Touch-IDs sind ≠ 0 (L30). `OS.get_static_memory_usage()` meldet im Web 0, Speicher ist so nicht messbar (L32).
- Offen (L36): Android, Home-Screen-App, PWA und Service Worker, Laufzeit über 2 min, schwächere iPhones, Download außerhalb des Heimnetzes.

### simulationskern-spike-2026-11-09 (Bitgleichheit)

- Gerät: iPhone 18 Pro, Safari 27.2. Dazu Chromium 157 und headless Linux (L20–22).
- Sonden 9 von 9 bitgleich auf allen Zielen. Prüfsummen von 3 Seeds stimmen überein (L24). SHA-256 mit `HashingContext` läuft im Web (L34).
- Ersatzlauf mit 17 393 künstlichen Ereignissen: 129 ms iPhone, 362 ms Chromium VM, 191 ms headless (L42). Das ist nicht bewertet.
- Befunde: Godot-JSON liest Zahlen als Float, deshalb Seed, Schlüssel und Prüfsumme als Text oder binär (L32). Timer-Auflösung 1000 µs in Safari auf dem iPhone (L33). Mit `thread_support=false` gibt es keine Threads, ein Build mit Threads ist ungeprüft (L36).
- Offen: AC-50 am echten Szenario `SZ`, Android, Build mit Threads (L42).

### simulationskern-spike2-2026-11-09 (Budgets)

- Gerät: iPhone 18 Pro, Safari 27.2. Dazu Chromium VM und headless (L27).
- Tick-Kosten: 8,0 µs je Ereignis auf dem iPhone bei 26 000 Ereignissen/Tag. Es bleiben 30,6 µs je Ereignis für die Fachsysteme (L30, L44).
- Nachholen 48 h: 414 ms, Tempo 212 285-fach (L29, L31). Bildzeit 16 641 µs, Scheibenbudget 8641 µs, längste Scheibe 9 ms bei einer Grenze von 10,641 ms, 0 von 149 darüber (L32–35).
- Erste Prognose: 7 ms Median, Maximum 8 ms (L33). Fork-Kopie von 442 KB: `duplicate(true)` 0,561 ms, `var_to_bytes`-Rundweg 1,888 ms (L36, L40).
- Kontrollverlauf voll (48 h, 3 Eingriffe, 4 Verläufe): 1683 ms, das sind etwa 3,2 s Wartezeit. Begrenzt auf 4 h: 142 ms (L37–38, L61). Gewählt: begrenzt mit Deckel 48 h (L19, L60).
- Hochrechnung, nicht gemessen: Bei vollem Fachsystem-Budget werden es etwa 8,1 s Rechenzeit und 15,6 s Wartezeit (L62).
- Offen: echte Fachsysteme, echtes Rendering (`render_us` ist der Platzhalter 6000), Kausal-Tags, Android, Wärme und Dauerlast (L70). Werte unter 10 ms sind wegen der Timer-Auflösung nur mit Vorbehalt verwertbar (L21).

### simulationskern-spike3-2026-11-09 (Spielstand, IndexedDB)

- Gerät: iPhone 18 Pro, Safari-Tab und Home-Screen-App. Dazu ein Kurztest in Chromium VM, der nicht gewertet wird (L25–32).
- IndexedDB direkt über `JavaScriptBridge` (Weg B): AC-53 10 von 10 bestanden. Bis zu `oncomplete` vergehen im Mittel 2,44 ms (100 Transaktionen, `durability: strict`) (L15, L34). `user://` liefert keine Bestätigung (L68).
- Beim Verlassen sichern reicht nicht: Bei `pagehide` blieben 0 von 68 Schreibvorgängen erhalten, bei `visibilitychange` hidden 8 von 74. `freeze` und `resume` kamen nie (L40–43, L70–71).
- Tab und App haben getrennten Speicher: Die App startet leer. `persist()` liefert im Tab false, in der App true. Quota etwa 41 GB (L49–57, L72–73).
- Nach 13 Tagen war weder im Tab noch in der App etwas gelöscht. Das ist eine Einzelbeobachtung und widerlegt die 7-Tage-Regel nicht (L83–92).
- Ein handgeschriebenes `manifest.json` mit `display: standalone` genügt, Godots PWA-Option ist nicht nötig (L75).
- Offen: Speichermangel, Android, zwei Plätze mit Generationen, Größe eines echten Spielstands, Einfrieren ohne Schließen (L79). Ein Service Worker und Offline-Start wurden nicht geprüft.

---

### Widersprüche und offene Punkte (Anzeige)

> Stand 2026-11-23, nicht nachgepflegt. Den aktuellen Stand je Punkt führt `docs/architecture/architecture-review-2026-12-06.md`, Abschnitt „Stand der Baseline-Widersprüche“.

**Widersprüche**

- **W1. Sendet 17 Kommandos direkt an den Kern?** EO L145 und L353 sagen ja: Kommandos, `kommando_pruefen` und Antwort laufen direkt, dazu der Zustand Live. Die Interaktionstabelle des Kerns (SK L103–112) hat keine Zeile für 17. Dort besitzen nur Brennpunkte und Maßnahmen (L106) und KI (L107) die Kommando-Schnittstelle. SK L458 sagt außerdem: „Entscheidungs-Oberfläche lesen den Kern nicht selbst … Statusmeldungen des Kerns laufen über den Spielstand“. Das widerspricht EO L145, nach dem 17 „Zustand Live“ vom Kern erhält. Wirkung: Ein ADR muss den Kommando-Pfad festlegen: 17 → Kern-Kommando-API, Fachsystem prüft (SK Regel 14), oder 17 → Fachsystem bzw. Brennpunkte → Kern. Ebenso den Weg des Live-Status.
- **W2. Zeitraffer und Kern.** SK L111 sagt „Zeitraffer … gibt an den Kern: nichts“, SK L452 dagegen „`t_lauf` als Rechengrenze, `zeitraffer_us`“. SK L114 sagt „Karte und Screens hängen nicht direkt vom Kern ab“, 16 ist aber ein Screen mit harter direkter Kern-Abhängigkeit (ZR L269). Wirkung: Die Architektur braucht eine ausdrückliche Ausnahme oder eine Fassade („Besuchs-/Ereignisstrom-Dienst“) zwischen Kern und Anzeige.
- **W3. Test-Messung liest das Kern-Log.** TM L28 sagt „nur über deren Lesesichten“. L61 liest aber „aus dem Log des Kerns mit Spielzeit“, um Käufe nach `t_i` für Status 3 zu finden. Der Kern bietet der Test-Messung nur „Öffnen“ an (SK L453). Wirkung: Es braucht eine Log-Lesesicht oder einen Nachweis-Vermerk „Kauf im Fenster“. Der Architektur-Scan aus AC-2 (L344) muss Lesen und Schreiben am Log unterscheiden.
- **W4. Tastatur.** EO Regel 13 (L83) und AC-18 (L540) sagen „kein Bildschirm außer ‚Import als Text‘ öffnet die Tastatur“. Das Gründungsblatt von 18 hat aber ein Namensfeld mit Tastatur (RI L34, L207, AC-17 L258). Wirkung: Das Text-Eingabe-ADR (RI OQ-1) muss beide Felder abdecken. EO-AC-18 ist zu präzisieren.
- **W5. Veraltete Status-Angaben.** ZR L273 nennt 17 „In Design“, 17 ist aber Approved. RI L167 sagt, der Kern nenne 18 nicht. Der Kern nennt 18 aber seit dem Nachzug (SK L83, L454). Die Architektur-Wirkung ist gering, aber `/architecture-review` würde darüber stolpern.
- **W6. Render-on-Demand gegen Rechnen je Bild.** KN L80 lässt die Karte im Leerlauf auf 0 bis 1 Bild/s ruhen. Der Netz-Spike nutzte `low_processor_mode` (2 Bilder/s, L23). Der Kern verteilt sein Scheibenbudget aber „je Bild“ (SK Regel 25 L82, Spike 2: 8641 µs je 16 641-µs-Bild). Prognose, Kontrollverläufe und Nachholen brauchen Bilder, die Karte will keine. Wirkung: Ein ADR zum Main-Loop muss klären, ob die Prozess-Schleife ohne Zeichnen weiterläuft, ob `low_processor_mode` nur bei leerer Rechenwarteschlange gilt, und wie 1 s zwischen zwei Bildern das Kontrollverlauf-Warten verlängert.
- **W7. Geräteangabe.** Spike 3 L92 nennt „iOS 18.7“. Spike 1 L37 erklärt diesen Wert für unzuverlässig, weil der User-Agent eingefroren ist. Das Referenzgerät ist iPhone 18 Pro mit iOS 27.2 (Spike 1 L22). Wirkung: iOS-Erkennung (EI OQ-1) nicht über die User-Agent-Version.

**Offene Punkte**

- **O1. Web-Plattform-ADR-Bündel vor `/create-epics`.** Zoom und Gesten sperren (KN OQ-4 L593), Safe Area (EO OQ-1 L586), Systemgeste Zurück (EO OQ-2 L587), iOS-Erkennung (EI OQ-1 L339), `prefers-reduced-motion` (ZR OQ-5 L471), Bildschirmtastatur (RI OQ-1 L268) und AccessKit im Web (EO OQ-3 L588). Dazu `accessibility_live` (ZR L372), gegen die Engine-Referenz 4.7 zu prüfen.
- **O2. Frame-Budget ungemessen.** Echtes Rendering fehlt, `render_us` ist der Platzhalter 6000 (Spike 2 L70). Platzwahl ≤ 16 ms (KN OQ-1 L590) und Scheiben ≤ 8,6 ms passen nicht gemeinsam in ein 16,6-ms-Bild. Die Platzwahl kann also nicht im selben Bild wie eine volle Scheibe laufen, oder das Scheibenbudget muss in diesem Bild weichen.
- **O3. Zeitraffer-Spike fehlt.** Es gibt keinen Ordner in `prototypes/`. AC-35 (≤ 33 ms je Bild, L456) ist vorläufig. `wand_pct` (F5 L186) ist geschätzt. Die Lesbarkeit der gestauchten Karte (OQ-7 L473) ist offen.
- **O4. Wartezeit der Kontrollverläufe.** Die Hochrechnung ergibt 15,6 s (Spike 2 L62). Das trifft Nachweis-Folge, Einstieg Teil 2 und 17 Regel 18 indirekt.
- **O5. Journal-Latenz unter Last.** Nur das Mittel von 2,44 ms ist gemessen, gegen `sichern_verzug_ms` 100 (EO OQ-10 L595).
- **O6. Threads.** Alle Messungen liefen mit `thread_support=false` (Spike 1 L36, Spike 2 L54). Die Architektur muss single-threaded mit Zeitscheiben bleiben. Ein Build mit Threads ist ungeprüft.
- **O7. Speicher-Budget.** Kein GDD dieser sechs nennt eines. Im Web ist der Speicher per `OS.get_static_memory_usage()` nicht messbar (Netz-Spike L32). Bekannt sind die Abschnittsgrößen `logbuch` ≈ 2 KB, `messung` ≤ 14 KB und die Kopie von 442 KB (Spike 2 L36). Die Größe eines echten Spielstands ist ungemessen (Spike 3 L79).
- **O8. Persistenz-Pfad.** IndexedDB direkt über `JavaScriptBridge` mit eigener Datenbank ist entschieden (SK Regel 26 L83, Spike 3 L67, L74). Ein Fake-Speicher für Tests und ein Ersatz für andere Ziele sind nötig. Die Abschnitte `logbuch`, `einstieg` und `messung` liegen außerhalb der Prüfsumme, `identitaet` liegt darin. Das muss das Spielstand-Schema abbilden.
- **O9. Sichern beim Verlassen ist unzuverlässig.** Bei `pagehide` blieb nichts erhalten (Spike 3 L70). TM verlangt deshalb den Besuchssatz vor dem Sicherungspunkt (L47). ZR rückt `gesehen_bis_s` „bei jedem Sichern“ vor (L66). Beide hängen am Takt `platz_takt_s` 120 s (Spielstand L121).
- **O10. Unicode in GDScript.** RI braucht NFC und Casefolding (L98, L108, L122). Das GDD nennt kein Engine-Mittel und kein Risiko. Prüfen, ob Godot 4.7 `String` das bietet. Sonst braucht es eine eigene Tabelle für U+0000 bis U+017F oder einen `JavaScriptBridge`-Weg, der aber für headless und deterministische Tests ungeeignet ist.
- **O11. Eingabe-Hoheit.** Sperren kommen aus 16 (Lauf), 17 (Senden, Querformat), 19 (Schritt) und der Spielstand-Sperre „woanders geöffnet“ (EI L145). Wirkung: ein zentraler Eingabe- oder Overlay-Verwalter, der Vorrang regelt (EO L131).
- **O12. Ladezeit und Offline.** Keine der sechs GDDs gibt eine Ladezeit vor. EI L32 hat nur einen Ladebildschirm. Gemessen sind 2650 ms beim ersten Aufruf, 784 ms aus dem Cache und 9 MB gzip (Netz-Spike L17, L25). Service Worker, Offline-Start der Home-Screen-App, Brotli und Cache-Busting sind ungeklärt. Spike 2 L65 zeigt, dass Safari einen alten Build aus dem Cache auslieferte. TM OQ-7 (L399) verlangt eine Build-Kennung.
- **O13. Einstieg OQ-8 (L346).** Sollen alte Stände ohne `einstieg` als fertig gelten? Ist vor `/create-epics` zu entscheiden und betrifft die Migrationslogik.
- **O14. Kommando-Bestätigung gegen Prognose-Neustart.** Nach einer Annahme startet die Prognose neu (EO L78). Zusammen mit dem Scheibenvorrang Live > Prognose > Kontrollverlauf (SK L82) braucht es einen Scheduler, den 17, Prognose und Nachweis gemeinsam nutzen.

## Teil D: Simulationskern

Die Kern-Anforderungen TR-kern-001 bis TR-kern-014 (provisional) sind in `docs/architecture/adr-0001-simulationskern.md`, Abschnitt „GDD Requirements Addressed“, vergeben, mit Verweis auf die Regeln in `design/gdd/simulationskern.md`. `/architecture-review` übernimmt sie von dort.

## Änderungsprotokoll 2026-12-06

Nachpflege auf den Stand nach Commit dff2672 (Folge-Änderungen der ADR-0001 bis ADR-0008 in 21 GDDs). Keine ID wurde umnummeriert oder gelöscht.

**Geändert (42):**

- TR-weltdaten-005: Ganzzahl-Format ist durch ADR-0004 entschieden (Zahlen als JSON-String, eigener Parser).
- TR-weltdaten-007: Abdruck ist jetzt SHA-256 je Abschnitt der Regeldaten.
- TR-weltdaten-008: Sprache, Ort und Testpfad des Bauwerkzeugs sind entschieden.
- TR-weltdaten-011: Das Startbudget der Regeldaten-Prüfung ist vorläufig ≤ 100 ms (ADR-0004).
- TR-liniennetz-001: Die Linie hat kein `eingriff_anlegen`, kein `eingriff_takt` und keine Tag-Liste mehr.
- TR-liniennetz-003: Die Aufrufe liefern nur noch Zeiten und Kennung, keine Tag-Liste.
- TR-fracht-001: Die Ladung hat keine Tag-Liste mehr.
- TR-fracht-006: Der Wegplan-Neubau ist Schritt 8 der Ladefolge.
- TR-fracht-007: Posten ohne Tag-Liste.
- TR-fracht-008: `fracht_abgeliefert` ohne Parameter `tags`.
- TR-schiffe-001: Schiff, Reise und Posten ohne Tag-Liste.
- TR-engpass-001: Die Kaikapazität ohne `quelle` ist vom Kern bestätigt.
- TR-engpass-009: Die Kai-Zuweisung bei gestiegenem `start_kais` ist Schritt 9 der Ladefolge, und ungültige Regeldaten haben keinen Rückfall mehr.
- TR-wirtschaft-001: Das Konto hat die reservierte `quelle` besitzer · 2^23 + (2^23 − 1), und die Hauptbuch-Zeile hat keine Tags.
- TR-wirtschaft-005: `kauf_buchen` ohne Parameter `tags`; der Kaufpreis für den Nachweis kommt aus dem Kommando.
- TR-spielstand-008: Die Ladepipeline hat jetzt elf feste Schritte nach ADR-0002 Abschnitt 9.
- TR-brennpunkte-001: Brennpunkte sendet nie, die Oberfläche sendet, und der Kern vergibt die ID in `kommando_senden`.
- TR-brennpunkte-004: Das Log des Besuchs kommt über die Log-Lesesicht.
- TR-brennpunkte-010: Die Stellschrauben sind Klasse B, und eine ungültige Klasse-B-Datei wird abgelehnt.
- TR-prognose-005: Der Rückfall von Live nach Nachholen verwirft Lauf und Abschlüsse, der Lauf geht nach Wartet.
- TR-prognose-007: Die Rangfolge mit `kontroll_anteil_min` ab der Erstanzeige gilt, und OQ 8 ist beantwortet.
- TR-prognose-014: Die Stellschrauben sind Klasse B, mit INV-2 und INV-3 in der Ladeprüfung.
- TR-nachweis-001: Der gezahlte Betrag kommt aus dem Kommando, nicht aus dem Hauptbuch.
- TR-nachweis-007: Nachweis-Vorlauf, Nacheinander-Rechnen, Mindestanteil und Drosselung sind ergänzt.
- TR-nachweis-009: Der Grund „Zwischenstand fehlt“ umfasst jetzt die Verdrängung.
- TR-investitionen-002: `preis_abweichend` steht in der Prüfreihenfolge.
- TR-investitionen-006: Die ID steht nur in Kommando, Log und Nachweis-Eintrag.
- TR-ki-002: `ki_zug` hat die Ereignisart-ID 30, und das KI-Konto hat die `quelle` 25 165 823.
- TR-ki-004: Die KI-Kommandos tragen keine Tag-Liste mehr.
- TR-ki-009: Die Befund-Schwelle ist `c_max_us`, und der Zug wird nicht geteilt.
- TR-ereignisse-002: Die Ereignisse tragen keine Tag-Liste mehr.
- TR-ereignisse-005: Die Bedingung `vorlauf_s` > `horizont_s` ist eine Querprüfung von Klasse A gegen Klasse B.
- TR-karte-006: Die Platzwahl läuft in Schritten mit `platzwahl_bild_us`, und der Host kürzt die Rechenscheibe.
- TR-zeitraffer-001: Das Signal „Öffnen“ kommt über `kern_status()`.
- TR-zeitraffer-002: Der Ereignisstrom läuft über `EreignisstromPort` im Pull-Verfahren.
- TR-zeitraffer-006: Das Beenden meldet über `abmelden()` ab.
- TR-oberflaeche-001: Die Oberfläche nutzt `KommandoPort` und `LesesichtPort.kern_status()`.
- TR-oberflaeche-002: Die Prüfung läuft über `KommandoPort.kommando_pruefen`, ohne erneute Prüfung bei gleicher Snapshot-ID.
- TR-oberflaeche-003: Das Senden läuft über `kommando_senden`, dort entsteht die Eingriffs-ID.
- TR-oberflaeche-004: Der Kern-Status kommt über `kern_status()`, Meldungen des Spielstands über dessen Lesesicht.
- TR-messung-001: Der Architektur-Scan erlaubt `log_lesen` als Lesen.
- TR-messung-006: Die Käufe nach `t_i` liest die Messung über `LesesichtPort.log_lesen`.

**Neu (3):**

- TR-nachweis-016: Verdrängung des ältesten Fensters durch einen dritten Zwischenstand.
- TR-nachweis-017: Lesesicht `verdraengt_bei_naechstem_eingriff` und Hinweis vor dem Bestätigen.
- TR-investitionen-014: Kaufpreis in den Nutzdaten von `linie_kaufen` und `kai_kaufen`, Ablehnung `preis_abweichend`.

**Entfallen (1):**

- TR-investitionen-007: Tag-Listen und `eingriff_anlegen` gibt es im MVP nicht mehr.

**Nur Zeilenverweise verschoben, Inhalt unverändert:** TR-weltdaten-002, -003, -004, -006, -009, -012; TR-liniennetz-002, -006, -011, -012; TR-schiffe-005, -006, -007, -008, -012; TR-wirtschaft-004, -007, -008, -009, -010; TR-prognose-006; TR-nachweis-002, -003, -004, -005, -006, -008, -010, -011, -012, -013, -014, -015; TR-karte-001, -002, -003, -004, -005, -007, -008, -009, -011, -012.
