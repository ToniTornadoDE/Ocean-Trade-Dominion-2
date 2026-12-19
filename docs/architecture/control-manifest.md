# Control Manifest

> **Engine**: Godot 4.7.2 (GDScript, Web-Export, `thread_support=false`, Renderer Compatibility)
> **Last Updated**: 2026-12-19
> **Manifest Version**: 2026-12-19
> **ADRs Covered**: ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008, ADR-0011, ADR-0013, ADR-0014
> **ADRs Not Covered**: ADR-0009, ADR-0010, ADR-0012 (seit 2026-12-19 Accepted; ihre Regeln sind in diesem Manifest noch nicht übernommen, `/create-control-manifest update`)
> **Status**: Active — regenerate with `/create-control-manifest update` when ADRs change

`Manifest Version` ist das Datum, an dem dieses Manifest erzeugt wurde. Stories übernehmen es beim Schreiben, und `/story-readiness` vergleicht die Version einer Story mit dieser, um Stories zu finden, die gegen alte Regeln geschrieben sind. Es ist immer gleich `Last Updated`: dasselbe Datum für verschiedene Leser.

Dieses Manifest ist eine Kurzreferenz für Programmierer. Es stammt aus elf Accepted ADRs (ADR-0001 bis ADR-0008, ADR-0011, ADR-0013, ADR-0014, samt ihren Nachträgen bis 2026-12-19), aus `project.yaml`, aus `.claude/docs/technical-preferences.md` und aus der Engine-Referenz unter `docs/engine-reference/godot/`. Den Grund für eine Regel nennt ihre ADR. Angaben wie „vorläufig“, „Platzhalter“ oder „Vorschlag“ gehören zur Regel; ein so markierter Wert ist nicht endgültig.

Schichten nach dem Feld `Layer` der ADRs: Foundation (ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0008), Core (ADR-0005, ADR-0011), Feature (ADR-0006), Presentation (ADR-0007, ADR-0013, ADR-0014; der Erbauer aus ADR-0014 gehört zum Core-Modul `identitaet`, der Lader-Teil aus ADR-0013 zur Foundation). Eine Regel, die mehrere Schichten betrifft, steht in jeder betroffenen Schicht.

---

## Foundation Layer Rules

*Gilt für: Simulationskern, Host und Hauptschleife, Spielstand und Speicher, Regeldaten und Lader, Test- und Messinfrastruktur*

### Required Patterns

**Kern: Aufbau, Ports und Zustandsänderung**

- **Der Kern liegt unter `src/kern/` und besteht aus `RefCounted`-Klassen ohne Knoten. Er muss ohne Szene laufen.** — Quelle: ADR-0001 Entscheidung 1, Implementation Guidelines
- **Der Kern definiert seine Ports als `@abstract`-Klassen: `KommandoPort`, `PrognosePort`, `LesesichtPort`, `EreignisstromPort`, `NachweisPort`, `SpeicherPort`, `UhrPort`, `ScheibenPort`.** — Quelle: ADR-0001 Entscheidung 1
- **`KommandoPort` ist der einzige Weg, der den Simulationszustand ändert.** Alle Zustandsänderungen von außen laufen über `KommandoPort.kommando_pruefen` (wirkungsfrei) und `kommando_senden`. Die einzige Ausnahme ist der Aufbau des Startzustands in `welt_gruenden`; er entsteht ohne Kommando-Log. — Quelle: ADR-0001 Entscheidung 1, Entscheidung 2, Entscheidung 7, Implementation Guidelines
- **Jede Zustandsänderung muss über ein Ereignis oder ein Kommando laufen.** Fachsysteme schreiben Zustand nur in ihrem eigenen Abschnitt, außer über die synchronen Fachaufrufe aus ADR-0005. — Quelle: ADR-0001 Implementation Guidelines
- **Der Kern hängt nur von seiner eigenen Schnittstelle `SpeicherPort` ab.** Der Spielstand implementiert sie und kennt das Schema der Abschnitte; der Host verdrahtet beide beim Start. — Quelle: ADR-0001 Entscheidung 1 (A15), ADR-0002 §1
- **Der Zustand besteht aus Abschnitten je System mit Schlüssel und Version.** Die Ereigniswarteschlange ordnet nach (Zeit, Phase, Quelle, Nummer). Kommandos haben Phase 255 und Quelle 0. — Quelle: ADR-0001 Entscheidung 1
- **Signaturen des Kerns** (`Kern._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)`, `bild()`, `zustand()`, `arbeit_offen()`, `sichtbarkeit_setzen()`, `fork()`, `welt_gruenden()`, `nachweis_anmelden()`, Felder `kommandos`, `prognose`, `lesesichten`, `ereignisstrom`) stehen verbindlich in ADR-0001 Key Interfaces. — Quelle: ADR-0001 Key Interfaces

**Determinismus**

- **Container im Zustand müssen geordnet durchlaufen werden: Arrays oder nach Schlüssel sortierte Durchläufe.** — Quelle: ADR-0001 Implementation Guidelines
- **Der Welt-Seed entsteht beim Host über `Crypto.generate_random_bytes` (4 Byte als int, 0 bis 2^32−1); Tests geben ihn im Fixture vor.** Der Kern nutzt keinen freien Zufall. — Quelle: ADR-0001 Entscheidung 7, ADR-0003 §2, ADR-0008 §4
- **Je Spielsekunde laufen höchstens `ereignisse_je_sekunde_max` Ereignisse (7 000, vorläufig, Spike).** Kommandos zählen nicht mit; der Sekundenzähler liegt im Zustand. Überzählige Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, es wandern die in Schlüsselreihenfolge letzten, und der Fehlerzähler E steigt je Verschiebung um 1. Das Überschreiten ist ein Fehlerfall, die CI schlägt an. Der endgültige Wert wird vor dem ersten Golden-Run gemessen. — Quelle: ADR-0001 Entscheidung 1, ADR-0008 §5
- **Kontrollverläufe ziehen mit dem Welt-Seed, Prognose-Forks mit dem Ersatz-Seed.** — Quelle: ADR-0006 Implementation Guidelines, ADR-0001 Entscheidung 3

**Rechenarbeit und Rangfolge**

- **Je Bild teilen sich vier Arbeiter das Budget aus `ScheibenPort.budget_us()` in dieser Rangfolge: 1 Hauptverlauf, 2 Nachweis-Vorlauf (nur im Zustand Nachholen), 3 Prognose, 4 Kontrollverläufe.** — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §1
- **Nachweis-Vorlauf (Entscheidung des Nutzers 2026-11-23):** Ein Kontrollauftrag ist fällig, sobald die Zielzeit seines Fensters feststeht. Im Nachholen bekommt der Vorlauf je Bild den Anteil `vorlauf_anteil` (vorläufig 50 %), insgesamt höchstens `nachweis_vorlauf_us` je Öffnen (vorläufig 2 000 000 µs, Klasse B). Danach bekommt der Hauptverlauf wieder das ganze Budget; der Rest rechnet neben Live. — Quelle: ADR-0001 Entscheidung 3, Alternative 1
- **Rangfolge in Live:** zuerst Live-Ereignisse; vom Rest erhält die Prognose bis zur Erstanzeige alles; danach erhalten Kontrollverläufe mindestens `kontroll_anteil_min` (vorläufig 25 %, Klasse B), solange Aufträge offen sind; ohne laufende Prognose erhalten Kontrollverläufe das ganze Restbudget. — Quelle: ADR-0001 Entscheidung 3
- **`vorlauf_anteil` gilt nur im Nachholen, `kontroll_anteil_min` nur in Live.** Beide wirken nie gleichzeitig; eine Summengrenze ist nicht nötig. Beide sind vorläufig bis Prüfpunkt A. — Quelle: ADR-0001 Implementation Guidelines, ADR-0004 §6
- **Kontrollverläufe laufen nacheinander, der älteste zuerst; immer rechnet höchstens ein Kontrollrechner.** — Quelle: ADR-0001 Entscheidung 3, Implementation Guidelines, ADR-0006 §3
- **`zwischenstand_max` bleibt 2.** Ein dritter Zwischenstand macht alle offenen Aufträge des ältesten Fensters zu „nicht ermittelt“. Die Lesesicht `verdraengt_bei_naechstem_eingriff` liefert das betroffene Fenster; bei nur einem offenen Fenster meldet sie nichts. — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §3
- **Rückfall Live → Nachholen wegen Rückstand:** Die Prognose wird verworfen; Kontrollverläufe pausieren am Ereignisrand und rechnen im Nachweis-Vorlauf weiter. **Versteckter Tab:** Der Kern geht nach Pausiert; Kontrollverläufe behalten ihren Fortschritt im Speicher. **Geschlossener Tab oder Absturz:** Neustart ab Zwischenstand, ein Versuch mehr, höchstens `kontroll_versuche_max` 3. — Quelle: ADR-0001 Entscheidung 3
- **Bei `ScheibenPort.gedrosselt()` werden Kontrollverläufe und Nachweis-Vorlauf zurückgestellt, ohne einen Versuch zu zählen.** Hauptverlauf und Prognose laufen weiter. Kontrollverläufe rechnen nur bei sichtbarem Tab. — Quelle: ADR-0001 Entscheidung 3, ADR-0003 §7
- **Budgets müssen an Ereignisrändern geprüft werden; eine Scheibe endet nie mitten in einem Ereignis.** — Quelle: ADR-0001 Implementation Guidelines
- **Alle `*_us`-Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen über `ScheibenPort.messen_us()`.** — Quelle: ADR-0001 Entscheidung 3 (W3), ADR-0003 §4
- **Kein Ereignis darf `c_max_us` überschreiten; das besitzende System teilt große Arbeit.** — Quelle: ADR-0001 Entscheidung 3, ADR-0005 §11
- **Invariante der Nachweis-Kontingente (INV-1):** `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, `eingriffe_nachweis_max` ≥ 2, `investitionen_nachweis_max` ≥ 1. Geprüft beim Laden der Klasse-B-Datei; bei Verstoß wird die Datei abgelehnt, die Vorgaben gelten, ein Protokolleintrag entsteht. — Quelle: ADR-0001 Entscheidung 6, ADR-0004 §6

**Fork**

- **`Kern.fork(art, seed_ersatz)` erzeugt eine tiefe Kopie aller Zustandsabschnitte über die Serialisierungs- oder Kopierfunktion jedes Moduls.** Der Fork hat eine eigene Ereigniswarteschlange, ein eigenes Kommando-Log, eine eigene `KommandoPort`-Instanz, eine eigene `LesesichtPort`-Instanz und ein eigenes `LesesichtRegister`. — Quelle: ADR-0001 Entscheidung 4
- **`KernFork` hat `halt_setzen(marke: HaltMarke)` und `am_halt() -> bool`.** Ein Fork mit Marke rechnet nie über sie hinaus, auch mit Restbudget. — Quelle: ADR-0001 Entscheidung 4, ADR-0006 §3
- **Abgeleitete, unveränderliche Objekte (Fracht-Wegplan, `HausfarbenLeser`) werden zwischen Original und Fork als Referenz geteilt, nicht kopiert.** Ändert ein Kommando im Fork das Netz, baut der Fork einen neuen Wegplan für sich. — Quelle: ADR-0001 Entscheidung 4
- **Der Kernzustand ist vollständig und billig kopierbar, ohne Engine-Objekte; Kopie und Original rechnen bitgleich weiter (Konzept-Bedingung 11).** — Quelle: ADR-0001 Entscheidung 4
- **Das Ergebnis eines Eingriffs kommt ausschließlich aus Kontrollverläufen; die Eingriffs-ID steht nur im Kommando, im Log und im Nachweis-Eintrag.** — Quelle: ADR-0001 Entscheidung 5

**`KernEinstellungen`, Testbau und Messbau**

- **Der Kern erfährt nur über `KernEinstellungen` (`src/kern/kern_einstellungen.gd`), ob ein Testbau oder Messbau läuft.** Host bzw. Testgerüst erzeugen die Instanz und übergeben sie als letzten Parameter von `Kern._init`; die Fachsysteme erhalten dieselbe Instanz im Konstruktor und lesen sie nur. Kein Code ändert die Werte nach dem Start. — Quelle: ADR-0001 Entscheidung 1 und Key Interfaces, ADR-0003 §2, ADR-0005 Implementation Guidelines
- **`testbau` setzt nur das Testgerüst auf `true`; der Host übergibt `testbau` immer als `false`. `messbau` setzt der Host aus dem Feature-Tag `messbau` (`OS.has_feature("messbau")`); das Testgerüst darf `messbau = true` nur mit `testbau = false` setzen.** — Quelle: ADR-0001 Key Interfaces, ADR-0003 §1, ADR-0008 §6 und §7
- **Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Kommandoart-Nummer; die Nummer (65 536 + Nummer) gilt nur im Ereignisstrom.** — Quelle: ADR-0002 (Befund K1, 2026-12-12), ADR-0005 Abschnitt 4
- **Web-Testbauten (Spielstand AC-38, Abbruchtest am iPhone, Golden-Run mit Seam) laufen im dritten Web-Export-Preset mit Feature-Tag `testbau`; Hauptszene ist eine Testgerüst-Szene unter `tests/web/`, nicht `Host`. Nur dieses Preset exportiert `tests/web/`; Spieler- und Messbau-Preset schließen `tests/` aus.** — Quelle: ADR-0003 §1, ADR-0008 §6, ADR-0002 (Testskizze)
- **`testbau` und `messbau` sind nie zugleich gesetzt; beide zugleich sind ein Programmfehler, und der Start scheitert.** — Quelle: ADR-0001 Entscheidung 1, ADR-0003 §1, ADR-0008 §7
- **An `testbau` hängen alle Testbau-Seams, die Invariantenprüfung nach jedem Ereignis und Kommando und der Prüfsummenvergleich vor und nach `kommando_pruefen`. An `messbau` hängen nur die Sonden und die Messbau-Seams (heute allein `KarteSeams.zeichnen_erzwingen`).** Im Messbau ist `testbau` aus. — Quelle: ADR-0008 §6, Implementation Guidelines, ADR-0003 §1
- **`MessbauSteuerung` (`src/host/messbau_steuerung.gd`) erzeugt der Host nur bei `OS.has_feature("messbau")`.** Sie hält die Sonden außerhalb des Kerns (Speicher-Sonde über `JavaScriptBridge`, Antwortzeit-Sonde an der Darstellung) und ist außerhalb von `KarteSeams` der einzige Aufrufer von `KarteSeams.zeichnen_erzwingen`. Sonden außerhalb des Kerns lesen `KernEinstellungen.messbau` nicht selbst. — Quelle: ADR-0003 §1 und Key Interfaces, ADR-0008 §6 und §7

**Nachweis-Port (Kernseite)**

- **`NachweisPort` (`src/kern/ports/nachweis_port.gd`) ist der einzige Weg des Kerns zum Nachweis.** Der Kern kennt nur den Port, nie die Klasse des Nachweises. — Quelle: ADR-0001 Entscheidung 3 und Key Interfaces, ADR-0006 §3
- **Host bzw. Testgerüst melden den Port vor dem Start des Ladens genau einmal mit `Kern.nachweis_anmelden(port)` an.** Ein zweiter ist ein Programmfehler und lässt den Start scheitern. Ohne Anmeldung gibt es keine Grenze und keine Kontrollaufträge. — Quelle: ADR-0001 Entscheidung 3, ADR-0003 §2, ADR-0006 §3
- **Nur der Hauptverlauf und der Planer des Kerns rufen den `NachweisPort`, nie ein Fork.** Kein Aufruf ändert Simulationszustand, Prüfsumme oder einen Zähler unter der Prüfsumme; der Nachweis schreibt nur seine Fensterdaten. — Quelle: ADR-0001 Entscheidung 3 und 4, ADR-0006 §3
- **`sichten` ist bei allen Port-Aufrufen außer `kontrolle_am_halt` das `LesesichtRegister` des Hauptverlaufs; bei `kontrolle_am_halt` ist es das Register des `KernFork`.** — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §3
- **Fensterende Form (a):** Bevor die Ereignisschleife ein Ereignis mit Zeit > `t_ende` eines offenen Fensters ausführt oder die Laufzeit ohne Ereignis über `t_ende` vorrückt, ruft sie `fensterende_erreicht(t_ende, -1, sichten)`, in Nachholen wie Live und innerhalb der laufenden Scheibe. Eine Scheibe endet nie zwischen dem letzten Ereignis von `t_ende` und diesem Aufruf. — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §3
- **Grenze ohne Abfrage je Ereignis:** Der Kern speichert `naechste_grenze_s()` (−1: keine) und vergleicht je Ereignis nur mit dieser Zahl. Neu fragt er nur nach `zuruecksetzen` (nach der Gründung; beim Laden erst nach der Wiedergabe in Schritt 11, nach `zielzeit_bestaetigt` und dem Feststellen des Öffnens), nach `zielzeit_bestaetigt`, nach jedem `kommando_angenommen` (nicht in der Wiedergabe von Schritt 11) und nach jedem `fensterende_erreicht`. — Quelle: ADR-0001 Entscheidung 3 (Nachtrag 2026-12-16), ADR-0002 §9 Schritt 11, ADR-0006 §3
- **Reihenfolge beim ersten Eingriff eines Besuchs (Live und Wiedergabe):** (1) alle Ereignisse der Sekunde t, deren KI-Kommandos und Spielerkommandos mit kleinerem Log-Index; (2) `fensterende_erreicht(t, log_index, sichten)`; (3) `zwischenstand_angelegt(t, log_index, sichten)` und Serialisieren des Zwischenstands (2 und 3 untereinander frei); (4) Wirkung über `kommando_anwenden`; (5) `kommando_angenommen(kommando, log_index, t, wirkung)`, Rückgabe in `verwaltung` ablegen; (6) `naechste_grenze_s()` neu fragen. Weitere Eingriffe desselben Besuchs: ohne 2 und 3. Jedes andere angenommene Spielerkommando: nur 4 bis 6. In der Wiedergabe von Schritt 11 legt ein Eintrag mit der Journal-Marke `zwischenstand_hier` Zwischenstand und Fenster unmittelbar davor an wie live (1 bis 5), mit dem Wert der Marke, nicht dem aktuellen Klasse-B-Wert; (6) entfällt dort; bei geänderter Regeldaten-Version entfällt die Neuanlage. Ein späterer erster Eingriff schließt ein Fenster aus dem Platz wie live (Form (b)). — Quelle: ADR-0001 Entscheidung 3 (Nachtrag 2026-12-16), ADR-0002 §9 Schritt 11, ADR-0006 §3
- **Bestätigte Zielzeit:** `zuletzt_aktiv` und `zielzeit` werden über `SpeicherPort.klein_schreiben` geschrieben; der Kern rechnet erst nach der Bestätigung, ruft dann `zielzeit_bestaetigt(t_ziel)` und fragt die Grenze neu. Nach dem Laden ruft er `zielzeit_bestaetigt` mit `LadeErgebnis.zielzeit`, wenn ≥ 0, über `Fenster.zielzeit_uebernehmen` erst nach der Wiedergabe in Schritt 11; danach `Besuch.oeffnen_feststellen(uhr)`, bei einem Öffnen `Fenster.oeffnen(zielzeit)`, erst dann die erste Grenzabfrage und das Nachholen. `zielzeit_bestaetigt` wirkt nur auf ein offenes Fenster mit `t_z` < `t_ziel` ohne festes `t_ende`. — Quelle: ADR-0001 Entscheidung 3 (Nachtrag 2026-12-16), ADR-0002 §9 Schritte 3 und 11, ADR-0006 §3
- **Nur der Kern schreibt `zuletzt_aktiv` und den Platz, auch beim Verstecken: Der Host ruft `Kern.sichtbarkeit_setzen(false)`, der Kern schreibt über `SpeicherPort`; der Host ruft `SpeicherPort` nicht selbst auf.** — Quelle: ADR-0001 Key Interfaces, ADR-0003 §6
- **Fensterdaten:** Beim Bauen eines Platzes holt der Kern sie mit `fensterdaten_lesen()` und legt sie im Abschnitt `fenster` (Version 2) unter `nachweis` ab, nicht in `verwaltung`; Zwischenstände und Kontrollaufträge bleiben in `verwaltung`. Den Inhalt der Fensterdaten liest der Kern nicht. Nach dem Laden ruft er `zuruecksetzen(fensterdaten)` in Schritt 7, nach `welt_gruenden` `zuruecksetzen(null)`, jeweils vor der ersten Grenzabfrage. — Quelle: ADR-0001 Entscheidung 3 (Nachtrag 2026-12-16), ADR-0002 §8, ADR-0006 §3
- **Fensterzustand im Platz:** Der Kern sichert den Zustand des offenen Fensters selbst im Abschnitt `fenster` unter `kern`: `[t_z, fenster_max_s, letzter_eingriff_s, t_ende]` (`t_ende` −1 ohne festes Ende, ohne offenes Fenster die leere Liste). In Schritt 7 baut er daraus das Fenster auf, danach ruft er `zuruecksetzen(fensterdaten)`. Ein verdrängter Zwischenstand wird beim Laden nicht neu angelegt; seine Aufträge enden mit `zwischenstand_fehlt`. Der Fensterzustand ist kein Simulationszustand und geht nicht in die Prüfsumme ein. — Quelle: ADR-0001 Entscheidung 3 (Nachtrag 2026-12-16), ADR-0002 §8, §9 Schritt 7
- **Kontrollaufträge (`KontrollAuftrag`, `src/kern/kontroll_auftrag.gd`) legt der Nachweis an; der Kern legt sie in `verwaltung` ab und führt `versuche`, `status` und `halt` allein.** Zusammenführen über den Schlüssel (`t_z`, `eingriff_id`): fachliche Felder neu, `versuche`, `status` und `halt` bleiben. Die `HaltMarke` setzt der Kern, sobald `t_ende` feststeht. — Quelle: ADR-0001 Entscheidung 3 und Key Interfaces, ADR-0006 §3
- **Endet ein Auftrag auf Kernseite endgültig ohne Wert, ruft der Kern `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, grund)` mit `&"zwischenstand_fehlt"`, `&"versuche_erschoepft"` oder `&"regeldaten_geaendert"` (nach `zuruecksetzen`).** — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §3

**Gründung einer neuen Welt**

- **Auslöser ist nur die Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“; sie ruft den Host-Dienst `gruendung_bestaetigen(name, hausfarbe, heimathafen)`.** Abbrechen ruft ihn nie. Der Dienst liefert false, wenn schon eine Gründung vorgemerkt oder offen ist. — Quelle: ADR-0001 Entscheidung 7, ADR-0003 §2 und Key Interfaces
- **Der Host merkt die Gründung vor, ergänzt den Welt-Seed und ruft zu Beginn des nächsten `_process`, vor `Kern.bild()`, `Kern.welt_gruenden(gruendung)`.** Die Hauptschleife läuft weiter; die Sperre liegt im Kern. — Quelle: ADR-0001 Entscheidung 7, ADR-0003 §2
- **`welt_gruenden` liefert −1 und ändert nichts, wenn schon eine Gründung läuft oder eine gescheitert ist.** Sonst verwirft der Kern alte Welt, Prognose, Forks, Zwischenstände und Kontrollaufträge, ruft `NachweisPort.zuruecksetzen(null)`, geht nach Laden, lehnt jedes Spielerkommando mit `nicht_live` ab, setzt Spielzeit aus `UhrPort.jetzt_s()` und den Welt-Seed, ruft `startzustand_anlegen` in Systemordnung (`identitaet` zuerst) und danach die Ableitungen in Systemordnung. — Quelle: ADR-0001 Entscheidung 7, ADR-0005 §1
- **Danach ruft der Kern `SpeicherPort.welt_anlegen(abschnitte, kopf)` und wartet auf `welt_angelegt`.** `&"ok"`: nach Live über Nachholen mit 0 Scheiben. `&"nicht_verfuegbar"`: nach Live ohne Platzbestätigung, Spielerkommandos mit `nicht_gesichert` abgelehnt. `&"gescheitert"`: neuen Startzustand verwerfen, bis zum Neuladen in Laden mit leeren Lesesichten. `&"woanders_geoeffnet"`: in Laden mit Grund „woanders geöffnet“. — Quelle: ADR-0001 Entscheidung 7
- **Der Kern-Status meldet die Gründung als Zustand Laden mit Grund `&"gruendung"` bzw. `&"gruendung_gescheitert"`.** — Quelle: ADR-0001 Entscheidung 7
- **Spielstand bei der Gründung:** neue Generation g beanspruchen; Platz mit Generation g, `journal_basis` g, Sicherungszeit aus dem `UhrPort` und den Eigenabschnitten bauen; nacheinander in Platz A und B schreiben, jeweils bestätigt, mit den Sicherungsnummern höchste lokale gültige plus 1 und plus 2; danach `laden(wert)` jeder Quelle, dann `welt_angelegt(&"ok")`. — Quelle: ADR-0002 §16, Implementation Guidelines
- **Höchstens eine Gründung ist offen; ein zweiter Aufruf von `welt_anlegen` liefert −1. Nach `&"gescheitert"` lehnt der Spielstand jeden weiteren Aufruf bis zum Neuladen mit −1 ab.** — Quelle: ADR-0002 §16

**Kern: Zeit, Log, Journal-Wiedergabe und Laden (Nachträge 2026-12-13 bis 2026-12-14)**

- **Spielzeit:** Die Klasse `Spielzeit` liest keine Uhr selbst; der Uhrwert kommt als Parameter. Gültig ist 0 bis 2^33 − 1 (`Spielzeit.MAX_S`); die Spielzeit läuft nie rückwärts; Zielzeit = max(Spielzeit, Uhr), Abwesenheit = max(0, Uhr − Spielzeit). Bei ungültiger Uhr gilt Zielzeit = Spielzeit, Abwesenheit 0, Grund `&"ungueltige_geraeteuhr"`, der Kern rechnet nicht. Ein angenommenes Kommando trägt die Spielzeit, nie die Uhr. Die Zeitmethoden des `Kern` selbst sind vorläufig. — Quelle: ADR-0001 Entscheidung 1 (Nachtrag V4, 2026-12-13)
- **`PlatzKopf` trägt genau `spielzeit_s`, `schema_version`, `regeldaten_version` (Version des Bündels, kein Abdruck) und `journal_basis`; Generation, Sicherungsnummer, Länge und Prüfsumme setzt der Spielstand.** `journal_basis` ist die niedrigste noch nicht eingearbeitete Journal-Generation, kein Log-Index; es gilt der Wortlaut von ADR-0002. — Quelle: ADR-0001 Entscheidung 1 (Nachträge V4, V4a, 2026-12-13)
- **Klasse-B-Werte des Kerns kommen über die vorläufigen Setter (`Kern.rueckstand_max_setzen`, `Kern.uhr_plausibel_setzen`, `nachhol_sicherung_setzen`, `ereignisse_je_sekunde_setzen`) bzw. `Kern.klasse_b_uebernehmen(klasse_b)`; Host oder Testgerüst lesen sie aus der Klasse-B-Datei und rufen die Setter vor `starten()` bzw. vor dem ersten `zeit_pruefen()`.** `live_rueckstand_max_s` erhält auch der `KommandoDienst`; beide Kopien müssen übereinstimmen. Ein Uhrsprung genau auf `uhr_plausibel_s` gilt als plausibel. — Quelle: ADR-0001 (Nachträge Klasse-B-Werte und Uhr-Plausibilität 2026-12-13), ADR-0002 (Nachtrag 2026-12-13, Laden über `Kern.laden_starten`)
- **Sichtbare Fristen (V7):** Kern und Spielstand merken sich am Beginn einer Frist den zuletzt mit `sichtbare_zeit_setzen(ms: int)` gemeldeten Zählerstand und vergleichen selbst mit `journal_frist_ms`, `platz_frist_ms` bzw. `nachhol_sicherung_s` · 1000. Kein neuer Port; `UhrPort` und `ScheibenPort` bleiben unverändert. Tests rufen `sichtbare_zeit_setzen` direkt mit gewählten Werten. — Quelle: ADR-0001 (Nachtrag V7), ADR-0003 §6 (Nachtrag V7), ADR-0005 (Nachtrag V7), alle 2026-12-13
- **Journal unter geänderten Regeldaten:** Nach einem Wechsel der `regeldaten_version` reiht der Kern Journal-Kommandos mit Quelle 1 (`EreignisLauf.QUELLE_JOURNAL`), Phase 255 und neuem Log-Index ein; sie laufen als Letztes ihrer Sekunde. Bei unveränderten Regeldaten haben alle Kommandos Quelle 0. — Quelle: ADR-0001 Entscheidung 1, „Terminkalender-Lauf“ (Nachtrag 2026-12-14)
- **Verworfene Journal-Kommandos bleiben im Log:** Lehnt die Vorprüfung (`EreignisLauf.journal_pruefung_setzen`) ein Kommando mit Quelle 1 zur Laufzeit ab, bleibt es mit seinem Log-Index im Log, trägt `Kommando.verworfen` und wirkt auch im Replay nicht; das Log führt `Kommando.quelle`, wenn sie nicht 0 ist. Abschnitt `log` hat Version 2 (schreibt immer 2, liest 1 und 2). Jeder Leser, der aus dem Log nachspielt, ruft `kommando_wiedergeben` auch für ein verworfenes Kommando und lässt nur die Wirkung aus; Besitz-Zähler bleiben vorgeschoben (Nummern eindeutig, nicht lückenlos). — Quelle: ADR-0001 Entscheidung 2 (Nachtrag 2026-12-14), ADR-0002 §8
- **Platzhalter-Kommandos unter `log_beginn` tragen einen eigenen Marker, werden nie gespeichert (nicht in `KommandoLog.als_wertbaum`, Abschnitt `log`, Journal, Zwischenstand-Replay oder Kontrollverlauf), und jeder Leser des Kern-Logs überspringt sie am Marker, nicht am Besitzer.** — Quelle: ADR-0001 Entscheidung 2 (Nachtrag 2026-12-14)
- **Ein Eingriff ohne Platz im Kontingent (`eingriffe_nachweis_max` bzw. `investitionen_nachweis_max`) erhält keinen Kontrollverlauf und keinen Aufruf `kontrolle_nicht_ermittelt`; „nicht ermittelt“ ergibt sich beim Nachweis, weil nie ein Halt gemeldet wird.** — Quelle: ADR-0001 Entscheidung 6 (Nachtrag 2026-12-14)
- **Abschnitt `kern` (Version 3):** enthält `log_ende` und `log_beginn` (`log_beginn` VORLÄUFIG bis zur GDD-Formel) sowie die Liste `[welt_seed, …]` des Zufallszustands. Der Welt-Seed steht nur in der Platz-Sicht; die Indexliste des Zufallszustands geht nach Entscheidung TD 2026-12-14 auch in die Prüfsumme ein (Umsetzung offen, simulationskern/story-055 AC-B7). Verläufe für Fork und Kontrollverlauf erhalten Seed und Zufall aus dem laufenden Kern, nicht aus dem Platz. — Quelle: ADR-0002 §6 (Nachträge 2026-12-14)
- **Die `KontrollVerwaltung` bleibt beim Laden nur erhalten, wenn genau der laufende Stand neu geladen wird (gleiche `regeldaten_version`, Spielzeit, `log_ende` und Prüfsumme); sonst neue, leere Verwaltung und `zuruecksetzen(fensterdaten)`, auch mit `null`.** Aufträge nur in den Fensterdaten ohne Zwischenstand meldet der Kern als `kontrolle_nicht_ermittelt` mit `&"zwischenstand_fehlt"`. — Quelle: ADR-0002 §6, §9 Schritt 7 (Nachtrag 2026-12-14)
- **Liefert `platz_schreiben`, `journal_anhaengen` oder `welt_anlegen` eine Auftrags-ID unter 0, behandelt der Kern das sofort wie `gescheitert`; es folgt kein Signal.** — Quelle: ADR-0002 Key Interfaces `SpeicherPort` (Nachtrag 2026-12-14)

**Spielstand, Speicher-Port und Journal**

- **Der Spielstand liegt unter `src/spielstand/` und implementiert `SpeicherPort`.** Den rohen Speicher spricht er über `SpeicherAdapter` an, mit `IdbAdapter` (Web) und `FakeAdapter` (headless, CI, Tests). Der Host wählt den Adapter über `OS.has_feature("web")`. — Quelle: ADR-0002 §1
- **Plattformcode des Spielstands liegt nur in `src/spielstand/adapter/idb_adapter.gd` und `src/spielstand/adapter/idb_bruecke.js`.** — Quelle: ADR-0002 §1
- **Der Spielstand erhält dieselbe `HostUhr` wie der Kern und liest daraus Sicherungszeit, `t_uhr` und mit dem Zeitzonenversatz vom Host (`HostEingaenge.zeitzone_versatz_s()`, Nachtrag 2026-12-13) das Datum des Exports.** Ein Uhrwert außerhalb 0 bis 2^33−1 wird als 0 („unbekannt“) geschrieben. Die Prüfung „Uhr unplausibel“ bleibt im Kern. — Quelle: ADR-0002 §1, ADR-0003 §3
- **Eigene IndexedDB `otd_spielstand` mit den Stores `klein`, `journal` und `plaetze`; alle Werte sind ArrayBuffer; Journal-Schlüssel sind binär aus Log-Index und Generation, je 8 Byte Big Endian.** Lesen, Kürzen und Export des Journals überspringen die Text-Schlüssel `waechter` und `ersetzen_offen`. — Quelle: ADR-0002 §2, §18
- **Außer dem Beanspruchen umfasst jede Transaktion genau einen Store; jede Lese-Schreib-Transaktion wird mit `durability: 'strict'` geöffnet, wo die Option existiert.** — Quelle: ADR-0002 §2, Implementation Guidelines
- **Ein Schreiben gilt erst bei `oncomplete` als bestätigt; `onerror` und `onabort` gelten als gescheitert.** — Quelle: ADR-0002 §3, Implementation Guidelines
- **Wächterlesen und Schreiben liegen in derselben Transaktion, im `onsuccess` der Leseanfrage im Brücken-Skript.** Ist der gelesene Wert höher als die eigene Generation, bricht die Brücke mit `abort()` ab und meldet `woanders_geoeffnet`. — Quelle: ADR-0002 §4, Implementation Guidelines
- **Bytes gehen über die Brücke in beiden Richtungen als Base64-Text** (Nachtrag 2026-12-13, entschieden durch Prüftest: Godot 4.7.2 übergibt einen `PackedByteArray` an JS als `undefined`). GDScript → JS mit `Marshalls.raw_to_base64`, in JS mit `atob` zu `Uint8Array`; JS → GDScript im dritten Feld der Antwort `[auftragId, ergebnis, datenBase64]`. `raw_to_base64` wird nie mit leerem Puffer gerufen (dann direkt `""`), und ein leerer Antworttext wird nicht dekodiert, sondern ergibt einen leeren `PackedByteArray`. Generationsvergleiche in JS über `DataView.getBigInt64` als BigInt, nie als Number. — Quelle: ADR-0002 §5, Implementation Guidelines
- **Zwei Plätze im Wechsel; höchstens eine Platztransaktion ist offen, auch nach Ablauf von `platz_frist_ms`.** Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt, und entfallen erst, wenn beide Plätze sie bestätigt enthalten. Jeder Tab beansprucht beim Laden eine eigene Generation. — Quelle: ADR-0002 §6, Implementation Guidelines
- **Binärformat `LWSS`:** Kennung, elf int64-Felder Little Endian (Kopf 92 Byte), Abschnitte aufsteigend nach Schlüssel in UTF-8-Byte-Reihenfolge, Wertbaum aus fünf Arten (Ganzzahl, Text, Bytes, Liste, Tabelle). Der Kodierer liegt in `src/gemeinsam/wertbaum/` und hängt von keinem anderen Modul ab. — Quelle: ADR-0002 §7
- **Ein Fließkommawert oder gemischte Tabellenschlüssel lassen das Kodieren scheitern; System und Schlüssel werden protokolliert.** — Quelle: ADR-0002 §7, Implementation Guidelines
- **Migrationen laufen auf einer Kopie, Abschnitt für Abschnitt `n → n+1`; die Formatversion migriert der Spielstand selbst vor allen Abschnitten.** Ein scheiternder Abschnitt lässt das ganze Laden scheitern, ohne ein Byte der Plätze zu ändern. Version größer als im Build oder unbekannter Schlüssel: „Bitte aktualisieren“, nichts teilweise geladen. — Quelle: ADR-0002 §8, Implementation Guidelines
- **Fehlt der Abschnitt eines Fachsystems, legt das System seinen Startzustand nur an, wenn seine Migration das für die gespeicherte Schema-Version ausdrücklich vorsieht; sonst scheitert das Laden.** — Quelle: ADR-0002 §8
- **Ändert ein Build das Format einer Kommandoart, liefert das besitzende System eine Kommando-Migration.** — Quelle: ADR-0002 §8
- **Abschnitt `fenster`, Version 2:** gehört dem Kern (`Kern.FENSTER_SCHLUESSEL`, `Kern.FENSTER_VERSION`), zählt nicht zur Prüfsumme (nicht in `Pruefsumme.ZAEHLENDE_ABSCHNITTE`) und ist eine Tabelle mit den Text-Schlüsseln `kern` (Liste von vier Ganzzahlen oder leer) und `nachweis` (Fensterdaten als Wertbaum wie in Version 1). Die Migration 1 → 2 (`AbschnittMigration._fenster`) legt `{kern: [], nachweis: <Wert der Version 1>}` an, packt nur ein und leitet nichts ab; ein Platz der Version 1 oder ohne den Abschnitt lädt mit geschlossenem Fenster. Version über 2: „Bitte aktualisieren“. Der Versionssprung ändert keine Prüfsumme und keine Golden-Run-Referenz. — Quelle: ADR-0002 §8 (Nachtrag 2026-12-16), ADR-0001 Entscheidung 3
- **Die Ladereihenfolge muss genau so eingehalten werden:** 1 Regeldaten prüfen, 2 Generation beanspruchen, 3 Plätze und `klein` lesen, Platz wählen, 4 Formatmigration, 5 Abschnitte prüfen und migrieren, 6 Journal anhängen (wirkt noch nicht), 7 Kern übernimmt Zustand und baut das Fenster aus `fenster.kern` auf, danach `zuruecksetzen(fensterdaten)`, 8 Wegplan, 9 Kai-Zuweisung, 10 Invarianten, 11 Nachholen, jetzt wirken die Journal-Einträge; die Wiedergabe wertet `zwischenstand_hier` aus, danach `zielzeit_bestaetigt`, `Besuch.oeffnen_feststellen` und bei einem Öffnen `Fenster.oeffnen`, erst dann Grenzabfrage und Nachholen. Kein Journal-Kommando wirkt vor Schritt 11. Die Pflichten von Schritt 11 gelten unabhängig vom Format des Abschnitts `fenster`. — Quelle: ADR-0002 §9 (Nachtrag 2026-12-16), Implementation Guidelines
- **Lässt sich die Datenbank nicht öffnen oder scheitert das Beanspruchen auch nach einem Wiederholversuch, endet das Laden mit L10 `&"nicht_verfuegbar"`; die Welt lebt nur im Arbeitsspeicher, jedes Spielerkommando wird mit `nicht_gesichert` abgelehnt.** Nach einem gescheiterten Beanspruchen schreibt der Spielstand bis zum Neuladen nie. — Quelle: ADR-0002 §9 Schritt 2, §17, Implementation Guidelines
- **Ein Platz wird nur am Ereignisrand und nur ohne offenen Journal-Eintrag geschrieben; der Spielstand kodiert dort und misst die Dauer mit `ScheibenPort.messen_us()`.** Liegt das Maximum über `c_max_us`, gilt der Ausweichweg: Zustandskopie am Ereignisrand, Kodieren in Scheiben aus dem Restbudget nach Live und vor Prognose. — Quelle: ADR-0002 §10
- **Journal-Obergrenze `journal_eintraege_max` (Vorschlag, vorläufig 1024):** Bis der Nutzer die GDD-Folge-Änderung freigibt, baut der Spielstand nur den Zähler und protokolliert das Überschreiten; er lehnt nichts ab. — Quelle: ADR-0002 §11
- **Export `LWEX` arbeitet auf den zuletzt bestätigten oder geladenen Bytes, ohne Regeldaten und Kern; Export und Download werden nur aus einem Tipp des Spielers ausgelöst.** — Quelle: ADR-0002 §13, Implementation Guidelines
- **Marke `ersetzen_offen` im Store `journal`:** im Beanspruchen eines Ersetzens geschrieben (nur, wenn der Block mindestens einen Journal-Eintrag trägt), in der Journal-Transaktion des Ersetzens gelöscht; jedes Beanspruchen liest und löscht sie. — Quelle: ADR-0002 §18, Implementation Guidelines
- **Jede Spielstand-Logik muss gegen `FakeAdapter` testbar sein; `IdbAdapter` enthält nur Übersetzung.** `FakeAdapter` bildet Einreihung, Fehlerfälle, fehlende Datenbank und die Marke `ersetzen_offen` nach. — Quelle: ADR-0002 §14, Implementation Guidelines
- **Journal-Schlüssel sind genau 16 Byte (Log-Index, dann Generation, je 8 Byte Big Endian, `AdapterFormat.journal_schluessel`); im Store `journal` ist jeder Schlüssel mit 16 Byte ein Eintrag, jeder andere ein Text-Schlüssel.** — Quelle: ADR-0002 §6 (Nachtrag 2026-12-13)
- **Das Brücken-Skript `idb_bruecke.js` legt einmalig `window.LWBruecke` an, enthält nur Übersetzung und wird zur Laufzeit aus `res://` gelesen und einmal mit `JavaScriptBridge.eval` ausgeführt, nicht in die Seite eingebettet; alle Web-Presets tragen `include_filter="src/*.js"`.** Antworten kommen erst bei `oncomplete`; `onabort` meldet `speicher_voll` bei `QuotaExceededError`, sonst `gescheitert`. — Quelle: ADR-0002 §1, §3 (Nachträge 2026-12-13)
- **`SpeicherAdapter.oeffnen(auftrag_id)` ist asynchron mit Ergebnis über `fertig` (`&"ok"` oder `&"gescheitert"`; `keine_datenbank` wird auf `&"gescheitert"` abgebildet).** — Quelle: ADR-0002 Key Interfaces (Nachtrag V8, 2026-12-13)
- **Ersetzen des Journals über `SpeicherAdapter.journal_ersetzen(auftrag_id, schluessel, werte, generation)`: eine Transaktion auf `journal`, die alle 16-Byte-Einträge und die Marke `ersetzen_offen` löscht und die Paare schreibt; scheitert sie, rollt alles zurück.** Über die Brücke gehen die Paare gebündelt als ein Base64-Text (`AdapterFormat.paare_buendeln`). — Quelle: ADR-0002 §13, Key Interfaces (Nachtrag 2026-12-13, freigegeben 2026-12-14)
- **Formatversionen:** Das Format ohne Sicherungszeit (Kopf 84 Byte) ist Formatversion 0 und wird von `FormatMigration` auf `PlatzFormat.FORMAT_VERSION` gehoben; jede Version über `FORMAT_VERSION` ergibt „Bitte aktualisieren“, auch neben einem gültigen älteren Platz; eine negative Version ist ein beschädigter Platz. — Quelle: ADR-0002 §7 (Nachtrag 2026-12-13)
- **Export:** `LWEX`-Kopf 44 Byte; ohne gültigen Platz entsteht der Rohexport `LWRO` (Kopf 52 Byte), den der Import erkennt und ablehnt. Log-Index und Generation eines Eintrags kommen aus seinem Schlüssel; weicht der Wertbaum-Kopf ab, gilt der Eintrag als beschädigt. — Quelle: ADR-0002 §13 (Nachtrag 2026-12-13)
- **`LadeErgebnis` trägt `zuletzt_aktiv` und `zielzeit` aus dem Store `klein` (Schritt 3 der Ladefolge).** — Quelle: ADR-0002 §9, Key Interfaces (Nachtrag 2026-12-11, freigegeben 2026-12-15)
- **Die Produktions-Brücke `SpeicherBruecke` hat keinen `FehlerPort`; jeden Pfad mit Auftrags-ID unter 0 protokolliert sie an eine Diagnose-Senke.** — Quelle: ADR-0002 Key Interfaces (Nachtrag 2026-12-14)

**Eigenabschnitte `einstieg`, `logbuch`, `messung`**

- **Die drei Abschnitte gehen nie über den `SpeicherPort` oder den Kern.** Der Spielstand definiert `EigenabschnittQuelle` (`src/spielstand/eigenabschnitt_quelle.gd`); Einstieg, Zeitraffer/Rückkehr/Logbuch und Test-Messung implementieren sie. — Quelle: ADR-0002 §15, Implementation Guidelines
- **Der Host meldet jede Quelle vor `laden_starten` mit `eigenabschnitt_anmelden` an; nur die drei reservierten Schlüssel, je einer.** Ein anderer Schlüssel oder eine zweite Quelle ist ein Programmfehler und lässt den Start scheitern. Die Logbuch-Quelle gibt es nur im Web-Build, nicht headless und nicht im Golden-Run. — Quelle: ADR-0002 §15, ADR-0003 §2
- **Ziehen statt Schieben:** Beim Bauen eines Platzes am Ereignisrand ruft der Spielstand `wert_lesen()` jeder Quelle; im Ausweichweg am selben Ereignisrand wie die Zustandskopie, tief kopiert. — Quelle: ADR-0002 §15
- **Eine Quelle erhält ihren Wert mit `laden(wert)` erst nach gelungenem Laden (unmittelbar vor `geladen` mit L1) bzw. bei der Gründung mit dem Wert aus `neue_welt_wert()` unmittelbar vor `welt_angelegt(&"ok")` oder `(&"nicht_verfuegbar")`, in Anmeldereihenfolge.** `migrieren`, `leer` und `neue_welt_wert` ändern keinen Zustand der Quelle. Ein Eigentümer, der zur Gründung selbst einen Wert anhängt, hängt ihn erst nach `laden` an. — Quelle: ADR-0002 §15, §16
- **Ein reservierter Abschnitt ohne angemeldete Quelle bleibt unverändert und wird in jeden folgenden Platz zurückgeschrieben; ein fehlender wird nicht angelegt.** — Quelle: ADR-0002 §15

**Host, Hauptschleife und Web-Plattform**

- **Export-Preset: `variant/thread_support=false`, `variant/extensions_support=false`, Renderer Compatibility.** Ein Build mit Threads braucht eine neue ADR. — Quelle: ADR-0003 §1, Implementation Guidelines
- **Ein zweites Web-Export-Preset trägt das Feature-Tag `messbau`; im Spieler-Preset fehlt es.** — Quelle: ADR-0003 §1
- **Auslieferung nur über HTTPS, auch für jeden Test am iPhone. Ein Web-Manifest mit `display: standalone` wird gebraucht.** — Quelle: ADR-0003 §1
- **Ein einziger Knoten `Host` (`src/host/host.gd`) ist die Wurzel der Hauptszene und besitzt die Hauptschleife.** Er erzeugt Regeldaten, Spielstand-Adapter und Kern und injiziert `HostUhr` und `HostScheiben`; er übergibt dem Kern den `HausfarbenLeser` aus `Darstellung.hausfarben()`, nie den Leser `Darstellung`. Außerhalb des Kerns gibt er denselben Leser nur noch an `IdentitaetGruendungsdaten.bauen` (ADR-0014). — Quelle: ADR-0003 §2, ADR-0014 Entscheidungen 2 und 4
- **Der Host ruft in `_process` genau einmal `Kern.bild()` auf und ist der einzige Knoten, der das tut.** Sein `process_priority` ist niedriger als der jedes Darstellungsknotens. — Quelle: ADR-0003 §2, Implementation Guidelines
- **`HostUhr.jetzt_s()` liefert `int(floor(Time.get_unix_time_from_system()))`.** In Tests ersetzt dieselbe Fake-Uhr die `HostUhr` für Kern und Spielstand. — Quelle: ADR-0003 §3
- **`HostScheiben.messen_us()` liefert `Time.get_ticks_usec()`; `budget_us()` rechnet die Kern-Formel minus angemeldete Bildkosten, nie unter `budget_min_us`.** `frame_us` ist der Median der letzten 30 Abstände; `render_us` (Platzhalter 6 000) für Bilder mit Zeichnen, `render_leer_us` (Platzhalter 1 000) ohne. — Quelle: ADR-0003 §4
- **Überzugsregel:** Liegt der Median über 60 Bilder mehr als `reserve_us` über dem Soll-Takt, senkt der Host das Budget schrittweise um `reserve_us` bis höchstens `budget_min_us`; hält das Fenster wieder, steigt es zurück. `reserve_us` muss mindestens 1 000 µs betragen (Platzhalter 2 000). — Quelle: ADR-0003 §4
- **Render-on-Demand: `application/run/low_processor_mode=true` bleibt dauerhaft gesetzt.** — Quelle: ADR-0003 §5, ADR-0007 §5
- **Mit offener Arbeit (`kern_status().arbeit_offen`) setzt der Host `Engine.max_fps = 0`; ohne offene Arbeit `Engine.max_fps = leerlauf_takt_fps` (Startwert 0).** Leerlauf gilt nur, wenn `arbeit_offen` falsch ist. — Quelle: ADR-0003 §5, Implementation Guidelines
- **Rückfallregel:** Zeigt Prüfung (1), dass `_process` mit `low_processor_mode` im Web nicht im vollen Takt läuft, schaltet der Host `OS.low_processor_usage_mode` bei offener Arbeit auf `false` und rechnet dann mit `render_us`. — Quelle: ADR-0003 §5
- **Sichtbarkeit:** Der Host meldet sich an `document.visibilitychange` und `pagehide` an; im Callback selbst ruft er `Kern.sichtbarkeit_setzen(false)` und stößt die Sicherung an. Lücken über `sichtbar_luecke_ms` (Platzhalter 1 000) gelten als Versteckt und wieder Sichtbar. — Quelle: ADR-0003 §6
- **`journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` laufen nur in sichtbarer Zeit.** Der Host führt den Zähler `sichtbare_zeit_ms()` (ganze ms, Start 0, steigt nur bei sichtbarem Tab mit `Time.get_ticks_msec()`, steht im Zustand Versteckt und während einer Lücke über `sichtbar_luecke_ms` still, wird nicht gespeichert) und meldet ihn einmal je Iteration vor der Scheibe des Kerns, zuerst mit `Spielstand.sichtbare_zeit_setzen(ms)`, dann mit `Kern.sichtbare_zeit_setzen(ms)`. Der Host entscheidet nie über den Ablauf einer Frist. — Quelle: ADR-0003 §6 (Nachtrag V7, 2026-12-13)
- **Zeitzonenversatz nur aus `HostEingaenge.zeitzone_versatz_s()` (`src/host/host_eingaenge.gd`):** im Web `-round(Date.getTimezoneOffset()) · 60` Sekunden (Osten positiv), außerhalb des Webs 0; kein Zahlenwert, NaN, Inf oder Betrag über 1 440 Minuten ergibt 0; die Quelle ist über den Konstruktor injizierbar. — Quelle: ADR-0003 §3 (Nachtrag V6, 2026-12-13)
- **Startfehler meldet `Host.starten` nur über `Ergebnis.fehler` (einziger maschinenlesbarer Weg) und zusätzlich genau einmal je Fehler an die injizierbare Senke `Eingaben.fehler_senke` (`func(art: StringName) -> void`, Standard `push_error`).** — Quelle: ADR-0003 Key Interfaces (Nachtrag 2026-12-14)
- **Drosselung (`gedrosselt`) gilt bei Durchsatz-Proxy über `drossel_fenster_s` (Platzhalter 10 s) ab `drossel_faktor_pm` (Platzhalter 1 500 ‰) der Besuchs-Referenz, beim 30-Hz-Deckel oder über die Battery API unter `akku_min_pm` (Platzhalter 200) ohne Laden.** Aufheben nach `drossel_pause_s` (Platzhalter 120 s) mit Probefenster. — Quelle: ADR-0003 §7
- **Jeder `JavaScriptBridge.create_callback` wird in einem Feld bzw. als Mitgliedsvariable gehalten, und jede Callback-Funktion hat genau einen Parameter vom Typ `Array`.** — Quelle: ADR-0002 §3, ADR-0003 §6, Implementation Guidelines

**Regeldaten und Datenformat**

- **Drei Datenklassen in getrennten Dateien:** Klasse A `assets/data/regeldaten/regeldaten.json` (eine `regeldaten_version`, ein Abdruck je Abschnitt, in der Prüfsumme), Klasse B `assets/data/stellschrauben/vorgaben.json` und `stellschrauben.json`, Darstellung `assets/data/darstellung/weltkarte.json` und `hausfarben.json`. — Quelle: ADR-0004 §1
- **Ob ein Wert Klasse A oder B ist, entscheidet allein die Kern-Definition (A ändert Zustand oder Prüfsumme; B betrifft nur Rechenzeit, Speicher, Annahme oder Anzeige).** Ein neuer Wert wird beim Anlegen eingeordnet; die Einordnung steht im GDD des besitzenden Systems. — Quelle: ADR-0004 §1, Implementation Guidelines
- **Jeder Zahlenwert in Daten steht als JSON-String nach der Grammatik `zahl := ["-"] ziffern ["." nullen]` und läuft durch `Ganzzahl.lesen`.** `65.0` ergibt 65; `65.5`, `6.5e1`, `+65`, `065`, ` 65`, `65.`, `""` und rohe JSON-Zahlen ergeben `nicht_ganzzahlig`; Überlauf ergibt `bereich`. — Quelle: ADR-0004 §2, Implementation Guidelines
- **Ein Wert, den ein GDD als Bruch führt, steht in der Datei als Ganzzahl in Tausendsteln; der Schlüssel endet auf `_milli` (Beispiel `rumpf_fps_milli`: `"1000"` = 1 Bild/s).** — Quelle: ADR-0004 §2
- **Der Parser akkumuliert in int64 und prüft vor jedem Ziffernschritt auf Überlauf.** — Quelle: ADR-0004 §2, Implementation Guidelines
- **Abdruck: SHA-256 über `HashingContext`, 64 Hex-Zeichen klein, je Abschnitt über die kanonische Kodierung aus `src/gemeinsam/wertbaum/` nach Normalisierung.** Lader und Bauwerkzeug nutzen denselben Parser, Kodierer und Abdruck-Code. — Quelle: ADR-0004 §3, §7, Implementation Guidelines
- **Der Lader liefert ein unveränderliches `Regeldaten`-Objekt; Leser geben nur Ganzzahlen, `StringName` oder Kopien zurück.** Listen laufen aufsteigend nach Kennung, Distanzen nach (`hafen_a`, `hafen_b`). `Regeldaten.welt.hat_kennung(art, id)` dient Migrationen und Kommandoprüfungen. — Quelle: ADR-0004 §4, Implementation Guidelines
- **Feste Prüfreihenfolge beim Laden (Stufen 1 bis 6); gemeldet wird der erste Verstoß.** Klasse A ungültig: kein `Regeldaten`-Objekt, Spiel startet nicht. Aktive Klasse-B-Datei ungültig: ganze Datei abgelehnt, Vorgaben gelten, Protokoll; die Gruppe Nachweis-Schließzeiten fällt dabei getrennt je Gruppe zurück (ADR-0013 §2). Darstellungsdaten blockieren nie. — Quelle: ADR-0004 §5, Implementation Guidelines, ADR-0013 Entscheidung 2
- **Die Klasse B wird je Gruppe ganz angenommen oder ganz abgelehnt, nie feldweise (Gruppen: Brennpunkte und Maßnahmen, Reederei-Identität, Prognose, Nachweis-Schließzeiten). Ein Fehler in der aktiven Datei lässt nur seine Gruppe auf die Vorgaben zurückfallen; Invarianten nur innerhalb einer Gruppe, gegen Klasse A oder gegen vom Host gesetzte Werte.** — Quelle: ADR-0004 §5 (Nachtrag 2026-12-19), Implementation Guidelines, ADR-0013 Entscheidung 2
- **Schließzeiten des Nachweises (ADR-0013):** `schliessen_halten_ms` (Text, 250 bis 600) und `schliessen_max_ms` (Liste aus genau zwei Texten: [0] 700 bis 1 600 für ein Fenster, [1] 1 200 bis 2 400 für zwei Fenster, [1] ≥ [0]) stehen in `vorgaben.json` und `stellschrauben.json`. Der Lader prüft sie als eigene Gruppe mit `WeltSchema.NACHWEIS_SCHLIESSZEITEN` in Stufe 4 (Verstoß: Spiel startet nicht) und Stufe 5 (Protokoll, nur diese Gruppe fällt auf die Vorgaben zurück; andere Gruppen bleiben unberührt, und umgekehrt). — Quelle: ADR-0013 Entscheidungen 1 und 2
- **Der Lader legt das Ergebnis als `LadeBefund.nachweis_schliesszeiten` ab: ein unveränderliches `NachweisSchliesszeiten` (`src/welt/nachweis_schliesszeiten.gd`) mit nur Gettern und Ganzzahlen, `null` nur bei `verstoss_a`. Der Host reicht es beim Aufbau an Einstieg und Karte, an nichts sonst.** — Quelle: ADR-0013 Entscheidungen 3 und 4, Key Interfaces
- **Pflicht-Invarianten INV-1 bis INV-3 und die Querbedingungen aus ADR-0004 §6 prüft der Lader; für die neuen Klasse-B-Werte aus ADR-0001, ADR-0002, ADR-0003 und ADR-0007 prüft er die sicheren Bereiche der jeweiligen ADR.** — Quelle: ADR-0004 §6
- **Der Lader bekommt die Dateiinhalte als Text; `FileAccess` ruft nur der Host.** — Quelle: ADR-0004 Key Interfaces
- **Das Bauwerkzeug ist headless GDScript unter `tools/weltdaten/`, läuft vor dem Export in der CI und bricht bei jedem Verstoß ab; `tools/` ist vom Export ausgeschlossen.** Werkzeug-Konstanten liegen in `tools/weltdaten/werkzeug.json`. Das Werkzeug prüft `kennungen.json`; eine Kennung wird nie wiederverwendet. — Quelle: ADR-0004 §7, Implementation Guidelines
- **Ein Deploy mit neuer `regeldaten_version` verwirft beim nächsten Laden Zwischenstände und offene Kontrollverläufe („nicht ermittelt (Regeländerung)“).** Eine Änderung nur an Klasse B erhöht die Version nicht. — Quelle: ADR-0004 §9, ADR-0006 §3
- **Mantel von `regeldaten.json`:** ein Bündel `{"regeldaten_version": "…", "welt": {...}, "kern": {...}, …}`; die `regeldaten_version` steht genau einmal auf oberster Ebene, jeder Abschnitt ist eine Tabelle unter dem Schlüssel seines Systems und trägt seinen Abdruck selbst unter `abdruck`. Listenschlüssel von `welt`: `regionen`, `haefen`, `distanzen`, `schiffsklassen`; die drei Namen der Schiffsklasse (`schiffsklassen`, `schiffsklasse`, `&"klasse"`) werden nicht vereinheitlicht. — Quelle: ADR-0004 §1 (Nachtrag V2, 2026-12-13)
- **Formate von `hausfarben.json`, `weltkarte.json`, `kuesten.json` (Küstenlinien in eigener Datei, nicht in `weltkarte.json`), `regeldaten_quelle.json`, `abdruecke.json` und `kennungen.json` stehen in der Dateitabelle von ADR-0004 §1; Leser und Werkzeuge halten sich daran.** — Quelle: ADR-0004 §1 (Nachträge 2026-12-13, freigegeben bis 2026-12-14)

**Test- und Messinfrastruktur**

- **Tests laufen mit gdUnit4 6.2.3 headless mit dem Befehl aus `project.yaml` (`commands.test`, `tools/ci/run-tests.sh`); auf einem frischen Klon geht `godot --headless --import` voraus.** Jeder Exit-Code außer 0 ist ein Fehlschlag, auch 101; „No test cases found“ gilt als Fehlschlag (Exit 3). — Quelle: ADR-0008 §1, Implementation Guidelines
- **Verzeichnisse und Namen:** Testwurzel plus Epic-Name: Unit-Tests `tests/unit/<epic>/`, Integrationstests `tests/integration/<epic>/`, Fixtures `tests/fixtures/<epic>/` (zum Beispiel `tests/unit/simulationskern/`; abweichende Pfade in GDDs gelten als veraltet), Testhilfen `tests/support/` (nur von `tests/` geladen), Browser und Golden-Run `tests/integration/web/`. Dateien `<system>_<feature>_test.gd`, Funktionen `test_<szenario>_<erwartung>()`, jeder Test mit Arrange, Act und Assert. — Quelle: ADR-0008 §2, Implementation Guidelines, ADR-0005 §14 (Nachtrag 2026-12-12)
- **Fakes (`FakeUhr`, `FakeScheibe`, `FakeSichtbarkeit`, `FakeSpeicher`) liegen in `tests/support/fakes/` und sind konkrete Unterklassen der Port-Basisklassen.** `FakeScheibe` arbeitet ereigniszählend, nicht zeitmessend. Jeder Fake ist selbst getestet. `mock()` und `spy()` auf einen konkreten Fake sind erlaubt. — Quelle: ADR-0008 §3, Implementation Guidelines
- **Unit-Tests nutzen Fakes für Uhr, Scheibe, Sichtbarkeit und Speicher; jeder Test baut seinen Zustand selbst auf und ab; Knoten werden mit `auto_free` freigegeben.** — Quelle: ADR-0008 Implementation Guidelines
- **Determinismus-Tests: Nachholen gleich Sekunde für Sekunde, Speichern und Laden, Reihenfolge-Unabhängigkeit, Fork, bekannte Antworten, Fehlerzähler und Architektur-Scans** (im Kern 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale und transzendente Funktionen, 0 UI-Bezüge; im Nachweis 0 Fließkomma; in Messung 0 Aufrufe von `KommandoPort`). — Quelle: ADR-0008 §4
- **Tests mit absichtlich erhöhtem Zähler tragen `erwartet_fehler` im Namen der Testsuite; alle anderen scheitern bei E > 0 oder einem System-Zähler > 0.** — Quelle: ADR-0008 §4, ADR-0005 §13
- **Golden-Run: Headless-Referenz schreibt ein Ergebnis-JSON (Prüfsumme als Text); Chrome über Playwright gegen den HTTPS-Web-Build; Safari am iPhone über HTTPS-Server und Ergebnis-Upload, nicht über Playwright-WebKit; mit `log_voll`.** Der Golden-Run meldet E und alle System-Zähler; jeder Wert über 0 ist ein Fehlschlag. — Quelle: ADR-0008 §5, Implementation Guidelines, ADR-0002 §14
- **Seams liegen nur in einer eigenen Klasse `<System>Seams` je System, nicht in fachlichen Methoden, und bleiben außerhalb ihres Baus (Testbau bzw. Messbau) ohne Wirkung.** Ein Scan-Test prüft, dass `src/` keine Seam-Methode außerhalb der Seam-Klassen nennt; einzige Ausnahme ist `src/host/messbau_steuerung.gd`, die nur Messbau-Seams ruft. Neue Seams brauchen eine Zeile in der Tabelle von ADR-0008 §6 oder im ADR des Systems; ein Seam ohne Test wird entfernt. — Quelle: ADR-0008 §6, Implementation Guidelines
- **Sonden laufen nur im Messbau und ändern keinen Zustand; Sonden in Kern und Fachsystemen lesen `KernEinstellungen.messbau`.** `SpeicherSonde`: Desktop/Headless über `OS.get_static_memory_usage()`, Web über den Höchststand des WASM-Heaps. — Quelle: ADR-0008 §7
- **Schwellen (`c_max_us`, Budgets) liest ein Test aus der Klasse-B-Datei, nie aus einer Konstante im Test.** — Quelle: ADR-0008 §2, Implementation Guidelines
- **Jeder Fehlerfall-Test für einen Fake-Speicher-Modus enthält zusätzlich die Gegenprobe ohne Fehler; eine Regressionsprüfung scheitert zuerst gegen den ungefixten Code.** — Quelle: ADR-0008 Implementation Guidelines
- **Browser-, UI- und E2E-Prüfungen laufen über das Plugin `playwright@claude-plugins-official`; eine `@playwright/test`-Suite wird erst angelegt, wenn ein Web-Build vorliegt.** — Quelle: ADR-0008 §9, Implementation Guidelines

### Forbidden Approaches

- **Nie `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge` im Kern verwenden** — der Kern muss headless und deterministisch laufen — Quelle: ADR-0001 Entscheidung 1, Implementation Guidelines
- **Nie `OS.has_feature` im Kern** — Testbau und Messbau kommen nur über `KernEinstellungen` — Quelle: ADR-0001 Entscheidung 1, ADR-0005 §9
- **Nie `Dictionary`-Iteration im Kern** (auch nicht über Regeldaten) — Durchlaufreihenfolge muss geordnet sein — Quelle: ADR-0001 Implementation Guidelines, ADR-0004 Implementation Guidelines, ADR-0002 Key Interfaces
- **`PrognosePort` ändert nie den Simulationszustand** — er steuert nur Laufzustand und Rechnerlisten — Quelle: ADR-0001 Implementation Guidelines, ADR-0006 §2
- **Forks berühren nie Journal, Speicher oder Ereignisstrom, und kein Fork ruft je den `NachweisPort`** — Quelle: ADR-0001 Entscheidung 4, Implementation Guidelines
- **Nie den Kern als Godot-Knotenbaum mit Signalen bauen** — nicht headless, nicht billig kopierbar, Signalreihenfolge für Determinismus ungeeignet — Quelle: ADR-0001 Alternative 4
- **Kontrollverläufe nie parallel rechnen** — im Single-Thread bringt Parallelität keine Zeit, nur Speicher — Quelle: ADR-0001 Alternative 3, ADR-0006 Implementation Guidelines
- **Keine Kausal-Tag-Listen im MVP** (kein `tags_gekappt`, kein `tags_je_objekt_max`, keine Tag-Anteile der Prüfsumme) — Entscheidung des Nutzers 2026-11-23 — Quelle: ADR-0001 Entscheidung 5, Alternative 2, ADR-0004 §6
- **Nie einen zweiten `NachweisPort` anmelden** — Programmfehler, der Start scheitert — Quelle: ADR-0001 Entscheidung 3
- **Nie ein Schreiben vor `oncomplete` als bestätigt behandeln** — Quelle: ADR-0002 Implementation Guidelines
- **Nie einen Rundweg nach GDScript zwischen Wächterlesen und Schreiben** — IndexedDB schreibt eine Transaktion fest, sobald keine Anfrage mehr offen ist — Quelle: ADR-0002 §4, Implementation Guidelines
- **Nie int64-Werte als JS-Number über die Brücke** — Quelle: ADR-0002 §5, Implementation Guidelines
- **Nie `user://` / `FileAccess` für den Spielstand** — keine Bestätigung, zweiter Tab unsichtbar, Datenverlust in Spike 3 — Quelle: ADR-0002 §12, Alternative 1, Implementation Guidelines
- **Nie `localStorage` für Plätze, Journal oder kleine Einträge** — kein atomarer Wächter, Größe und Dauerhaftigkeit unbelegt — Quelle: ADR-0002 Alternative 2, Implementation Guidelines
- **Nie OPFS für den Spielstand** — kein atomarer Wächter, synchroner Zugriff nur im Worker, ungeprüft auf dem Referenzgerät — Quelle: ADR-0002 Alternative 3
- **Kein anderes Modul ruft `JavaScriptBridge` für den Spielstand** — Quelle: ADR-0002 §1
- **Nach einem gescheiterten Beanspruchen nie schreiben, bis zum Neuladen** — Quelle: ADR-0002 §17, Implementation Guidelines
- **Kein Code außer Host und Spielstand-Adapter verwendet `Time`, `OS`, `Engine` oder `JavaScriptBridge`** — Quelle: ADR-0003 Implementation Guidelines
- **Nie `OS.get_ticks_msec()`; stattdessen `Time.get_ticks_msec()` bzw. `Time.get_ticks_usec()`** — Quelle: ADR-0003 Implementation Guidelines, `deprecated-apis.md`
- **Nie einzelne Scheiben unter 10 ms als Messwert berichten** — Safari löst nur 1 ms auf — Quelle: ADR-0003 §4, Implementation Guidelines, ADR-0008 Implementation Guidelines
- **Sichern beim Verstecken ist nie der einzige Weg, Daten zu bestätigen** — `pagehide`/`visibilitychange` sind unzuverlässig (Spike 3) — Quelle: ADR-0003 §6, Implementation Guidelines
- **`low_processor_mode` nie ausschalten, um immer 60 Bilder/s zu zeichnen** — verletzt KN Regel 16 und AC-33 und das Akku-Ziel — Quelle: ADR-0003 Alternative 1
- **Nie Leerlauf mit gedrosselter Schleife bei offener Arbeit** — 72 s Rechenzeit würden bei 1 Hz über zwei Stunden dauern — Quelle: ADR-0003 Alternative 2, §5
- **Nie im Web Worker rechnen** — unverhältnismäßig, Determinismus neu zu belegen, Threads ungeprüft — Quelle: ADR-0003 Alternative 3
- **Drosselung nie nur über die Battery API erkennen** — Safari hat keine — Quelle: ADR-0003 Alternative 4
- **Zahlenwerte in Daten nie als JSON-Zahl schreiben oder lesen** — Godot liest JSON-Zahlen als Float, über 2^53 gehen Bits verloren — Quelle: ADR-0004 §2, Alternative 1, Implementation Guidelines
- **Nie `to_float`, `to_int`, `float()` oder `int()` auf den Rohtext eines Zahlen-Strings** — Quelle: ADR-0004 §2, Implementation Guidelines
- **Kein eigenes Textformat und kein Godot-Variant-Textformat (`ConfigFile`, `.tres`, `str_to_var`) für Regeldaten** — mehr Code ohne Gewinn bzw. Engine-Bindung des Formats — Quelle: ADR-0004 Alternative 2, Alternative 3
- **Klasse B nie in die Regeldaten-Datei legen** — jede Änderung verwürfe Zwischenstände und Nachweise — Quelle: ADR-0004 Alternative 4
- **Leser geben nie einen Setter oder eine Referenz auf interne Container heraus** — Quelle: ADR-0004 §4, Implementation Guidelines
- **Darstellungsdaten gehen nie in Abdruck, Version oder Prüfsumme ein; ein Hausfarben-Hex-Wert gelangt nie in Zustand, Prüfsumme oder Zwischenstand** — Quelle: ADR-0004 §4, Implementation Guidelines
- **`NachweisSchliesszeiten` und `IdentitaetGruendungsdaten` gehen nie an Kern, Fachsysteme, Nachweis oder Spielstand, nie über den `LesesichtPort` oder einen Snapshot und nie in Zustand, Prüfsumme, Zwischenstand, Abdruck oder `regeldaten_version`** — Quelle: ADR-0013 Entscheidung 4, ADR-0014 Entscheidung 4, beide Implementation Guidelines
- **`einstieg_nachweis_warten_ms` wird nie ein eigener Datenschlüssel** — sie ist abgeleitet (ADR-0013 Entscheidung 5) — Quelle: ADR-0013 Implementation Guidelines
- **Eine Kennung wird nie wiederverwendet** — Quelle: ADR-0004 Implementation Guidelines
- **`mock()` nie direkt auf eine `@abstract`-Port-Basisklasse** — Parse Error (geprüft 2026-12-07) — Quelle: ADR-0008 Implementation Guidelines
- **Unit-Tests berühren nie Dateisystem, Netzwerk, Datenbank, `Time` oder `OS`; Testreihenfolge darf nicht zählen** — Quelle: ADR-0008 Implementation Guidelines
- **Kein Testbau-Seam wirkt im Messbau; Sonden und Messbau-Seams hängen nie an `testbau`** — Quelle: ADR-0008 §6, Implementation Guidelines
- **Kein eigener Testläufer ohne gdUnit4** — Quelle: ADR-0008 Alternative 1
- **Golden-Run nie nur mit Playwright-WebKit als Safari-Nachweis** — kein Nachweis für Kern AC-49 und AC-50 — Quelle: ADR-0008 §5, Alternative 2
- **Keine zeitmessende Fake-Scheibe mit echter Uhr** — Tests müssen deterministisch sein — Quelle: ADR-0008 Alternative 3
- **Die Messliste `production/estimates/pruefpunkt-a-messliste.md` wird durch das Testgerüst nie geändert oder kopiert** — Quelle: ADR-0008 §8, Implementation Guidelines
- **Startfehler des Hosts gehen nie über `Kern.fehler_melden` oder einen `FehlerPort`** — E steht in der Prüfsumme — Quelle: ADR-0003 Key Interfaces (Nachtrag 2026-12-14)
- **Kein Platzhalter-Kommando wird gespeichert, und kein Leser erkennt einen Platzhalter am Besitzer 0** — Quelle: ADR-0001 Entscheidung 2 (Nachtrag 2026-12-14)
- **Ein zur Laufzeit verworfenes Journal-Kommando wird nie aus dem Log entfernt und nie durch einen Platzhalter ersetzt** — verschöbe Log-Indizes und Warteschlangen-Schlüssel; ein Platzhalter hält den Index nicht über Sichern und Laden — Quelle: ADR-0001 Entscheidung 2 (Nachtrag 2026-12-14)
- **Den Zeitzonenversatz nicht über `Time.get_time_zone_from_system()` lesen** — widerspricht TR-messung-002 — Quelle: ADR-0003 §3 (Nachtrag V6, 2026-12-13)
- **Keine Fristprüfung im Host (`frist_abgelaufen(art)`), kein eigener Lese-Port für die sichtbare Zeit, kein Feld in den Scheiben-Aufrufen** — Quelle: ADR-0003 §6 (Nachtrag V7, verworfene Wege)
- **Nie einen `PackedByteArray` direkt an einen `JavaScriptObject`-Aufruf übergeben** — kommt in JS als `undefined` an — Quelle: ADR-0002 §5 (Nachtrag 2026-12-13)
- **Den Fensterzustand nie in den Abschnitt `kern` legen (kein Sprung `kern` 3 → 4), und die Migration `fenster` 1 → 2 leitet nie Fensterzustand aus alten Daten ab** — das Versionswort von `kern` geht in die Prüfsumme ein; die Migration ist eine echte Kette, die nur einpackt, keine Toleranz — Quelle: ADR-0002 §8 (Nachtrag 2026-12-16)

### Performance Guardrails

- **Kern, Nachholen 48 h**: gemessen 414 ms (nur Kern, Spike 2) — Quelle: ADR-0001 Performance Implications
- **Kontrollverläufe**: sechs Verläufe hochgerechnet ≈ 2 525 ms je 48 h (Annahme D5, nicht gemessen); Kosten je Kontrollverlauf: rund 420 ms (Spike-Werte), 2 s (Platzhalter), 1 683 ms (gemessen mit künstlichen Ereignissen); die gültige Zahl liefert Prüfpunkt A — Quelle: ADR-0001 Entscheidung 3, Performance Implications
- **Nachweis-Vorlauf**: höchstens `nachweis_vorlauf_us` (vorläufig 2 000 000 µs) Wanduhr je Öffnen; Live kommt um höchstens diesen Betrag später — Quelle: ADR-0001 Entscheidung 3, Performance Implications
- **Ereignisgrenze**: kein Ereignis über `c_max_us` (2 000 µs, Klasse B) — Quelle: ADR-0001 Entscheidung 3, ADR-0002 §10, ADR-0005 §11
- **Zustandsspeicher**: höchstens 15 gleichzeitige Zustände (Live, 2 Zwischenstände, 1 Kontrollverlauf, bis zu 10 Prognose-Kopien, 1 Arbeitspuffer) zu je 442 KB, rund 6,6 MB, mit Sicherheitsfaktor 4 rund 26 MB (Schätzung); gemessen wird die WASM-Heap-Spitze gegen `memory_ceiling_mb` 512 — Quelle: ADR-0001 Entscheidung 4, ADR-0008 §7
- **Fork-Kopie**: Spike-Größe 442 KB in 0,56 ms — Quelle: ADR-0001 Entscheidung 4, ADR-0005 Performance Implications
- **Journal-Eintrag**: im Mittel 2,44 ms bis `oncomplete` (Spike 3), asynchron; Kodierdauer eines Platzes offen (Spielstand AC-42), gemessen in der jeweiligen Story — Quelle: ADR-0002 Performance Implications
- **Laden aus dem Cache**: Platzlesen, Datenprüfsumme, Migration und Journal-Auswahl zählen zu `load_cached_ms` 1000 — Quelle: ADR-0002 Performance Implications
- **Host im Leerlauf**: geschätzt unter 0,2 ms je Iteration (zu messen); bei offener Arbeit bis zu `budget_max_us` je Iteration — Quelle: ADR-0003 Performance Implications
- **Regeldaten-Prüfung beim Start (vorläufig)**: höchstens 100 ms für Stufen 1 bis 6 im MVP-Umfang, höchstens 250 ms bei 25 Häfen und 300 Distanzen, auf dem iPhone 18 Pro; gemessen als Summe über 100 Läufe geteilt durch 100 — Quelle: ADR-0004 §8, Performance Implications
- **Regeldaten-Speicher**: unter 1 MB im MVP, Rohtexte nach dem Laden freigegeben — Quelle: ADR-0004 Performance Implications
- **Sonden**: Werte unter 10 ms im Safari-Tab gelten als „nicht gemessen“; Headless-Zeiten sind nur Regressionshinweise; die Budgets des Referenzgeräts misst nur der Lauf auf dem iPhone — Quelle: ADR-0008 §7

---

## Core Layer Rules

*Gilt für: Fachsystem-Modulvertrag, Fachsysteme (`identitaet`, `liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`, `investitionen`, `ki`, `ereignisse`), Lesesichten*

### Required Patterns

**Modulvertrag `Fachsystem`**

- **Jedes Fachsystem erbt von `Fachsystem` (`src/kern/modul/fachsystem.gd`, `@abstract`, `RefCounted`, ohne Knoten); das ist die einzige Form, in der ein System beim Kern auftritt.** — Quelle: ADR-0005 §1, Implementation Guidelines
- **Abstrakte Pflichtmethoden:** `schluessel()`, `version()`, `abschnitt_schreiben(schreiber)`, `abschnitt_lesen(leser, version) -> bool`, `kopieren()`, `ereignisarten()`, `kommandoarten()`, `kommando_pruefen(kommando) -> PruefErgebnis`, `kommando_anwenden(kommando) -> Wirkung`, `ereignis_behandeln(ereignis)`. — Quelle: ADR-0005 Key Interfaces
- **Acht optionale Hooks mit Standardrumpf:** `startzustand_anlegen(gruendung, lesesichten)`, `nach_laden_ableiten(lesesichten)`, `abschluss_nach_aufruf()`, `invarianten()`, `fehlerzaehler()`, `apis_verdrahten(register: ApiRegister)`, `nach_laden(ladekontext: Ladekontext)`, `fork_verdrahten(port: KommandoPort)`. — Quelle: ADR-0005 §1, §2, Key Interfaces (Nachträge 2026-12-12 und 2026-12-13, freigegeben 2026-12-14)
- **`fork_verdrahten(port)` ruft nur `KernFork.erzeugen` für jede Kopie, nachdem der Fork seinen `KommandoPort` gebaut hat; ein Kommandos sendendes System (KI) verdrahtet sich darin auf den Port des Forks. Der Hauptverlauf ruft den Hook nie.** — Quelle: ADR-0005 (Nachtrag 2026-12-13, freigegeben 2026-12-14)
- **Lesesicht-Hook:** Jedes Fachsystem liefert seine Lesesicht über einen optionalen Hook der Basisklasse (Vorschlag `lesesicht() -> Lesesicht`, Standardrumpf null; die genaue Signatur legt die Umsetzungs-Story fest). — Quelle: ADR-0005 §3 (Nachtrag 2026-12-14, freigegeben 2026-12-15)
- **Folgeplan-Hook:** Ein System, das Ereignisse aus seinem eigenen Zustand plant, meldet sich vor dem Start mit `Kern.ereignisplan_anmelden(schluessel)` an und bietet `geplante_ereignisse() -> Array[Ereignis]` mit allen künftig geplanten Einträgen. — Quelle: ADR-0005 §1 (Nachtrag 2026-12-14)
- **Systemordnung ist eine Konstante im Kern: `identitaet`, `liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`, `investitionen`, `ki`, `ereignisse`.** Sie bestimmt die Reihenfolge von Abschnitten, Ableitungen, Hooks und Invarianten; die Registrierungsreihenfolge zählt nicht. Fehlt ein System oder kommt es doppelt vor, scheitert der Start. — Quelle: ADR-0005 §1
- **Host oder Testgerüst registriert jedes Fachsystem über `Kern.modul_registrieren(modul: Fachsystem)`; der Kern prüft beim Start, dass jede Stelle der Systemordnung genau einmal besetzt ist.** — Quelle: ADR-0001 Key Interfaces, ADR-0005 §1
- **Verdrahtung in zwei Phasen: Der Kern baut alle Fachsysteme ohne fremde Fachsystem-APIs; danach ruft er in Systemordnung bei jedem System genau einmal `apis_verdrahten(register)`, vor Laden und Gründung.** Über das `ApiRegister` erhält ein System nur die schmalen API-Objekte (`src/systeme/<system>/api/<system>_api.gd`, z. B. `LiniennetzApi`) und Port-Klassen (bisher `UmlaufQuelle`), die die Matrix erlaubt; eine Anfrage außerhalb der Matrix und ein zweiter Aufruf sind Startfehler. Ports und Objekte des Hosts (`KernEinstellungen`, Regeldaten, Weltdaten-API) bleiben Konstruktor-Abhängigkeiten. Jeder `KernFork` verdrahtet jede Kopie genau einmal mit seinem eigenen Register. Die Befüllung des Registers legt Simulationskern Story 008 fest. — Quelle: ADR-0005 §1, §8 (Nachtrag 2026-12-12)
- **Jede fremde Fachsystem-API kommt nur über `apis_verdrahten(register)`, im Hauptverlauf und in jeder Fork-Kopie; so holt auch Engpass die `WirtschaftApi` für `wert_ersatz`.** Eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen. Im Spielerbau ist eine fehlende API der Matrix ein Startfehler; der Rückfall „`wert_ersatz` ist 0“ gilt nur in Tests, die Engpass ohne Wirtschaft bauen. — Quelle: ADR-0005 §1, §8 (Nachtrag 2026-12-16)
- **Ein Fachsystem erhält dieselbe `KernEinstellungen`-Instanz wie der Kern im Konstruktor und liest sie nur.** — Quelle: ADR-0005 Implementation Guidelines, ADR-0001 Entscheidung 1
- **Phasen der Hooks:** Bei der Gründung ruft der Kern `startzustand_anlegen` in Systemordnung; nur `identitaet` wertet die Gründungsdaten aus, alle anderen lesen den Heimathafen über `identitaet_lesen()`; Investitionen baut im Hook den Startzustand nach Investitionen Regel 15 ohne Kommando-Log. Danach laufen `nach_laden_ableiten` in Systemordnung (nach Laden, Gründung und Fork). Nur beim Laden ruft der Kern danach `nach_laden(ladekontext)` in Systemordnung (Schritt 9 der Ladefolge, ADR-0002 §9: Kai-Zuweisung durch Engpass nach gestiegenem `start_kais`); dort darf ein System auch Lesesichten späterer Systeme lesen. Nach jedem abgeschlossenen Ereignis und Kommando ruft der Kern `abschluss_nach_aufruf()` in Systemordnung. Vor all dem läuft beim Start `apis_verdrahten`. — Quelle: ADR-0005 §1, §2, ADR-0001 Entscheidung 7 (Nachtrag 2026-12-12)

**Zustandsabschnitt**

- **Jedes System schreibt und liest seinen Abschnitt in einer im Code dokumentierten, festen Feldreihenfolge über `AbschnittSchreiber` (Ganzzahl, Text, Bytes, Liste mit Länge, Tabelle mit aufsteigenden Schlüsseln); derselbe Code schreibt in Prüfsumme und Wertbaum.** Listen von Stammobjekten liegen aufsteigend nach `quelle`. — Quelle: ADR-0005 §2, Implementation Guidelines
- **`abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück; ein scheiternder Abschnitt lässt das ganze Laden scheitern.** — Quelle: ADR-0005 §2, ADR-0002 §8
- **Abgeleitetes (Fracht-Wegplan, Caches) gehört nicht in den Abschnitt; es wird in `nach_laden_ableiten` bzw. nach dem Fork neu gebaut oder, wenn unveränderlich, geteilt.** In der Ableitung liest ein System nur Lesesichten früherer Systeme. — Quelle: ADR-0005 §2
- **Schmutzmarken und Änderungsverfolgung werden in ausdrücklichen Methoden gesetzt.** Fracht rechnet den Wegplan beim ersten Lesen oder spätestens in `abschluss_nach_aufruf()` genau einmal neu. — Quelle: ADR-0005 §2, Implementation Guidelines

**Lesesichten, `LesesichtRegister`**

- **Eine Lesesicht ist eine Unterklasse von `Lesesicht` mit schreibgeschützter Schnittstelle, trägt `snapshot_id` und `gueltig_ab_s` und enthält nur Werte oder tiefe Kopien: `duplicate(true)` bei Array und Dictionary, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen; ein flaches `duplicate()` auf verschachtelten Werten ist verboten.** Ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht. Lesesichten am `LesesichtPort` dürfen je Snapshot-ID zwischengespeichert werden; das `LesesichtRegister` baut eine Sicht dagegen bei jedem `sicht(schluessel)` neu, ohne Zwischenspeicher. — Quelle: ADR-0005 §3, Implementation Guidelines (Nachtrag 2026-12-14)
- **Das `LesesichtRegister` eines Verlaufs fragt bei `sicht(schluessel)` das Modul dieses Verlaufs mit dem Zustandsschlüssel `schluessel` und baut die Sicht zum Zeitpunkt des Aufrufs; jeder `KernFork` hat sein eigenes Register über seine eigenen Kopien.** — Quelle: ADR-0005 §3 (Nachtrag 2026-12-14, freigegeben 2026-12-15)
- **Log-Lesesicht für Fachsysteme:** Das `LesesichtRegister` bietet `log_lesen(ab_index, max_n) -> Array[LogEintrag]` und `besuch_log_beginn() -> int` über das Log des eigenen Verlaufs; im Fork ist `besuch_log_beginn` der Wert des Hauptverlaufs beim Erzeugen des Forks. `LogEintrag.nutzdaten` ist eine tiefe Kopie (`duplicate(true)`) der Nutzdaten des angenommenen Kommandos ohne `neue_quellen`, beim Lesen erzeugt. Nur Brennpunkte und die Test-Messung lesen das Log, die KI nie. — Quelle: ADR-0005 §7 (Nachtrag 2026-12-15)
- **Besuchsgrenze `besuch_log_beginn()`:** Log-Länge im Moment, in dem `Besuch.oeffnen_feststellen` ein Öffnen feststellt; abgeleitet, nie gespeichert. Ohne Öffnen nach dem Laden gehört zum Besuch die längste Folge von Spielerkommandos ohne Platzhalter am Ende des Logs, in der jeder Abstand zwischen zwei Kommandos und der Abstand des letzten zu `zuletzt_aktiv` kleiner als `besuch_pause_s` ist. Journal-Kommandos zählen nicht zur Ableitung, liegen aber nach ihr und gehören immer zum laufenden Besuch. Ohne Öffnen seit dem Start und ohne Log ist der Wert 0. — Quelle: ADR-0005 §7 (Nachträge 2026-12-15 und 2026-12-16)
- **Innerhalb der Rechnung eines Verlaufs lesen Hooks und Kern-Aufrufer über das `LesesichtRegister` dieses Verlaufs (`sicht(schluessel)`, `laufzeit_s()`).** Jeder Verlauf hat genau ein Register; im `KernFork` immer dessen Register. Eine Lesesicht aus dem Register trägt `snapshot_id` = −1 und gilt nur bis zum Ende des Aufrufs. — Quelle: ADR-0005 §3, Key Interfaces, ADR-0001 Entscheidung 4
- **Berechnete Lesesichten ohne Zustand sind reine Funktionen des Snapshots, ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler.** — Quelle: ADR-0005 §3
- **Leserechte je Leser folgen der Tabelle „Lesewege“ in ADR-0005 §7** (z. B. KI liest nur `heimatregion` aus `identitaet_lesen()`; Brennpunkte und Test-Messung lesen die Log-Lesesicht; der Spielstand liest Abschnitte über `abschnitt_schreiben`). — Quelle: ADR-0005 §7
- **Nur `identitaet` hält den `HausfarbenLeser`; es erhält ihn vom Kern. Den Rückfall Minze `#40D0B0` hält `identitaet` als eigene Konstante.** Außerhalb des Kerns erhält ihn nur die statische Funktion `IdentitaetGruendungsdaten.bauen` desselben Moduls vom Host (ADR-0014). — Quelle: ADR-0005 §7, ADR-0004 §4, ADR-0014 Entscheidung 2
- **`identitaet` stellt `IdentitaetGruendungsdaten` (`src/systeme/identitaet/identitaet_gruendungsdaten.gd`) mit der reinen, statischen Funktion `bauen(regeln, hausfarben, name_max, ki_vergleichsformen)` bereit.** Sie setzt für einen leeren Hex-Wert dieselbe Minze-Konstante ein wie die Lesesicht und leitet den Heimathafen-Namen mit derselben Funktion ab; das Objekt ist unveränderlich, gibt nur Kopien zurück und trägt keine Texte. Der Erbauer nennt nur Typen aus `src/welt/`, keine Klasse eines anderen Fachsystems. — Quelle: ADR-0014 Entscheidungen 1 bis 3, Key Interfaces

**Kommandos und Kommandonummern**

- **Jede Kommandoart gehört genau einem besitzenden System und wird über `kommandoarten()` angemeldet; doppelte Arten lassen den Start scheitern.** Liniennetz, Schiffe, Engpass, Wirtschaft und Investitionen besitzen Kommandoarten, senden aber nicht. — Quelle: ADR-0005 §4, §7, ADR-0001 Entscheidung 2
- **Kommandoart-Nummern 0 bis 65 535, Klasse A in derselben Regeldatei wie die Ereignisart-IDs:** 1 `takt_setzen`, 2 `linie_aufloesen`, 10 `schiffszahl_setzen`, 20 `grundsatz_setzen`, 30 `kredit_aufnehmen`, 31 `kredit_tilgen`, 40 `linie_kaufen`, 41 `kai_kaufen`, 42 `schiff_kaufen`, 43 `region_erschliessen` (mit Accepted fest). Der Lader lehnt doppelte Nummern oder Namen und fehlende angemeldete Arten ab. Im Ereignisstrom erscheint eine Kommandoart als 65 536 + Nummer. — Quelle: ADR-0005 §4, ADR-0007 §3
- **Prüfreihenfolge von `kommando_pruefen`:** (1) Kern-Zustand (`nicht_live`, `wartet_auf_sicherung`), (2) Prüfung des besitzenden Systems in der Reihenfolge der GDD-Tabelle, (3) `quelle_erschoepft`. `nicht_gesichert` entsteht erst beim Journal-Schreiben. Jede Prüfkette hat einen Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen. — Quelle: ADR-0005 §4, Implementation Guidelines
- **`kommando_pruefen` ist wirkungsfrei**, auch für Teilprüfungen anderer Systeme; ein Testbau-Test vergleicht die Prüfsumme samt Zählern vor und nach jedem Aufruf. — Quelle: ADR-0005 §4, Implementation Guidelines
- **`kommando_anwenden` wiederholt die vollständige Prüfung, führt die Wirkung in Phase 255 aus und liefert `Wirkung` mit dem gezahlten Betrag.** Scheitert die wiederholte Prüfung: Spieler im Hauptverlauf E+1, KI ohne E, im Kontrollverlauf Ablehnung ohne E. — Quelle: ADR-0005 §4
- **Sender:** Die Entscheidungs-Oberfläche sendet alle Spielerkommandos (Besitzer 1, nur in Live, mit Journal); die KI-Reederei sendet im `ki_zug` höchstens ein Kommando (Besitzer 2 bis 4, Eingriffs-ID 0, ohne Journal); die Prognose sendet nur in den eigenen Fork; Testgerüst nur in Testbauten. Alle anderen Systeme senden nie. — Quelle: ADR-0005 §7, ADR-0001 Entscheidung 2
- **Der Kern nimmt Spielerkommandos nur im Zustand Live an.** — Quelle: ADR-0005 §7
- **`kauf_vorpruefen(besitzer, kommando)` ist eine wirkungsfreie Abfrage der Investitionen-Lesesicht am `LesesichtPort`, Aufrufer nur EO und KI (KI höchstens viermal je Zug).** — Quelle: ADR-0005 §7
- **Neue IDs im Kommando nur über die Nutzdaten-Schlüssel `stammobjekte_neu` (Ganzzahl, vom Sender), `neue_quellen` (vom Kern eingetragen, nie vom Sender) und `eingriff_anfordern` (Wahrheitswert, nur Spielerkommandos).** Besitzer 1 vergibt Stammobjekte in Bereich 0, alle anderen Besitzer in Bereich 1. Die Typprüfung der Nutzdaten bleibt Sache des Zielsystems. — Quelle: ADR-0005 §6 (Nachtrag 2026-12-13)
- **`Gruendung.stammobjekt_vergeben(besitzer, bereich)` vergibt Stammobjekte nur während `startzustand_anlegen`; außerhalb liefert sie `KEINE_QUELLE` und erhöht E.** — Quelle: ADR-0005 §1 (Nachtrag 2026-12-14)

**Ereignisse, Phasen, IDs**

- **Systeme melden Ereignisarten über `ereignisarten()` nur mit Namen; IDs und Phasen stehen in der Regeldatei der Ereignisarten (Klasse A).** Der Lader lehnt doppelte IDs oder Namen, Phasen außerhalb 0 bis 254, die ID 65535 und fehlende Namen ab. — Quelle: ADR-0005 §5
- **Ereignisart-IDs (mit Accepted fest):** 1 `nachfrage_wandel` (Phase 5), 2 `fracht_entsteht` (10), 3 `fracht_start`, 4 `nachfrage_phase`, 10 `liegezeit_ende` (20), 11 `abfahrt` (30), 12 `ankunft` (40), 20 `stichtag` (50), 30 `ki_zug` (60), 40 `ereignis_planen` (3), 41 `ereignis_beginn` (4), 42 `ereignis_ende` (4), 65535 `ART_PROGNOSE_SEED` reserviert. Jede spätere Änderung mischt alle Ziehungen neu und braucht eine neue Regeldaten-Version. — Quelle: ADR-0005 §5
- **Phase 255 ist für Kommandos reserviert; das Ereignis `ki_zug` läuft in Phase 60, sein Kommando wirkt in Phase 255.** — Quelle: ADR-0005 §5
- **`quelle = besitzer · 2^23 + laufnummer`; Besitzer 0 Welt, 1 Spieler, 2 bis 4 KI-Reederei, 5 bis 255 reserviert.** Das Konto jedes Besitzers ≥ 1 hat die reservierte letzte Laufnummer `besitzer · 2^23 + (2^23 − 1)`. — Quelle: ADR-0005 §6
- **Folgeplan, Einreihen:** Der Kern reiht `geplante_ereignisse()` bei der Gründung ein und nach jedem Ereignis und jedem angewendeten Kommando, jeweils für **alle** angemeldeten Systeme in Systemordnung, vor `abschluss_nach_aufruf` und vor dem Kommando-Haken des Nachweises. Eingereiht wird jeder Eintrag, dessen Identität `(art, quelle, nummer)` nicht in der Schlange steht und dessen Schlüssel größer als der laufende ist (nach einem Kommando der Schlüssel des Kommandos, Phase 255). Ein verworfenes Journal-Kommando reiht nichts ein; beim Laden wird nicht eingereiht. — Quelle: ADR-0005 §1 (Nachträge 2026-12-14, freigegeben 2026-12-14 und 2026-12-15)
- **Folgeplan, Identität:** eindeutig unter den gleichzeitig geplanten Einträgen eines Systems, nie die Zeit. Ein Folgetermin darf die Identität des eben gelaufenen Ereignisses tragen. Ein System nimmt einen gelaufenen Eintrag aus `geplante_ereignisse()` heraus oder liefert ihn nur mit Schlüssel kleiner oder gleich dem laufenden. — Quelle: ADR-0005 §1 (Nachtrag 2026-12-14)
- **Verlegen eines Termins:** Will ein System die Zeit eines eingereihten Termins ändern, vergibt es dem neuen Termin eine neue Nummer und erkennt den alten Eintrag beim Eintreffen an der Nummer als veraltet; es behandelt ihn ohne Wirkung und ohne Fehlerzähler (Muster Schiffe, `planungsnummer`). Ein Eintrag, den der Kern wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt, ist deshalb nicht veraltet. Feste Nummern (zum Beispiel 0) nur, solange das System die Zeit eines eingereihten Termins nie ändert. — Quelle: ADR-0005 §1 (Nachtrag 2026-12-16)
- **Diagnose `folgeplan_verlegung_verworfen`:** Im Testbau meldet der Kern einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit abweicht (Verschiebung durch `ereignisse_je_sekunde_max` ausgenommen), mit Art und Quelle. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht. — Quelle: ADR-0005 §1 (Nachtrag 2026-12-16)

**Fachaufrufe, Invarianten, Fehlerzähler**

- **Fachsysteme rufen sich innerhalb eines Ereignisses oder Kommandos direkt und synchron auf, ausschließlich in den Richtungen der Matrix in ADR-0005 §8.** — Quelle: ADR-0005 §8, Implementation Guidelines
- **Matrixpfade aus dem Nachtrag 2026-12-12:** Liniennetz liest `umlauf_s(haefen, bezugsklasse)` bei Schiffe über den Port `UmlaufQuelle`; Fracht liest `wert_ersatz(herkunft, ziel)` als Methode der `EngpassApi` (reine Funktion, kein Feld in `LadeRegeln`); Investitionen ruft im Startzustand die Teilwirkung `schiffszahl_setzen(linie, 1)` bei Schiffe ohne Kommando-Log; Engpass liest die wartende Ladung aus der Fracht-Lesesicht über das `LesesichtRegister`. — Quelle: ADR-0005 §8
- **Engpass liest die Lesesicht von Schiffe über das Register (`zustand` und `hafen` je Schiff), um Fehlaufrufe für ein Schiff am Kai zu erkennen. Schiffe ruft `kai_anfragen` vor dem Wechsel nach Am Kai oder Wartet auf Kai und `kai_freigeben` vor dem Wechsel aus Am Kai.** — Quelle: ADR-0005 §8 (Nachtrag 2026-12-14, freigegeben 2026-12-15)
- **Einziger erlaubter Wiedereintritt: Schiffe → Engpass `kai_freigeben` löst `kai_zugewiesen` bei Schiffe aus; im Rückruf kein weiteres `kai_anfragen` für dasselbe Paar (Besitzer, Hafen).** Die Tiefengrenze von 4 Ebenen (Vorschlag) ist ein Test-Invariant. — Quelle: ADR-0005 §8
- **Ein Scan-Test unter `tests/unit/simulationskern/` prüft, dass kein Fachsystem eine konkrete Klasse eines anderen nennt (erlaubt: `*Api`, `Lesesicht`, Port-Klassen der Matrix wie `UmlaufQuelle`); ein Aufrufprotokoll-Test prüft die Matrix in `SZ`.** — Quelle: ADR-0005 §8, §14 (Nachtrag 2026-12-12)
- **Fehlaufrufe: Zustand bleibt, E steigt über die einzige Methode `Kern.fehler_melden(art, schluessel)`; nur Ereignisse führt zusätzlich einen eigenen Zähler F.** — Quelle: ADR-0005 §8, §13
- **Invarianten lesen ausschließlich Lesesichten und laufen in Systemordnung; nach dem Laden in jedem Build einmal, im Testbau zusätzlich nach jedem Ereignis und Kommando.** — Quelle: ADR-0005 §9
- **Verstoß gegen eine Invariante nach dem Laden im Spielerbetrieb: Laden gelingt, E steigt je verletzter Invariante um 1, der Host protokolliert den ersten Fall lokal.** (Entscheidung des Nutzers 2026-12-12; „Laden scheitert“ ist verworfen.) — Quelle: ADR-0005 §9, Alternative 5, ADR-0002 §9 Schritt 10
- **Die CI prüft E und jeden System-Zähler (`fehlerzaehler()`) einzeln; F zählt nicht zusätzlich in E.** — Quelle: ADR-0005 §13, ADR-0008 §4
- **Ein Ereignis, das `c_max_us` überschreiten kann, teilt das besitzende System:** Teil verarbeiten, Fortschritt im eigenen Abschnitt merken, Folgeereignis derselben Art, Quelle und Sekunde mit größerer Nummer planen. — Quelle: ADR-0005 §11, Implementation Guidelines
- **Der Messbau erfasst über `KernEinstellungen.messbau` je Ereignisart Anzahl, Summe und Maximum der Kosten; ein Ereignis mit Maximum über `c_max_us` fällt im Messbau durch.** — Quelle: ADR-0005 §11, ADR-0008 §7

**Unicode-Namensvergleich (`identitaet`)**

- **Namensvergleich und -länge nur über das reine Modul `UnicodeNamen` im Fachsystem Identität (statische Funktionen, keine Knoten, keine Plattform-APIs): `erlaubt(cp)`, `nfc(text)`, `casefold(text)`, `vergleichsform(text)` = `nfc(casefold(nfd(text)))`, `laenge(text)` = Codepunkte von `nfc(text)`.** — Quelle: ADR-0011 §1
- **NFC nach UAX #15, beschränkt auf den Vorrat; die Paartabelle enthält jede Zusammensetzung, deren Teile im Vorrat liegen, auch mit Ergebnis außerhalb U+017F. Casefolding nach `CaseFolding.txt` Status C und F, ohne türkische T-Regeln.** — Quelle: ADR-0011 §2, §3
- **Die Tabellen erzeugt nur `tools/unicode/tabellen_erzeugen.py` nach `assets/data/text/unicode_namen.json` mit Kopf `unicode_version`; der Lader prüft Kopf und Form als Klasse A nach ADR-0004.** — Quelle: ADR-0011 §4
- **KI-Namen werden beim Laden einmal in `vergleichsform` gebracht; der Lader weist Daten ab, deren KI-Namen nicht schon in NFC stehen.** — Quelle: ADR-0011 §5
- **`vergleichsform` faltet U+2019 vor dem Casefolding zu U+0027; gespeichert und angezeigt wird der Name wie eingegeben.** — Quelle: ADR-0011 §6 (Entscheidung des Nutzers 2026-12-14, D1)

**GDScript-Form**

- **`@abstract` steht als Annotation in eigener Zeile vor `class_name`; abstrakte Methoden haben keinen Rumpf. Jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return`.** — Quelle: ADR-0005 Implementation Guidelines, `current-best-practices.md` (GDScript 4.5+ und 4.7)
- **Jede öffentliche Methode hat einen Doc-Kommentar; keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10.** — Quelle: ADR-0005 Implementation Guidelines

### Forbidden Approaches

- **Nie Godot-Signale, `call_deferred`, Autoloads oder einen Ereignisbus im Kern und in den Fachsystemen** — Verbindungsreihenfolge und Zeitpunkt gefährden die Bitgleichheit — Quelle: ADR-0005 §8, Alternative 1, Implementation Guidelines
- **Meldungen wie `takt_geaendert`, `linie_angelegt`, `linie_aufgeloest`, `kai_zugewiesen` nie als Kern-Ereignisse** — sie sind direkte Aufrufe; als Ereignisse kosteten sie Budget und verschöben die Wirkung — Quelle: ADR-0005 §8, Alternative 2
- **Keine Vermittlerklasse im Kern für Fachaufrufe** — Indirektion je Ereignis, Kern müsste Fachlogik kennen — Quelle: ADR-0005 Alternative 3
- **F nie über `Kern.fehler_melden` in E melden** — Quelle: ADR-0005 §13, Alternative 4
- **Kein Fachsystem nennt eine konkrete Klasse eines anderen Fachsystems (per `preload`, `load` oder `class_name`); nur `*Api`, `Lesesicht` und die Port-Klassen der Matrix (bisher `UmlaufQuelle`)** — Quelle: ADR-0005 §8, Implementation Guidelines (Nachtrag 2026-12-12)
- **Nie APIs anderer Fachsysteme im Konstruktor übergeben und keine eigene Verdrahtungsmethode je System (etwa `schiffe_verdrahten`); nie Arbeit für Schritt 9 der Ladefolge in `nach_laden_ableiten`** — Quelle: ADR-0005 §1, §2 (Nachtrag 2026-12-12)
- **Kein Aufruf außerhalb der Matrix aus ADR-0005 §8** — Quelle: ADR-0005 §8
- **Kein Fachsystem verwendet `OS`, `Time`, `Engine` oder einen `Node`** — Quelle: ADR-0005 Implementation Guidelines
- **Nie Zustand in Packed-Arrays über einen Setter beobachten** — seit 4.7 läuft der Setter beim Schreiben eines Elements nicht mehr — Quelle: ADR-0005 §2, Implementation Guidelines, `current-best-practices.md` (GDScript 4.7)
- **`kommando_pruefen` ändert nie Zustand, Zähler, Zufallsindex, Fehlerzähler und plant keine Ereignisse** — Quelle: ADR-0005 §4, Implementation Guidelines
- **Keine variadischen Argumente in Schnittstellen zwischen Systemen** — Signaturen sollen statisch prüfbar bleiben — Quelle: ADR-0005 Implementation Guidelines
- **Kein Fachsystem trägt, kopiert oder gibt Tags zurück** — Quelle: ADR-0005 §10, Implementation Guidelines
- **Ereignisart-IDs und Phasen stehen nie im Code; nur Namen** — Quelle: ADR-0005 §5, Implementation Guidelines
- **Eine Lesesicht aus dem `LesesichtRegister` wird nie zwischengespeichert; Lesesichten enthalten nie Referenzen auf Zustandsobjekte** — Quelle: ADR-0005 §3
- **Kein Fachsystem meldet einen der reservierten Schlüssel `einstieg`, `logbuch`, `messung` an** — der Build scheitert — Quelle: ADR-0005 §7, ADR-0002 §15
- **Kein anderes Fachsystem als `identitaet` hält den `HausfarbenLeser`** (außerhalb des Kerns nur `IdentitaetGruendungsdaten.bauen`, ADR-0014) — Quelle: ADR-0005 §7, ADR-0004 §4, ADR-0014 Entscheidung 2
- **Der Kern ruft `IdentitaetGruendungsdaten.bauen` nie, und kein `Identitaet`-Objekt hält das Ergebnis** — Quelle: ADR-0014 Entscheidung 2, Implementation Guidelines
- **Nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt** — Quelle: ADR-0002 §8
- **Keine Setzmethode des Hosts für fremde Fachsystem-APIs (etwa `wirtschaft_setzen`)** — Fork-Kopien erhielten die API nicht, und der Fork rechnet anders als der Hauptverlauf — Quelle: ADR-0005 §1, §8 (Nachtrag 2026-12-16)
- **Einen eingereihten Eintrag nie über den Folgeplan verlegen; keine feste Nummer für einen Termin, dessen Zeit sich ändern kann** — der Kern verwirft den neuen Eintrag, der alte läuft zur alten Zeit — Quelle: ADR-0005 §1 (Nachträge 2026-12-14 und 2026-12-16)
- **Ein nach `ereignisse_je_sekunde_max` verschobener Eintrag gilt nie wegen seiner späteren Zeit als veraltet** — Quelle: ADR-0005 §1 (Nachtrag 2026-12-16)
- **Den Folgeplan nicht nur beim System des laufenden Ereignisses oder Kommandos abfragen** — synchrone Fachaufrufe ändern den Plan anderer Systeme — Quelle: ADR-0005 §1 (Nachtrag 2026-12-14, freigegeben 2026-12-15)
- **Nie `TextServer.string_to_lower` für den Namensvergleich** — Kleinschreibung statt Casefolding (ß bleibt ß), keine NFC, sprach- und plattformabhängig — Quelle: ADR-0011 Alternative 1
- **Nie `String.normalize`/`toLowerCase` im Browser über `JavaScriptBridge`** — fehlt headless und im Golden-Run, verletzt ADR-0001 — Quelle: ADR-0011 Alternative 2
- **Nie nur `String.to_lower()` ohne NFC** — „e + Akzent“ und „é“ zählen verschieden, ß und ss bleiben verschieden — Quelle: ADR-0011 Alternative 3

### Performance Guardrails

- **Fachsysteme je Ereignis**: Kernkosten 8,0 µs (Spike 2), Planungsmittel `c_e_us` 38 µs (Platzhalter), Rest 30,6 µs je Ereignis für alle Fachsysteme; keine Aufteilung je System, gemessen in der Story, die `flotte_max` festlegt — Quelle: ADR-0005 §12, Performance Implications
- **KI-Zug**: `ki_zug_us` ≤ 380 µs (Planwert, Klasse B); zwischen 380 µs und `c_max_us` Warnung im Messbau, über `c_max_us` ein Befund für `technical-director`; im MVP wird nicht vorsorglich geteilt — Quelle: ADR-0005 §11
- **`kopieren()`**: muss die Größenordnung des Spike-Forks halten (442 KB, 0,56 ms) — Quelle: ADR-0005 Performance Implications
- **Ableitung nach dem Laden**: Teil der Ladezeit (`load_first_ms` 3 000, `load_cached_ms` 1 000), ungemessen — Quelle: ADR-0005 Performance Implications
- **Folgeplan-Einreihen**: Kosten je Schritt O(Summe der Planlängen aller angemeldeten Systeme), gemessen nach §12 — Quelle: ADR-0005 §1 (Nachtrag 2026-12-14, freigegeben 2026-12-15)
- **Log-Lesesicht**: `log_lesen` liefert höchstens `max_n` Einträge; Brennpunkte liest nur ab `besuch_log_beginn` — Quelle: ADR-0005 §7 (Nachtrag 2026-12-15)
- **`UnicodeNamen`**: je Tastendruck ein Durchlauf über höchstens 32 Codepunkte; Tabellen unter 50 KB (Schätzung) — Quelle: ADR-0011 Performance Implications

---

## Feature Layer Rules

*Gilt für: Prognose, Nachweis und Kontrollaufträge, Planer-Rechner*

### Required Patterns

- **Gemeinsame Schnittstelle `Rechner` (`@abstract`) mit `schritt(budget_us) -> int`, `fertig()`, `klasse()` (`&"prognose_abschluss"`, `&"prognose_lauf"`, `&"kontrolle"`) und `verwerfen()`.** Der Planer verteilt je Bild: Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Prognose (Abschlüsse ältester zuerst, dann sichtbarer Lauf, ab Erstanzeige mit `kontroll_anteil_min` geteilt), Kontrollverläufe. — Quelle: ADR-0006 §1
- **Rechner enden an Ereignisrändern und überschreiten das übergebene Budget höchstens um `c_max_us`.** — Quelle: ADR-0006 Implementation Guidelines
- **Prognose-Lauf:** n + 1 Forks, reihum Messpunkt für Messpunkt; Ergebnisse in die Ablage `prognose` (Verwaltungsdaten). Beim Bestätigen werden Kandidaten- und Basis-Fork zum Abschluss-Rechner. Bei Pausiert oder Rückfall nach Nachholen werden Lauf und Abschlüsse verworfen („Abgelegt unvollständig“); bei offener Oberfläche bleiben die Kandidaten, der Lauf geht nach „Wartet“. — Quelle: ADR-0006 §2
- **Steuerung über `PrognosePort` (`src/kern/prognose/prognose_port.gd`): `lauf_anfordern(quelle, kandidaten, anlass) -> int` mit Anlass `&"oeffnen"`, `&"wahl"`, `&"zurueck"`, `&"katalog_neu"`; `lauf_verwerfen(anlass)` mit `&"schliessen"`, `&"ueberdeckt"`.** Bestätigen läuft über `KommandoPort`, nicht über den Port. — Quelle: ADR-0006 §2, Key Interfaces
- **Der Port legt jede Anforderung in eine Warteschlange und gibt sofort eine Anforderungsnummer zurück; `Kern.bild()` verarbeitet die Warteschlange zu Beginn des nächsten Bildes in Aufrufreihenfolge, vor der Scheibe des Hauptverlaufs.** — Quelle: ADR-0006 §2, Implementation Guidelines, ADR-0001 Key Interfaces
- **Die Prognose verwirft Kandidaten ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1) und rechnet die ersten `massnahmen_je_brennpunkt`.** Jede Anforderung ersetzt den laufenden oder wartenden Lauf, außer im Sonderfall „doppelter Neustart“ (Anlass `&"katalog_neu"` mit gleicher gefilterter Liste wie der nach dem Bestätigen selbst gestartete Lauf). — Quelle: ADR-0006 §2
- **Anforderungsnummer:** ein einziger Zähler im Laufzustand (nicht in Verwaltungsdaten oder Prüfsumme), über die ganze Sitzung auch über `welt_gruenden` hinweg, nur ein Neuladen beginnt bei 1. Jede neu vergebene Nummer ist größer als jede frühere; eine unterdrückte Anforderung gibt die Nummer des selbst gestarteten Laufs zurück und vergibt keine neue. — Quelle: ADR-0006 §2
- **Rückmeldung an die Oberfläche nur über die Lesesicht der Prognose im Snapshot (Stufe, „lohnt ab“, Laufzustand, Anforderungsnummer).** — Quelle: ADR-0006 §2
- **Nachweis implementiert `NachweisPort`; Signaturen in ADR-0001 Key Interfaces.** Die Meldung `kommando_angenommen` an den Nachweis ist ein Port-Aufruf und kein Hook des `Fachsystem`-Vertrags; der Nachweis ist kein registriertes Fachsystem und hat keinen Zustandsabschnitt. — Quelle: ADR-0006 §3, ADR-0005 §7, ADR-0001 Entscheidung 3
- **Kontrollaufträge je Fenster:** je Maßnahme mit Platz ein Verlauf ohne sie, je Investition mit Platz einer ohne sie, ab zwei Plätzen ein Verlauf ohne alle. Je Auftrag: Eingriffs-ID, Kommando-Art, Ziel, alter und neuer Wert, gezahlter Betrag aus dem Kommando, Versuche, Status. — Quelle: ADR-0006 §3
- **Messen mit einer einzigen Funktion `messwerte_lesen(sichten: LesesichtRegister, t_s)` für Haupt- und Kontrollverlauf; fünf Werte nur für Besitzer 1; die Sekunde wird ausdrücklich übergeben.** Gesättigte Summanden setzen `gueltig` auf falsch. — Quelle: ADR-0006 §3, Key Interfaces, Implementation Guidelines
- **`HaltMarke` (`src/kern/nachweis/halt_marke.gd`) mit `t_s` und `vor_log_index`: Form (a) Sekundenende (`-1`), Form (b) vor einem neuen Eingriff mit dem Log-Index im Hauptverlauf.** Am Halt ruft der Planer `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, fork.register)`. — Quelle: ADR-0006 §3, Key Interfaces
- **Reihenfolge der Kontrollverläufe:** ältestes Fenster zuerst, im Fenster in Log-Reihenfolge, der Verlauf ohne alle zuletzt. Die Arbeitskopie entsteht aus dem Zwischenstand und wird nach dem Ende verworfen. Ergebnisse eines Fensters werden erst freigegeben, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind. — Quelle: ADR-0006 §3
- **Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.** — Quelle: ADR-0006 Implementation Guidelines
- **Bei Regeldaten-Wechsel verwirft der Lader Zwischenstände und offene Aufträge; Ergebnis „nicht ermittelt“ mit Grund „Regeldaten geändert“.** Betriebsregel: ein Versionssprung kostet jedem Spieler höchstens die offenen Nachweise von 2 Fenstern; das steht in den Release-Notizen. — Quelle: ADR-0006 §3
- **Die Zahl gleichzeitig lebender Zustände zählt nur ADR-0001 Entscheidung 4; die 10 Prognose-Kopien teilen sich auf höchstens 4 Lauf-Forks und 6 Abschluss-Forks auf.** — Quelle: ADR-0006 §4

### Forbidden Approaches

- **Der `PrognosePort` forkt oder rechnet nie im Aufruf** — Determinismus: Forks entstehen erst im nächsten `Kern.bild()` — Quelle: ADR-0006 §2, Implementation Guidelines
- **Die Prognose schreibt nie in Log, Journal oder Ereignisstrom; Steuerereignisse der Oberfläche sind keine Kommandos** — Quelle: ADR-0006 §2
- **Prognose-Forks werden nie gespeichert; Prognose-Abschlüsse werden nicht gespeichert und nach dem Laden fortgesetzt** — widerspricht Prognose Regel 15 — Quelle: ADR-0006 §2, Alternative 3, Implementation Guidelines
- **Ein Kontrollrechner rechnet nie über seine `HaltMarke` hinaus, auch mit Restbudget** — Quelle: ADR-0006 §3, Implementation Guidelines
- **Ein gesicherter Hauptwert wird nie überschrieben** — Quelle: ADR-0006 §3, Implementation Guidelines
- **Nie mehr als ein Kontrollrechner gleichzeitig** — Quelle: ADR-0006 Implementation Guidelines
- **Der Nachweis schätzt nie einen Wert; ohne fertigen Kontrollverlauf lautet das Ergebnis „nicht ermittelt“** — Quelle: ADR-0006 Implementation Guidelines
- **Der Nachweis sendet nie Kommandos und prüft keine** — Quelle: ADR-0005 §7, ADR-0001 Entscheidung 2
- **Keine getrennten, fest reservierten Budgets je Rechnerart** — verschenkt Budget — Quelle: ADR-0006 Alternative 1
- **Kontrollverläufe nicht nach jedem Besuch sofort im Hintergrund rechnen** — vor dem nächsten Öffnen fehlt die Zielzeit — Quelle: ADR-0006 Alternative 2
- **Kein Ereignisrand mitten in der Sekunde `t_ende` ist ein Messpunkt** — Quelle: ADR-0006 §3

### Performance Guardrails

*(Unterabschnitt ergänzt, weil ADR-0006 Zahlen nennt; das Skill-Template sieht ihn für diese Schicht nicht vor.)*

- **Kontrollverlauf über 48 h**: 1 683 ms gemessen mit künstlichen Ereignissen; sechs Verläufe hochgerechnet ≈ 2 525 ms (D5), wartet auf Messung A — Quelle: ADR-0006 Performance Implications
- **Prognose-Lauf**: 3,2 s (Spike-Werte) bzw. 15,5 s (Platzhalter), wartet auf Messung A — Quelle: ADR-0006 Performance Implications, ADR-0001 Entscheidung 3
- **Zwischenstände**: höchstens `zwischenstand_max` 2 × rund 442 KB, mit vollen Fachsystemen geschätzt bis 4-mal so viel — Quelle: ADR-0006 §3

---

## Presentation Layer Rules

*Gilt für: Karte und Netzdarstellung, Entscheidungs-Oberfläche (EO), Zeitraffer/Rückkehr/Logbuch, Einstieg, Identität (UI), Eingabe*

### Required Patterns

- **Lesen nur über Snapshots:** Nach `Kern.bild()` holt jeder Darstellungsknoten in seinem `_process` genau einmal `LesesichtPort.snapshot()` und liest in diesem Bild nur daraus. Ein `Snapshot` ist unveränderlich, `snapshot_id` steigt streng und ist nie −1. — Quelle: ADR-0007 §1, Key Interfaces, Implementation Guidelines
- **Die Darstellung darf Darstellungszustand halten (Kamera, Auswahl, offene Sheets, Lauf-Uhr), aber nie Spielzustand.** — Quelle: ADR-0007 §1
- **Die Darstellung liest nur über `LesesichtPort`, nie über das `LesesichtRegister`.** — Quelle: ADR-0005 §3
- **Nur die Entscheidungs-Oberfläche hält Referenzen auf `KommandoPort` und `PrognosePort`.** Sie ruft `kommando_pruefen` beim Öffnen eines Sheets und bei jeder neuen `snapshot_id`, solange ein Sheet offen ist; nach `kommando_senden` sperrt sie alle Primärknöpfe bis `kommando_bestaetigt` oder `kommando_abgelehnt`; es ist immer nur ein Kommando unterwegs. — Quelle: ADR-0007 §2, Implementation Guidelines, ADR-0006 §2
- **Die EO liest den Kern-Status über `LesesichtPort.kern_status()`; Meldungen, die dem Spielstand gehören, über dessen Lesesicht.** — Quelle: ADR-0007 §2
- **Die EO merkt sich die zuletzt von `PrognosePort.lauf_anfordern` erhaltene Anforderungsnummer; eine Prognose-Lesesicht mit gleicher oder größerer Nummer ist aktuell, eine kleinere wird nicht angezeigt.** — Quelle: ADR-0007 Implementation Guidelines, ADR-0006 §2
- **Vor dem Bestätigen eines Eingriffs, der einen Auftrag verdrängen würde, zeigt die EO „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“** (im Sheet als unterste Lesezeile des Kopfs über `daumen_oben`, im Bestätigungsstreifen als Zeile seines Texts); der Hinweis sperrt nichts und kostet keinen Tipp. — Quelle: ADR-0001 Entscheidung 3, ADR-0006 §3
- **Die Hausfarbe wird nur über `identitaet_lesen().hausfarbe_hex` gelesen; ist die Lesesicht leer, gilt Minze `#40D0B0`.** **Ausnahme (Hex-Ausnahme, ADR-0014 §5):** Das Gründungsblatt liest die Hex-Werte seiner Tupfen in allen drei Fällen, in denen es öffnet (leerer Speicher, „neue Welt“ aus einer bestehenden Welt, „neue Welt“ nach gescheitertem Laden), aus `IdentitaetGruendungsdaten.hausfarbe_hex`. Jede andere Anzeige der Hausfarbe, auch die der eben gegründeten Reederei nach dem Abgleiten des Blatts, liest weiter nur `identitaet_lesen().hausfarbe_hex`. — Quelle: ADR-0007 Implementation Guidelines, ADR-0004 §4, ADR-0005 §7, ADR-0014 Entscheidung 5
- **Das Gründungsblatt liest Hex-Werte, Schlüsselliste, Vorwahl (`vorwahl_schluessel()`), `name_max`, KI-Vergleichsformen und Heimathafen nur aus dem `IdentitaetGruendungsdaten`, das der Host beim Öffnen übergibt; Farbnamen und den Heimathafen-Namen löst es über Textschlüssel auf (`heimathafen_name_key()`, leer zeigt „—“). Es gibt `heimathafen()` unverändert an `Host.gruendung_bestaetigen`.** — Quelle: ADR-0014 Entscheidungen 1, 4, Implementation Guidelines
- **Die Darstellung erhält die Schließzeiten des Nachweises nur über `NachweisSchliesszeiten`, das der Host beim Aufbau übergibt (Einstieg; Karte, sobald ihr Epic sie braucht).** Der Einstieg rechnet `warten_ms` = `halten_ms()` + `max_zwei_fenster_ms()` (Startwerte 400 + 1 600 = 2 000), bei reduzierter Bewegung 0; die Formel gehört dem Einstieg, nicht dem Wertobjekt. Die Wartezeit läuft in sichtbarer Zeit über eine injizierte Zeitquelle. — Quelle: ADR-0013 Entscheidungen 4 und 5, Implementation Guidelines
- **Tests bauen `NachweisSchliesszeiten` und `IdentitaetGruendungsdaten` aus Fixtures oder Factory-Funktionen (`IdentitaetGruendungsdaten` über `bauen` aus `RI-Daten`); 400, 1 600, `#40D0B0`, `#B884F0` und 24 sind dort Grenzwerte der Akzeptanzkriterien.** — Quelle: ADR-0013 und ADR-0014 Implementation Guidelines
- **Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.** — Quelle: ADR-0007 Implementation Guidelines, ADR-0003 §2
- **Zeitraffer über `EreignisstromPort`:** `abonnieren(zeitraffer_us)` mit `zeitraffer_us` = `lauf_ms` · 1000 (0 = Überspringen), je Bild `t_lauf_melden(t_lauf)`, Entnahme im Pull-Verfahren mit `entnehmen(max_n)` als `PackedInt64Array` mit 6 Werten je Eintrag; Tipp, Überspringen oder reduzierte Bewegung führen zu `abmelden()`. — Quelle: ADR-0007 §3, Implementation Guidelines, ADR-0001 Entscheidung 1
- **Belegung der 6 Werte:** [0] Spielsekunde, [1] Art (Ereignisart-ID 0 bis 65 535 bzw. 65 536 + Kommandoart-Nummer), [2] `quelle`, [3] `besitzer`, [4] und [5] artabhängig nach der Tabelle in ADR-0007 §3. Im Strom stehen alle Ereignisse des Hauptverlaufs und von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen`. Der Zeitraffer zeichnet nur Einträge mit Wert 3 = 1. — Quelle: ADR-0007 §3, Key Interfaces, ADR-0005 §4
- **Logbuch-Zeilen kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer.** — Quelle: ADR-0007 §3
- **Die Test-Messung liest Käufe über `LesesichtPort.log_lesen(ab_index, max_n)` und sendet nichts.** Der `LesesichtPort` des Hauptverlaufs bietet zusätzlich `besuch_log_beginn()` mit derselben Bedeutung wie im `LesesichtRegister`. — Quelle: ADR-0007 §4, ADR-0005 §7 (Nachtrag 2026-12-15)
- **Render-on-Demand der Karte:** `queue_redraw()` nur bei neuer `snapshot_id` mit sichtbarer Änderung, laufendem Übergang, ziehendem Finger oder fälligem Bewegungstakt nach `bildrate` (`welle_fps`, sonst `rumpf_fps`, sonst 0). Der Bewegungstakt ist ein ganzzahliger Abstand in Millisekunden, gezählt mit `delta`; `rumpf_fps` liest die Karte als `rumpf_fps_milli` (Tausendstel, Startwert 1000, Bereich 200 bis 2 000), Abstand `1 000 000 / rumpf_fps_milli`. Zwischen Snapshots interpoliert die Karte nur fahrende Rümpfe. — Quelle: ADR-0007 §5
- **Die Karte meldet im Bild N mit `Host.zeichnen_angekuendigt(true)`, wenn sie in Bild N+1 zeichnen wird.** — Quelle: ADR-0007 §5, ADR-0003 §4
- **`KarteSeams` (`src/anzeige/karte/`) mit `zeichnen_erzwingen(an)` wirkt nur im Messbau (Schalter `messbau`, vom Host beim Aufbau gesetzt, nicht `testbau`); im Spieler-Preset kehrt der Aufruf sofort ohne Wirkung zurück.** Die Karte ruft `OS.has_feature` nicht selbst. — Quelle: ADR-0007 §5, Key Interfaces, ADR-0003 §1, ADR-0008 §6
- **Platzwahl in Schritten:** Ein neuer Snapshot mit geänderter Geometrie startet im nächsten Bild einen Lauf; je Bild bis `platzwahl_bild_us` (Platzhalter 4 000 µs, Klasse B) in fester Hafen-Reihenfolge, ein Hafen wird nie geteilt; Ergebnis gleich dem Lauf am Stück (Test). Jeder Schritt wird im Bild davor mit `Host.bildkosten_anmelden(platzwahl_bild_us)` angemeldet. Bis zum Ende zeichnet die Karte den alten Snapshot samt alter Platzwahl; ein neuer Snapshot mit geänderter Geometrie startet den Lauf neu. — Quelle: ADR-0007 §6, Implementation Guidelines
- **Eingabe:** Berührungen als `InputEventScreenTouch`/`InputEventScreenDrag`, nur der `index` des ersten Fingers zählt. Maus und Tastatur werden über den Ereignistyp bzw. `InputEvent.DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD` erkannt. `emulate_mouse_from_touch` bleibt an; die Karte verwirft Maus-Ereignisse mit `event.device == InputEvent.DEVICE_ID_EMULATION`. — Quelle: ADR-0007 §7, `deprecated-apis.md`, `current-best-practices.md` (UI and Input 4.7)
- **Doppelter Fokus (4.6):** Wahl und Druckzustand der EO sind eigener Darstellungszustand, kein Godot-Fokus; Fokus ohne Anzeige setzt Code mit `grab_focus(true)`. — Quelle: ADR-0007 §7, `current-best-practices.md` (UI 4.6)
- **Ein zentraler Knoten `EingabeSperre` regelt den Vorrang der Sperren; gesperrte Bereiche setzen `focus_behavior_recursive` bzw. `mouse_filter` rekursiv.** — Quelle: ADR-0007 §7
- **Die Live-Region des Zeitraffers nutzt `Control.accessibility_live` mit dem Typ `AccessibilityServer.AccessibilityLiveMode`.** — Quelle: ADR-0007 §7, Engine Compatibility, `deprecated-apis.md`
- **Reduzierte Bewegung:** Karte, Zeitraffer und EO lesen nur den wirksamen Wert des Felds „Bewegung reduzieren“ (System / An / Aus, Vorgabe „System“ folgt `prefers-reduced-motion`). Die Geräte-Einstellung liegt außerhalb des Spielstands. — Quelle: ADR-0007 §8
- **Eigenabschnitte:** Einstieg (`einstieg`) und Zeitraffer/Rückkehr/Logbuch (`logbuch`) implementieren `EigenabschnittQuelle` und setzen ihre Werte sofort im eigenen Speicher; bei einer neuen Welt liefert Zeitraffer für `logbuch` den leeren Wert. — Quelle: ADR-0002 §15, ADR-0005 §7

### Forbidden Approaches

- **Die Darstellung nutzt nie Kern-Interna, den Spielstand-Adapter oder `JavaScriptBridge` direkt** — Quelle: ADR-0007 Implementation Guidelines, ADR-0005 §7
- **Karte, Zeitraffer, Identität (UI) und Einstieg erhalten nie eine Referenz auf `KommandoPort`; ein Architektur-Scan prüft das** — Quelle: ADR-0007 §2, ADR-0005 §7
- **Kein Darstellungsknoten liest in einem Bild aus mehr als einem Snapshot** — Quelle: ADR-0007 Implementation Guidelines
- **Eine Prognose-Lesesicht mit kleinerer Anforderungsnummer wird nie angezeigt** — Quelle: ADR-0007 Implementation Guidelines
- **Die Darstellung rechnet nie selbst Hausfarben-Schlüssel in Hex um und liest nie die Farbtabelle** — Quelle: ADR-0007 Implementation Guidelines, ADR-0004 §4
- **Kein Darstellungsteil außer dem Gründungsblatt hält `IdentitaetGruendungsdaten`; die Darstellung hält nie `HausfarbenLeser`, `Darstellung` oder `LadeBefund` und setzt nie selbst Minze als Rückfall für einen Tupfen ein** — Quelle: ADR-0014 Implementation Guidelines, V5
- **Das Gründungsblatt nimmt den Heimathafen nie aus einer Lesesicht der alten Welt; weder Blatt noch Erbauer rechnen eine Vergleichsform der KI-Namen** — Quelle: ADR-0014 Implementation Guidelines, ADR-0011 §5
- **Die Darstellung lädt nie per `preload` oder `load` einen Pfad unter `src/systeme/`; sie nennt `IdentitaetGruendungsdaten` nur über den `class_name`** — Quelle: ADR-0014 Entscheidung 1
- **Die Darstellung liest nie `stellschrauben.json` oder `vorgaben.json` selbst und führt `schliessen_halten_ms`, `schliessen_max_ms` oder die Wartezeit (`2000`, `1600`) nie als Konstante; `einstieg_nachweis_warten_ms` ist kein Datenschlüssel** — Quelle: ADR-0013 Implementation Guidelines, V5
- **Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf** — Quelle: ADR-0007 Implementation Guidelines, ADR-0001 Entscheidung 7
- **Die Karte startet nie je Bild oder beim Ziehen eine Platzwahl** — Quelle: ADR-0007 Implementation Guidelines
- **Platzwahl nie am Stück mit Kern-Scheibe auf `budget_min_us`** — hält das Bildbudget nicht — Quelle: ADR-0007 Alternative 1
- **Die Karte erzwingt nie ein Bild, um den Kern rechnen zu lassen** — Quelle: ADR-0007 §5
- **Für AC-62 kein simuliertes Ziehen; erzwungenes Zeichnen nur über `KarteSeams.zeichnen_erzwingen`, und `zeichnen_erzwingen` wird außerhalb von `KarteSeams` und `MessbauSteuerung` nie genannt** — Quelle: ADR-0007 §5, ADR-0008 §6
- **Eingabecode nimmt nie `event.device == 0` oder Touch-Index 0 an** — Quelle: ADR-0007 §7, Implementation Guidelines, `deprecated-apis.md`
- **Der Zeitraffer entnimmt nie über ein Signal je Ereignis** — Pull-Verfahren hält die Bildzeit begrenzt — Quelle: ADR-0007 §3
- **Spielerkommandos und KI-Kommandos außer `linie_kaufen` und `region_erschliessen` stehen nie im Ereignisstrom; Forks schreiben nie hinein** — Quelle: ADR-0007 §3
- **Kein Kern-Status über die Spielstand-Lesesicht** — Quelle: ADR-0007 Alternative 2
- **Keine Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer** — Quelle: ADR-0007 Alternative 3
- **Darstellung und Test-Messung senden nie über `KommandoPort`** — Quelle: ADR-0005 §7, ADR-0007 §4

### Performance Guardrails

*(Unterabschnitt ergänzt, weil ADR-0007 Zahlen nennt; das Skill-Template sieht ihn für diese Schicht nicht vor.)*

- **Antwort auf Tippen**: höchstens 100 ms vom Touch-Ereignis bis zum ersten Bild mit sichtbarer Antwort, Web-Build auf dem iPhone 18 Pro, berichtet als Maximum, Werte als JSON in `production/qa/evidence/` — Quelle: ADR-0007 §5, ADR-0008 §7
- **Platzwahl**: höchstens `platzwahl_bild_us` (Platzhalter 4 000 µs) je Bild; mit Platzhaltern höchstens rund 5 Bilder (etwa 83 ms) hinter dem Snapshot der EO — Quelle: ADR-0007 §6, Performance Implications
- **Zeitraffer**: Lauf hält die 33-ms-Grenze (ZR AC-35); Ereignispuffer höchstens 3,1 MB — Quelle: ADR-0007 §6, Performance Implications
- **Schiffe AC-62**: mit 150 eigenen fahrenden Rümpfen mit Heckwelle mindestens 3 564 Bilder in 60 s bei erzwungenem Zeichnen — Quelle: ADR-0007 §5

---

## Global Rules (All Layers)

### Naming Conventions

| Element | Convention | Example | Source |
|---------|-----------|---------|--------|
| Classes | PascalCase | `KernEinstellungen`, `NachweisPort` | `naming.classes` in project.yaml |
| Variables | snake_case | `vor_log_index`, `snapshot_id` | `naming.variables` in project.yaml |
| Signals/Events | past_tense | `welt_angelegt`, `geschrieben` | `naming.signals` in project.yaml |
| Files | snake_case | `kern_einstellungen.gd`, `nachweis_port.gd` | `naming.files` in project.yaml |
| Scenes | snake_case | (noch keine Szene in den ADRs benannt) | `naming.scenes` in project.yaml |
| Constants | SCREAMING_SNAKE | `ART_PROGNOSE_SEED` | `naming.constants` in project.yaml |

Testdateien heißen `<system>_<feature>_test.gd`, Testfunktionen `test_<szenario>_<erwartung>()` — Quelle: ADR-0008 §2.

### Performance Budgets

| Target | Value | Source |
|--------|-------|--------|
| Framerate | 60 | `performance.target_framerate` in project.yaml |
| Frame budget | 16,67 ms | `performance.frame_budget_ms` in project.yaml |
| Draw calls | null, nicht gesetzt (erst nach dem ersten Bau-Profil) | `performance.draw_call_limit` in project.yaml |
| Memory ceiling | 512 MB (Höchststand des Wasm-Heaps; Annahme ohne Quelle) | `performance.memory_ceiling_mb` in project.yaml |
| Ladezeit erster Start | 3 000 ms | `performance.load_first_ms` in project.yaml |
| Ladezeit aus dem Cache | 1 000 ms | `performance.load_cached_ms` in project.yaml |
| Download gzip | 10 MB | `performance.download_gzip_mb` in project.yaml |
| WASM roh | 40 MB | `performance.wasm_raw_mb` in project.yaml |
| Durchsetzung | `warn` | `performance.enforce` in project.yaml |

### Approved Libraries / Addons

- gdUnit4 — zugelassen als Testläufer (headless); installiert ist Version 6.2.3 unter `addons/gdUnit4/` — Quelle: `technical-preferences.md` (Testing), ADR-0008 §1
- Sonst ist in `technical-preferences.md` keine Bibliothek eingetragen („None configured yet“) — Quelle: `technical-preferences.md` (Allowed Libraries / Addons)

### Forbidden Patterns (technical-preferences.md)

- In `technical-preferences.md` ist kein verbotenes Muster eingetragen („None configured yet“). Die verbotenen Muster dieses Manifests stammen aus den ADRs und der Engine-Referenz. — Quelle: `technical-preferences.md` (Forbidden Patterns)

### Forbidden APIs (Godot 4.7.2)

Diese APIs sind für Godot 4.7.2 veraltet oder umbenannt. Aufgenommen sind nur Einträge, die für ein 2D-Kartenspiel mit Renderer Compatibility im Single-Thread-Web-Export zutreffen; nicht eindeutige stehen unter „Offen“.

- `duplicate()` auf verschachtelten `Resource`-Bäumen — seit 4.5; stattdessen `duplicate_deep()` (Lesesichten, ADR-0005 §3) — Quelle: `deprecated-apis.md`, ADR-0005
- `OS.get_ticks_msec()` — seit 4.0; stattdessen `Time.get_ticks_msec()` (im Projekt ohnehin nur im Host)
- `yield()` — seit 4.0; stattdessen `await signal`
- `connect("signal", obj, "method")` und String-basiertes `connect()` — seit 4.0; stattdessen `signal.connect(callable)` mit typisierter Verbindung (im Kern und in Fachsystemen sind Signale ohnehin verboten, ADR-0005 §8)
- `instance()` / `PackedScene.instance()` — seit 4.0; stattdessen `instantiate()`
- `event.device == 0` zur Erkennung von Maus oder Tastatur — seit 4.7; stattdessen `event is InputEventMouse` / `InputEventKey` oder `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`
- `DisplayServer.AccessibilityLiveMode` für `Control.accessibility_live` — seit 4.7; stattdessen `AccessibilityServer.AccessibilityLiveMode`
- `RichTextLabel.ImageUpdateMask.UPDATE_WIDTH_IN_PERCENT` sowie `width_in_percent`/`height_in_percent` in `add_image()`/`update_image()` — seit 4.7; stattdessen `UPDATE_WIDTH_UNIT` bzw. `width_unit`/`height_unit` (gilt für UI-Code mit `RichTextLabel`)
- Muster: untypisierte `Array` / `Dictionary` — stattdessen `Array[Type]` und typisierte Variablen
- Muster: `$NodePath` in `_process()` — stattdessen eine mit `@onready var` gecachte Referenz
- Wenn verwendet (2D): `TileMap` → `TileMapLayer` (seit 4.3); `YSort` → `Node2D.y_sort_enabled` (seit 4.0); `VisibilityNotifier2D` → `VisibleOnScreenNotifier2D` (seit 4.0); `Navigation2D` → `NavigationServer2D` (seit 4.0)
- Source: `docs/engine-reference/godot/deprecated-apis.md`

### Required Patterns (current-best-practices.md)

- **Typisierte Überschreibungen erben den Rückgabetyp und brauchen ein explizites `return` (4.7).** — Quelle: `current-best-practices.md` (GDScript 4.7), ADR-0005 Implementation Guidelines
- **Das Schreiben eines Packed-Array-Elements ruft den Setter nicht mehr auf (4.7); wo der Setter laufen muss, das ganze Array zuweisen.** — Quelle: `current-best-practices.md` (GDScript 4.7), ADR-0005 Implementation Guidelines
- **`@abstract` für abstrakte Klassen und Methoden; abstrakte Methoden ohne Rumpf (4.5).** — Quelle: `current-best-practices.md` (GDScript 4.5+)
- **Lambdas erfassen Locals als Wert; geteilter Zustand nur über einen Referenztyp.** — Quelle: `current-best-practices.md` (GDScript 4.5+)
- **`CanvasItem`-Linien haben seit 4.7 keinen Antialiasing-Saum; Linien, die auf das alte Aussehen bauten, verbreitern.** — Quelle: `current-best-practices.md` (Rendering 4.7), ADR-0007 Engine Compatibility
- **Maus- und Tastatur-Ereignisse melden `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`; den Ereignistyp prüfen statt `device == 0`.** — Quelle: `current-best-practices.md` (UI and Input 4.7)
- **GDScript-Dateien mit `rg --glob "*.gd"` suchen, nie mit `rg --type gdscript`.** — Quelle: `current-best-practices.md` (Tooling)
- **Parse-Prüfung über `.claude/scripts/godot-parse-check.gd`, nicht über `--check-only` oder `--import`.** — Quelle: `current-best-practices.md` (Command Line)

### Cross-Cutting Constraints

- **Determinismus und Bitgleichheit Chrome/Safari tragen das Spiel:** kein freier Zufall, geordnete Durchläufe, Ganzzahlen statt Fließkomma in Kern, Nachweis und Daten, Golden-Run je Seed bitgleich. — Quelle: ADR-0001 Entscheidung 1 und Implementation Guidelines, ADR-0004 §2, ADR-0008 §4 und §5
- **Single-Thread-Web:** keine Threads, keine Worker, `thread_support=false`; ein Build mit Threads braucht eine neue ADR. — Quelle: ADR-0003 §1, Implementation Guidelines, Alternative 3
- **Plattformzugriff (`Time`, `OS`, `Engine`, `JavaScriptBridge`) nur im Host und im Spielstand-Adapter (`MessbauSteuerung` liegt im Host); `FileAccess` ruft nur der Host.** — Quelle: ADR-0003 §1, §2, Implementation Guidelines, ADR-0004 Key Interfaces
- **Klasse-B-Werte und Schwellen kommen aus den Stellschrauben-Dateien, nie aus Konstanten im Code oder Test.** — Quelle: ADR-0004 §1, ADR-0008 §2
- **Eine Story, die eine offene Messung trägt (Platz-Kodieren, Regeldaten-Startbudget, Ereignisbudget je System), misst sie über ihre Abnahmekriterien; diese Messungen stehen nicht in der Messliste.** — Quelle: ADR-0002 Performance Implications, ADR-0004 §8, ADR-0005 §12, ADR-0008 §8
- **Revisionsklausel ADR-0001 „Messung an Prüfpunkt A“ (Nutzer 2026-12-10):** Die Messungen D5-Rechenzeit, Dauerlast und Prognose-Laufzeit (S2-b) an Prüfpunkt A können ADR-0001 erneut öffnen; verfehlt eine ihr Budget, wird die ADR überarbeitet oder ersetzt. Werte wie `nachweis_vorlauf_us`, `vorlauf_anteil` und `kontroll_anteil_min` sind deshalb vorläufig. — Quelle: ADR-0001 Status
- **Revisionsklausel ADR-0003 „Messung an Prüfpunkt A“ (Nutzer 2026-12-10):** Die Messungen Dauerlast und Web-Verhalten (E4, E5) können ADR-0003 erneut öffnen. — Quelle: ADR-0003 Status
- **Revisionsklausel ADR-0006 „Messung an Prüfpunkt A“ (Nutzer 2026-12-10):** Die Messungen D5-Rechenzeit und Prognose-Laufzeit (S2-b) können ADR-0006 erneut öffnen. — Quelle: ADR-0006 Status
- **Klausel ADR-0002 „WebKit-Rollback-Test“ (Nutzer 2026-12-10):** Ob WebKit eine abgebrochene IndexedDB-Transaktion vollständig zurückrollt, ist NOT SOURCEABLE; der Nutzer nimmt das Risiko an. Absicherung sind Journal, zwei Plätze im Wechsel und Datenprüfsumme je Platz. Der Abbruchtest am iPhone bleibt geplant; scheitert er, wird ADR-0002 erneut geöffnet. — Quelle: ADR-0002 Status
- **Bei einem Engine-Upgrade sind die ADRs mit Knowledge Risk HIGH neu zu prüfen.** — Quelle: ADR-0002, ADR-0004, ADR-0005, ADR-0008 Engine Compatibility (Note)
- **Den Status einer ADR ändert nur der Nutzer oder `technical-director` auf seine ausdrückliche Bestätigung.** — Quelle: ADR-0001 bis ADR-0008, ADR-0011, ADR-0013 und ADR-0014 Status
- **Jeder Nachtrag zu einer Accepted ADR gilt erst mit der Freigabe des Nutzers; bis dahin gilt der freigegebene Wortlaut bzw. der Code als benannte Abweichung.** — Quelle: ADR-0001, ADR-0002, ADR-0005 (Nachträge 2026-12-13 bis 2026-12-16)

#### Zu prüfen (Verification Required, keine gesicherten Fakten)

- Bitgleichheit Chrome/Safari im Golden-Run mit vollen Fachsystemen; Packed-Array-Elementschreiben ohne Setter verliert keine Zustandsänderung — Quelle: ADR-0001 Engine Compatibility
- WebKit-Rollback abgebrochener Transaktionen (auch für `LWBruecke.journal_ersetzen`, bisher nur per Textprüfung abgedeckt) — Quelle: ADR-0002 Engine Compatibility (Nachträge 2026-12-13). Entschieden und belegt seit 2026-12-13, nicht mehr offen: `PackedByteArray` an JS (kommt als `undefined` an, Base64 gilt), 16-Byte-Schlüssel und `DataView.getBigInt64` auf Chromium und iPhone (iOS 27.2.1), Base64-Auffüllung von `raw_to_base64`, Laden des Brücken-Skripts aus `res://`.
- Ob `String` in Godot 4.7.2 normalisiert: beantwortet (keine Normalisierungs- oder Casefold-Methode, `"é".length()` ist 2); offen bleibt T2 aus ADR-0011 — Quelle: ADR-0011 Engine Compatibility
- `_process` mit `low_processor_mode=true` im vollen rAF-Takt; Wirkung von `Engine.max_fps` im Web; `visibilitychange`-Callback vor dem Einfrieren; iOS-Stromsparmodus auf 30 Hz; Wirkung von `OS.low_processor_usage_mode_sleep_usec` im Web — Quelle: ADR-0003 §5, §6, Engine Compatibility
- `JSON.parse` liefert Strings unverändert und per `typeof` unterscheidbar; gleicher SHA-256-Abdruck in Web, Chromium und headless; `*.json` unter `assets/data/` ohne Import-Umwandlung im Export — Quelle: ADR-0004 Engine Compatibility
- `@abstract`-Form parst und verhindert `Fachsystem.new()`; Override ohne `return` wird abgelehnt; Packed-Arrays als Rückgabe Referenz oder Kopie; `make_read_only()` ist keine tragende Annahme — Quelle: ADR-0005 Engine Compatibility
- Rechenzeiten an Prüfpunkt A; bitgleiche Kontrollverläufe Chrome/Safari — Quelle: ADR-0006 Engine Compatibility
- Platzwahl-Dauer am Gerät; echter `render_us`; doppelter Fokus am Gerät; `DEVICE_ID_EMULATION` bei Web-Touch — Quelle: ADR-0007 Engine Compatibility
- WASM-Heap-Sonde in Safari-Tab und Home-Screen-App; Playwright-Chromium mit dem HTTPS-Web-Build; Messpunkte der Antwortzeit-Sonde im Web — Quelle: ADR-0008 §7, Engine Compatibility

#### Offen (Unresolved)

- **`journal_eintraege_max`:** nur Zähler und Protokoll, keine Ablehnung, bis der Nutzer die GDD-Folge-Änderung freigibt. — Quelle: ADR-0002 §11
- **KI-Kommandos im Ereignisstrom:** Ob `linie_kaufen` und `region_erschliessen` bleiben, ist eine Nutzerentscheidung; bis dahin gilt „bleiben“. — Quelle: ADR-0007 §3
- **Fork und Journal-Vorprüfung:** Ein Fork erbt `journal_pruefung_setzen` nicht (`EreignisLauf.duplizieren`); ein Fork, der vor dem Lauf eines Journal-Kommandos mit Quelle 1 abzweigt, ist bis zur Korrektur nicht verlässlich (simulationskern/story-055 AC-B4). — Quelle: ADR-0001 Entscheidung 2 (Nachtrag 2026-12-14)
- **Abschnitt `kern` älterer Versionen (1, 2) wird tolerant gelesen statt migriert; vor dem ersten Release mit Spieler-Plätzen ersetzt ein Migrationsschritt 2 → 3 den toleranten Leser.** Der erste Platz einer neuen Welt trägt Seed und Zufall noch nicht (story-055 AC-B2). — Quelle: ADR-0002 §6, §8 (Nachtrag 2026-12-14)
- **`LesesichtRegister` befüllen und Log-Lesesicht:** Beide Nachträge brauchen eigene Stories im Epic Simulationskern; bis dahin liefert `sicht()` im echten Kern null. — Quelle: ADR-0005 §3, §7 (Nachträge 2026-12-14 und 2026-12-15)
- **Nicht aufgenommen, weil nicht in einer ADR:** Kern-Invariante „kein Ereignis (außer Kommandos aus einer Wiedergabe) liegt vor der Laufzeit“ (Vorschlag in `production/sprints/sprint-020-adr-entwuerfe.md`); „Lesewege ändern E nie, fehlende Lesesicht einmal beim Verdrahten melden“ (B9) und Messszenen unter `src/host/messbau/` (B18) aus `production/sprints/sprint-020-td-befunde.md`. Sie werden Regeln erst mit einem freigegebenen ADR-Nachtrag.
- **Engine-Einträge, deren Geltung unklar ist (nicht als Verbot aufgenommen):** `Compositor` + `CompositorEffect` statt manueller Post-Process-Ketten (Verfügbarkeit im Renderer Compatibility unklar); `Texture2D` → `Texture` bei Shader-Standardtexturen (ob das Projekt Shader nutzt, ist offen); `AnimationPlayer.method_call_mode`/`playback_active` → `AnimationMixer` (ob `AnimationPlayer` genutzt wird, ist offen); `AudioEffectSpectrumAnalyzer.tap_back_pos` entfernt (Audio-Nutzung offen); Addons über den Asset-Store-Arbeitsbereich statt AssetLib (Editor-Ablauf, kein Code). — Quelle: `docs/engine-reference/godot/deprecated-apis.md`, `current-best-practices.md`
- **Ausgelassene Engine-Einträge (treffen nicht zu):** `VisibilityNotifier3D`, `Navigation3D`, `get_world()`, `EditorSceneFormatImporterFBX`, `Skeleton3D.bone_pose_updated`, `EditorSceneFormatImporter.IMPORT_*`, GodotPhysics3D → Jolt (alle 3D bzw. 3D-Import). — Quelle: `docs/engine-reference/godot/deprecated-apis.md`
