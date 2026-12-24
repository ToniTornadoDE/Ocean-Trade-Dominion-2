## Wurzelknoten der Hauptszene und Besitzer der Hauptschleife (ADR-0003 §2).
##
## Der Host ruft in [method _process] genau einmal [method Kern.bild] auf und ist der einzige Knoten,
## der das tut. Seine [member Node.process_priority] liegt unter der jedes Darstellungsknotens, damit
## die Kern-Scheibe eines Bildes vor der Darstellung läuft und diese den Snapshot dieses Bildes liest.
## `application/run/low_processor_mode=true` steht dauerhaft in `project.godot`.
##
## Schleifenreihenfolge (ADR-0003, Diagramm): Takt messen, Budget, [code]Kern.bild()[/code]. Die Schritte
## Sichtbarkeit und Lücke, Drossel-Fenster, Fristen und Leerlauf ergänzen die Stories 012 bis 017 an
## den mit "Platz für Story" markierten Stellen.
##
## Verdrahtung von Kern, Ports und Spielstand ist Story 009: [method starten] baut sie aus [Eingaben]
## und ruft [method verdrahten]. Bis dahin tut [method _process] nichts. Die Meldung bei einem Verstoß
## in Klasse A ist Datenlieferung ([constant MELDUNG_DATEN_BESCHAEDIGT]); den Bildschirm dazu baut
## das Einstieg-Epic (`design/ux/einstieg.md`).
class_name Host
extends Node

## Priorität des Hosts. Darstellungsknoten behalten die Standardpriorität 0 oder höher.
const HOST_PRIORITAET: int = -1000

## Pfade der Regeldaten-Texte, die [method produktions_eingaben] liest (ADR-0003 §2: Dateizugriff nur im Host).
const PFAD_REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const PFAD_VORGABEN: String = "res://assets/data/stellschrauben/vorgaben.json"
const PFAD_STELLSCHRAUBEN: String = "res://assets/data/stellschrauben/stellschrauben.json"
const PFAD_DARSTELLUNG: String = "res://assets/data/darstellung/weltkarte.json"
const PFAD_HAUSFARBEN: String = "res://assets/data/darstellung/hausfarben.json"
## Küstenlinien der Karte (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1); fehlt die Datei, zeichnet die Karte kein Land.
const PFAD_KUESTEN: String = "res://assets/data/darstellung/kuesten.json"
const PFAD_HOST_WERTE: String = "res://assets/data/host/host_werte.json"
const PFAD_SPIELSTAND_WERTE: String = "res://assets/data/spielstand/spielstand_werte.json"
const PFAD_LADEBILDSCHIRM: String = "res://assets/data/darstellung/ladebildschirm.json"
## Darstellungswerte der Karte (karte/001).
const PFAD_KARTE: String = "res://assets/data/darstellung/karte.json"
## Texte des Einstiegs (einstieg/005 und 008): Hinweisband und Installationsanleitung.
const PFAD_EINSTIEG_TEXTE: String = "res://assets/data/darstellung/einstieg_texte.json"
## Darstellungswerte der Installationsanleitung (einstieg/008).
const PFAD_ANLEITUNG: String = "res://assets/data/darstellung/anleitung.json"
## Erste Auftrags-ID der Anzeigeart-Abfrage. Die Ladepipeline zählt ab 1 mit eigenem Zähler; die Abfrage läuft zugleich
## und darf ihre IDs nicht treffen, weil der Adapter nur über die ID zuordnet.
const UMGEBUNG_ERSTE_AUFTRAG_ID: int = 1_000_000
## Szene der Installationsanleitung (einstieg/008); der Host hängt sie an, wenn der Einstieg sie wählt.
const ANLEITUNG_SZENE: PackedScene = preload("res://src/anzeige/einstieg/anleitung.tscn")
## Szene der Karte (karte/001); der Host hängt sie beim echten Spielstart vor dem Ladebildschirm an.
const KARTE_SZENE: PackedScene = preload("res://src/anzeige/karte/karte.tscn")
## Szene des Ladebildschirms (einstieg/003); der Host hängt sie beim echten Spielstart als Kind an.
const LADEBILDSCHIRM_SZENE: PackedScene = preload("res://src/anzeige/einstieg/ladebildschirm.tscn")
## Fehlerart: Eine Pflichtdatei der Hauptszene fehlt ([member Ergebnis.fehler_grund]: "Datei fehlt: <pfad>").
## Das ist ein Ladefehler des Builds, kein Verstoß der Regeldaten; die Meldung "Spieldaten beschädigt" bleibt aus.
const FEHLER_DATEI_FEHLT: StringName = &"datei_fehlt"

## Wörtliche Meldung bei einem Verstoß der Klasse A (Weltdaten GDD, ADR-0004 Abschnitt 5).
const MELDUNG_DATEN_BESCHAEDIGT: String = "Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update."
## Fehlerart: Regeldaten mit Verstoß in Klasse A.
const FEHLER_DATEN: StringName = &"daten_beschaedigt"
## Fehlerart: Feature-Tags `testbau` und `messbau` zugleich (Programmfehler).
const FEHLER_TAGS: StringName = &"tags_widerspruch"
## Fehlerart: Werte des Scheibenbudgets fehlen oder sind ungültig.
const FEHLER_SCHEIBEN: StringName = &"scheiben_werte"
const TAG_TESTBAU: StringName = &"testbau"
const TAG_MESSBAU: StringName = &"messbau"
## Feature-Tag des Web-Builds; er wählt den [IdbAdapter].
const TAG_WEB: StringName = &"web"
## Fehlerart: Eine Anmeldung beim Spielstand ist gescheitert (anderer Schlüssel oder zweite Quelle).
const FEHLER_ANMELDUNG: StringName = &"anmeldung_gescheitert"
## Fehlerart: Der Nachweis wurde ein zweites Mal angemeldet (Programmfehler).
const FEHLER_NACHWEIS: StringName = &"nachweis_doppelt"
## Schlüssel des Fachsystems, dessen geplante Ereignisse der Kern bei der Gründung einreiht (fracht/026 Teil B).
const EREIGNISPLAN_FRACHT: StringName = &"fracht"
## Fehlerart: Die Klasse-B-Datei des Hosts ist ungültig.
const FEHLER_HOST_WERTE: StringName = &"host_werte"
## Fehlerart: Die Klasse-B-Datei des Kerns fehlt, ist ungültig oder der Kern lehnt sie ab (host/027).
## Der Grund steht in [member Ergebnis.fehler_grund].
const FEHLER_KERN_KLASSE_B: StringName = &"kern_klasse_b"
## Fehlerart: Die Darstellungsdaten des Ladebildschirms sind ungültig (einstieg/003).
const FEHLER_LADEBILDSCHIRM: StringName = &"ladebildschirm"
## Fehlerart: Die Darstellungswerte der Karte sind ungültig (karte/001).
const FEHLER_KARTE: StringName = &"karte"
## Fehlerart: Die Wertedateien der Entscheidungs-Oberfläche sind ungültig (EO Story 023, [HostOberflaeche]).
const FEHLER_OBERFLAECHE: StringName = &"oberflaeche"
## Fehlerart: Die Wertedateien des Zeitraffers sind ungültig (Zeitraffer, Host-Anschluss, [HostZeitraffer]).
const FEHLER_ZEITRAFFER: StringName = &"zeitraffer"
## Fehlerart: Die Texte des Einstiegs oder die Werte der Installationsanleitung sind ungültig (einstieg/008).
const FEHLER_ANLEITUNG: StringName = &"anleitung"
## Fehlerart: Die Unicode-Tabellen der Namen fehlen oder verletzen Klasse A (identitaet/007, ADR-0011, ADR-0004).
## Die verletzten Schlüssel stehen in [member Ergebnis.fehler_grund].
const FEHLER_UNICODE_TABELLEN: StringName = &"unicode_tabellen"
## Startfehler: [method starten] bekam einen anderen [PlattformPort], obwohl [method plattform] schon einen geliefert hat.
## Der Dienst liefert während der ganzen Laufzeit dieselbe Instanz (ADR-0009 §2).
const FEHLER_PLATTFORM: StringName = &"plattform_wechsel"
## Fehlerart: Die Texte des Gründungsblatts sind ungültig (identitaet/010).
const FEHLER_GRUENDUNGSBLATT: StringName = &"gruendungsblatt"
## Fehlerart: Texte oder Maße des Meldebildschirms sind ungültig (einstieg/011).
const FEHLER_MELDUNG: StringName = &"meldebildschirm"
## Fehlerart: Texte oder Maße der Textkarte der Führung sind ungültig (einstieg/014).
const FEHLER_TEXTKARTE: StringName = &"textkarte"
## Szene des Gründungsblatts (identitaet/009); der Host hängt sie im Produktweg an, sobald der Einstieg sie wählt.
const GRUENDUNGSBLATT_SZENE: PackedScene = preload("res://src/anzeige/identitaet/gruendungsblatt.tscn")
## Deckkraft der Abdeckung hinter dem Gründungsblatt (UX-Spec Gründungsblatt, Petrol 82 %).
const ABDECKUNG_ALPHA: float = 0.82
## Pfad der Unicode-Tabellen der Namen.
const PFAD_UNICODE_TABELLEN: String = UnicodeNamen.PFAD_TABELLEN


## Quellen der Verdrahtung. Alles Außenwelt kommt als Text oder Callable herein, damit der Test es ersetzt.
class Eingaben extends RefCounted:
	## Texte der Regeldaten-Dateien (Klasse A, Vorgaben und Stellschrauben der Klasse B, Darstellung).
	var regeldaten_roh: String = ""
	var vorgaben_roh: String = ""
	var stellschrauben_roh: String = ""
	var darstellung_roh: String = ""
	var hausfarben_roh: String = ""
	## Text von `kuesten.json`; leer heißt fehlend (nie blockierend, nur ein Protokolleintrag in `Darstellung`).
	var kuesten_roh: String = ""
	## Klasse-B-Werte des Scheibenbudgets. Eine Quelle in `LadeBefund` gibt es noch nicht (offen).
	var scheiben_werte: HostScheiben.Werte = null
	## Baut den Speicher-Adapter (`func() -> SpeicherAdapter`); ungültig heißt [IdbAdapter] im Web-Build, sonst [FakeAdapter].
	var adapter_fabrik: Callable = Callable()
	## Speicher für den Kern; der Spielstand-Adapter folgt in Story 010.
	var speicher: SpeicherPort = null
	## Zeitquelle der [HostUhr] in Sekunden (float); ungültig heißt Systemzeit.
	var uhr_quelle: Callable = Callable()
	## `Date.getTimezoneOffset()` in Minuten für die Ortszeit der Anzeige; ungültig heißt Quelle von [HostEingaenge].
	var versatz_quelle: Callable = Callable()
	## Zeitquelle der [HostScheiben] in Mikrosekunden; ungültig heißt Systemuhr.
	var scheiben_zeit: Callable = Callable()
	## `func(name: StringName) -> bool`; ungültig heißt `OS.has_feature`.
	var tag_quelle: Callable = Callable()
	## Baut den Kern mit den Parametern von `Kern._init`; ungültig heißt `Kern.new`.
	var kern_fabrik: Callable = Callable()
	## Baut den Spielstand (`func() -> Spielstand`); ungültig heißt `Spielstand.new`.
	var spielstand_fabrik: Callable = Callable()
	## Quelle des Eigenabschnitts `einstieg`; `null` meldet nichts an.
	var einstieg_quelle: EigenabschnittQuelle = null
	## Quelle von iOS gegen anderes System für den Text der Anleitung, `func() -> bool` (einstieg/008); ohne Quelle gilt "kein iOS".
	var ist_ios_quelle: Callable = Callable()
	## Port zur Plattform (ADR-0009 §2). `null` heißt: [method starten] wählt über [method plattform_fuer], im Web-Build
	## eine [WebPlattform], sonst eine [DesktopPlattform].
	var plattform: PlattformPort = null
	## Brücke zum Skript `otdPlattform` für die Wahl von [WebPlattform]; `null` heißt [WebBruecke]. Tests setzen einen Fake.
	var web_bruecke: PlattformBruecke = null
	## Quelle des Eigenabschnitts `logbuch` (Zeitraffer, Rückkehr, Logbuch); nur im Web-Build angemeldet.
	var logbuch_quelle: EigenabschnittQuelle = null
	## Quelle des Eigenabschnitts `messung` (Test-Messung); `null` meldet nichts an.
	var messung_quelle: EigenabschnittQuelle = null
	## Quelle der Prognose-Ablage (Eintrag `prognose` in `verwaltung`, prognose/016); `null` lädt und sichert keine Ablage.
	## Sie geht nur an den Ladeweg, nicht an `eigenabschnitt_anmelden`.
	var prognose_quelle: EigenabschnittQuelle = null
	## Der Nachweis; der Host meldet ihn vor dem Laden genau einmal beim Kern an. `null` meldet nichts an.
	var nachweis: NachweisPort = null
	## `func(v: Verstoss) -> void` für das Entwicklerprotokoll des Laders (Stufe 5/6, Prüfung 7);
	## ungültig heißt `push_warning`.
	var protokoll_senke: Callable = Callable()
	## Klasse-B-Werte der Drosselung. `null` lässt die Drosselung aus (Datei unter `assets/data/` fehlt noch).
	var drossel_werte: Drosselung.Werte = null
	## Seam-Objekt der Karte (`KarteSeams`) für die [MessbauSteuerung] und die Karte; `null` heißt: keine Steuerung,
	## auch bei gesetztem Tag `messbau`. [method produktions_eingaben] setzt ein [KarteSeams]; [method starten] setzt
	## dessen Schalter `messbau` aus dem Feature-Tag.
	var karte_seams: RefCounted = null
	## Text von `assets/data/darstellung/karte.json` (karte/001). Nur mit [member systeme_starten] gelesen.
	var karte_werte_roh: String = ""
	## Text von [constant Neuigkeiten.DATEI] (einstieg/022). Leer: kein „Was ist neu“ und kein Eintrag im Kontor.
	var neuigkeiten_roh: String = ""
	## Texte der Wertedateien der Oberfläche je Pfad ([method HostOberflaeche.dateien_lesen]); nur mit [member systeme_starten].
	var oberflaeche_roh: Dictionary = {}
	## Texte der Wertedateien des Zeitraffers je Pfad ([method HostZeitraffer.dateien_lesen]); nur mit [member systeme_starten].
	var zeitraffer_roh: Dictionary = {}
	## Text von `assets/data/host/host_werte.json` (Klasse B des Hosts). Gesetzt: Drosselwerte und Leerlauftakt
	## daraus (ersetzt [member drossel_werte]) und der [HostTakt] entsteht. Leer: kein [HostTakt].
	var host_werte_roh: String = ""
	## Text von `assets/data/regeldaten/kern_klasse_b.json` ([method HostKlasseB.laden]). Gesetzt: Der Host gibt den
	## Block vor dem ersten `zeit_pruefen()` an den Kern; im Messbau entsteht daraus die Kostensonde. Leer: Der Host
	## übergibt nichts, es sei denn [member systeme_starten] ist gesetzt (echter Spielstart), dann ist es ein
	## Startfehler [constant FEHLER_KERN_KLASSE_B] (Datei fehlt).
	var kern_klasse_b_roh: String = ""
	## Text von `assets/data/darstellung/ladebildschirm.json` (einstieg/003). Nur mit [member systeme_starten] gelesen:
	## Dann hängt der Host den [Ladebildschirm] an; leer ist dort ein Startfehler [constant FEHLER_DATEI_FEHLT].
	var ladebildschirm_roh: String = ""
	## Text von `assets/data/darstellung/einstieg_texte.json` (einstieg/008). Nur mit [member systeme_starten] gelesen.
	var einstieg_texte_roh: String = ""
	## Text von `assets/data/darstellung/anleitung.json` (einstieg/008). Nur mit [member systeme_starten] gelesen.
	var anleitung_werte_roh: String = ""
	## Text von `assets/data/darstellung/meldebildschirm.json` (einstieg/011). Nur mit [member systeme_starten] gelesen.
	var meldebildschirm_roh: String = ""
	## Text von `assets/data/text/unicode_namen.json` (identitaet/007). Nur mit [member systeme_starten] gelesen:
	## Eine fehlende Datei (leerer Text) ist [constant FEHLER_DATEI_FEHLT], ungültiger Text [constant FEHLER_UNICODE_TABELLEN].
	var unicode_tabellen_roh: String = ""
	## Text von `assets/data/darstellung/gruendungsblatt_texte.json` (identitaet/010). Nur mit [member systeme_starten]
	## gelesen: leer ist ein Startfehler [constant FEHLER_DATEI_FEHLT], ungültig [constant FEHLER_GRUENDUNGSBLATT].
	var gruendungsblatt_texte_roh: String = ""
	## Ersatz für `Engine.max_fps` im Test; `null` heißt die echte Engine.
	var max_fps_schnittstelle: HostTakt.MaxFps = null
	## Neulade-Callable nach dem Ersetzen durch einen Import (ADR-0002 §19, spielstand/050). Ungültig: im Web-Build
	## `location.reload()`, sonst nichts.
	var neu_laden: Callable = Callable()
	## `func() -> int`: Ereignisse der letzten Kern-Scheibe; ungültig heißt `Kern.ereignisse_letzte_scheibe`,
	## wenn der Kern sie hat, sonst 0.
	var ereignis_quelle: Callable = Callable()
	## Zeitquelle für die Wanduhr der Kern-Scheibe in Mikrosekunden (`func() -> int`); ungültig heißt Systemuhr.
	## Getrennt von [member scheiben_zeit], damit die Taktmessung der [HostScheiben] eine Lesung je Iteration behält.
	var scheibe_uhr: Callable = Callable()
	## Senke für Startfehler (`func(art: StringName) -> void`); ungültig heißt `push_error`. Reine Diagnose
	## für Entwickler: Sie meldet jede Fehlerart genau einmal und wirkt nicht auf den Ablauf. Startfehler
	## gehen nie an den FehlerPort, denn der erhöht E, und E steht in der Prüfsumme (ADR-0003-Nachtrag V1).
	var fehler_senke: Callable = Callable()
	## Zufallsquelle der Gründung (`func() -> PackedByteArray`, 4 Byte); ungültig heißt
	## `Crypto.generate_random_bytes(4)`. Einzige Zufallsquelle des Hosts.
	var zufall_quelle: Callable = Callable()
	## `func(zeile: String) -> void` für die Logzeile der Sichtbarkeits-Anmeldung; ungültig heißt `print`.
	## Eine fehlende Anmeldung ist kein Startfehler (ADR-0003-Nachtrag V1).
	var sichtbarkeit_log: Callable = Callable()
	## `func() -> int` in ms für den Zähler sichtbarer Zeit; ungültig heißt `Time.get_ticks_msec`.
	var sichtbar_uhr_ms: Callable = Callable()
	## `true`: Der Host baut die Fachsysteme aus dem [LadeBefund] ([HostSysteme]) und startet sie über
	## [HostStart] (host/026), das ist der echte Spielstart. `false` (Vorgabe): Der Host ruft weder Systeme noch
	## `Kern.starten`; ältere Tests der Verdrahtung brauchen das. Einzige Stelle in `src/`, die es auf `true` setzt:
	## [method produktions_eingaben] (einstieg/001), gerufen von [method _ready] beim Laden der Hauptszene.
	var systeme_starten: bool = false
	## Gründung der Brücke aus [method produktions_eingaben]; der Start bindet Adapter und Uhr (einstieg/006 Zusatz).
	var gruendung: HostGruendung = null
	## `platz_frist_ms` des Spielstands aus `spielstand_werte.json`; 0 heißt: nicht gelesen. Mit `systeme_starten` ist
	## 0 ein Startfehler [constant FEHLER_DATEI_FEHLT] (kein Ersatzwert).
	var platz_frist_ms: int = 0
	## `platz_takt_s` und `journal_platz_max` (Spielstand Regel 7) aus derselben Datei; 0 heißt: nicht gelesen. Für den
	## echten Spielstart gilt dasselbe wie für [member platz_frist_ms].
	var platz_takt_s: int = 0
	var journal_platz_max: int = 0


## Ergebnis von [method Host.starten]. `fehler` ist leer, wenn der Start gelang.
class Ergebnis extends RefCounted:
	var fehler: StringName = &""
	## Grund des Fehlers für den Entwickler; heute nur bei [constant FEHLER_KERN_KLASSE_B] gesetzt.
	var fehler_grund: String = ""
	## Meldung für den Spieler (nur bei [constant FEHLER_DATEN]).
	var meldung: String = ""
	## Erster Verstoß der Klasse A mit Art und Kennung für das Protokoll.
	var verstoss: Verstoss = null
	## Befund des Laders; `null` vor dem ersten Start.
	var befund: LadeBefund = null
	## Darstellung samt Hausfarben (nur bei gültigen Regeldaten).
	var darstellung: Darstellung = null
	## Uhr des Hosts, dieselbe Instanz wie im Kern.
	var uhr: HostUhr = null
	## Scheibenbudget, dieselbe Instanz wie im Kern.
	var scheiben: HostScheiben = null
	## Einstellungen, mit denen der Kern gebaut wurde.
	var einstellungen: KernEinstellungen = null
	## Gebauter Kern; `null`, wenn der Start scheiterte.
	var kern: Kern = null
	## Gebauter Spielstand; `null`, wenn der Start scheiterte.
	var spielstand: Spielstand = null
	## Speicher-Adapter des Spielstands: [IdbAdapter] im Web-Build, sonst [FakeAdapter].
	var adapter: SpeicherAdapter = null
	## Umschlag um [member adapter], über den der Spielstand liest und schreibt; er merkt den Stand für Export und
	## Vergleich (spielstand/050). `null` ohne Adapter.
	var merker: HostMerkAdapter = null
	## Klasse-B-Regeln von Brennpunkte und Maßnahmen (dieselbe Instanz wie in `befund`); `null`, wenn
	## kein Text der Klasse B vorlag. Die Fachsysteme erhalten sie per Konstruktor, sobald der Kern sie
	## durchreicht.
	var brennpunkte_regeln: BrennpunkteRegeln = null
	## Regeln von Ereignisse (dieselbe Instanz wie in `befund`); `null`, wenn der Abschnitt fehlt.
	var ereignis_regeln: EreignisRegeln = null
	## Wie oft [HostStart] [method Startweg.vor_start] und [method Startweg.nach_start] rief (Diagnose, ohne Wirkung).
	var startweg_vor_aufrufe: int = 0
	var startweg_nach_aufrufe: int = 0
	## Einstieg des Produktionsstarts (einstieg/006 Zusatz); hängt am Ladebildschirm, `null` ohne `systeme_starten`.
	var einstieg: Einstieg = null
	## Installationsanleitung, solange sie steht (einstieg/008); sonst `null`.
	var anleitung: Anleitung = null
	## Die geprüften Unicode-Tabellen der Namen (identitaet/007); `null` ohne `systeme_starten`. Der Host hält sie
	## und gibt sie weiter: an Identität beim Bau der Systeme, später an das Gründungsblatt.
	var unicode_tabellen: UnicodeTabellen = null
	## Daten des Gründungsblatts (ADR-0014): einmal nach dem Laden der Regeldaten gebaut, `null` bei `verstoss_a` oder
	## ohne Regeldaten der Identität. Der Host übergibt sie nur an das Gründungsblatt.
	var gruendungsdaten: IdentitaetGruendungsdaten = null
	## Gründungsblatt, solange es steht (identitaet/010); sonst `null`.
	var gruendungsblatt: Gruendungsblatt = null
	## Abdeckung hinter dem Gründungsblatt, solange es steht; sonst `null`.
	var gruendungsblatt_abdeckung: ColorRect = null
	## `func() -> bool`: die Anzeigeart ist beantwortet; `null` ohne Einstieg.
	var anzeigeart_bekannt: Callable = Callable()
	## Gründung der Brücke, gebunden an Adapter und Uhr des Starts; `null` ohne [member Eingaben.gruendung].
	var gruendung: HostGruendung = null
	## Quellen-Adapter von Brennpunkte über dem Register des Hauptverlaufs (einstieg/006); `null` vor dem Start.
	var brennpunkte_quellen: BrennpunkteQuellenRegister = null
	## Katalog-Adapter von Brennpunkte über dem Register des Hauptverlaufs (einstieg/006); `null` vor dem Start.
	var brennpunkt_sichten: BrennpunktKatalogSichtenRegister = null
	## Meldungen des Laders, die den Start nicht blockieren (dieselbe Liste wie in `befund`).
	var protokoll: Array[Verstoss] = []
	## Drosselung, falls [member Eingaben.drossel_werte] gesetzt war; sonst `null`.
	var drosselung: Drosselung = null
	## Der Nachweis wurde angemeldet.
	var nachweis_angemeldet: bool = false
	## `fenster_max_s` aus Klasse B des Kerns in Sekunden; -1 ohne gelesenen Wert (dann bindet der Host keine Quelle).
	var fenster_max_s: int = -1
	## `laden_starten` lief für diesen Start.
	var laden_gestartet: bool = false
	## Ladeweg über die [SpeicherBruecke] (einstieg/002); `null`, wenn der Speicher keine Brücke ist.
	var lader: HostLaden = null
	## Test-Messung des Starts (messung/007); `null` ohne [member Eingaben.systeme_starten] oder mit eigener Quelle.
	var messung: HostMessung = null
	## Import-Weg des Starts (spielstand/050); `null` ohne Lader.
	var import: HostImport = null
	## Ablauf von Export, Import und „Neue Welt“ (EO Story 021); `null` ohne Import-Weg.
	var spielstand_ablauf: HostSpielstandAblauf = null
	## Lädt die Seite neu; ungültig, wo es keine gibt (Desktop ohne Eingabe).
	var neu_laden: Callable = Callable()
	## Verbindung des Ablaufs mit Oberfläche und Gründungsblatt; `null` ohne Oberfläche.
	var spielstand_anschluss: HostSpielstandAnschluss = null
	## Karte des Starts (karte/001); `null` ohne [member Eingaben.systeme_starten].
	var karte: Karte = null
	## Anschluss der Entscheidungs-Oberfläche (EO Story 023); `null` ohne [member Eingaben.systeme_starten].
	var oberflaeche: HostOberflaeche = null
	## Zeitraffer des Starts (Rückkehr und Logbuch); `null` ohne [member Eingaben.systeme_starten].
	var zeitraffer: Zeitraffer = null
	## Gemeinsamer Lesesicht-Port der Darstellung ([BildLesesichtPort], ein Snapshot je Bild, ADR-0007 §1); Karte,
	## Oberfläche und Zeitraffer lesen über ihn. `null` ohne Kern; siehe [method Host.lesesicht_der_darstellung].
	var lesesicht: BildLesesichtPort = null
	## Anschluss des Zeitraffers ([HostZeitraffer]); `null` ohne [member Eingaben.systeme_starten].
	var zeitraffer_anschluss: HostZeitraffer = null
	## Ortszeit der Anzeige, dieselbe Instanz in Oberfläche und Zeitraffer; `null` vor dem Einhängen der Oberfläche.
	var ortszeit: Ortszeit = null
	## Speicher-Umgebung des Starts (für die [SpielstandLesesicht] der Oberfläche); `null` ohne Adapter.
	var speicher_umgebung: SpeicherUmgebung = null
	## Ladebildschirm des Starts (einstieg/003); `null` ohne [member Eingaben.systeme_starten]. Er gibt sich nach
	## dem Ladeergebnis selbst frei.
	var ladebildschirm: Ladebildschirm = null
	## Meldebildschirm nach „Laden gescheitert“ (einstieg/011), unsichtbar ohne Meldung; `null` ohne
	## [member Eingaben.systeme_starten]. Bei [constant FEHLER_DATEN] steht er ohne Kern und Einstieg.
	var meldung_schirm: HostMeldung = null
	## Hinweisband über Ladebildschirm, Anleitung und Gründungsblatt; `null` ohne Adapter.
	var einstieg_band: HostEinstiegBand = null
	## Gemeinsame Sperre `EINSTIEG` für Meldung und Führung (einstieg/014).
	var einstieg_sperre: HostEinstiegSperre = null
	## Teil 1 der Führung (einstieg/014); `null` ohne Karte, Oberfläche oder Zeitraffer.
	var teil1: HostTeil1 = null
	## „Was ist neu“ (einstieg/022); `null` ohne gültige Datei.
	var neuigkeiten: HostNeuigkeiten = null
	## Teil 2 der Führung (einstieg/018 bis 020).
	var teil2: HostTeil2 = null
	## Steuerung des Messbaus: genau eine bei gesetztem Tag `messbau` und gelieferten Seams, sonst `null`.
	var messbau_steuerung: MessbauSteuerung = null
	## Takt nach offener Arbeit; `null` ohne [member Eingaben.host_werte_roh].
	var takt: HostTakt = null
	## Anbindung an die Sichtbarkeit des Tabs; `null`, wenn der Start scheiterte.
	var sichtbarkeit: HostSichtbarkeit = null
	## Battery-API-Anbindung, gebunden an [member drosselung]; `null` ohne Drosselung.
	var akku: HostAkku = null
	## Zähler der sichtbaren Zeit samt Lücken-Erkennung; `null` ohne [member Eingaben.host_werte_roh].
	var sichtbare_zeit: HostSichtbareZeit = null


## Haken für Tests der Hauptszene: `func(eingaben: Eingaben) -> void`. [method _ready] ruft ihn nach dem Bau der
## Produktions-Eingaben und vor [method starten]; so ersetzt ein Test Uhr, Speicher und Kern-Fabrik, ohne `_ready`
## zu umgehen. Der Haken muss vor `add_child` gesetzt sein. Produktionscode setzt ihn nicht.
var eingaben_anpassen: Callable = Callable()

var _kern: Kern
## Ergebnis des Starts aus [method _ready]; `null` vor dem Start und wenn der Host von Hand verdrahtet wurde.
var _start_ergebnis: Ergebnis = null
var _ready_gelaufen: bool = false
var _startmeldung: String = ""
var _scheiben: HostScheiben
## Zeitstempel der vorigen Iteration in Mikrosekunden; -1 bis zur ersten Iteration.
var _letzter_takt_us: int = -1
## Sichtbarkeit des Tabs; `true` bis zur ersten Meldung (Story 013 meldet).
var _sichtbar: bool = true
var _takt: HostTakt = null
var _ereignis_quelle: Callable = Callable()
var _scheibe_uhr: Callable = Callable()
var _fehler_senke: Callable = Callable()
var _zufall_quelle: Callable = Callable()
## Vorgemerkte Gründung; `null`, wenn keine ansteht. Der nächste [method _process] gibt sie an den Kern.
var _gruendung_vorgemerkt: Gruendung = null
var _bestaetigungs_aufrufe: int = 0
var _gruendung_offen: bool = false
## Der angemeldete Nachweis für die Quittung der Karte (ADR-0015 Lücke 3c); `null` ohne Anmeldung.
var _nachweis_quittung: Object = null  # Duck-Typing bis nachweis/019, nicht über den NachweisPort (ADR-0015)
## Startbedingung von Teil 2, an die der Host `gesehen` des Nachweises bindet (einstieg/009); `null` bis zum Setzen.
var _teil2_bedingung: Teil2Bedingung = null
var _live_gemeldet: bool = false
var _zeit: HostSichtbareZeit = null
var _spielstand: Spielstand = null
var _akku: HostAkku = null
var _plattform: PlattformPort = null
# `true`, solange [member _plattform] nur die Vorgabe des Dienstes ist und kein Port von außen kam.
var _plattform_vorgabe: bool = false


## Setzt [member Node.process_priority] auf [constant HOST_PRIORITAET].
func _init() -> void:
	process_priority = HOST_PRIORITAET


## Startet beim Laden der Hauptszene genau einmal: baut [method produktions_eingaben] und ruft [method starten]
## (einstieg/001, AC-1). Ein Host, der schon von Hand verdrahtet ist ([method verdrahten]), startet nicht noch einmal;
## ein zweites `_ready` nach erneutem Einhängen auch nicht. Das Ergebnis liefert [method start_ergebnis].
func _ready() -> void:
	if _ready_gelaufen or _kern != null:
		return
	_ready_gelaufen = true
	var eingaben: Eingaben = produktions_eingaben()
	if eingaben_anpassen.is_valid():
		eingaben_anpassen.call(eingaben)
	var fehlt: String = _fehlende_pflichtdatei(eingaben)
	if fehlt != "":
		_start_ergebnis = Ergebnis.new()
		_start_ergebnis.fehler_grund = "Datei fehlt: %s" % fehlt
		_fehler_setzen(_start_ergebnis, FEHLER_DATEI_FEHLT)
		return
	_start_ergebnis = starten(eingaben)
	if eingaben.systeme_starten:
		if _start_ergebnis.fehler == FEHLER_DATEN:
			_meldung_ohne_kern(_start_ergebnis, eingaben)
		if _start_ergebnis.fehler == &"":
			_karte_anhaengen(_start_ergebnis, eingaben)
		if _start_ergebnis.fehler == &"":
			_oberflaeche_anhaengen(_start_ergebnis, eingaben)
		if _start_ergebnis.fehler == &"":
			_zeitraffer_anhaengen(_start_ergebnis, eingaben)
		if _start_ergebnis.fehler == &"":
			_ladebildschirm_anhaengen(_start_ergebnis, eingaben)
		if _start_ergebnis.fehler == &"" and _start_ergebnis.oberflaeche != null:
			_start_ergebnis.oberflaeche.regeln_setzen(HostOberflaeche.regeln_aus_befund(_start_ergebnis.befund))
			_start_ergebnis.oberflaeche.befund_setzen(_start_ergebnis.befund)
			_start_ergebnis.oberflaeche.lesesicht = lesesicht_der_darstellung(_start_ergebnis)
			_start_ergebnis.oberflaeche.ergebnis_bausteine = HostZeitraffer.bausteine_aus(eingaben.kern_klasse_b_roh)
			_start_ergebnis.oberflaeche.fenster_max_s = _start_ergebnis.fenster_max_s
			_start_ergebnis.oberflaeche.ergebnis_namen = _start_ergebnis.zeitraffer_anschluss.namen()
			_start_ergebnis.oberflaeche.messung_aktiv = _start_ergebnis.messung != null \
					and _start_ergebnis.messung.quelle().aktiv()
			_start_ergebnis.oberflaeche.besuchsgrenze = _start_ergebnis.zeitraffer_anschluss.besuchsgrenze()
			_start_ergebnis.oberflaeche.einrichten(_start_ergebnis.kern, _start_ergebnis.karte, plattform(),
					_start_ergebnis.befund.nachweis_schliesszeiten, _start_ergebnis.speicher_umgebung,
					_start_ergebnis.spielstand, HostOberflaeche.schluessel_als_text)
			if _start_ergebnis.spielstand_ablauf != null and _start_ergebnis.einstieg != null:
				_start_ergebnis.spielstand_anschluss = HostSpielstandAnschluss.new(_start_ergebnis.spielstand_ablauf,
						_start_ergebnis.oberflaeche.oberflaeche, _start_ergebnis.einstieg, gruendung_bestaetigen, plattform())
				_start_ergebnis.spielstand_anschluss.sperre_verbinden(_start_ergebnis.neu_laden,
						_start_ergebnis.zeitraffer_anschluss)
			# Die Geräte-Einstellungen entstehen erst in `einrichten`; danach bekommt der Zeitraffer „Bewegung reduzieren“.
			if _start_ergebnis.zeitraffer_anschluss != null:
				_start_ergebnis.zeitraffer_anschluss.geraete_anbinden(_start_ergebnis.oberflaeche.geraete)
		var stand_quelle: Callable = _start_ergebnis.lader.stand_quelle() if _start_ergebnis.lader != null else Callable()
		laden_beginnen(_start_ergebnis, stand_quelle)


## Baut die Eingaben des echten Spielstarts aus den Dateien unter `res://assets/data/`: Regeldaten, Vorgaben,
## Stellschrauben, Darstellung, Hausfarben, Scheibenwerte und die Klasse-B-Datei des Kerns ([method HostKlasseB.laden]).
## Setzt [member Eingaben.systeme_starten] auf `true`; kein anderer Produktionscode tut das. Fehlt eine Datei, bleibt
## der Text leer und [method starten] meldet den Fehler (fehlende Hausfarben sind nur ein Protokolleintrag).
## Der Speicher ist die [SpeicherBruecke] über dem Spielstand des Starts; das Laden verdrahtet einstieg/002 ([HostLaden]); die Gründung der neuen Welt folgt in einer späteren Story.
## `host_werte_roh` ist gesetzt, damit der [HostTakt] im Spiel läuft (ADR-0003 §5); Tests ersetzen
## [member Eingaben.max_fps_schnittstelle], damit `Engine.max_fps` unberührt bleibt.
func produktions_eingaben() -> Eingaben:
	var e: Eingaben = Eingaben.new()
	e.regeldaten_roh = _datei_lesen(PFAD_REGELDATEN)
	e.vorgaben_roh = _datei_lesen(PFAD_VORGABEN)
	e.stellschrauben_roh = _datei_lesen(PFAD_STELLSCHRAUBEN)
	e.darstellung_roh = _datei_lesen(PFAD_DARSTELLUNG)
	e.hausfarben_roh = _datei_lesen(PFAD_HAUSFARBEN)
	e.kuesten_roh = _datei_lesen(PFAD_KUESTEN)
	e.kern_klasse_b_roh = HostKlasseB.laden()
	e.ladebildschirm_roh = _datei_lesen(PFAD_LADEBILDSCHIRM)
	e.karte_werte_roh = _datei_lesen(PFAD_KARTE)
	e.neuigkeiten_roh = _datei_lesen(Neuigkeiten.DATEI)
	if e.neuigkeiten_roh.is_empty():
		push_error("Host: %s fehlt; „Was ist neu“ entfällt." % Neuigkeiten.DATEI)
	e.oberflaeche_roh = HostOberflaeche.dateien_lesen()
	e.zeitraffer_roh = HostZeitraffer.dateien_lesen()
	e.karte_seams = KarteSeams.new()
	e.einstieg_texte_roh = _datei_lesen(PFAD_EINSTIEG_TEXTE)
	e.anleitung_werte_roh = _datei_lesen(PFAD_ANLEITUNG)
	e.meldebildschirm_roh = _datei_lesen(MeldebildschirmWerte.DATEI)
	e.unicode_tabellen_roh = _datei_lesen(PFAD_UNICODE_TABELLEN)
	e.gruendungsblatt_texte_roh = _datei_lesen(GruendungsblattTexte.DATEI)
	e.host_werte_roh = _datei_lesen(PFAD_HOST_WERTE)
	e.scheiben_werte = HostScheiben.Werte.laden()
	e.platz_frist_ms = _spielstand_wert_lesen("platz_frist_ms")
	e.platz_takt_s = _spielstand_wert_lesen("platz_takt_s")
	e.journal_platz_max = _spielstand_wert_lesen("journal_platz_max")
	var stand: Spielstand = Spielstand.new()
	e.spielstand_fabrik = func() -> Spielstand: return stand
	e.gruendung = HostGruendung.new(stand, e.platz_frist_ms)
	e.speicher = SpeicherBruecke.new(stand, e.gruendung, _module_des_kerns)
	e.einstieg_quelle = EinstiegFortschritt.new()
	e.logbuch_quelle = LogbuchQuelle.new()
	e.ist_ios_quelle = HostIos.erkennen
	e.nachweis = Nachweis.new()
	e.systeme_starten = true
	return e


## Ergebnis des Starts aus [method _ready]; `null`, solange `_ready` nicht lief.
func start_ergebnis() -> Ergebnis:
	return _start_ergebnis


## Übergibt Kern und Scheiben. [param kern] und [param scheiben] dürfen nicht `null` sein; die
## Scheiben sind dieselbe Instanz, die der Kern als [ScheibenPort] erhielt.
func verdrahten(kern: Kern, scheiben: HostScheiben) -> void:
	assert(kern != null and scheiben != null, "Host braucht Kern und HostScheiben")
	_kern = kern
	_scheiben = scheiben
	_letzter_takt_us = -1


## Setzt den [HostTakt]; ohne ihn bleibt `max_fps` unberührt. `null` löst ihn.
func takt_setzen(takt: HostTakt) -> void:
	_takt = takt


## Setzt die Quelle der Ereignisse je Scheibe (`func() -> int`); ungültig heißt Lesefunktion des Kerns.
func ereignis_quelle_setzen(quelle: Callable) -> void:
	_ereignis_quelle = quelle


## Setzt die Zeitquelle der Scheibenmessung (`func() -> int`, Mikrosekunden); ungültig heißt Systemuhr.
func scheibe_uhr_setzen(uhr: Callable) -> void:
	_scheibe_uhr = uhr


## Der Plattform-Dienst der Darstellung (ADR-0009 §2): dieselbe Instanz für die ganze Laufzeit. Nach [method starten]
## ist es [member Eingaben.plattform], bei `null` dort das Ergebnis von [method plattform_fuer]. Vor dem Start wählt der
## Dienst nach dem Feature-Tag `web` des Editors bzw. Exports; [method starten] übernimmt diese Instanz bei `null`.
## Bekommt [method starten] danach einen anderen Port, scheitert der Start mit [constant FEHLER_PLATTFORM]; die Instanz
## wird nie ersetzt; einzige Ausnahme ist die Vorgabe vor dem Start, die [method starten] bei `null` durch die Wahl
## aus [member Eingaben.tag_quelle] und [member Eingaben.web_bruecke] ersetzt, wenn deren Art abweicht.
func plattform() -> PlattformPort:
	if _plattform == null:
		_plattform = plattform_fuer(_feature_tag)
		_plattform_vorgabe = true
		_plattform_groesse_anbinden()
	return _plattform


## Meldet [param port] die sichtbare Größe [param groesse] für `querformat` (ADR-0009 §12; web-plattform/009). Nur
## [WebPlattform] und [DesktopPlattform] nehmen sie an; ein anderer Port (etwa ein Test-Fake) bleibt unberührt.
static func plattform_groesse_melden(port: PlattformPort, groesse: Vector2) -> void:
	if port is WebPlattform:
		(port as WebPlattform).groesse_melden(groesse)
	elif port is DesktopPlattform:
		(port as DesktopPlattform).groesse_melden(groesse)


# Setzt den Bildfaktor der Plattform am Fenster und hängt beides an: den Faktor und `size_changed` des Viewports (je
# einmal); meldet die aktuelle Größe. Ohne Baum ohne Wirkung.
func _plattform_groesse_anbinden() -> void:
	if not is_inside_tree() or _plattform == null:
		return
	var v: Viewport = get_viewport()
	if not v.size_changed.is_connected(_auf_viewport_groesse):
		v.size_changed.connect(_auf_viewport_groesse)
	if not _plattform.bildfaktor_geaendert.is_connected(_auf_bildfaktor):
		_plattform.bildfaktor_geaendert.connect(_auf_bildfaktor)
	_auf_bildfaktor(_plattform.bildfaktor())
	_auf_viewport_groesse()


# 1 dp = 1 CSS-Pixel (ADR-0009 §2): Das Canvas hat CSS-Größe mal Gerätefaktor, die Inhaltsskalierung teilt ihn wieder
# heraus; gezeichnet wird weiter in voller Auflösung. Die Textgröße (§11) ist davon getrennt.
func _auf_bildfaktor(faktor: float) -> void:
	get_window().content_scale_factor = faktor


func _auf_viewport_groesse() -> void:
	plattform_groesse_melden(_plattform, get_viewport().get_visible_rect().size)


## Wählt den Port für [param tag]: im Web-Build ([constant TAG_WEB]) eine [WebPlattform] über [param bruecke] (bei `null`
## eine [WebBruecke]), sonst eine [DesktopPlattform]. Ist das Skript `otdPlattform` nicht erreichbar, bleibt es mit einer
## Warnung bei der [DesktopPlattform]. Speichert nichts.
func plattform_fuer(tag: Callable, bruecke: PlattformBruecke = null) -> PlattformPort:
	if not tag.call(TAG_WEB):
		return DesktopPlattform.new()
	var b: PlattformBruecke = bruecke if bruecke != null else WebBruecke.new()
	if not b.verfuegbar():
		push_warning("Host: Skript otdPlattform nicht erreichbar, neutrale Plattform")
		return DesktopPlattform.new()
	return WebPlattform.new(b, _sichtbare_breite_godot)


# Sichtbare Breite des Bildes in Godot-Einheiten (ADR-0009 §2); 0 ohne Viewport.
func _sichtbare_breite_godot() -> float:
	var v: Viewport = get_viewport() if is_inside_tree() else null
	return v.get_visible_rect().size.x if v != null else 0.0


## Baut Regeldaten, Uhr, Scheiben, Einstellungen, Kern und Spielstand in der Reihenfolge von ADR-0003 §2
## und verdrahtet sie. Verletzen die Regeldaten Klasse A, entsteht kein Kern, kein Spielstand und der
## Speicher bleibt unberührt; [method startmeldung] nennt dann den Wortlaut. Melden die Tags `testbau` und
## `messbau` zugleich, scheitert der Start. Der Host übergibt `testbau` immer als `false`.
func starten(eingaben: Eingaben) -> Ergebnis:
	var e: Ergebnis = Ergebnis.new()
	_startmeldung = ""
	_fehler_senke = eingaben.fehler_senke
	if eingaben.plattform == null:
		var wahl: Callable = eingaben.tag_quelle if eingaben.tag_quelle.is_valid() else _feature_tag
		if _plattform == null or _plattform_vorgabe:
			# Der Dienst war nur die Vorgabe vor dem Start (kein Port von außen): Die Tag-Quelle und die Brücke der
			# Eingaben entscheiden, damit ein vorab gerufener Dienst keinen injizierten Fake verwirft.
			var gewaehlt: PlattformPort = plattform_fuer(wahl, eingaben.web_bruecke)
			if _plattform == null or gewaehlt.get_script() != _plattform.get_script():
				_plattform = gewaehlt
			_plattform_vorgabe = true
		eingaben.plattform = _plattform
	elif _plattform != null and _plattform != eingaben.plattform:
		# Die Instanz von plattform() wechselt nie: ein anderer Port nach einem Dienstaufruf oder einem Start scheitert.
		_fehler_setzen(e, FEHLER_PLATTFORM)
		return e
	else:
		_plattform_vorgabe = false
	_plattform = eingaben.plattform
	_plattform_groesse_anbinden()
	_zufall_quelle = eingaben.zufall_quelle
	var lader: RegeldatenLader = RegeldatenLader.new()
	var bezug: Dictionary = HostKlasseB.prognose_bezug(eingaben.kern_klasse_b_roh)
	if not bezug.is_empty():
		lader.fenster_max_s = bezug[&"fenster_max_s"]
		lader.eingriffe_nachweis_max = bezug[&"eingriffe_nachweis_max"]
	e.befund = lader.laden(eingaben.regeldaten_roh, eingaben.vorgaben_roh,
			eingaben.stellschrauben_roh, eingaben.darstellung_roh)
	if not e.befund.ist_gueltig():
		_fehler_setzen(e, FEHLER_DATEN)
		e.verstoss = e.befund.verstoss_a
		e.meldung = MELDUNG_DATEN_BESCHAEDIGT
		_startmeldung = e.meldung
		return e
	e.darstellung = Darstellung.aus_text(eingaben.darstellung_roh, e.befund.regeln.welt, eingaben.hausfarben_roh,
			eingaben.kuesten_roh)
	_gruendungsdaten_bauen(e)
	var tag: Callable = eingaben.tag_quelle if eingaben.tag_quelle.is_valid() else _feature_tag
	var messbau_tag: bool = tag.call(TAG_MESSBAU)
	var host_werte: HostWerte = HostWerte.aus_text(eingaben.host_werte_roh) if eingaben.host_werte_roh != "" else null
	if host_werte != null and _plattform is WebPlattform:
		(_plattform as WebPlattform).datei_max_bytes = host_werte.datei_max_bytes
	var klasse_b: HostKlasseB.Lesung = null
	if eingaben.kern_klasse_b_roh != "" or eingaben.systeme_starten:
		klasse_b = HostKlasseB.lesen(eingaben.kern_klasse_b_roh, messbau_tag)
	var vorfehler: StringName = _vorpruefen(eingaben, tag.call(TAG_TESTBAU), messbau_tag, host_werte)
	var unicode: UnicodeTabellen = null
	if vorfehler == &"" and eingaben.systeme_starten:
		var tabellen: UnicodeTabellen.Pruefung = UnicodeNamen.laden(eingaben.unicode_tabellen_roh)
		if tabellen.ok():
			unicode = tabellen.tabellen
			e.unicode_tabellen = unicode
		else:
			vorfehler = FEHLER_UNICODE_TABELLEN
			e.fehler_grund = "Unicode-Tabellen ungültig: %s" % [tabellen.fehler]
	if vorfehler == &"" and klasse_b != null and not klasse_b.ok():
		vorfehler = FEHLER_KERN_KLASSE_B
		e.fehler_grund = klasse_b.grund
	if vorfehler != &"":
		_fehler_setzen(e, vorfehler)
		return e
	e.uhr = HostUhr.new(eingaben.uhr_quelle)
	e.scheiben = HostScheiben.new(eingaben.scheiben_werte, eingaben.scheiben_zeit)
	e.einstellungen = KernEinstellungen.new()
	e.einstellungen.testbau = false
	e.einstellungen.messbau = messbau_tag
	var fabrik: Callable = eingaben.kern_fabrik if eingaben.kern_fabrik.is_valid() else _kern_neu
	e.kern = fabrik.call(e.uhr, e.scheiben, eingaben.speicher, e.befund.regeln,
			e.darstellung.hausfarben(), e.einstellungen)
	# Tabellen von Ereignisstrom und Logbuch-Ring aus den Regeldaten (ADR-0005 §4 und §5, ADR-0007 §3), vor jedem
	# Abonnenten; ohne sie bleiben Strom, Zeitraffer und Logbuch im Spiel leer.
	e.kern.ereignis_tabellen_setzen(e.befund.regeln.ereignisart_ids(), e.befund.regeln.kommandoart_nummern())
	e.kern.ereignisplan_anmelden(EREIGNISPLAN_FRACHT)
	if klasse_b != null and not _klasse_b_uebernehmen(e, klasse_b, messbau_tag):
		return e
	if eingaben.karte_seams is KarteSeams:
		(eingaben.karte_seams as KarteSeams).messbau = messbau_tag
	if messbau_tag and eingaben.karte_seams != null:
		e.messbau_steuerung = MessbauSteuerung.new(eingaben.karte_seams)
	_befunde_verteilen(e, eingaben, host_werte)
	e.spielstand = eingaben.spielstand_fabrik.call() if eingaben.spielstand_fabrik.is_valid() else Spielstand.new()
	_platz_regel_binden(e, eingaben)
	_adapter_bauen(e, eingaben, tag.call(TAG_WEB))
	if eingaben.gruendung != null:
		eingaben.gruendung.binden(e.merker, e.uhr)
		e.gruendung = eingaben.gruendung
	if klasse_b != null:
		HostKlasseB.frist_bild_max_anwenden(e.spielstand, e.gruendung, klasse_b)
		HostKlasseB.zwischenstand_max_anwenden(e.spielstand, klasse_b)
		HostKlasseB.verlaeufe_je_fenster_anwenden(e.spielstand, klasse_b)
	_messung_bauen(e, eingaben)
	_anmelden(e, eingaben, tag.call(TAG_WEB))
	_prognose_quelle_bauen(e, eingaben)
	_lader_bauen(e, eingaben, tag.call(TAG_WEB))
	_import_bauen(e, eingaben, tag.call(TAG_WEB))
	verdrahten(e.kern, e.scheiben)
	_sichten_anmelden(e)
	if eingaben.systeme_starten:
		HostStart.starten(e, HostSysteme.bauen(e.befund, e.einstellungen, unicode, e.darstellung.hausfarben()), e.befund.regeln.welt, eingaben.fehler_senke)
		_prognose_nachweis_binden(e, eingaben.nachweis)
		_ki_port_binden(e)
	_takt_bauen(e, eingaben, host_werte)
	_fristen_bauen(e, eingaben, host_werte, tag.call(TAG_WEB))
	e.sichtbarkeit = HostSichtbarkeit.new(sichtbarkeit_gewechselt, eingaben.sichtbarkeit_log)
	e.sichtbarkeit.anmelden(tag.call(TAG_WEB))
	return e


# Prognose Story 023: Die Prognose fragt den Nachweis bei jeder Annahme, ob die Maßnahme einen eigenen Nachweis hat (GDD
# prognose.md Regel 12), und legt die Kommandoart mit der Nummer der Regeldaten ab (Regel 13). Ohne diese Bindung rechnet
# nach dem Bestätigen kein Abschluss weiter. Erst nach dem Start der Systeme, vorher gibt es keine Prognose. Das
# Methoden-Callable hält nur die Objekt-ID des Nachweises (kein Zyklus). Ein anderer NachweisPort oder keiner bindet nichts.
func _prognose_nachweis_binden(e: Ergebnis, nachweis: NachweisPort) -> void:
	var echt: Nachweis = nachweis as Nachweis
	if echt == null or e.kern == null or not e.kern.prognose is Prognose:
		return
	(e.kern.prognose as Prognose).nachweis_verdrahten(echt.hat_eigenen_nachweis, e.befund.regeln.kommandoart_nummern())
	# Story 024: stehende Strichelung bis zum Nachweis (Regel 14); die Quelle hält Kern und Nachweis nur schwach.
	(e.kern.prognose as Prognose).strich_quelle_verdrahten(HostStrichQuelle.new(e.kern, echt))


# KI Story 006: Die KI-Reederei sendet im Hauptverlauf über den Kommando-Port des Kerns (ADR-0005 §7). Der Kern baut
# seinen Dienst bei Gründung und Laden neu; die KI holt den Port darum je Zug über die Methode des Kerns (ein
# Methoden-Callable hält nur die Objekt-ID, kein Zyklus). Ohne System `ki` geschieht nichts.
## Die Zustandsschlüssel, deren Lesesichten jeder Snapshot der Darstellung trägt ([method Snapshot.sicht],
## simulationskern/073): die Vereinigung der Listen aller Verbraucher, ohne Doppel. Zeitraffer: `wirtschaft`
## ([constant Besuchsgrenze.SICHT_WIRTSCHAFT]) und `ereignisse` ([constant HostZeitraffer.SICHT_EREIGNISSE]); Karte: [method Karte.benoetigte_sichten].
static func sichten_der_darstellung() -> Array[StringName]:
	var liste: Array[StringName] = []
	var alle: Array[StringName] = Karte.benoetigte_sichten()
	alle.append(Besuchsgrenze.SICHT_WIRTSCHAFT)
	alle.append(HostZeitraffer.SICHT_EREIGNISSE)
	for schluessel: StringName in alle:
		if not liste.has(schluessel):
			liste.append(schluessel)
	return liste


## Meldet [method sichten_der_darstellung] genau einmal je Start am Kern an. Kein Verbraucher ruft
## `LesesichtPort.sichten_anmelden` selbst; die Anmeldung hängt am Kern und gilt nach dem Laden weiter.
func _sichten_anmelden(e: Ergebnis) -> void:
	if e.kern != null:
		lesesicht_der_darstellung(e).sichten_anmelden(sichten_der_darstellung())


## Gemeinsamer Lesesicht-Port der Darstellung für den Start [param e]: beim ersten Aufruf eine [BildLesesichtPort]-Hülle
## um den Port des Kerns, danach dieselbe. Karte, Oberfläche und Zeitraffer bekommen ihn statt des rohen Ports, damit es
## genau einen Snapshot je Bild gibt (ADR-0007 §1). `null` ohne Kern.
static func lesesicht_der_darstellung(e: Ergebnis) -> BildLesesichtPort:
	if e.lesesicht == null and e.kern != null:
		e.lesesicht = BildLesesichtPort.new(e.kern.lesesicht_port())
	return e.lesesicht


func _ki_port_binden(e: Ergebnis) -> void:
	if e.kern == null:
		return
	for system: Fachsystem in e.kern.module_in_ordnung():
		var ki: KiReederei = system as KiReederei
		if ki != null:
			ki.kommando_port_quelle_setzen(e.kern.kommando_dienst)


## Prüft Tags, Scheibenwerte und Host-Werte vor dem Bau; liefert die Fehlerart oder `&""`.
## [param host_werte] ist `null`, wenn kein Text vorlag oder er ungültig war; ungültig meldet
## [constant FEHLER_HOST_WERTE]. Reihenfolge: Tags, Scheibenwerte, Host-Werte.
func _vorpruefen(eingaben: Eingaben, testbau_tag: bool, messbau_tag: bool, host_werte: HostWerte) -> StringName:
	if testbau_tag and messbau_tag:
		return FEHLER_TAGS
	if eingaben.scheiben_werte == null:
		return FEHLER_SCHEIBEN
	if eingaben.host_werte_roh != "" and host_werte == null:
		return FEHLER_HOST_WERTE
	return &""


## Gibt die Klasse-B-Werte an den Kern, vor `laden_starten`, Gründung und dem ersten `zeit_pruefen()` (host/027).
## Im Messbau schaltet der Host danach die Messung des Einreihens ein; ohne Messbau gibt es keine Sonde.
## Liefert `false` und setzt [constant FEHLER_KERN_KLASSE_B], wenn der Kern den Block ablehnt.
func _klasse_b_uebernehmen(e: Ergebnis, l: HostKlasseB.Lesung, messbau: bool) -> bool:
	if not e.kern.klasse_b_uebernehmen(l.block):
		e.fehler_grund = "Kern lehnt den Block klasse_b ab: %s" % e.kern.startfehler()
		_fehler_setzen(e, FEHLER_KERN_KLASSE_B)
		return false
	HostKlasseB.setter_anwenden(e.kern, l)
	_kontroll_grenzen_binden(e, l)
	if messbau:
		var sonde: EreignisKostenSonde = e.kern.kosten_sonde()
		if sonde == null:
			e.fehler_grund = "Messbau ohne Kostensonde"
			_fehler_setzen(e, FEHLER_KERN_KLASSE_B)
			return false
		sonde.einreihen_messung_setzen(true)
	return true


# Gibt `zwischenstand_max` und `kontroll_versuche_max` (ADR-0006) aus dem Block `klasse_b` an den Kern und merkt sich
# `fenster_max_s` für die Quelle des Nachweises. Fehlt ein Wert oder ist er keine Ganzzahl, bleibt der Kern bei seinem Standard.
func _kontroll_grenzen_binden(e: Ergebnis, l: HostKlasseB.Lesung) -> void:
	var zwischen: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get("zwischenstand_max"))
	var versuche: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get("kontroll_versuche_max"))
	if zwischen.ok and versuche.ok:
		e.kern.kontroll_grenzen_setzen(zwischen.wert, versuche.wert)
	var fenster: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get("fenster_max_s"))
	e.fenster_max_s = fenster.wert if fenster.ok else -1


## Meldet [param nachweis] beim Kern an, genau einmal je Start. Ein zweiter Versuch ist ein
## Programmfehler: Er erreicht den Kern nicht, setzt [constant FEHLER_NACHWEIS] und liefert `false`;
## [method laden_beginnen] startet dann nicht.
func nachweis_anmelden(e: Ergebnis, nachweis: NachweisPort) -> bool:
	if e.kern == null or e.nachweis_angemeldet:
		_fehler_setzen(e, FEHLER_NACHWEIS)
		return false
	e.nachweis_angemeldet = true
	e.kern.nachweis_anmelden(nachweis)
	nachweis_quittung_binden(nachweis)
	_nachweis_zieltabellen_binden(e, nachweis)
	return true


# Nachweis Story 006: Der Nachweis zählt die Plätze mit dem Planer des Kerns (Klasse B; Methoden-Callable, die nur die
# Objekt-ID hält, kein Zyklus Kern -> Nachweis -> Kern) und übersetzt Taktstufe und Grundsatz in Zahlen.
func _nachweis_zieltabellen_binden(e: Ergebnis, nachweis: NachweisPort) -> void:
	var echt: Nachweis = nachweis as Nachweis
	if echt == null:
		return
	echt.planer_quelle_setzen(e.kern.kontroll_planer)
	var stufen: Array[int] = []
	if e.befund != null and e.befund.liniennetz_regeldaten != null:
		stufen = e.befund.liniennetz_regeldaten.takt_stufen_s()
	var wahlen: Dictionary = {}
	for fach: StringName in HostZeitrafferNamen.FAECHER:
		wahlen[fach] = EngpassZustand.wahlen_des_fachs(fach)
	echt.zieltabellen_setzen(stufen, wahlen)
	# Nachweis Story 004: übrige Klasse-B-Werte; die Schwellen der Prognose liest eine Host-Methode je Aufruf (nie die Schließzeiten, ADR-0013).
	if e.befund != null:
		echt.stellschrauben_setzen(e.befund.nachweis_stellschrauben)
	echt.schwellen_quelle_setzen(Callable(self, &"_nachweis_schwellen_lesen").bind(e))
	if e.fenster_max_s >= 0:
		echt.fenster_max_quelle_setzen(Callable(self, &"_nachweis_fenster_max_lesen").bind(e))
	echt.skala_geld_quelle_setzen(Callable(self, &"_nachweis_skala_geld_lesen").bind(e))
	# Nachweis Story 030: Ohne diese beiden Quellen rechnet der Nachweis im Spiel kein Fenster fertig und liest keine Prognose.
	echt.fertig_quelle_setzen(Callable(self, &"_nachweis_fertig_eingaben_lesen").bind(e))
	echt.ablage_quelle_setzen(Callable(self, &"_nachweis_ablage_lesen").bind(e))
	# Nachweis Story 031: Fehlaufrufe des Nachweises zählen am FehlerPort des Hauptverlaufs, nicht in einem eigenen Port.
	echt.fehler_setzen(e.kern.fehler_port())


# Eingaben zum Fertigstellen eines Fensters (Nachweis Story 015 und 030), je Freigabe frisch gelesen: `messpunkte_s` aus den
# Prognose-Einstellungen, `erloes_grund` aus den Regeldaten der Wirtschaft, je Klasse die eigenen Schiffe und `betriebskosten_tag`
# aus der Lesesicht der Wirtschaft des Hauptverlaufs (Besitzer 1, ADR-0005 §7) und `bk_min` als kleinstes `betriebskosten_tag`.
# Klassen stehen in sortierter Schlüsselreihenfolge. Ohne Lesesicht (vor der Gründung) bleiben die Listen leer und `bk_min` 0.
func _nachweis_fertig_eingaben_lesen(e: Ergebnis) -> NachweisFertigstellen.FertigEingaben:
	var f: NachweisFertigstellen.FertigEingaben = NachweisFertigstellen.FertigEingaben.new()
	if e.befund != null and e.befund.prognose_einstellungen != null:
		f.messpunkte_s = e.befund.prognose_einstellungen.messpunkte_s
	if e.befund != null and e.befund.wirtschaft_regeldaten != null:
		f.erloes_grund = e.befund.wirtschaft_regeldaten.erloes_grund
	if e.kern == null:
		return f
	var sicht: WirtschaftLesesicht = e.kern.lesesicht_register().sicht(&"wirtschaft") as WirtschaftLesesicht
	if sicht == null:
		return f
	var klassen: Array[StringName] = []
	klassen.assign(sicht.betriebskosten_tag.keys())
	klassen.sort_custom(func(x: StringName, y: StringName) -> bool: return Ganzzahl.lesen(String(x)).wert < Ganzzahl.lesen(String(y)).wert)
	for klasse: StringName in klassen:
		var kosten: int = sicht.betriebskosten_tag[klasse]
		f.n_je_klasse.append(sicht.flotte.get(klasse, 0))
		f.kosten_tag_je_klasse.append(kosten)
		f.bk_min = kosten if f.kosten_tag_je_klasse.size() == 1 else mini(f.bk_min, kosten)
	return f


# Prognose-Ablage je Eingriffs-ID für den Nachweis (Story 012 und 030): `delta` und `erl_basis` des Eintrags, bei jedem Aufruf
# frisch aus der Ablage der Prognose am Kern gelesen (keine Kopie im Nachweis, ADR-0005 §7); leer ohne Prognose oder Eintrag.
func _nachweis_ablage_lesen(eingriff_id: int, e: Ergebnis) -> Dictionary:
	if e.kern == null or not e.kern.prognose is Prognose:
		return {}
	var ablage: PrognoseAblage = (e.kern.prognose as Prognose).ablage()
	if ablage == null or not ablage.hat(eingriff_id):
		return {}
	var eintrag: PrognoseAblage.Eintrag = ablage.eintrag(eingriff_id)
	return {Nachweis.ABLAGE_DELTA: eintrag.delta, Nachweis.ABLAGE_ERL_BASIS: eintrag.erl_basis}


# `fenster_max_s` aus Klasse B des Kerns (GDD Nachweis Tuning Knobs: gelesen, nicht besessen).
func _nachweis_fenster_max_lesen(e: Ergebnis) -> int:
	return e.fenster_max_s


# `skala_geld` aus den Regeldaten der Wirtschaft des Befunds (GDD Nachweis Tuning Knobs: gelesen, nicht besessen); 0, wenn sie fehlen.
func _nachweis_skala_geld_lesen(e: Ergebnis) -> int:
	if e.befund == null or e.befund.wirtschaft_regeldaten == null:
		return 0
	return e.befund.wirtschaft_regeldaten.skala_geld


# Stufen-Schwellen (klein, mittel, groß) in Promille aus den Einstellungen der Prognose des Befunds; leer, wenn sie fehlen.
func _nachweis_schwellen_lesen(e: Ergebnis) -> Array[int]:
	var schwellen: Array[int] = []
	if e.befund == null or e.befund.prognose_einstellungen == null:
		push_error("Host: Prognose-Einstellungen fehlen, der Nachweis erhält keine Stufen-Schwellen.")
		return schwellen
	var p: PrognoseEinstellungen = e.befund.prognose_einstellungen
	schwellen.assign([p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm])
	return schwellen


## Ruft `Kern.laden_starten` höchstens einmal je Start und nur, wenn der Start gelang (keine Anmeldefehler,
## kein doppelter Nachweis). Die Anmeldungen liegen bereits in [method starten] davor.
## Liefert `true`, wenn der Kern das Laden begann.
func laden_beginnen(e: Ergebnis, stand_quelle: Callable) -> bool:
	if e.kern == null or e.fehler != &"" or e.laden_gestartet:
		return false
	e.laden_gestartet = true
	return e.kern.laden_starten(stand_quelle)


## Baut den Platzschreiber des Spielstands über dem Adapter des Starts und derselben [HostUhr], die der
## Kern erhielt (ADR-0003 §2, Uhrweg I1). Aufruf nach dem Laden, wenn Generation und Sicherungsnummern bekannt sind.
func platz_schreiber_bauen(e: Ergebnis, platz_frist_ms: int, generation: int, nummer_a: int,
		nummer_b: int) -> PlatzSchreiber:
	return e.spielstand.platz_schreiber_bauen(e.merker, e.uhr, platz_frist_ms, generation, nummer_a, nummer_b)


## Reicht jede Meldung des Entwicklerprotokolls an [param senke] (`func(v: Verstoss) -> void`).
static func protokoll_weiterreichen(protokoll: Array[Verstoss], senke: Callable) -> void:
	for v: Verstoss in protokoll:
		senke.call(v)


## Meldung des letzten Starts; leer, wenn er gelang. Im Produktweg zeigt sie der Meldebildschirm ([method _meldung_ohne_kern]).
func startmeldung() -> String:
	return _startmeldung


## Meldet Zusatzkosten in Mikrosekunden für das nächste Bild (ADR-0003 §4; Darstellung, ADR-0007).
## Die Meldung greift im nächsten [method Kern.bild]. Der Host schließt sein Bild gleich nach
## [code]Kern.bild()[/code] ab; die Darstellung läuft danach und meldet damit für das Bild danach.
## Vor [method verdrahten] geht die Meldung verloren.
func bildkosten_anmelden(us: int) -> void:
	if _scheiben != null:
		_scheiben.bildkosten_anmelden(us)


## Meldet, ob das nächste Bild zeichnet ([code]true[/code]: `render_us`, sonst `render_leer_us`).
## Gilt wie [method bildkosten_anmelden] für das nächste Bild.
func zeichnen_angekuendigt(ja: bool) -> void:
	if _scheiben != null:
		_scheiben.zeichnen_angekuendigt(ja)


## Liefert `true`, solange der Tab sichtbar ist, und vor der ersten Meldung. Die Darstellung liest
## damit, ob sie zeichnen darf (ADR-0003, Key Interfaces).
func ist_sichtbar() -> bool:
	return _sichtbar


## Setzt den Sichtbarkeitszustand für [method ist_sichtbar]. Aufrufer ist die Sichtbarkeits-Erkennung
## des Hosts (Story 013); sie ruft getrennt `Kern.sichtbarkeit_setzen`.
func sichtbarkeit_melden(sichtbar: bool) -> void:
	_sichtbar = sichtbar
	if _zeit != null:
		_zeit.wechsel_melden()


## Zahl der Aufrufe von [method gruendung_bestaetigen] (auch der abgelehnten); Tests prüfen damit, dass Abbrechen nie einen ruft.
func bestaetigungs_aufrufe() -> int:
	return _bestaetigungs_aufrufe


## Merkt die Gründung der Bestätigung im Gründungsblatt vor (ADR-0003, Key Interfaces). Der Host erzeugt
## den Welt-Seed und ruft zu Beginn des nächsten [method _process], vor [method Kern.bild],
## [method Kern.welt_gruenden]. Liefert `false`, wenn schon eine Gründung vorgemerkt oder offen ist,
## und vor [method verdrahten]; dann ändert sich nichts. Der Fehlerweg ist nur der Rückgabewert.
## Nur die Bestätigung ruft das; Abbrechen ruft es nie.
func gruendung_bestaetigen(name: String, hausfarbe: StringName, heimathafen: int) -> bool:
	_bestaetigungs_aufrufe += 1
	if _kern == null or _gruendung_vorgemerkt != null or _gruendung_offen:
		return false
	# Ersetzt die neue Welt eine bestehende oder war das Laden gescheitert, beansprucht erst die Bestätigung im Streifen „Neue Welt“
	# (GDD Reederei-Identität Regel 7), siehe [HostSpielstandAblauf].
	if _start_ergebnis != null and _start_ergebnis.einstieg != null and not _start_ergebnis.einstieg.gruenden_erlaubt():
		push_warning("Host: Gründung ohne Bestätigung im Streifen \"Neue Welt\" abgelehnt.")
		return false
	var g: Gruendung = Gruendung.new()
	g.name = name
	g.hausfarbe = hausfarbe
	g.heimathafen = heimathafen
	_gruendung_vorgemerkt = g
	return true


## Meldet: Die Karte hat Schritt 0 der Schließ-Folge für das Fenster [param t_z] begonnen, auch wenn die Folge ohne
## Animation endet (ADR-0015 Lücke 3c, ADR-0007 §2). Der Host ruft im selben Aufruf `folge_begonnen(t_z)` am Nachweis.
## Ohne angemeldeten Nachweis, oder wenn dieser `folge_begonnen` noch nicht hat, passiert nichts und es wird kein Fehler
## gezählt. Wirkt nur auf Verwaltungsdaten des Nachweises, nie auf Kernzustand oder Prüfsumme.
func nachweis_folge_begonnen(t_z: int) -> void:
	if _nachweis_quittung == null or not is_instance_valid(_nachweis_quittung):
		return
	if _nachweis_quittung.has_method(&"folge_begonnen"):
		_nachweis_quittung.call(&"folge_begonnen", t_z)


## Merkt [param nachweis] für [method nachweis_folge_begonnen] und bindet sein Signal `gesehen(t_z)` an
## [method Teil2Bedingung.nachweis_gesehen] der gesetzten Bedingung. Hat der Nachweis das Signal noch nicht (nachweis/019),
## bleibt es bei der Merkung. Ein früher gemerkter Nachweis wird gelöst. [method nachweis_anmelden] ruft das nach der Anmeldung.
## Der Parameter ist ein [Object], nicht der [NachweisPort]: Der Host hält den Nachweis nicht über den Port (ADR-0015).
## nachweis/019 tippt auf [Nachweis], entfernt `has_method`/`has_signal` und ergänzt einen Vertragstest gegen das echte [Nachweis].
func nachweis_quittung_binden(nachweis: Object) -> void:
	if _nachweis_quittung != null and is_instance_valid(_nachweis_quittung) \
			and _nachweis_quittung.has_signal(&"gesehen"):
		var alt: Callable = Callable(self, &"_on_nachweis_gesehen")
		if _nachweis_quittung.is_connected(&"gesehen", alt):
			_nachweis_quittung.disconnect(&"gesehen", alt)
	_nachweis_quittung = nachweis
	if nachweis != null and nachweis.has_signal(&"gesehen"):
		nachweis.connect(&"gesehen", _on_nachweis_gesehen)


## Setzt die Startbedingung von Teil 2, die `gesehen` des Nachweises erhält. Die Reihenfolge zu
## [method nachweis_quittung_binden] ist gleich: Die Bedingung wird erst beim Senden gelesen.
func teil2_bedingung_setzen(bedingung: Teil2Bedingung) -> void:
	_teil2_bedingung = bedingung


func _on_nachweis_gesehen(_t_z: int) -> void:
	if _teil2_bedingung != null:
		_teil2_bedingung.nachweis_gesehen()


## Nimmt einen Wechsel der Sichtbarkeit von [HostSichtbarkeit] an: ruft sofort im Callback
## [method Kern.sichtbarkeit_setzen] (der Kern sichert selbst) und merkt den Zustand für [method ist_sichtbar].
## Der Host ruft den Speicher nicht.
func sichtbarkeit_gewechselt(sichtbar: bool) -> void:
	_sichtbar = sichtbar
	if _zeit != null:
		_zeit.wechsel_melden()
	if _kern != null:
		_kern.sichtbarkeit_setzen(sichtbar)
		_messung_bild()


## Setzt Zähler und Spielstand der Fristmessung (Story 014). Ohne Zähler meldet der Host keine Zeit.
## Der Spielstand darf `null` sein; dann geht der Stand nur an den Kern.
func fristen_setzen(zeit: HostSichtbareZeit, spielstand: Spielstand) -> void:
	_zeit = zeit
	_spielstand = spielstand


## Stand der sichtbaren Zeit in ms; 0 ohne Zähler.
func sichtbare_zeit_ms() -> int:
	return _zeit.stand_ms() if _zeit != null else 0


func _process(_delta: float) -> void:
	if _kern == null or _scheiben == null:
		return
	_gruendung_ausfuehren()
	_takt_messen()
	# Platz für Story 016: Drossel-Fenster.
	_luecke_und_fristen()
	_kern_scheibe()
	# Die Scheibe hat den Kern weitergerechnet: Ein Snapshot, den ein Eingabe-Handler vorher in diesem Bild geholt hat, gilt
	# nicht mehr. Die Darstellung (höhere Priorität) holt danach genau einen neuen.
	if _start_ergebnis != null and _start_ergebnis.lesesicht != null:
		_start_ergebnis.lesesicht.verwerfen()
	_messung_bild()
	_einstieg_anzeigeart_melden()
	_einstieg_live_melden()
	_takt_anwenden()


## Misst die Iteration, behandelt eine Lücke wie Versteckt und wieder Sichtbar und meldet den Stand der
## sichtbaren Zeit zuerst an den Spielstand, dann an den Kern (ADR-0003 §6, V7). Läuft vor [method Kern.bild].
## Nach einer Lücke zählt der nächste Abstand nicht (höchstens eine Iteration Ungenauigkeit).
func _luecke_und_fristen() -> void:
	if _zeit == null:
		return
	if _zeit.iteration(_sichtbar):
		sichtbarkeit_gewechselt(false)
		sichtbarkeit_gewechselt(true)
	var ms: int = _zeit.stand_ms()
	if _spielstand != null:
		_spielstand.sichtbare_zeit_setzen(ms)
	if _start_ergebnis != null and _start_ergebnis.gruendung != null:
		_start_ergebnis.gruendung.sichtbare_zeit_setzen(ms)
	_kern.sichtbare_zeit_setzen(ms)


## Gibt die vorgemerkte Gründung mit frischem Seed an den Kern, vor [method Kern.bild]. Die Gründung gilt als
## offen, bis der Kern sie nicht mehr führt ([method GruendungAblauf.laeuft]); liefert der Kern -1, ist sie
## sofort wieder frei.
func _gruendung_ausfuehren() -> void:
	if _gruendung_offen:
		var ablauf: GruendungAblauf = _kern.gruendung_ablauf()
		_gruendung_offen = ablauf != null and ablauf.laeuft()
	if _gruendung_vorgemerkt == null:
		return
	var g: Gruendung = _gruendung_vorgemerkt
	_gruendung_vorgemerkt = null
	g.welt_seed = _seed_ziehen()
	# Die Welt entsteht um die Fahrzeit der Startlinie vor der Bestätigung (investitionen/018, ADR-0003 §2).
	var befund: LadeBefund = _start_ergebnis.befund if _start_ergebnis != null else null
	if befund != null and befund.regeln != null:
		# Der Heimathafen der Welt kommt aus den Regeldaten (Reederei-Identität Regel 6), nicht aus der Gründung.
		var hafen: int = befund.identitaet_regeldaten.spieler_heimathafen if befund.identitaet_regeldaten != null \
				else g.heimathafen
		g.vorlauf_s = Investitionen.vorlauf_s(befund.regeln.welt, hafen,
				SchiffeFormeln.reise_quelle(befund.schiffe_regeldaten))
	var auftrag: int = _kern.welt_gruenden(g)
	_gruendung_offen = auftrag >= 0
	if auftrag < 0:
		# Der Kern lehnt ab (nicht gestartet, Gründung läuft schon, gesperrt nach `gescheitert` oder `woanders_geoeffnet`).
		# Das Blatt darf nicht in „Wird gegründet …“ hängen bleiben: Der Weg ist „gescheitert“ (Sheet „Speichern nicht
		# möglich“, Blatt weg, kein Bedienelement öffnet es wieder).
		push_warning("Host: Der Kern hat die Gründung abgelehnt.")
		if _start_ergebnis != null and _start_ergebnis.einstieg != null:
			_start_ergebnis.einstieg.welt_angelegt(&"gescheitert")


# Bindet die Platzsicherung in Live (Spielstand Regel 7) an den Kern: Die Regel und die offenen Transaktionen kennt der
# Platzschreiber, der erst nach dem Laden entsteht. Ohne ihn und ohne Werte ist kein Platz fällig.
func _platz_regel_binden(e: Ergebnis, eingaben: Eingaben) -> void:
	if eingaben.platz_takt_s <= 0 or eingaben.journal_platz_max <= 0:
		return
	var stand: Spielstand = e.spielstand
	var takt_s: int = eingaben.platz_takt_s
	var journal_max: int = eingaben.journal_platz_max
	e.kern.platz_regel_setzen(func(t_uhr_s: int, t_platz_ok_s: int, ungesichert: int) -> bool:
		var schreiber: PlatzSchreiber = stand.platz_schreiber()
		return schreiber != null and not schreiber.gesperrt \
				and schreiber.platz_faellig(true, true, t_uhr_s, t_platz_ok_s, takt_s, ungesichert, journal_max))


# Ein Wert aus der Klasse-B-Datei des Spielstands; 0, wenn Datei oder Schlüssel fehlen oder der Wert keine
# positive Ganzzahl ist (`_fehlende_pflichtdatei` macht daraus einen Startfehler).
func _spielstand_wert_lesen(name: String) -> int:
	var daten: Variant = JSON.parse_string(_datei_lesen(PFAD_SPIELSTAND_WERTE))
	if daten is Dictionary and (daten as Dictionary).get(name) is float:
		return maxi(0, int((daten as Dictionary)[name]))
	return 0


## Meldet dem Einstieg, dass die Anzeigeart beantwortet ist (er verteilt ein wartendes Ladeergebnis dann); ohne Wartenden ohne Wirkung.
func _einstieg_anzeigeart_melden() -> void:
	if _start_ergebnis == null or _start_ergebnis.einstieg == null or not _start_ergebnis.anzeigeart_bekannt.is_valid():
		return
	if _start_ergebnis.anzeigeart_bekannt.call():
		_start_ergebnis.einstieg.anzeigeart_gemeldet()


## Meldet dem Einstieg einmal, dass der Kern Live ist (einstieg/005; der Einstieg fragt den Kern nie selbst).
func _einstieg_live_melden() -> void:
	if _live_gemeldet or _start_ergebnis == null or _start_ergebnis.einstieg == null:
		return
	if _kern.zustand() != KernZustand.LIVE:
		return
	_live_gemeldet = true
	_start_ergebnis.einstieg.kern_ist_live()


## Liest 4 Byte der Zufallsquelle als Zahl ohne Vorzeichen (Big-Endian), 0 bis 2^32 - 1.
func _seed_ziehen() -> int:
	var b: PackedByteArray = _zufall_quelle.call() if _zufall_quelle.is_valid() else Crypto.new().generate_random_bytes(4)
	return (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3]


## Setzt [member Ergebnis.fehler] und meldet die Art genau einmal an die Senke. Einzige Stelle, die das tut.
func _fehler_setzen(e: Ergebnis, art: StringName) -> void:
	e.fehler = art
	if _fehler_senke.is_valid():
		_fehler_senke.call(art)
	else:
		push_error("Host-Startfehler: %s" % art)


## Meldet den Abstand zur vorigen Iteration an [HostScheiben]; das stößt dort die Auswertung der
## Überzugsregel alle 60 Abstände an. Die erste Iteration meldet nichts.
func _takt_messen() -> void:
	var jetzt_us: int = _scheiben.messen_us()
	if _letzter_takt_us >= 0:
		_scheiben.abstand_melden(jetzt_us - _letzter_takt_us)
	_letzter_takt_us = jetzt_us


## Genau ein [method Kern.bild] je Iteration. Davor erfährt [HostScheiben], ob der Kern nachholt. Danach meldet der Host Scheibenzeit (Wanduhr um
## [method Kern.bild]) und Ereignisse an die Drosselung; dann endet das Bild für die Scheiben.
func _kern_scheibe() -> void:
	if _start_ergebnis != null and _start_ergebnis.zeitraffer_anschluss != null:
		_start_ergebnis.zeitraffer_anschluss.vor_scheibe()
	_scheiben.nachholen_melden(_kern.zustand() == KernZustand.NACHHOLEN)
	var anfang_us: int = _scheibe_us()
	_kern.bild()
	_scheiben.scheibe_gemessen(maxi(0, _scheibe_us() - anfang_us), _ereignisse_lesen())
	_scheiben.bild_abschliessen()


func _scheibe_us() -> int:
	return _scheibe_uhr.call() if _scheibe_uhr.is_valid() else Time.get_ticks_usec()


## Ereignisse der letzten Kern-Scheibe aus der Quelle des Hosts, sonst [method Kern.ereignisse_letzte_scheibe].
func _ereignisse_lesen() -> int:
	if _ereignis_quelle.is_valid():
		return _ereignis_quelle.call()
	return _kern.ereignisse_letzte_scheibe()


## Setzt `max_fps` nach `arbeit_offen` des Kerns (ADR-0003 §5). Ein Wechsel auf offen wirkt noch in derselben
## Iteration, weil der Status nach der Scheibe gelesen wird.
func _takt_anwenden() -> void:
	if _takt != null:
		_takt.anwenden(_kern.kern_status().arbeit_offen)


## Legt die Klasse-B-Befunde des Laders ins Ergebnis, reicht das Entwicklerprotokoll an die Senke und
## verbindet die Drosselung, wenn Werte vorliegen.
func _befunde_verteilen(e: Ergebnis, eingaben: Eingaben, host_werte: HostWerte) -> void:
	e.brennpunkte_regeln = e.befund.brennpunkte_regeln
	e.ereignis_regeln = e.befund.ereignis_regeln
	e.protokoll = e.befund.protokoll
	var senke: Callable = eingaben.protokoll_senke if eingaben.protokoll_senke.is_valid() else _protokoll_warnen
	protokoll_weiterreichen(e.protokoll, senke)
	var drossel: Drosselung.Werte = host_werte.drossel if host_werte != null else eingaben.drossel_werte
	if drossel != null:
		e.drosselung = Drosselung.new(drossel)
		e.scheiben.drosselung_setzen(e.drosselung)


## Baut den [HostTakt] und die Ereignisquelle, wenn die Klasse-B-Datei des Hosts vorlag.
func _takt_bauen(e: Ergebnis, eingaben: Eingaben, host_werte: HostWerte) -> void:
	_ereignis_quelle = eingaben.ereignis_quelle
	_scheibe_uhr = eingaben.scheibe_uhr
	if host_werte == null:
		return
	e.takt = HostTakt.new(host_werte.leerlauf_takt_fps, eingaben.max_fps_schnittstelle)
	takt_setzen(e.takt)


## Baut den Zähler sichtbarer Zeit (mit Host-Werten) und bindet [HostAkku] an die Drosselung (AC-B1, host/017).
func _fristen_bauen(e: Ergebnis, eingaben: Eingaben, host_werte: HostWerte, web: bool) -> void:
	if host_werte != null:
		e.sichtbare_zeit = HostSichtbareZeit.new(host_werte.sichtbar_luecke_ms, eingaben.sichtbar_uhr_ms)
		fristen_setzen(e.sichtbare_zeit, e.spielstand)
	if e.drosselung != null:
		e.akku = HostAkku.new(e.drosselung.akku_setzen, e.drosselung.akku_fehlt)
		_akku = e.akku
		e.akku.anmelden(web)


## Bindet den Ladeweg an die [SpeicherBruecke], wenn der Speicher eine ist (einstieg/002). Die Quellen stehen dann
## schon beim Spielstand ([method _anmelden]); der Lader reicht sie an die Pipeline. Die Quelle für `logbuch` nur bei
## [param web] wie in [method _anmelden] (Zeitraffer-Story 007, ADR-0002 §15), damit ein Platz ohne den Abschnitt
## im Web-Build leer lädt.
func _lader_bauen(e: Ergebnis, eingaben: Eingaben, web: bool) -> void:
	if not eingaben.systeme_starten or not eingaben.speicher is SpeicherBruecke:
		return
	var quellen: Dictionary = {}
	if eingaben.einstieg_quelle != null:
		quellen[eingaben.einstieg_quelle.schluessel()] = eingaben.einstieg_quelle
	if web and eingaben.logbuch_quelle != null:
		quellen[eingaben.logbuch_quelle.schluessel()] = eingaben.logbuch_quelle
	if eingaben.messung_quelle != null:
		quellen[eingaben.messung_quelle.schluessel()] = eingaben.messung_quelle
	if eingaben.prognose_quelle != null:
		quellen[eingaben.prognose_quelle.schluessel()] = eingaben.prognose_quelle
	e.lader = HostLaden.new(e.spielstand, e.merker, eingaben.speicher as SpeicherBruecke, _module_des_kerns, quellen,
			e.uhr, eingaben.platz_frist_ms)


## Baut die Quelle der Prognose-Ablage (prognose/016), wenn die Eingaben keine mitbringen und die Systeme starten: Sie
## kennt `ablage_max` aus den Klasse-B-Einstellungen, liest beim Sichern die lebende Ablage der Prognose am Kern und reicht
## beim Laden die neue Ablage zurück (`Prognose.ablage_ersetzen`). Beide Wege halten das Ergebnis nur schwach, damit Ergebnis,
## Lader und Quelle keinen Zyklus bilden; die Prognose hält die Quelle nie. Die Brücke schreibt den Eintrag als `verwaltung.prognose`.
func _prognose_quelle_bauen(e: Ergebnis, eingaben: Eingaben) -> void:
	if eingaben.prognose_quelle == null and eingaben.systeme_starten and e.befund != null \
			and e.befund.prognose_einstellungen != null:
		var ref: WeakRef = weakref(e)
		var ersetzer: Callable = func(neu: PrognoseAblage) -> void:
			var ergebnis: Ergebnis = ref.get_ref() as Ergebnis
			if ergebnis != null and ergebnis.kern != null and ergebnis.kern.prognose is Prognose:
				(ergebnis.kern.prognose as Prognose).ablage_ersetzen(neu)
		var lieferant: Callable = func() -> PrognoseAblage:
			var ergebnis: Ergebnis = ref.get_ref() as Ergebnis
			if ergebnis != null and ergebnis.kern != null and ergebnis.kern.prognose is Prognose:
				return (ergebnis.kern.prognose as Prognose).ablage()
			return null
		eingaben.prognose_quelle = PrognoseAblageQuelle.new(e.befund.prognose_einstellungen.ablage_max, ersetzer, lieferant)
	var quelle: PrognoseAblageQuelle = eingaben.prognose_quelle as PrognoseAblageQuelle
	if quelle != null and eingaben.speicher is SpeicherBruecke:
		(eingaben.speicher as SpeicherBruecke).verwaltung_quelle_setzen(
				func() -> Dictionary: return {"prognose": quelle.verwaltungs_eintrag()})


## Baut die Test-Messung aus den Klasse-B-Einstellungen, wenn die Eingaben keine Quelle mitbringen und die Systeme starten
## (messung/007): Quelle für Anmeldung und Ladeweg, Besuchssatz bei Live nach einer bestätigten neuen Welt.
func _messung_bauen(e: Ergebnis, eingaben: Eingaben) -> void:
	if not eingaben.systeme_starten or eingaben.messung_quelle != null or e.befund == null \
			or e.befund.messung_einstellungen == null:
		return
	e.messung = HostMessung.fuer_host(e.befund.messung_einstellungen, e.uhr, HostEingaenge.new(), e.kern, eingaben.nachweis)
	eingaben.messung_quelle = e.messung.quelle()
	var messung: HostMessung = e.messung
	# ADR-0002 §19: Bei L1 mit geladenem Import folgt ein Besuchssatz (Test-Messung Regel 3, AC-27 Teile 2 und 3).
	if eingaben.speicher != null:
		eingaben.speicher.geladen.connect(func(le: LadeErgebnis) -> void:
			if le != null and le.code == &"L1" and le.import_geladen:
				messung.import_geladen())
	if e.gruendung != null:
		e.gruendung.welt_angelegt.connect(func(_id: int, ergebnis: StringName) -> void:
			if ergebnis == &"ok":
				messung.welt_angelegt())


## Baut den Import-Weg (spielstand/050, ADR-0002 §19): Prüfen mit den Fachabschnitten und Quellen des Laders, Ersetzen
## über den Adapter des Starts, danach die Neulade-Callable der Eingaben (Web ohne eigene: `location.reload()`).
func _import_bauen(e: Ergebnis, eingaben: Eingaben, web: bool) -> void:
	if e.lader == null or e.merker == null or e.spielstand == null:
		return
	e.neu_laden = _neu_laden_aus(eingaben, web)
	var lader: HostLaden = e.lader
	e.import = HostImport.new(e.spielstand, e.merker, lader.fachabschnitte, lader.quellen, e.neu_laden, e.merker.lokaler_stand)
	if web:
		e.import.bildausgabe_setzen(HostImport.EngineBildausgabe.new())
	if e.kern != null:
		e.kern.journal_frist_abgelaufen.connect(e.import.frist_abgelaufen)
	var eingaenge: HostEingaenge = HostEingaenge.new()
	e.spielstand_ablauf = HostSpielstandAblauf.new(e.import, e.merker, e.uhr,
			func() -> int: return eingaenge.zeitzone_versatz_s())
	e.spielstand_ablauf.messung_binden(e.messung)


# Neulade-Callable der Eingaben; ohne sie im Web `location.reload()`, sonst ungültig.
func _neu_laden_aus(eingaben: Eingaben, web: bool) -> Callable:
	if eingaben.neu_laden.is_valid() or not web:
		return eingaben.neu_laden
	return func() -> void: JavaScriptBridge.eval("location.reload()", true)


# Baut den Speicher-Adapter und den Umschlag, der gelesene Bytes merkt; öffnet und liest nichts.
func _adapter_bauen(e: Ergebnis, eingaben: Eingaben, web: bool) -> void:
	if eingaben.adapter_fabrik.is_valid():
		e.adapter = eingaben.adapter_fabrik.call()
	else:
		e.adapter = IdbAdapter.new() if web else FakeAdapter.new()
	if e.adapter != null:
		e.merker = HostMerkAdapter.new(e.adapter)


# Beschädigte Regeldaten (L7, GDD Weltdaten AC-22): Es gibt weder Kern noch Spielstand noch Einstieg. Der Host zeigt die
# Meldung selbst; ihr Export liest die Plätze, ohne eine Generation zu beanspruchen oder zu schreiben.
func _meldung_ohne_kern(e: Ergebnis, eingaben: Eingaben) -> void:
	var web: bool = (eingaben.tag_quelle if eingaben.tag_quelle.is_valid() else _feature_tag).call(TAG_WEB)
	_adapter_bauen(e, eingaben, web)
	if e.merker == null:
		return
	e.uhr = HostUhr.new(eingaben.uhr_quelle)
	e.neu_laden = _neu_laden_aus(eingaben, web)
	e.speicher_umgebung = SpeicherUmgebung.new(e.merker, AuftragsZaehler.new(UMGEBUNG_ERSTE_AUFTRAG_ID))
	var sicht: HostMeldung.BandSicht = HostMeldung.BandSicht.new(e.speicher_umgebung, Spielstand.new(), KernStatus.new())
	if not _meldung_anhaengen(e, eingaben, sicht):
		return
	# Erst zeigen: Das öffnet den Speicher und lädt im Web die Brücke. Vorher antwortet sie auf die Anzeigeart stets „Tab“.
	e.meldung_schirm.zeigen(Verteilung.waehlen(&"L7", false))
	e.speicher_umgebung.pruefen()


# Hängt den Meldebildschirm unsichtbar an, über Karte, Oberfläche und Zeitraffer und unter allem, was danach kommt. Falsch
# bei ungültigen Werten; ein Start ohne Fehler scheitert dann.
func _meldung_anhaengen(e: Ergebnis, eingaben: Eingaben, band_sicht: HostMeldung.BandSicht) -> bool:
	var werte: HostMeldung.Werte = HostMeldung.Werte.aus_roh(eingaben.meldebildschirm_roh, eingaben.ladebildschirm_roh,
			eingaben.oberflaeche_roh)
	if werte.fehler_pfad != "":
		if e.fehler == &"":
			e.fehler_grund = "Ungültige Datei: %s" % werte.fehler_pfad
			_fehler_setzen(e, FEHLER_MELDUNG)
		else:
			push_error("Host: Meldebildschirm ohne gültige Datei %s" % werte.fehler_pfad)
		return false
	e.meldung_schirm = HostMeldung.new(werte, plattform(), e.merker, e.uhr, e.neu_laden, band_sicht)
	add_child(e.meldung_schirm)
	return true


## Prüft einen Importblock mit den Systemen und Quellen des laufenden Spiels (spielstand/050, Regel 16); schreibt nichts.
## `null` ohne Import-Weg.
func import_pruefen(block: PackedByteArray) -> ImportPruefung:
	if _start_ergebnis == null or _start_ergebnis.import == null:
		return null
	return _start_ergebnis.import.pruefen(block)


## Ersetzt den lokalen Stand mit [param pruefung] (Regel 17); danach lädt der Host neu. -1, wenn nichts beginnt.
func import_ersetzen(pruefung: ImportPruefung) -> int:
	if _start_ergebnis == null or _start_ergebnis.import == null:
		return -1
	return _start_ergebnis.import.ersetzen(pruefung)


## Kern-Status und Nachweis-Lesesicht an die Test-Messung, nach jedem Bild und jedem Sichtbarkeitswechsel (messung/007).
func _messung_bild() -> void:
	if _start_ergebnis != null and _start_ergebnis.messung != null:
		_start_ergebnis.messung.host_bild()


## Meldet die Quellen und den Nachweis vor dem Laden an. Anmeldefehler des Spielstands lassen den Start scheitern.
func _anmelden(e: Ergebnis, eingaben: Eingaben, web: bool) -> void:
	var quellen: Array[EigenabschnittQuelle] = [eingaben.einstieg_quelle]
	if web:
		quellen.append(eingaben.logbuch_quelle)
	quellen.append(eingaben.messung_quelle)
	for quelle: EigenabschnittQuelle in quellen:
		if quelle != null:
			e.spielstand.eigenabschnitt_anmelden(quelle)
	if eingaben.nachweis != null:
		nachweis_anmelden(e, eingaben.nachweis)
	if not e.spielstand.anmeldefehler().is_empty():
		_fehler_setzen(e, FEHLER_ANMELDUNG)


# Pfad der ersten fehlenden Pflichtdatei (Regeldaten, Vorgaben, Stellschrauben, Darstellung); leer, wenn alle da sind.
func _fehlende_pflichtdatei(e: Eingaben) -> String:
	if e.regeldaten_roh == "":
		return PFAD_REGELDATEN
	if e.vorgaben_roh == "":
		return PFAD_VORGABEN
	if e.stellschrauben_roh == "":
		return PFAD_STELLSCHRAUBEN
	if e.darstellung_roh == "":
		return PFAD_DARSTELLUNG
	if e.systeme_starten and e.ladebildschirm_roh == "":
		return PFAD_LADEBILDSCHIRM
	if e.systeme_starten and e.unicode_tabellen_roh == "":
		return PFAD_UNICODE_TABELLEN
	if e.systeme_starten and e.gruendungsblatt_texte_roh == "":
		return GruendungsblattTexte.DATEI
	if e.systeme_starten and e.speicher is SpeicherBruecke \
			and (e.platz_frist_ms <= 0 or e.platz_takt_s <= 0 or e.journal_platz_max <= 0):
		return PFAD_SPIELSTAND_WERTE
	return ""


# Hängt die Karte vor dem Ladebildschirm an (karte/001), damit dieser und das Gründungsblatt über ihr stehen. Die Karte
# erhält nur lesende Eingaben: den Lesesicht-Port des Kerns, die jeweils aktuelle Lage, die Schließzeiten des Nachweises, die
# Seams und die schmale Host-Schnittstelle. Die Quelle von „Bewegung reduzieren“ baut noch niemand (EO Regel 24): ungültig
# heißt der Systemwert der Lage. Ungültige Darstellungswerte sind ein Startfehler.
func _karte_anhaengen(e: Ergebnis, eingaben: Eingaben) -> void:
	var werte: KarteWerte = KarteWerte.aus_text(eingaben.karte_werte_roh)
	if werte == null:
		e.fehler_grund = "Ungültige Datei: %s" % PFAD_KARTE
		_fehler_setzen(e, FEHLER_KARTE)
		return
	var seams: KarteSeams = eingaben.karte_seams as KarteSeams
	if seams == null:
		seams = KarteSeams.new()
	var host_port: KarteHostPort = KarteHostPort.new()
	host_port.nachweis_folge_begonnen_ziel = nachweis_folge_begonnen
	host_port.zeichnen_angekuendigt_ziel = zeichnen_angekuendigt
	host_port.bildkosten_anmelden_ziel = bildkosten_anmelden
	var lage_quelle: Callable = func() -> PlattformLage: return _plattform.lage() if _plattform != null else null
	var karte: Karte = KARTE_SZENE.instantiate() as Karte
	karte.einrichten(lesesicht_der_darstellung(e), lage_quelle, e.befund.nachweis_schliesszeiten, Callable(), seams, host_port, werte)
	_karte_quellen_setzen(karte, e)
	karte.platzwahl_bild_us_setzen(platzwahl_bild_us(eingaben.stellschrauben_roh))
	add_child(karte)
	e.karte = karte


## Klasse-B-Wert `platzwahl_bild_us` aus dem Text der Stellschrauben (Karte Story 006, ADR-0004 §6); fehlt er oder ist er
## kein positiver Ganzzahl-String, gilt [constant Karte.PLATZWAHL_BILD_US_RUECKFALL].
static func platzwahl_bild_us(stellschrauben_roh: String) -> int:
	var d: Variant = JSON.parse_string(stellschrauben_roh) if stellschrauben_roh != "" else null
	if d is Dictionary:
		var z: GanzzahlErgebnis = Ganzzahl.lesen((d as Dictionary).get("platzwahl_bild_us"))
		if z.ok and z.wert > 0:
			return z.wert
	return Karte.PLATZWAHL_BILD_US_RUECKFALL


# Reicht der Karte die Weltdaten der Darstellung (Hafenlagen, Bögen, Namensseite, Namen) und die Quelle der Lesesichten
# durch (Karte-Stories 004/005, Verdrahtung). Die Lesesichten kommen aus dem Register des Verlaufs, bis `Snapshot.sicht`
# sie liefert (Simulationskern-Story 073); die Karte nimmt die Sicht des Snapshots zuerst.
func _karte_quellen_setzen(karte: Karte, e: Ergebnis) -> void:
	var register: LesesichtRegister = e.kern.lesesicht_register()
	karte.sicht_quelle_setzen(func(_snapshot: Snapshot, schluessel: StringName) -> Lesesicht:
		return register.sicht(schluessel))
	# Brennpunkte des Spielers für die Treffer (Karte Story 008): Häfen und Linien mit Brennpunkt je Snapshot.
	var liste: Callable = HostOberflaeche.brennpunkt_liste_quelle(register, e.befund, KommandoDienst.BESITZER_SPIELER)
	if liste.is_valid():
		karte.brennpunkte_quelle_setzen(func(snapshot: Snapshot) -> Dictionary:
			var haefen: PackedInt64Array = PackedInt64Array()
			var linien: PackedInt64Array = PackedInt64Array()
			var bl: BrennpunktListe = liste.call(snapshot) as BrennpunktListe
			if bl != null:
				for bp: Brennpunkt in bl.eintraege:
					if bp.hafen != 0:
						haefen.append(bp.hafen)
					elif bp.linie != 0:
						linien.append(bp.linie)
			return {"haefen": haefen, "linien": linien})
	if e.darstellung == null or e.befund == null or e.befund.regeln == null:
		return
	var d: Darstellung = e.darstellung
	var welt: WeltLeser = e.befund.regeln.welt
	var lage: Callable = func(hafen: int) -> Variant: return Vector2(d.lage(hafen)) if d.hat_lage(hafen) else null
	var name: Callable = func(hafen: int) -> String:
		return HostOberflaeche.schluessel_als_text(welt.text_schluessel(WeltLeser.ART_HAFEN, hafen))
	karte.weltdaten_setzen(KarteWeltdaten.neu(welt.haefen(), lage, d.boegen, d.namen_seite, name,
			KommandoDienst.BESITZER_SPIELER, d.kuesten))


# Prüft die Wertedateien der Oberfläche und hängt sie über der Karte ein (EO Story 023); ungültig ist ein Startfehler.
func _oberflaeche_anhaengen(e: Ergebnis, eingaben: Eingaben) -> void:
	var a: HostOberflaeche = HostOberflaeche.aus_roh(eingaben.oberflaeche_roh)
	if a.fehler_pfad != "":
		e.fehler_grund = "Ungültige Datei: %s" % a.fehler_pfad
		_fehler_setzen(e, FEHLER_OBERFLAECHE)
		return
	a.marke_werte_setzen(KarteWerte.aus_text(eingaben.karte_werte_roh))
	a.anhaengen(self, e.karte)
	a.ortszeit_setzen(_ortszeit_von(e, eingaben))
	e.oberflaeche = a


# Die eine Ortszeit der Anzeige (zeitraffer/019), beim ersten Aufruf gebaut.
func _ortszeit_von(e: Ergebnis, eingaben: Eingaben) -> Ortszeit:
	if e.ortszeit == null:
		var eingaenge: HostEingaenge = HostEingaenge.new(eingaben.versatz_quelle)
		e.ortszeit = Ortszeit.new(func() -> int: return eingaenge.zeitzone_versatz_s())
	return e.ortszeit


# Prüft die Wertedateien des Zeitraffers und hängt ihn über der Oberfläche ein (unter Ladebildschirm und Gründungsblatt,
# die danach kommen); ungültig ist ein Startfehler wie bei der Oberfläche.
func _zeitraffer_anhaengen(e: Ergebnis, eingaben: Eingaben) -> void:
	var a: HostZeitraffer = HostZeitraffer.aus_roh(eingaben.zeitraffer_roh,
			HostZeitraffer.besuch_pause_aus(eingaben.kern_klasse_b_roh),
			String(eingaben.oberflaeche_roh.get(HostOberflaeche.PFAD_ERGEBNISKARTE, "")))
	if a.fehler_pfad != "":
		e.fehler_grund = "Ungültige Datei: %s" % a.fehler_pfad
		_fehler_setzen(e, FEHLER_ZEITRAFFER)
		return
	var quelle: LogbuchQuelle = eingaben.logbuch_quelle as LogbuchQuelle
	a.ortszeit_setzen(_ortszeit_von(e, eingaben))
	a.lesesicht_setzen(lesesicht_der_darstellung(e))
	a.fenster_quellen_setzen(e.fenster_max_s, HostOberflaeche.schluessel_als_text,
			HostZeitraffer.bausteine_aus(eingaben.kern_klasse_b_roh))
	a.namen_quellen_setzen(e.befund, HostOberflaeche.schluessel_als_text,
			String(eingaben.oberflaeche_roh.get(HostOberflaeche.PFAD_GRUNDSAETZE, "")))
	a.anhaengen(self, e.kern, e.uhr, e.karte, e.oberflaeche.oberflaeche if e.oberflaeche != null else null,
			quelle if quelle != null else LogbuchQuelle.new(), plattform(), e.befund, e.gruendung)
	e.zeitraffer_anschluss = a
	e.zeitraffer = a.zeitraffer


# Hängt den Ladebildschirm vor dem Ladebeginn an (einstieg/003): Das Ergebnis kann noch im Aufruf von
# `laden_beginnen` kommen. Ungültige Darstellungsdaten sind ein Startfehler (kein Ladebeginn).
func _ladebildschirm_anhaengen(e: Ergebnis, eingaben: Eingaben) -> void:
	var werte: LadebildschirmWerte = LadebildschirmWerte.aus_text(eingaben.ladebildschirm_roh)
	if werte == null:
		e.fehler_grund = "Ungültige Datei: %s" % PFAD_LADEBILDSCHIRM
		_fehler_setzen(e, FEHLER_LADEBILDSCHIRM)
		return
	var texte: EinstiegTexte = EinstiegTexte.aus_text(eingaben.einstieg_texte_roh)
	if texte == null:
		e.fehler_grund = "Ungültige Datei: %s" % PFAD_EINSTIEG_TEXTE
		_fehler_setzen(e, FEHLER_ANLEITUNG)
		return
	var anleitung_werte: AnleitungWerte = AnleitungWerte.aus_text(eingaben.anleitung_werte_roh)
	if anleitung_werte == null:
		e.fehler_grund = "Ungültige Datei: %s" % PFAD_ANLEITUNG
		_fehler_setzen(e, FEHLER_ANLEITUNG)
		return
	var gruendungsblatt_texte: GruendungsblattTexte = GruendungsblattTexte.aus_text(eingaben.gruendungsblatt_texte_roh)
	if gruendungsblatt_texte == null:
		e.fehler_grund = "Ungültige Datei: %s" % GruendungsblattTexte.DATEI
		_fehler_setzen(e, FEHLER_GRUENDUNGSBLATT)
		return
	if e.gruendungsdaten == null or e.unicode_tabellen == null:
		# Ohne Daten bliebe der Einstieg stumm auf dem Gründungsblatt stehen: Startfehler statt leerem Bildschirm.
		e.fehler_grund = "Gründungsdaten fehlen (Regeldaten der Identität oder Unicode-Tabellen)"
		_fehler_setzen(e, FEHLER_GRUENDUNGSBLATT)
		return
	var bild: Ladebildschirm = LADEBILDSCHIRM_SZENE.instantiate() as Ladebildschirm
	bild.einrichten(werte)
	e.einstieg = Einstieg.new(texte)
	# Ein Programmfehler des Einstiegs ist im Host nur sichtbar (Programmfehler-Merker, push_error), er bricht den Start nicht ab.
	e.einstieg.assert_bei_fehler = false
	# Tab oder App kommt aus der Anzeigeart des Spielstands (GDD Regel 18); bis zur Antwort wartet der Einstieg.
	if e.adapter != null and e.spielstand != null:
		var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(e.merker, AuftragsZaehler.new(UMGEBUNG_ERSTE_AUFTRAG_ID))
		e.speicher_umgebung = umgebung
		e.einstieg.ist_app_quelle = func() -> bool: return umgebung.ist_app
		e.einstieg.anzeigeart_bekannt_quelle = func() -> bool: return umgebung.anzeigeart_bekannt
		e.anzeigeart_bekannt = func() -> bool: return umgebung.anzeigeart_bekannt
		umgebung.pruefen()
	e.einstieg.nachweis_schliesszeiten = e.befund.nachweis_schliesszeiten
	e.einstieg.ist_ios_quelle = eingaben.ist_ios_quelle
	if eingaben.einstieg_quelle is EinstiegFortschritt:
		e.einstieg.fortschritt = eingaben.einstieg_quelle as EinstiegFortschritt
	e.einstieg_sperre = HostEinstiegSperre.new(func(an: bool) -> void:
		if e.oberflaeche != null:
			e.oberflaeche.oberflaeche.einstieg_schritt(an))
	if not _teil1_anhaengen(e, eingaben):
		bild.free()
		return
	# Ohne Adapter (nur in Tests) gibt es weder Laden noch Export, also auch keine Meldung.
	if e.merker != null:
		var band_sicht: HostMeldung.BandSicht = null
		if e.speicher_umgebung != null:
			band_sicht = HostMeldung.BandSicht.new(e.speicher_umgebung, e.spielstand, e.kern.kern_status())
		if not _meldung_anhaengen(e, eingaben, band_sicht):
			bild.free()
			return
		e.meldung_schirm.verbinden(e.einstieg, e.kern, func(an: bool) -> void:
			e.einstieg_sperre.setzen(HostEinstiegSperre.MELDUNG, an))
		if eingaben.speicher != null:
			eingaben.speicher.geladen.connect(e.meldung_schirm.ladeergebnis_melden)
		if band_sicht != null:
			e.einstieg_band = HostEinstiegBand.new(e.einstieg, plattform(), band_sicht, e.meldung_schirm.band_werte())
	_anleitung_verdrahten(e, texte, anleitung_werte, werte)
	if e.gruendung != null:
		e.gruendung.welt_angelegt.connect(func(_id: int, ergebnis: StringName) -> void: e.einstieg.welt_angelegt(ergebnis))
	_gruendungsblatt_verdrahten(e, gruendungsblatt_texte)
	e.einstieg.ladebildschirm_verdrahten(bild.beendet)
	# Ohne Speicher (nur in Tests der Hauptszene) kommt nie ein Ergebnis; produktiv ist er immer gesetzt.
	if eingaben.speicher != null:
		bild.verdrahten(eingaben.speicher.geladen)
	add_child(bild)
	if e.einstieg_band != null:
		add_child(e.einstieg_band)
	e.ladebildschirm = bild


# Hängt Teil 1 der Führung (einstieg/014) über Karte, Oberfläche und Zeitraffer ein, unter der Meldung. `false` bei einer
# ungültigen Datei (Startfehler).
func _teil1_anhaengen(e: Ergebnis, eingaben: Eingaben) -> bool:
	if e.karte == null or e.oberflaeche == null or e.zeitraffer_anschluss == null:
		return true
	var werte: TextkarteWerte = TextkarteWerte.aus_text(_datei_lesen(TextkarteWerte.DATEI))
	if werte == null:
		e.fehler_grund = "Ungültige Datei: %s" % TextkarteWerte.DATEI
		_fehler_setzen(e, FEHLER_TEXTKARTE)
		return false
	var q: HostTeil1.Quellen = HostTeil1.Quellen.new()
	q.einstieg = e.einstieg
	q.karte = e.karte
	q.oberflaeche = e.oberflaeche.oberflaeche
	q.zeitraffer = e.zeitraffer_anschluss.zustand()
	q.lesesicht = lesesicht_der_darstellung(e)
	q.plattform = plattform()
	q.sperre = e.einstieg_sperre
	# Die Geräte-Einstellungen entstehen erst beim Einrichten der Oberfläche.
	var anschluss: HostOberflaeche = e.oberflaeche
	q.ruhe = HostTeil2Quellen.new(q.oberflaeche, q.zeitraffer, q.lesesicht, q.sperre,
			func() -> bool: return anschluss.geraete != null and anschluss.geraete.bewegung_reduziert())
	if e.einstieg.fortschritt == null or e.einstieg.nachweis_schliesszeiten == null:
		return true
	q.teil2 = e.einstieg.teil2_bedingung_bauen(q.ruhe)
	teil2_bedingung_setzen(q.teil2)
	var welt: WeltLeser = e.befund.regeln.welt
	q.hafen_name = func(hafen: int) -> String:
		return HostOberflaeche.schluessel_als_text(welt.text_schluessel(WeltLeser.ART_HAFEN, hafen))
	q.schrift_faktor_pm = func() -> int:
		return anschluss.geraete.schrift_faktor_pm() if anschluss.geraete != null else 1000
	q.teu_je_punkt = int(KarteWerte.aus_text(eingaben.karte_werte_roh).teu_je_punkt)
	_neuigkeiten_anhaengen(e, eingaben, q)
	e.teil1 = HostTeil1.new(q, werte)
	add_child(e.teil1)
	_teil2_anhaengen(e, q, werte)
	return true


# Hängt „Was ist neu“ (einstieg/022) vor der Führung ein. Eine ungültige Datei ist kein Startfehler: Das Spiel läuft ohne.
func _neuigkeiten_anhaengen(e: Ergebnis, eingaben: Eingaben, q: HostTeil1.Quellen) -> void:
	if eingaben.neuigkeiten_roh.is_empty():
		return
	var n: Neuigkeiten = Neuigkeiten.aus_text(eingaben.neuigkeiten_roh)
	if n == null:
		push_error("Host: Ungültige Datei %s; „Was ist neu“ entfällt." % Neuigkeiten.DATEI)
		return
	q.oberflaeche.neuigkeiten_setzen(n)
	var anschluss: HostOberflaeche = e.oberflaeche
	e.neuigkeiten = HostNeuigkeiten.new(n, e.einstieg, q.oberflaeche,
			func() -> GeraeteEinstellungen: return anschluss.geraete,
			HostBeginn.new(q.ruhe, q.teil2, q.plattform, q.lesesicht, q.karte, q.ruhe.oberflaeche_in_ruhe))
	q.ruhe.neuigkeiten_stehen_an = e.neuigkeiten.steht_an
	add_child(e.neuigkeiten)


# Hängt Teil 2 (einstieg/018 und 019) über Teil 1 ein und verbindet „Einstieg wiederholen“ (einstieg/020).
func _teil2_anhaengen(e: Ergebnis, q1: HostTeil1.Quellen, werte: TextkarteWerte) -> void:
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var adapter: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, e.befund)
	if adapter != null:
		var kandidaten: Callable = HostOberflaeche.kandidaten_quelle(register, e.befund,
				HostKommandoVerweis.new(e.kern.kommando_dienst, e.kern.zwischenstand_ablauf))
		q1.ruhe.brennpunkte_setzen(
				HostOberflaeche.brennpunkt_liste_quelle(register, e.befund, KommandoDienst.BESITZER_SPIELER),
				func(bp: Brennpunkt) -> bool:
					return BrennpunkteBearbeitet.ist_bearbeitet(bp, BrennpunkteBearbeitet.lesen(q1.lesesicht), adapter.sichten),
				func(bp: Brennpunkt) -> bool: return not (kandidaten.call(bp) as Array).is_empty())
	var o: Oberflaeche = q1.oberflaeche
	var q: HostTeil2.Quellen = HostTeil2.Quellen.new()
	q.einstieg = q1.einstieg
	q.karte = q1.karte
	q.oberflaeche = o
	q.zeitraffer = q1.zeitraffer
	q.lesesicht = q1.lesesicht
	q.plattform = q1.plattform
	q.sperre = q1.sperre
	q.ruhe = q1.ruhe
	q.bedingung = q1.teil2
	q.hafen_name = q1.hafen_name
	q.linie_name = HostOberflaeche.linien_name_quelle(q1.lesesicht, e.befund.regeln.welt, HostOberflaeche.schluessel_als_text)
	q.schrift_faktor_pm = q1.schrift_faktor_pm
	e.teil2 = HostTeil2.new(q, werte)
	add_child(e.teil2)
	o.einstieg_wiederholen_gewuenscht.connect(func() -> void:
		if e.einstieg.wiederholen():
			o.schliessen())


# Zeigt die Installationsanleitung (einstieg/008), wenn der Einstieg sie wählt, und nimmt sie mit dem Wechsel des Bildschirms
# wieder weg. Texte und Werte sind vorher geprüft ([method _ladebildschirm_anhaengen] bricht sonst den Start mit einem Fehler ab).
# Beim Erscheinen steht einmal die Zeile `EINSTIEG: ANLEITUNG ios=ja|nein` im Protokoll (Beleg der Erkennung im Browserlauf).
func _anleitung_verdrahten(e: Ergebnis, texte: EinstiegTexte, werte: AnleitungWerte,
		lade_werte: LadebildschirmWerte) -> void:
	e.einstieg.bildschirm_gewaehlt.connect(func(wahl: Verteilung.Wahl) -> void:
		if wahl.bildschirm != Verteilung.Bildschirm.ANLEITUNG or e.anleitung != null:
			return
		var ios: bool = e.einstieg.ist_ios()
		var a: Anleitung = ANLEITUNG_SZENE.instantiate() as Anleitung
		a.einrichten(texte, werte, ios, lade_werte)
		a.plattform_verbinden(plattform())
		a.probieren_getippt.connect(e.einstieg.anleitung_verlassen)
		add_child(a)
		_einstieg_band_nach_oben(e)
		e.anleitung = a
		print("EINSTIEG: ANLEITUNG ios=%s" % ("ja" if ios else "nein")))
	e.einstieg.bildschirm_gewechselt.connect(func(bildschirm: Verteilung.Bildschirm) -> void:
		if bildschirm != Verteilung.Bildschirm.ANLEITUNG and e.anleitung != null:
			e.anleitung.queue_free()
			e.anleitung = null)


# Baut die Daten des Gründungsblatts einmal nach dem Laden der Regeldaten (ADR-0014 Entscheidung 4, Nachtrag 2026-12-20).
# KI-Vergleichsformen: leere Liste, solange `ki_name` fehlt. Ohne Regeldaten oder Stellschrauben der Identität bleibt es `null`.
func _gruendungsdaten_bauen(e: Ergebnis) -> void:
	var b: LadeBefund = e.befund
	if b == null or not b.ist_gueltig() or b.identitaet_regeldaten == null or b.identitaet_stellschrauben == null:
		return
	e.gruendungsdaten = IdentitaetGruendungsdaten.bauen(b.identitaet_regeldaten, b.regeln.welt,
			e.darstellung.hausfarben(), b.identitaet_stellschrauben.name_max, PackedStringArray())


# Zeigt das Gründungsblatt (identitaet/010), wenn der Einstieg es wählt, und nimmt es mit dem Wechsel des Bildschirms weg.
# Die Bestätigung geht nur über [method gruendung_bestaetigen]; nach `welt_angelegt` `ok` oder `nicht_verfuegbar` gleitet das
# Blatt ab und meldet es dem Einstieg. Das Blatt erhält nur [member Ergebnis.gruendungsdaten].
func _gruendungsblatt_verdrahten(e: Ergebnis, texte: GruendungsblattTexte) -> void:
	e.einstieg.bildschirm_gewaehlt.connect(func(wahl: Verteilung.Wahl) -> void:
		if wahl.bildschirm == Verteilung.Bildschirm.GRUENDUNGSBLATT:
			_gruendungsblatt_zeigen(e, texte))
	e.einstieg.bildschirm_gewechselt.connect(func(bildschirm: Verteilung.Bildschirm) -> void:
		if bildschirm == Verteilung.Bildschirm.GRUENDUNGSBLATT:
			_gruendungsblatt_zeigen(e, texte)
		else:
			_gruendungsblatt_entfernen(e))
	if e.gruendung != null:
		e.gruendung.welt_angelegt.connect(func(_id: int, ergebnis: StringName) -> void:
			if e.gruendungsblatt != null and (ergebnis == &"ok" or ergebnis == &"nicht_verfuegbar"):
				e.gruendungsblatt.abgleiten(e.gruendungsblatt_abdeckung))


func _gruendungsblatt_zeigen(e: Ergebnis, texte: GruendungsblattTexte) -> void:
	if e.gruendungsblatt != null:
		return
	if e.gruendungsdaten == null or e.unicode_tabellen == null:
		push_error("Host: Das Gründungsblatt hat keine Daten.")
		return
	var zustand: GruendungsblattZustand = GruendungsblattZustand.new(e.gruendungsdaten, texte, e.unicode_tabellen,
			e.einstieg.gruendungsfall())
	var port: PlattformPort = _plattform if not (_plattform is DesktopPlattform) else null
	var abdeckung: ColorRect = ColorRect.new()
	abdeckung.name = "GruendungsblattAbdeckung"
	abdeckung.color = Color(Gruendungsblatt.PETROL, ABDECKUNG_ALPHA)
	abdeckung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Das Blatt ist modal: Die Abdeckung fängt Eingaben ab, damit nichts darunter reagiert.
	abdeckung.mouse_filter = Control.MOUSE_FILTER_STOP
	var blatt: Gruendungsblatt = GRUENDUNGSBLATT_SZENE.instantiate() as Gruendungsblatt
	blatt.bewegung_reduziert = _plattform != null and _plattform.lage().reduzierte_bewegung_system
	blatt.einrichten(zustand, texte, port)
	# Ersetzt die neue Welt eine bestehende oder war das Laden gescheitert, fragt zuerst der Streifen (GDD Regel 7).
	if e.spielstand_anschluss != null and e.einstieg.gruendungsfall() != GruendungsblattZustand.Fall.LEER:
		e.spielstand_anschluss.blatt_setzen(blatt, abdeckung, zustand)
		blatt.gruenden_getippt.connect(e.spielstand_anschluss.gruenden_getippt)
	else:
		blatt.gruenden_getippt.connect(func(p: GruendungsblattZustand.Parameter) -> void:
			gruendung_bestaetigen(p.name, p.hausfarbe, p.heimathafen))
		# Leerer Speicher: Der Spieler kann einen Stand mitbringen (GDD Einstieg, Edge Case Umzug; AC-14).
		if e.spielstand_anschluss != null and e.oberflaeche != null:
			blatt.import_link_setzen(e.oberflaeche.import_link_text(), e.oberflaeche.import_link_grund())
			e.spielstand_anschluss.import_link_verbinden(blatt, abdeckung)
	# Abbrechen ruft nie einen Dienst: der Einstieg stellt den Zustand davor wieder her (identitaet/011).
	blatt.abbrechen_getippt.connect(e.einstieg.gruendung_abbrechen)
	blatt.abgeglitten.connect(e.einstieg.gruendung_blatt_abgeglitten)
	add_child(abdeckung)
	_einstieg_band_nach_oben(e)
	add_child(blatt)
	e.gruendungsblatt_abdeckung = abdeckung
	e.gruendungsblatt = blatt
	blatt.oeffnen()


func _einstieg_band_nach_oben(e: Ergebnis) -> void:
	if e.einstieg_band != null:
		move_child(e.einstieg_band, -1)


func _gruendungsblatt_entfernen(e: Ergebnis) -> void:
	if e.gruendungsblatt == null:
		return
	e.gruendungsblatt.queue_free()
	e.gruendungsblatt_abdeckung.queue_free()
	e.gruendungsblatt = null
	e.gruendungsblatt_abdeckung = null


# Text der Datei; leer, wenn sie fehlt.
func _datei_lesen(pfad: String) -> String:
	if not FileAccess.file_exists(pfad):
		return ""
	return FileAccess.get_file_as_string(pfad)


# Module des Kerns für die SpeicherBruecke; sie stehen erst nach `Kern.starten` fest.
func _module_des_kerns() -> Array[Fachsystem]:
	if _kern == null:
		return []
	return _kern.module_in_ordnung()


func _protokoll_warnen(v: Verstoss) -> void:
	push_warning("Regeldaten Stufe %d %s %s" % [v.stufe, v.art, v.kennung])


func _feature_tag(name: StringName) -> bool:
	return OS.has_feature(name)


func _kern_neu(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	return Kern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)
