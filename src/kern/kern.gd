## Der Simulationskern (ADR-0001).
##
## GERÜST: Story 008 legte die Registrierung der Fachsysteme, die Startprüfung und die Hook-Läufe
## in Systemordnung an, Story 013 die Spielzeit und Zielzeit. Warteschlange und Zustandsmaschine
## folgen in späteren Stories.
##
## VORLÄUFIG (nicht in ADR-0001 Key Interfaces): [method stand_uebernehmen], [method zeit_pruefen],
## [method auf_zielzeit_vorruecken], [method zielzeit_s], [method abwesenheit_s], [method rechnet],
## [method uhr_ungueltig], [method ja_angeboten], [method scheiben_geplant], [method kommando_zeitstempel],
## [method rueckstand_max_setzen], [method zustandsmaschine], [method spielzeit_zustand].
## Sie sind das Zeitgerüst der Story 013; die Stories 019, 020 und 023 ersetzen oder bündeln sie
## hinter Laden und Nachholen. Das Feld prognose aus ADR-0001 gibt es seit Prognose Story 001; die Felder kommandos, lesesichten und
## ereignisstrom sind noch nicht angelegt; die Story, die sie anlegt, ist offen.
##
## Startfehler sind Programmfehler: [method starten] gibt false zurück und [method startfehler]
## nennt den ersten Grund. Der Kern stürzt nicht ab und ändert danach nichts mehr.
class_name Kern
extends RefCounted

## Systemordnung (ADR-0005 §1). Sie bestimmt die Reihenfolge, in der Abschnitte geschrieben,
## Ableitungen gerechnet, Hooks gerufen und Invarianten geprüft werden. Die Reihenfolge der
## Registrierung zählt nicht. Konstante im Kern, nicht in einer Datendatei: sie gehört zur
## Semantik der Prüfsumme.
const SYSTEMORDNUNG: Array[StringName] = [
	&"identitaet", &"liniennetz", &"schiffe", &"engpass", &"fracht",
	&"wirtschaft", &"investitionen", &"ki", &"ereignisse",
]

## Schlüssel des Abschnitts `log` im Platz (GDD Regel 14); er gehört dem Kern, kein Fachsystem darf ihn führen.
const LOG_SCHLUESSEL: StringName = &"log"
## Version des Abschnitts `log`. 2 trägt `quelle` und `verworfen` je Eintrag; der Build schreibt 2 und liest 1 und 2
## (Version 1: ohne beide Schlüssel, Migration leer; Story 055 AC-B9).
const LOG_VERSION: int = 2
## Schlüssel, unter dem der Platz die Fensterdaten des Nachweises trägt (Wertbaum, siehe
## [method NachweisPort.fensterdaten_lesen]); [method Spielstand.lade_stand_bauen] liest ihn.
const FENSTER_SCHLUESSEL: StringName = &"fenster"
## Version des Platz-Abschnitts `fenster`: ab 2 (Story 067) `{kern: [t_z, max_s, letzter_eingriff_s, t_ende],
## nachweis: <Fensterdaten des Nachweises>}`; Version 1 war nur der Wertbaum des Nachweises (Story 055 AC-B5).
## Ab 3 (Story simulationskern/071, ADR-0015 Lücke 4) kommt `kontrolle` dazu: die Verwaltung der Kontrollaufträge
## ([method KontrollVerwaltung.verwaltung_lesen]); sie geht nicht in die Prüfsumme P ein.
const FENSTER_VERSION: int = 3
## Grund in [member KernStatus.grund], wenn ein anderer Tab eine höhere Generation hält (Story 031).
const GRUND_WOANDERS: StringName = &"woanders_geoeffnet"

## Die Frist des offenen Journal-Eintrags ist abgelaufen ([signal JournalFrist.haengt_gemeldet]). Der Host
## verbindet damit das Ersetzen (Story spielstand/046, AC-4); der Kern kennt den Spielstand nicht.
signal journal_frist_abgelaufen
## Der Vorlauf einer neuen Welt ist gerechnet (Story spielstand/055, ADR-0002 §15, Nachtrag 2026-12-24). Kommt genau einmal
## je Gründung mit Vorlauf, im Zustand Live und bevor der Kern den Platz am Ende des Vorlaufs baut: Eigene Abschnitte, die
## den Live-Moment brauchen (Besuchsgrenzen im Logbuch), setzen ihn hier. Ohne Vorlauf und nach einem Laden kommt es nicht.
signal vorlauf_beendet


var _einstellungen: KernEinstellungen
# Diagnosen des Testbaus zu verworfenen Folgeplan-Verlegungen (Story 064); im Spieler- und Messbau stets leer.
# Lebensdauer: bis zum nächsten Bau der Maschine (Start, Gründung, Laden); höchstens EreignisLauf.DIAGNOSE_MAX
# Einträge je Lauf (Hauptverlauf, jeder Fork), also nie unbegrenzt.
var _folgeplan_diagnosen: Array[String] = []
var _uhr: UhrPort
var _scheiben: ScheibenPort
var _speicher: SpeicherPort
# Wächter der Generation (Story 031): ein Schreibergebnis „woanders geöffnet“ schickt den Kern nach Pausiert.
var _generation: Generation
var _regeln: Regeldaten
var _hausfarben: RefCounted
var _nachweis: NachweisPort
var _spielzeit: Spielzeit = Spielzeit.new()
var _status: KernStatus = KernStatus.new()
var _zustand: KernZustand = KernZustand.new(_status)
var _uhr_pruefung: UhrPruefung = UhrPruefung.new()
# live_rueckstand_max_s (Klasse B); 0, bis rueckstand_max_setzen() ihn setzt.
var _rueckstand_max_s: int = 0
# Letzter Stand aus zeit_pruefen().
var _uhr_s: int = 0
var _uhr_ungueltig: bool = false
var _rechnet: bool = false
var _scheiben_geplant: int = -1
var _registriert: Array[Fachsystem] = []
# Fachsysteme in Systemordnung; leer bis zu einem erfolgreichen Start.
var _geordnet: Array[Fachsystem] = []
# Angebot des Hosts: "angerufener:rolle" -> RefCounted. Nur nachgeschlagen, nie durchlaufen.
var _angebot: Dictionary = {}
var _gestartet: bool = false
var _startfehler: String = ""
var _journal_frist: JournalFrist
# Meldestelle für Fehlaufrufe mit dem Fehlerzähler E des Hauptverlaufs (Story 046).
var _fehler_port: FehlerPort = FehlerPort.new()
# Laden, Wiedergabe und Nachholen (Story 049). Die Teile entstehen beim ersten Bedarf, nach dem Start.
var _laden: Laden
var _stand_quelle: Callable = Callable()
var _stand: LadeStand = null
var _lade_grund: StringName = &""
var _wiedergabe_offen: bool = false
var _schlange: EreignisWarteschlange
var _besitz: Besitz
var _log: KommandoLog
var _lauf: EreignisLauf
var _dienst: KommandoDienst
var _nachholen: Nachholen
var _nachholen_gestartet: bool = false
# true, solange das Ende des Vorlaufs einer neuen Welt noch zu melden ist ([signal vorlauf_beendet]).
var _vorlauf_offen: bool = false
var _ereignisse_scheibe: int = 0
var _lesesichten: LesesichtRegister = KernLesesichten.new(_spielzeit, _geordnet)
# Am [LesesichtPort] angemeldete Zustandsschlüssel (simulationskern/073); jeder Port des Hauptverlaufs teilt diese Liste.
var _sichten_angemeldet: Array[StringName] = []
# Schlüssel der Systeme, deren geplante Ereignisse der Kern einreiht und fortschreibt (fracht/026 AC-B2).
var _plan_schluessel: Array[StringName] = []
var _nachhol_sicherung_s: int = 0
# Spielzeit der Gründung für den Kopf jedes Platzes; 0 = unbekannt (Story spielstand/054).
var _gruendungszeit_s: int = 0
# Platzsicherung (Spielstand AC-17, AC-18): Wanduhr der letzten bestätigten Sicherung, wartender Auftrag,
# Uhrstand des wartenden Auftrags, unbestätigtes Verstecken, einmaliger Versuch am ersten Ereignisrand.
var _t_platz_ok_s: int = 0
var _platz_wartet: bool = false
var _platz_kandidat_s: int = 0
# Log-Ende des zuletzt bestätigten Platzes; Spielerkommandos ab hier stehen in keinem bestätigten Platz.
var _platz_ok_log_ende: int = 0
# Regel `platz_faellig` des Spielstands (siehe platz_regel_setzen) und die Uhrsekunde ihrer letzten Prüfung in Live.
var _platz_regel: Callable = Callable()
var _platz_geprueft_s: int = -1
var _nachsichern: bool = false
# Letztes Ladeergebnis; der Gründungsablauf erhält es bei jeder Antwort und bei seiner Anlage (Story 045, AC-1).
var _lade_ergebnis: LadeErgebnis = null
var _rand_offen: bool = false
var _ereignisse_je_sekunde_max: int = 0
var _sichtbar_ms: int = 0
var _sichtbar_bekannt: bool = false
# journal_frist_ms (Klasse B); -1, solange keine Klasse-B-Werte übernommen sind
# (dann verdrahtet der Kern kein Journal).
var _journal_frist_ms: int = -1
# frist_bild_max_ms (Klasse B): höchstens so viele ms zählt ein Bild auf die Journal-Frist; -1 zählt voll.
var _frist_bild_max_ms: int = -1
var _journal_weg: JournalWeg
var _wiedergabe_abbruch: int = -1
# Die vom Kern selbst gebaute Frist; eine über journal_frist_anbinden gesetzte gehört dem Aufrufer.
var _eigene_frist: JournalFrist
var _gruendung: GruendungAblauf
# Klasse-B-Werte für Besuch und Fenster (Story 052); -1, solange keine Klasse-B-Werte übernommen sind.
var _besuch_pause_s: int = -1
var _fenster_min_s: int = -1
var _fenster_max_s: int = -1
var _takt_s: int = -1
# Klasse A (VORLÄUFIG gesetzt über kontroll_grenzen_setzen); die Verwaltung rechnet 0 als 1.
var _zwischenstand_max: int = 0
var _kontroll_versuche_max: int = 0
var _besuch: Besuch
# Log-Index des ersten Eintrags des laufenden Besuchs (ADR-0005 §7, Nachtrag 2026-12-15): abgeleitet, nie
# gespeichert und nicht im Zustand; Prüfsumme, Golden Run und Journal bleiben davon unberührt.
var _besuch_log_beginn: int = 0
var _naechste_snapshot_id: int = 1
# Zwischenmerker des Ladens: derselbe Besuch setzt fort; zuletzt_aktiv des Standes.
var _besuch_setzt_fort: bool = false
var _zuletzt_aktiv_geladen_s: int = -1
var _fenster: Fenster
var _verwaltung: KontrollVerwaltung
# Nur während des Ladens gesetzt: die Verwaltung, die _besuch_verdrahten statt einer neuen übernimmt.
var _verwaltung_behalten: KontrollVerwaltung
## Schalter `log_voll` (GDD Regel 14): Im Golden-Run und in der CI bleibt das Log ab Start vollständig; ein Platz
## schreibt es dann ab dem ersten Eintrag, den der geladene Stand noch hat. Im Spielerbetrieb false.
var log_voll: bool = false
## Steuerweg der Entscheidungs-Oberfläche in die Prognose (ADR-0006 §2, Prognose Story 001). Der Host setzt ihn beim
## Start; null heißt ohne Prognose. Der Kern ruft [method PrognosePort.anforderungen_verarbeiten] zu Beginn jedes
## Bildes in Live vor der Scheibe des Hauptverlaufs.
var prognose: PrognosePort = null
# Log-Grenzen für den Abschnitt `kern` des nächsten Platzes (siehe _nachhol_sichern); 0 bei einer neuen Welt.
var _platz_log_ende: int = 0
var _platz_log_beginn: int = 0
# true, wenn der geladene Platz eine andere regeldaten_version trug: Journal wirkt mit neuen Log-Indizes.
var _regeln_gewechselt: bool = false
var _zwischenstand: ZwischenstandAblauf
# Rangfolge der Rechenarbeit (Story 050 Teil B): Planer, Vorlauf und Kontingente aus Klasse B.
var _rechen_planer: RechenPlaner
var _vorlauf: NachweisVorlauf
var _kontrolle_rechner: NachweisVorlauf = null
var _kontroll_planer: KontrollPlaner = null
var _vorlauf_us: int = 0
var _vorlauf_anteil: int = 0
var _kontroll_anteil_min: int = 0
var _tab_sichtbar: bool = true
# Zufall des Hauptverlaufs (GDD Regel 9): Forks erben eine Kopie, der Hauptverlauf bleibt unberührt.
var _zufall: ZufallZustand = ZufallZustand.new()
var _welt_seed: int = 0
# Teile des Hauptverlaufs, aus denen Forks entstehen; null bis zum Aufbau von Lauf und Warteschlange.
var _verlauf: KernFork.Verlauf = null
# Ereignisstrom (Regel 24) und Kostensonde (Messbau); null ohne die zugehörigen Klasse-B-Werte.
var _strom: Ereignisstrom = null
var _sonde: EreignisKostenSonde = null
# Höchste Dauer einer Scheibe in Mikrosekunden (Klasse B `c_max_us`); 0 ohne Wert: dann kodiert der Speicher in einem Zug.
var _c_max_us: int = 0
# Anteil des Durchlaufbudgets in Prozent, den das Kodieren in Scheiben behält (Klasse B `kodier_anteil`).
var _kodier_anteil: int = KODIER_ANTEIL_STANDARD
var _puffer_max: int = 0
var _ereignisse_pro_tag: int = 0
var _ereignisart_ids: Dictionary = {}
var _kommandoart_nummern: Dictionary = {}
# Ring der Logbuch-Zusammenfassungen des Hauptverlaufs (ADR-0007 §3a); immer vorhanden, unabhängig von Strom und Puffer.
var _zusammenfassungen: LogbuchZusammenfassungen = LogbuchZusammenfassungen.new({}, {})

## Kontingent des Kontrollrechners in Live: ohne Grenze je Öffnen (nur der Vorlauf im Nachholen ist gedeckelt).
const KONTROLL_OHNE_GRENZE_US: int = 0x3FFFFFFFFFFFFFFF
## Klasse-B-Name des größten Rückstands in Live (Sekunden); darüber geht der Kern nach Nachholen.
const NAME_RUECKSTAND: StringName = &"live_rueckstand_max_s"
## Klasse-B-Namen der Rechenplanung; fehlt ein Name, gilt 0 (Vorlauf aus, keine Reserve).
const NAMEN_PLANUNG: Array[StringName] = [&"nachweis_vorlauf_us", &"vorlauf_anteil", &"kontroll_anteil_min",
		&"kodier_anteil"]
## Standard für `kodier_anteil` (Prozent), wenn der Name in den Klasse-B-Werten fehlt (Spielstand-Story 048).
const KODIER_ANTEIL_STANDARD: int = 25
## Standard für `kontroll_anteil_min` (Prozent), wenn der Name in den Klasse-B-Werten fehlt
## (GDD: 25 %, Story 054, AC-B19).
const KONTROLL_ANTEIL_MIN_STANDARD: int = 25


## Live-Rechner des [RechenPlaner]: rechnet im Zustand Nachholen eine Scheibe des echten [Nachholen]. Der Kern
## ruft die Rechenschritte über Callables; die Klasse hält ihn nicht.
class HauptRechner extends RechenPlaner.Rechner:
	var _arbeit: Callable
	var _rechne: Callable

	func _init(arbeit: Callable, rechne: Callable) -> void:
		_arbeit = arbeit
		_rechne = rechne

	func hat_arbeit() -> bool:
		return bool(_arbeit.call())

	func rechnen(budget_us: int) -> int:
		return int(_rechne.call(budget_us))


## Parameter nach ADR-0001 Key Interfaces. [param hausfarben] ist der schmale Leser nur für
## [code]identitaet[/code] (ADR-0004 §4); typisiert als RefCounted, bis [code]HausfarbenLeser[/code]
## im Epic weltdaten besteht. [param einstellungen] sind die Bauschalter; der Kern friert sie ein
## (nur lesbar nach dem Start). Sind testbau und messbau zugleich gesetzt, ist das ein
## Programmfehler: [method startfehler] nennt ihn, [method starten] gibt false zurück und es
## entsteht kein lauffähiger Kern. Der Anfangszustand ist [code]&"laden"[/code].
func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> void:
	_uhr = uhr
	_scheiben = scheiben
	_speicher = speicher
	_generation = Generation.new(speicher)
	_generation.woanders_gemeldet.connect(_auf_woanders)
	_regeln = regeln
	if regeln != null:
		_ereignisse_je_sekunde_max = regeln.ereignisse_je_sekunde_max()
	_hausfarben = hausfarben
	_einstellungen = einstellungen
	_einstellungen.einfrieren()
	log_voll = _einstellungen.log_voll
	if not _einstellungen.ist_gueltig():
		_fehler_merken("testbau und messbau zugleich gesetzt (ADR-0001 Entscheidung 1)")


## Aktueller Zustand: &"laden", &"nachholen", &"live" oder &"pausiert". Anfangswert &"laden".
## Die Regeln stehen in [KernZustand] (Story 019).
func zustand() -> StringName:
	return _status.zustand


## Setzt [code]live_rueckstand_max_s[/code] (Klasse B, Sekunden) von Hand. Überholt: Der Kern liest den Wert
## selbst aus dem Block `klasse_b` ([method klasse_b_uebernehmen], Story 055 AC-B3); der Setter bleibt nur für
## Aufrufer, die keinen Block übergeben.
func rueckstand_max_setzen(sekunden: int) -> void:
	_rueckstand_max_s = maxi(0, sekunden)


## Setzt [code]uhr_plausibel_s[/code] (Klasse B, Sekunden; Story 020). VORLÄUFIG wie [method rueckstand_max_setzen].
## Ohne Aufruf gibt es keine Plausibilitätsprüfung.
func uhr_plausibel_setzen(sekunden: int) -> void:
	_uhr_pruefung.schwelle_setzen(sekunden)


## true, solange die Uhr-Rückfrage offen ist (Zustand Laden, Grund [constant UhrPruefung.GRUND]).
func uhr_rueckfrage_offen() -> bool:
	return _status.grund == UhrPruefung.GRUND and _uhr_pruefung.rueckfrage_offen()


## Antwort auf die Uhr-Rückfrage: [param stimmt] true heißt, das angezeigte Datum stimmt („Ja“).
## „Ja“ wechselt von Laden nach Nachholen; das Nachholen ist vollständig, ohne Deckel. „Nein“ ändert
## nichts und schreibt nichts; der nächste Start fragt erneut. Gibt false zurück, wenn keine
## Rückfrage offen ist.
func uhr_rueckfrage_beantworten(stimmt: bool) -> bool:
	if not uhr_rueckfrage_offen() or not _uhr_pruefung.antworten(stimmt):
		return false
	if stimmt:
		_status.grund = &""
		_rechnet = true
		_scheiben_geplant = -1
		_zustand.geladen()
		if _woanders_sperren():
			return true
		if _stand != null:
			_nachholen_beginnen()
	return true


## Die Zustandsmaschine; der [KommandoDienst] prüft Kommandos gegen sie. VORLÄUFIG, bis die
## Zusammenführung des Kerns die Teile selbst verdrahtet.
func zustandsmaschine() -> KernZustand:
	return _zustand


## Die Spielzeit des Kerns; Lauf und Dienst müssen dieselbe Instanz nutzen. VORLÄUFIG wie oben.
func spielzeit_zustand() -> Spielzeit:
	return _spielzeit


## Meldet die Sichtbarkeit des Tabs (ADR-0001, ADR-0003 §6). false: Aus Nachholen oder Live geht der
## Kern nach Pausiert und schreibt Platz und [code]zuletzt_aktiv[/code] selbst über den
## [SpeicherPort]; in Laden und Pausiert geschieht nichts. true: Aus Pausiert geht der Kern mit neuer
## Zielzeit (Uhr jetzt) nach Nachholen; bei ungültiger Uhr bleibt er in Pausiert. Die Antworten der
## Schreibaufträge wertet Story 027 aus.
func sichtbarkeit_setzen(sichtbar: bool) -> void:
	_tab_sichtbar = sichtbar
	if _zustand.haengt():
		return
	if _journal_frist != null and _journal_frist.sichtbarkeit_melden(sichtbar, sichtbarkeit_setzen):
		return
	if not sichtbar:
		if _zustand.verstecken():
			_status.oeffnen_seit = -1
			_prognose_pausiert()
			_sichern()
		return
	if _zustand.zustand() != KernZustand.PAUSIERT:
		return
	_uhr_lesen()
	if _rechnet:
		_zustand.zeigen()
		_oeffnen_pruefen()
		_rand_sicherung_vormerken()


## Übernimmt die Klasse-B-Werte des Kerns aus dem Block `klasse_b` der Klasse-B-Datei (Name auf Text, ADR-0004 §2).
## Der Kern liest `journal_frist_ms`, `besuch_pause_s`, `fenster_min_s`, `fenster_max_s` und `zuletzt_aktiv_takt_s`
## selbst; steht `live_rueckstand_max_s` im Block, liest er auch ihn (ungültig ist ein Startfehler; fehlt er, bleibt
## der bisherige Wert, Story 055 AC-B3) mit [method Ganzzahl.lesen] und verdrahtet danach [JournalWeg],
## [JournalFrist], [Besuch], [Fenster] und
## [ZwischenstandAblauf] bei jedem Aufbau seiner Teile (Story 051, AC-1; Story 052, AC-1). Fehlt ein Wert oder ist
## er keine gültige Ganzzahl, ist das ein Startfehler ([method startfehler]) und die Funktion gibt false zurück;
## der Kern übernimmt dann nichts und verdrahtet kein Journal. Der Aufruf gehört vor [method laden_starten] und
## [method welt_gruenden]: er wirkt auf Teile, die danach entstehen. Die Werte wirken nur auf Annahme und Zustand,
## nie auf Prüfsumme oder Regeldaten-Version. Der Aufruf ist atomar: Schlägt eine Prüfung fehl, auch die der Paare
## `puffer_max`/`ereignisse_pro_tag` und `messschwelle_us`/`c_max_us` (je beide oder keiner), bleibt der Kern
## unverändert. `kontroll_anteil_min` gilt ohne Eintrag als [constant KONTROLL_ANTEIL_MIN_STANDARD].
## `zusammenfassungen_max` (Kapazität des Rings der Logbuch-Zusammenfassungen, zeitraffer/018) ist optional, ohne Eintrag
## [constant LogbuchZusammenfassungen.KAPAZITAET_STANDARD]; ein Wert unter 1 ist ein Startfehler. Rief der
## Kern seinen Planer schon auf, wird er mit den neuen Werten neu verdrahtet (Story 054, AC-B19).
func klasse_b_uebernehmen(klasse_b: Dictionary) -> bool:
	var werte: Dictionary = {}
	var planung: Dictionary = {}
	for name: StringName in NAMEN_PLANUNG:
		if not klasse_b.has(String(name)) and not klasse_b.has(name):
			planung[name] = _planung_standard(name)
			continue
		var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(name), klasse_b.get(name)))
		if not gelesen.ok or gelesen.wert < 0 or (name != &"nachweis_vorlauf_us" and gelesen.wert > 100):
			return _fehler_merken("klasse_b_uebernehmen: %s ist ungültig" % name)
		if name == &"kodier_anteil" and gelesen.wert < 1:
			return _fehler_merken("klasse_b_uebernehmen: kodier_anteil muss zwischen 1 und 100 liegen")
		planung[name] = gelesen.wert
	for name: StringName in [&"journal_frist_ms", &"besuch_pause_s", &"fenster_min_s", &"fenster_max_s",
			&"zuletzt_aktiv_takt_s"]:
		var ergebnis: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(name), klasse_b.get(name)))
		if not ergebnis.ok or ergebnis.wert < 0:
			return _fehler_merken("klasse_b_uebernehmen: %s fehlt oder ist ungültig" % name)
		werte[name] = ergebnis.wert
	var strom_sonde: Dictionary = _strom_und_sonde_lesen(klasse_b)
	if strom_sonde.is_empty():
		return false
	var rueckstand: int = _rueckstand_lesen(klasse_b)
	if rueckstand < 0:
		return false
	_rueckstand_max_s = rueckstand
	_journal_frist_ms = werte[&"journal_frist_ms"]
	_besuch_pause_s = werte[&"besuch_pause_s"]
	_fenster_min_s = werte[&"fenster_min_s"]
	_fenster_max_s = werte[&"fenster_max_s"]
	_takt_s = werte[&"zuletzt_aktiv_takt_s"]
	_vorlauf_us = planung[&"nachweis_vorlauf_us"]
	_vorlauf_anteil = planung[&"vorlauf_anteil"]
	_kontroll_anteil_min = planung[&"kontroll_anteil_min"]
	_kodier_anteil = planung[&"kodier_anteil"]
	_kontroll_planer = KontrollPlaner.aus_klasse_b(klasse_b)
	_strom_und_sonde_anwenden(strom_sonde)
	if _rechen_planer != null:
		_planer_verdrahten()
	return true


# Standardwert eines fehlenden Planungswerts.
func _planung_standard(name: StringName) -> int:
	if name == &"kontroll_anteil_min":
		return KONTROLL_ANTEIL_MIN_STANDARD
	if name == &"kodier_anteil":
		return KODIER_ANTEIL_STANDARD
	return 0


# Liest `live_rueckstand_max_s` aus dem Block (Story 055 AC-B3), ohne etwas zu ändern. Fehlt er, gilt der bisherige
# Wert; ein ungültiger Wert ist ein Startfehler und gibt -1 zurück.
func _rueckstand_lesen(klasse_b: Dictionary) -> int:
	var name: String = String(NAME_RUECKSTAND)
	if not klasse_b.has(name) and not klasse_b.has(NAME_RUECKSTAND):
		return _rueckstand_max_s
	var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(name, klasse_b.get(NAME_RUECKSTAND)))
	if not gelesen.ok or gelesen.wert < 0:
		_fehler_merken("klasse_b_uebernehmen: %s ist ungültig" % NAME_RUECKSTAND)
		return -1
	return gelesen.wert


# Liest `zusammenfassungen_max` aus dem Block (zeitraffer/018, ADR-0007 §3a Punkt 7), ohne etwas zu ändern. Fehlt er,
# gilt [constant LogbuchZusammenfassungen.KAPAZITAET_STANDARD]; ein Wert unter 1 oder keine Ganzzahl ist ein Startfehler
# und gibt -1 zurück.
func _zusammenfassungen_max_lesen(klasse_b: Dictionary) -> int:
	var name: StringName = &"zusammenfassungen_max"
	if not klasse_b.has(String(name)) and not klasse_b.has(name):
		return LogbuchZusammenfassungen.KAPAZITAET_STANDARD
	var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(name), klasse_b.get(name)))
	if not gelesen.ok or gelesen.wert < 1:
		_fehler_merken("klasse_b_uebernehmen: %s ist ungültig" % name)
		return -1
	return gelesen.wert


# Liest die optionalen Werte von Strom (puffer_max, ereignisse_pro_tag) und Sonde (messschwelle_us, c_max_us),
# dazu die Kapazität des Rings der Logbuch-Zusammenfassungen (zusammenfassungen_max, nie fehlend in der Rückgabe),
# ohne etwas zu ändern. Fehlt ein Paar ganz, gibt es den Strom oder die Sonde nicht; ein ungültiger Wert und ein
# halbes Paar sind Startfehler. Gibt bei einem Fehler eine leere Tabelle zurück, sonst die Werte (nie leer).
func _strom_und_sonde_lesen(klasse_b: Dictionary) -> Dictionary:
	var werte: Dictionary = {&"gelesen": true}
	for name: StringName in [&"puffer_max", &"ereignisse_pro_tag", &"messschwelle_us", &"c_max_us"]:
		if not klasse_b.has(String(name)) and not klasse_b.has(name):
			continue
		var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(name), klasse_b.get(name)))
		if not gelesen.ok or gelesen.wert < 0:
			_fehler_merken("klasse_b_uebernehmen: %s ist ungültig" % name)
			return {}
		werte[name] = gelesen.wert
	for paar: Array in [[&"puffer_max", &"ereignisse_pro_tag"], [&"messschwelle_us", &"c_max_us"]]:
		if werte.has(paar[0]) != werte.has(paar[1]):
			_fehler_merken("klasse_b_uebernehmen: %s und %s gehören zusammen" % [paar[0], paar[1]])
			return {}
	werte[&"zusammenfassungen_max"] = _zusammenfassungen_max_lesen(klasse_b)
	if werte[&"zusammenfassungen_max"] < 1:
		return {}
	return werte


# Setzt die gelesenen Werte von Strom und Sonde, die Kapazität des Rings und baut den Strom neu.
func _strom_und_sonde_anwenden(werte: Dictionary) -> void:
	_puffer_max = int(werte.get(&"puffer_max", 0))
	_ereignisse_pro_tag = int(werte.get(&"ereignisse_pro_tag", 0))
	_zusammenfassungen.kapazitaet_setzen(int(werte[&"zusammenfassungen_max"]))
	_sonde = null
	_c_max_us = int(werte.get(&"c_max_us", 0))
	if werte.has(&"messschwelle_us") and werte.has(&"c_max_us"):
		_sonde = EreignisKostenSonde.new(_einstellungen, _scheiben, werte[&"messschwelle_us"], werte[&"c_max_us"])
	_strom_bauen()


# Bemisst den Puffer des Stroms aus Abwesenheit und ereignisse_pro_tag (Formel ereignis_puffer); ohne Abnehmer nichts.
func _strom_bemessen() -> void:
	if _strom != null:
		_strom.bemessen(_strom.zeitraffer_us(), abwesenheit_s(), _ereignisse_pro_tag)


# Wie _strom_bemessen für das Nachholen nach der Gründung: Die Uhr kann seit dem Verwerfen ungelesen sein, der Vorlauf steht fest.
func _gruendung_strom_bemessen() -> void:
	if _strom != null:
		_strom.bemessen(_strom.zeitraffer_us(), maxi(abwesenheit_s(), _gruendung.vorlauf_s()), _ereignisse_pro_tag)


# Legt den Ereignisstrom neu an, sobald puffer_max bekannt ist; ein angemeldeter Abnehmer geht dabei verloren.
func _strom_bauen() -> void:
	_strom = null
	if _puffer_max > 0:
		_strom = Ereignisstrom.new(_ereignisart_ids, _kommandoart_nummern, _puffer_max)
	if _lauf != null:
		_lauf.strom_setzen(_strom)
		_lauf.sonde_setzen(_sonde)
	if _nachholen != null:
		_nachholen.strom_setzen(_strom)


## Setzt die Tabellen von Strom und Logbuch-Ring: Ereignisart (Name) auf ID 0 bis 65 535, Kommandoart auf Nummer
## (Klasse A, ADR-0005 §4 und §5). Der Host ruft sie einmal nach dem Bau des Kerns mit
## [method Regeldaten.ereignisart_ids] und [method Regeldaten.kommandoart_nummern]. Wirkt vor dem Abonnieren; ein
## Abnehmer geht verloren.
func ereignis_tabellen_setzen(ereignisart_ids: Dictionary, kommandoart_nummern: Dictionary) -> void:
	_ereignisart_ids = ereignisart_ids.duplicate()
	_kommandoart_nummern = kommandoart_nummern.duplicate()
	_zusammenfassungen.tabellen_setzen(_ereignisart_ids, _kommandoart_nummern)
	_strom_bauen()


## Meldet an, dass der Kern die geplanten Ereignisse des Systems [param schluessel] (Methode
## [code]geplante_ereignisse[/code]) bei der Gründung einreiht und nach jedem Ereignis und jedem angewendeten Kommando (auch
## eines anderen Systems) jeden Eintrag, dessen Identität `(art, quelle, nummer)` nicht in der Warteschlange steht
## und der später liegt als das laufende Ereignis oder Kommando (fracht/026 AC-B2, Story 056 und 058). Beim Laden reiht der Kern nichts ein: Die Warteschlange kommt aus
## dem Abschnitt `kern`. Vor dem Start; danach ist es ein Startfehler.
func ereignisplan_anmelden(schluessel: StringName) -> void:
	if _gestartet:
		_fehler_merken("ereignisplan_anmelden nach dem Start")
		return
	if not _plan_schluessel.has(schluessel):
		_plan_schluessel.append(schluessel)


## Zufallsquelle des Hauptverlaufs `(quelle, art, index) -> int` über den [ZufallZustand] mit Welt-Seed und E des
## Kerns. Sie liest den Zustand bei jedem Aufruf neu, denn Gründung und Laden ersetzen ihn.
func zufall_ziehen(quelle: int, art: int, index: int) -> int:
	return _zufall.ziehen(_welt_seed, quelle, art, index, _fehler_port.zaehler())


## Reine Zufallsquelle des Hauptverlaufs ohne Indexzähler und ohne E, mit dem Welt-Seed.
func zufall_rein(quelle: int, art: int, index: int) -> int:
	return Zufall.zufall_wert(_welt_seed, quelle, art, index)


# Bindet die Zufallsquellen der Systeme mit `zufall_setzen` und `zufall_rein_setzen` an den Hauptverlauf.
func _zufall_binden() -> void:
	for system: Fachsystem in _geordnet:
		if system.has_method(&"zufall_setzen") and system.has_method(&"zufall_rein_setzen"):
			system.call(&"zufall_setzen", zufall_ziehen)
			system.call(&"zufall_rein_setzen", zufall_rein)


# Diagnose des Testbaus (Story 064): merkt einen verworfenen Verlegungsversuch; ändert weder E noch Zustand.
func _verlegung_diagnose_melden(art: StringName, quelle: int, fork: bool) -> void:
	if _folgeplan_diagnosen.size() >= EreignisLauf.DIAGNOSE_MAX:
		return
	_folgeplan_diagnosen.append("folgeplan_verlegung_verworfen art=%s quelle=%d%s" % [art, quelle, " fork" if fork else ""])


# Meldet eine Art ohne Phase in den Regeldaten (Folgeplan, Story 056).
func _phase_fehlt_melden(_art: StringName, quelle: int) -> void:
	_fehler_port.melden(&"ereignisphase_fehlt", quelle)


# Reiht die geplanten Ereignisse der angemeldeten Systeme ein; die Phase kommt aus den Regeldaten.
func _plan_einreihen() -> void:
	var phasen: Dictionary = _regeln.ereignisphasen() if _regeln != null else {}
	for system: Fachsystem in _geordnet:
		if not _plan_schluessel.has(system.schluessel()) or not system.has_method(&"geplante_ereignisse"):
			continue
		for ereignis: Ereignis in system.call(&"geplante_ereignisse") as Array[Ereignis]:
			if not phasen.has(ereignis.art):
				_fehler_port.melden(&"ereignisphase_fehlt", ereignis.quelle)
				continue
			_lauf.ereignis_planen(ereignis, phasen[ereignis.art] as int)


## Der Ereignisstrom des Hauptverlaufs als Port (ADR-0007 §3): [code]abonnieren[/code], [code]entnehmen[/code] und
## [code]abmelden[/code] laufen darüber. Der Kern bemisst den Puffer beim Beginn des Nachholens aus der Abwesenheit.
## null ohne Klasse-B-Wert [code]puffer_max[/code].
func ereignisstrom() -> EreignisstromPort:
	return _strom


## Ring der Logbuch-Zusammenfassungen des Hauptverlaufs (ADR-0007 §3a, zeitraffer/018); nie null. Die Darstellung liest
## ihn nur über [method LesesichtPort.zusammenfassungen_lesen] ([method lesesicht_port]); Kern-Tests lesen ihn direkt.
## Er gehört nicht zum Zustand, nicht zur Prüfsumme und nicht in den Platz.
## [codeblock]
## var ende: int = kern.logbuch_zusammenfassungen().ende()
## [/codeblock]
func logbuch_zusammenfassungen() -> LogbuchZusammenfassungen:
	return _zusammenfassungen


## Die Kostensonde des Messbaus; null ohne [code]messschwelle_us[/code] und [code]c_max_us[/code]. Ohne
## [member KernEinstellungen.messbau] liest sie die Uhr nie. Ein Fork erbt sie nicht.
func kosten_sonde() -> EreignisKostenSonde:
	return _sonde


## Setzt den Welt-Seed des Hauptverlaufs (Forks ziehen damit, wenn sie keinen Ersatz-Seed tragen). Gründung und Laden
## rufen das selbst (Story 054, AC-B13); von außen nur noch für Tests ohne beides. Ein negativer Seed ist ein
## Fehlaufruf: Er geht an den [FehlerPort] (Art [code]welt_seed_negativ[/code]) und ändert nichts, denn die
## Platz-Sicht des Abschnitts [code]kern[/code] hängt an einem Seed ab 0.
func welt_seed_setzen(welt_seed: int) -> void:
	if welt_seed < 0:
		_fehler_port.melden(&"welt_seed_negativ", welt_seed)
		return
	_welt_seed = welt_seed
	if _verlauf != null:
		_verlauf.welt_seed = welt_seed


## Der Welt-Seed des Hauptverlaufs (0 bis 2^32−1).
func welt_seed() -> int:
	return _welt_seed


## Zufallszustand des Hauptverlaufs; Forks ziehen auf einer Kopie.
func zufall_zustand() -> ZufallZustand:
	return _zufall


## Erzeugt einen Fork des Hauptverlaufs ([method KernFork.erzeugen]): tiefe Kopie mit eigener Warteschlange, eigenem
## Log, eigenen Port-Instanzen und eigenem Fehlerzähler. Er berührt weder Journal, Speicher noch Ereignisstrom.
## [param seed_ersatz] 0 heißt Welt-Seed. null vor dem Start.
func fork(art: StringName, seed_ersatz: int) -> KernFork:
	if not _gestartet:
		return null
	_maschine_bauen()
	return KernFork.erzeugen(art, seed_ersatz, _verlauf)


## Länge des Kommando-Logs des Hauptverlaufs (Prognose Formel `prognose_seed`, „Länge des Kommando-Logs beim
## Start“; Eingabe von [method KernFork.prognose_seed]). Dieselbe Größe, die der Kern als Log-Ende misst.
## 0 vor dem Start oder ohne gebaute Maschine. Ändert nichts und baut nichts.
func log_laenge() -> int:
	if not _gestartet or _log == null:
		return 0
	return _log.groesse()


## Die höchste Dauer einer Scheibe in Mikrosekunden aus Klasse B (`c_max_us`); 0 ohne Wert (Spielstand-Story 048).
## Mit einem Wert größer 0 übergibt der Kern den Platz am Ereignisrand dem Kodieren in Scheiben.
func c_max_us() -> int:
	return _c_max_us


## Der [KontrollPlaner] aus den Klasse-B-Werten; null vor [method klasse_b_uebernehmen]. Hat er die Datei
## abgelehnt, gelten die Vorgaben und der Host liest [method KontrollPlaner.protokoll].
func kontroll_planer() -> KontrollPlaner:
	return _kontroll_planer


## Der [RechenPlaner] des Kerns (Rangfolge nach GDD Regel 25); null vor dem Start. Die Prognose setzt der Host
## über [method RechenPlaner.prognose_setzen].
func rechen_planer() -> RechenPlaner:
	if not _gestartet:
		return null
	_maschine_bauen()
	return _rechen_planer


## Der [NachweisVorlauf] des Kerns; null vor dem Start und ohne Klasse-B-Werte (dann gibt es keine Verwaltung).
func nachweis_vorlauf() -> NachweisVorlauf:
	rechen_planer()
	return _vorlauf


## Ein Durchlauf der Hauptschleife: verteilt das Scheibenbudget in fester Rangfolge (Regel 25) über den
## [RechenPlaner]: Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Prognose, Kontrollverläufe. Außerhalb von
## Live und Nachholen, ohne gültige Uhr oder ohne Start geschieht nichts. Bei unsichtbarem Tab oder
## [code]gedrosselt[/code] ruht die Kontrolle ohne Versuch. Fällt der Kern von Live nach Nachholen zurück,
## verwirft der Planer die Prognose.
## In Live folgt die Spielzeit der Uhr (GDD Zustandstabelle): Der Durchlauf liest sie zuerst genau einmal und rechnet
## den Rückstand noch im selben Bild ([method _live_uhr_folgen]). Nachholen behält die Zielzeit seines Beginns; ist es
## fertig, liest das nächste Bild in Live die Uhr. In Laden und Pausiert liest [method bild] keine Uhr.
func bild() -> void:
	_ereignisse_scheibe = 0
	if not _gestartet:
		return
	# Vor der Prüfung von _rechnet: Eine ungültige Uhr hält Live an, und nur ein neues Lesen setzt es fort.
	_live_uhr_folgen()
	if not _rechnet:
		return
	var zustand: StringName = _zustand.zustand()
	if zustand != KernZustand.LIVE and zustand != KernZustand.NACHHOLEN:
		# Auffangnetz für Wege nach Pausiert, die keinen eigenen Aufruf haben (zum Beispiel „Sichern hängt“ der Frist).
		if zustand == KernZustand.PAUSIERT:
			_prognose_pausiert()
		return
	_maschine_bauen()
	_besuch_takt(zustand)
	if prognose != null and zustand == KernZustand.LIVE:
		# Sicherheitsnetz für Erstaufbau und Neuverdrahtung: Der Planer hat dann noch keinen Rechner der Prognose.
		if _rechen_planer.prognose() == null:
			_rechen_planer.prognose_setzen(prognose.rechner())
		prognose.anforderungen_verarbeiten(self)
	_rechen_planer.durchlauf(zustand, _tab_sichtbar)
	# Erst jetzt ist die Wiedergabe des Journals zu Ende: Ihre Kommandos wirken im Nachholen und legen dort ihre Aufträge an.
	if _verwaltung != null and _zustand.zustand() == KernZustand.LIVE:
		_verwaltung.marken_ohne_auftrag_verwerfen()
	_live_platz_pruefen()


# Live bei sichtbarem Tab (GDD Spielstand Regel 7): fragt die Regel des Spielstands am Ereignisrand, höchstens einmal je
# Uhrsekunde. So folgt auf ein gescheitertes Schreiben der nächste Versuch nicht in jedem Bild (Regel 10).
func _live_platz_pruefen() -> void:
	if not _platz_regel.is_valid() or not _tab_sichtbar or _zustand.zustand() != KernZustand.LIVE \
			or not _rechnet or _frist_sperrt() or _nachholen.laeuft():
		return
	# Die Wanduhr, nicht die Spielzeit: Nach einem Uhrsprung zurück steht die Spielzeit, der Takt läuft weiter.
	if _uhr_s == _platz_geprueft_s:
		return
	_platz_geprueft_s = _uhr_s
	# Springt die Uhr zurück, zählt der Takt ab der neuen Uhr (GDD Edge Cases „Uhr“, AC-08).
	_t_platz_ok_s = mini(_t_platz_ok_s, _uhr_s)
	if _platz_regel.call(_uhr_s, _t_platz_ok_s, _journal_ungesichert()):
		_nachhol_sichern(_spielzeit.sekunden())


# Angenommene Spielerkommandos ab dem Log-Ende des zuletzt bestätigten Platzes (GDD Spielstand, `journal_ungesichert`).
func _journal_ungesichert() -> int:
	var zahl: int = 0
	for eintrag: LogEintrag in _log.lesen(_platz_ok_log_ende, _log.naechster_index()):
		if eintrag.besitzer == KommandoDienst.BESITZER_SPIELER:
			zahl += 1
	return zahl


# Live: liest die Uhr und wertet sie wie [method zeit_pruefen] aus (Zielzeit, Rückfall nach Nachholen, Uhr-Rückfrage).
# Nicht, solange die Journal-Frist sperrt: Dann rechnet der Kern nicht, das bestätigte Kommando wirkt zuerst, und erst
# der Nachlauf der Frist prüft die Zeit (GDD Edge Case „Bestätigung eines Journal-Eintrags“, AC-78).
func _live_uhr_folgen() -> void:
	if _zustand.zustand() == KernZustand.LIVE and not _frist_sperrt():
		zeit_pruefen()


# Regel 17: `zuletzt_aktiv` in Nachholen und Live mindestens alle `zuletzt_aktiv_takt_s`. Ohne den Takt gälte ein Neuladen
# nach einem Besuch ohne Kommando, der länger als `besuch_pause_s` dauerte, als neues Öffnen. Den Abstand prüft [Besuch].
# In Live gilt die Uhr, die [method bild] schon gelesen hat (ein Lesen je Bild); im Nachholen liest sie sonst niemand.
func _besuch_takt(zustand: StringName) -> void:
	if _besuch == null:
		return
	var uhr_s: int = _uhr_s if zustand == KernZustand.LIVE else _uhr.jetzt_s()
	if Spielzeit.ist_gueltig(uhr_s):
		_besuch.takt(uhr_s)


# Der Port der Prognose für die Meldungen des [ZwischenstandAblauf]; null ohne Prognose.
func _prognose_port() -> PrognosePort:
	return prognose


# Meldet der Prognose, dass der Kern pausiert: Alle ihre Forks fallen weg (ADR-0006 §2 „Verwerfen“). Wiederholt rufbar.
func _prognose_pausiert() -> void:
	if prognose != null:
		prognose.pausiert()


## Zahl der Ereignisse, die die letzte [method bild]-Scheibe gerechnet hat (host/012 AC-B1). Ein Bild ohne
## Rechnen (nicht gestartet, anderer Zustand, Frist sperrt, Grenze `t_lauf`) liefert 0. Der Host liest den Wert
## nach jedem Bild für die Drosselung.
func ereignisse_letzte_scheibe() -> int:
	return _ereignisse_scheibe


# Hat der Hauptverlauf Arbeit? Im Nachholen und (AC-B12) in Live, sobald der Kern einen Ereignislauf hat: Spielzeit
# hinter der Zielzeit (Einträge der laufenden Sekunde laufen, sobald die Uhr weiterrückt). Nicht, solange die
# Journal-Frist sperrt.
func _haupt_hat_arbeit() -> bool:
	if _nachholen == null or _lauf == null or _frist_sperrt():
		return false
	var zustand: StringName = _zustand.zustand()
	if zustand != KernZustand.NACHHOLEN and zustand != KernZustand.LIVE:
		return false
	# Nachholen ohne Rückstand (Tab in derselben Sekunde versteckt und gezeigt, Uhr hinter der Spielzeit) ist Arbeit:
	# Erst das Beginnen mit 0 Scheiben führt nach Live (GDD Zustandstabelle „auch sofort bei 0 Scheiben“).
	if zustand == KernZustand.NACHHOLEN:
		return true
	return _nachholen.laeuft() or zielzeit_s() > _spielzeit.sekunden()


# Rechnet eine Scheibe des echten Nachholens (beginnt es bei Bedarf) mit dem Budget des Planers (AC-B10) und
# meldet die gemessenen Mikrosekunden. In Live holt dieselbe Scheibe den kleinen Rückstand auf; das Sichern am Ende
# des Nachholens (Regel 7) gilt nur im Zustand Nachholen.
func _haupt_rechnen(budget_us: int) -> int:
	var anfang_us: int = _scheiben.messen_us()
	if not _nachholen.laeuft():
		_nachholen_gestartet = true
		if not _nachholen.starten(zielzeit_s()):
			_vorlauf_ende_melden()
			return 0
		# Nur im Nachholen mit Rückstand: In Live ist er eine Sekunde; danach (oder nach 0) bemessen, schrumpfte der Puffer
		# eines laufenden Zeitraffers auf einen Platz und bremste das Rechnen auf ein Ereignis je Bild.
		if _zustand.zustand() == KernZustand.NACHHOLEN:
			_strom_bemessen()
	var war_laufend: bool = _nachholen.laeuft()
	var im_nachholen: bool = _zustand.zustand() == KernZustand.NACHHOLEN
	_ereignisse_scheibe += _nachholen.scheibe_rechnen(budget_us)
	if im_nachholen:
		_nachholen_ende_sichern(war_laufend)
	return maxi(0, _scheiben.messen_us() - anfang_us)


# Baut den Rechenplaner über den Teilen des Verlaufs; ohne Verwaltung (ohne Klasse-B-Werte) gibt es weder
# Kontrollrechner noch Vorlauf.
func _planer_verdrahten() -> void:
	_rechen_planer = RechenPlaner.new(_scheiben, _kontroll_anteil_min)
	_rechen_planer.live_setzen(HauptRechner.new(_haupt_hat_arbeit, _haupt_rechnen))
	_rechen_planer.kodierer_setzen(KodierRechner.new(_speicher, _scheiben), _kodier_anteil)
	# Der Planer ist neu; der Rechner der Prognose muss mit (der Host setzt ihn beim Start zusätzlich).
	if prognose != null:
		_rechen_planer.prognose_setzen(prognose.rechner())
	_vorlauf = null
	_kontrolle_rechner = null
	if _verwaltung == null:
		return
	_kontrolle_rechner = NachweisVorlauf.new(_verwaltung, _log, _scheiben, KONTROLL_OHNE_GRENZE_US)
	_rechen_planer.kontrolle_setzen(_kontrolle_rechner)
	_vorlauf = NachweisVorlauf.new(_verwaltung, _log, _scheiben, _vorlauf_us)
	_rechen_planer.vorlauf_setzen(_vorlauf, _vorlauf_anteil)


## Setzt `zwischenstand_max` und `kontroll_versuche_max` (Klasse A) für die [KontrollVerwaltung]. VORLÄUFIG wie
## [method ereignisse_je_sekunde_setzen]; wirkt auf Teile, die danach entstehen (die Verwaltung rechnet 0 als 1).
func kontroll_grenzen_setzen(zwischenstand_max: int, kontroll_versuche_max: int) -> void:
	_zwischenstand_max = maxi(0, zwischenstand_max)
	_kontroll_versuche_max = maxi(0, kontroll_versuche_max)


## Der [ZwischenstandAblauf] des Kerns (Schritte 1 bis 6, Story 052); null vor dem Start und ohne Klasse-B-Werte
## ([method klasse_b_uebernehmen]). Baut bei Bedarf die Teile des Kerns.
func zwischenstand_ablauf() -> ZwischenstandAblauf:
	if not _gestartet:
		return null
	_maschine_bauen()
	return _zwischenstand


## Der [Besuch] des Kerns; null unter denselben Bedingungen wie [method zwischenstand_ablauf].
func besuch() -> Besuch:
	zwischenstand_ablauf()
	return _besuch


## Das [Fenster] des Kerns; null unter denselben Bedingungen wie [method zwischenstand_ablauf].
func fenster() -> Fenster:
	zwischenstand_ablauf()
	return _fenster


## Die [KontrollVerwaltung] des Kerns; null unter denselben Bedingungen wie [method zwischenstand_ablauf].
func kontroll_verwaltung() -> KontrollVerwaltung:
	zwischenstand_ablauf()
	return _verwaltung


## Der [KommandoDienst] des Kerns, bei Bedarf gebaut; null vor dem erfolgreichen Start. VORLÄUFIG, bis der
## Host-Zugang für Spielerkommandos besteht.
func kommando_dienst() -> KommandoDienst:
	if not _gestartet:
		return null
	_maschine_bauen()
	return _dienst


## Gründet eine neue Welt (ADR-0001 Entscheidung 7, Story 042 und 051). Der Kern nutzt seinen eigenen
## [GruendungAblauf]. Eine Gründung gilt als neuer Kern: sie verlässt jeden Zustand, auch „Sichern hängt“
## (AC-6); die späte Antwort auf einen alten, hängenden Journal-Eintrag zählt danach nicht. Gibt die
## Auftrags-ID des Speichers zurück oder -1, wenn der Kern nicht gestartet ist, eine Gründung läuft oder eine
## gescheitert ist oder der Seed der Gründung negativ ist (dann ändert sich nichts; der Seed-Fehler geht an den
## [FehlerPort]).
func welt_gruenden(gruendung: Gruendung) -> int:
	if not _gestartet:
		return -1
	# Ein negativer Seed ist ein Fehlaufruf (siehe welt_seed_setzen): Er geht an den FehlerPort, nichts ändert sich.
	if gruendung.welt_seed < 0:
		_fehler_port.melden(&"welt_seed_negativ", gruendung.welt_seed)
		return -1
	if _gruendung == null:
		_maschine_bauen()
		_gruendung = GruendungAblauf.new(_speicher, _zustand, _status, _geordnet, _nachweis, _nachholen,
				_spielzeit, _uhr, _regeln, _gruendung_verwerfen, _lesesichten)
		_gruendung.abgeschlossen.connect(_auf_gruendung_abgeschlossen)
		# Der erste Platz trägt den Abschnitt `kern` mit Seed und Zufall (055 AC-B2);
		# die Brücke braucht dafür eine Version.
		_gruendung.kern_hilfen_setzen(_gruendung_strom_bemessen, _gruendung_kern_werte)
		_gruendung.einreihen_setzen(_plan_einreihen)
		_gruendung.welt_bindung_setzen(besitz, fehler_port)
		_gruendung.laden_ausgewertet(_lade_ergebnis)
	return _gruendung.welt_gruenden(gruendung)


## Der [GruendungAblauf] des Kerns; null vor der ersten Gründung.
func gruendung_ablauf() -> GruendungAblauf:
	return _gruendung


## Bindet die Frist auf Journal und kleine Einträge (Story 028). Mit ihr hält der Kern ein Verstecken
## bei offenem Eintrag zurück; nach „Sichern hängt“ nimmt er keine Sichtbarkeit mehr an.
func journal_frist_anbinden(frist: JournalFrist) -> void:
	_journal_frist = frist
	_frist_weiterreichen(frist)


# Reicht das Hängen der Frist als [signal journal_frist_abgelaufen] weiter; doppelt verbindet er nie.
func _frist_weiterreichen(frist: JournalFrist) -> void:
	if frist != null and not frist.haengt_gemeldet.is_connected(_auf_frist_haengt):
		frist.haengt_gemeldet.connect(_auf_frist_haengt)


## true, nachdem ein Schreibauftrag „woanders geöffnet“ ergab (GDD Regel 26). Der Kern ist dann in Pausiert
## mit dem Grund [code]woanders_geoeffnet[/code] in [method kern_status], schreibt nichts mehr und verlässt
## den Zustand nur durch Neuladen. Die Anzeige gehört der Entscheidungs-Oberfläche.
func woanders_geoeffnet() -> bool:
	return _generation.woanders()


# Ein anderer Tab hat eine höhere Generation: nach Pausiert, gesperrt wie bei „Sichern hängt“ (Story 031).
# In Laden ohne Wirkung auf den Zustand: dort schreibt der Kern nichts; der Grund meldet das Laden (L11).
func _auf_woanders() -> void:
	if _zustand.sichern_haengt():
		_prognose_pausiert()
		_status.grund = GRUND_WOANDERS


# Wendet eine Meldung „woanders geöffnet“ an, die in Laden eintraf oder deren Sperre eine Gründung aufhob
# (Story 050 Teil A, AC-B7): aus Laden über Nachholen nach Pausiert, gesperrt, Grund [constant GRUND_WOANDERS].
# Ein bestehender Grund „Sichern hängt“ bleibt. Gibt true zurück, wenn der Wächter „woanders“ kennt;
# der Aufrufer geht dann nicht nach Nachholen oder Live.
func _woanders_sperren() -> bool:
	if not _generation.woanders():
		return false
	if _zustand.zustand() == KernZustand.LADEN:
		_zustand.geladen()
	if _zustand.sichern_haengt():
		_prognose_pausiert()
		_status.grund = GRUND_WOANDERS
	return true


# Eine erfolgreiche Gründung hob die Sperre auf; kennt der Wächter „woanders“, endet der Kern in Pausiert.
# Scheitert die Gründung, bleibt ihr eigener Grund.
func _auf_gruendung_abgeschlossen(ergebnis: StringName) -> void:
	# Mit Vorlauf rechnet das Nachholen ab hier (Story 079); [method scheiben_geplant] meldet es wie jedes andere.
	if _nachholen.laeuft():
		_nachholen_gestartet = true
		_scheiben_geplant = -1
		_vorlauf_offen = true
	if ergebnis == &"ok" or ergebnis == &"nicht_verfuegbar" or ergebnis == GruendungAblauf.GRUND_WOANDERS:
		_woanders_sperren()


## Löst den Wächter der Generation vom Speicher. Der Host ruft das, wenn ein neuer Kern denselben Speicher
## übernimmt: der alte Kern hört dann keine Schreibergebnisse mehr und meldet kein „woanders“ (AC-B7).
func loesen() -> void:
	_generation.loesen()


func _auf_frist_haengt() -> void:
	journal_frist_abgelaufen.emit()


## Der Host meldet den Stand der sichtbaren Zeit in ms (ADR-0003 §6, Fristmessung). Der Kern gibt ihn
## an die Journal-Frist und an das [Nachholen] weiter (ADR-0001 Nachtrag V7); ohne beide ohne Wirkung.
func sichtbare_zeit_setzen(ms: int) -> void:
	_sichtbar_ms = ms
	_sichtbar_bekannt = true
	if _nachholen != null:
		_nachholen.sichtbare_zeit_setzen(ms)
	if _journal_frist != null:
		_journal_frist.zeit_setzen(ms)


## Status für die Darstellung (Zustand, Grund, [member KernStatus.arbeit_offen], [member KernStatus.oeffnen_seit]:
## Uhrsekunde des jüngsten Öffnens, gesetzt beim Öffnen aus Pausiert und beim Öffnen nach dem Laden, -1 ab
## dem Verstecken bis zum nächsten Öffnen; Zeitraffer-Story 004). Dieselbe Instanz bei jedem
## Aufruf; [member KernStatus.arbeit_offen] trägt den Wert von [method arbeit_offen] zum Zeitpunkt des Aufrufs.
func kern_status() -> KernStatus:
	_status.arbeit_offen = arbeit_offen()
	return _status


## Hat der Kern offene Arbeit (ADR-0003 §5, ADR-0001 Key Interfaces)? Wahr bei Nachholen, laufendem
## Nachweis-Vorlauf, laufender Prognose, offenem Kontrollverlauf, Live mit Rückstand nach der Scheibe oder einem
## angemeldeten Ereignisstrom-Abnehmer mit nicht leerem Puffer (Entscheidung technical-director 2026-12-14, V2:
## der Abnehmer allein zählt nicht). Wartet das Nachholen auf die Rechengrenze [code]t_lauf[/code] des Abnehmers
## ([method Ereignisstrom.t_lauf_erreicht]), bleibt der Zustand Nachholen und damit der Wert [code]true[/code], bis der
## Abnehmer die Grenze anhebt oder sich abmeldet: Die Abfrage sagt „es ist noch zu rechnen“, nicht „es rechnet
## gerade“. Im Zustand Pausiert und ohne Start gilt [code]false[/code]. Reine Abfrage:
## ändert weder Zustand noch Prüfsumme.
func arbeit_offen() -> bool:
	if not _gestartet:
		return false
	var zustand: StringName = _zustand.zustand()
	if zustand == KernZustand.PAUSIERT:
		return false
	if zustand == KernZustand.NACHHOLEN:
		return true
	if _strom != null and _strom.abonniert() and _strom.eintraege() > 0:
		return true
	if zustand != KernZustand.LIVE:
		return false
	return _live_rueckstand() or _planer_hat_arbeit()


# Live mit Rückstand: Der Hauptverlauf rechnet noch (siehe _haupt_hat_arbeit). Vor dem ersten bild() fehlt der
# Ereignislauf; dann zählt die Zielzeit hinter der Spielzeit, denn bild() baut ihn und rechnet sie ab.
func _live_rueckstand() -> bool:
	if _nachholen == null or _lauf == null:
		return _rechnet and not _frist_sperrt() and zielzeit_s() > _spielzeit.sekunden()
	# Bei ungültiger Uhr rechnet bild() nicht: Eine angefangene Scheibe zählt dann nicht als Arbeit.
	return _rechnet and _haupt_hat_arbeit()


# Arbeit der Nebenrechner: Kodieren in Scheiben, Nachweis-Vorlauf, Prognose und Kontrollverlauf des Planers.
func _planer_hat_arbeit() -> bool:
	if _speicher.kodieren_offen():
		return true
	if _vorlauf != null and _vorlauf.hat_arbeit():
		return true
	if _rechen_planer == null:
		return false
	# Nur mit rechnender Uhr: bild() verarbeitet sonst nichts, und die Arbeit bliebe für immer offen. Dieser Zweig
	# gilt nur in Live; in Nachholen meldet arbeit_offen() ohnehin Arbeit.
	if prognose != null and _rechnet and prognose.anforderungen_offen():
		return true
	var rechner: RechenPlaner.PrognoseRechner = _rechen_planer.prognose()
	if rechner != null and rechner.hat_arbeit():
		return true
	return _kontrolle_rechner != null and _kontrolle_rechner.hat_arbeit()


## Übernimmt die Spielzeit aus einem geladenen Stand. Gibt false zurück und ändert nichts, wenn der
## Wert außerhalb 0 bis 2^33-1 liegt oder hinter der Spielzeit zurückläge (nie rückwärts).
func stand_uebernehmen(spielzeit_s: int) -> bool:
	return _spielzeit.uebernehmen(spielzeit_s)


## Liest die Uhr genau einmal und wertet sie aus (Kern Regeln 1 bis 3, Edge Cases „Uhr“).
## Ungültig (negativ oder über 2^33-1): Grund &"ungueltige_geraeteuhr", der Kern rechnet nicht
## und bietet kein „Ja“ an. Uhr nicht vor der Spielzeit und gültig: Abwesenheit steht in
## [method abwesenheit_s]. Uhr bis zur Spielzeit: 0 Scheiben, Zustand &"live".
## In Live mit Rückstand über [code]live_rueckstand_max_s[/code] wechselt der Kern nach Nachholen.
## Rückfrage bei Uhr über uhr_plausibel_s ist Story 020, das Nachholen in Scheiben Story 023.
func zeit_pruefen() -> void:
	_uhr_lesen()
	if not _rechnet or _woanders_sperren():
		return
	var rueckstand: int = _spielzeit.abwesenheit(_uhr_s)
	# Laden → Nachholen: Uhr gültig und plausibel (Review 020: sonst bliebe Laden nach einer Uhrkorrektur hängen).
	_zustand.geladen()
	if rueckstand == 0:
		# Nachholen → Live; Nachholen ohne Scheiben dauert keinen Durchlauf.
		_zustand.uhr_erreicht()
	elif rueckstand > _rueckstand_max_s:
		# Regel 17: Vergingen dabei mindestens `besuch_pause_s` ohne Rechnen, ist der Übergang ein Öffnen, auch ohne
		# Sichtbarkeitssignal. Die Prüfung kommt vor dem Takt in [method bild], der `zuletzt_aktiv` auffrischt.
		if _zustand.rueckstand_ueberschritten() and rueckstand >= _besuch_pause_s:
			_oeffnen_pruefen()


## Spielzeit in Sekunden; läuft nie rückwärts.
func spielzeit_s() -> int:
	return _spielzeit.sekunden()


## Spielzeit der Gründung in Unix-Sekunden (Spielstand Regel 4); 0 heißt „unbekannt“. Sie zählt nicht zum Zustand der
## Simulation und nicht zu ihrer Prüfsumme.
func gruendungszeit_s() -> int:
	return _gruendungszeit_s


## Zielzeit nach dem letzten Lesen der Uhr ([method zeit_pruefen], in Live je [method bild]): Maximum aus Spielzeit und Uhr; bei
## ungültiger Uhr die Spielzeit.
func zielzeit_s() -> int:
	return _spielzeit.zielzeit(_uhr_s)


## Abwesenheit nach dem letzten Lesen der Uhr (wie [method zielzeit_s]): max(0, Uhr - Spielzeit); 0 bei ungültiger Uhr.
func abwesenheit_s() -> int:
	return _spielzeit.abwesenheit(_uhr_s)


## true, wenn die Uhr bei der letzten Prüfung ungültig war.
func uhr_ungueltig() -> bool:
	return _uhr_ungueltig


## true, solange der Kern rechnen darf: false vor der ersten Prüfung und bei ungültiger Uhr.
func rechnet() -> bool:
	return _rechnet


## Der Kern bietet bei ungültiger Uhr nie „Ja“ an. Die Rückfrage selbst kommt mit Story 020;
## bis dahin ist die Antwort false.
func ja_angeboten() -> bool:
	return false


## Zahl der Rechenscheiben bis zur Zielzeit: 0, wenn nichts nachzuholen ist (Abwesenheit 0)
## oder die Uhr ungültig ist. Läuft das echte [Nachholen], ist es -1 (die Vorausplanung aus Klasse B
## ist offen); nach seinem Ende ist es die Zahl der gerechneten Scheiben.
func scheiben_geplant() -> int:
	if _nachholen != null and _nachholen_gestartet and _nachholen.laeuft():
		return -1
	if _nachholen != null and _nachholen_gestartet and _scheiben_geplant == -1:
		return _nachholen.scheiben()
	return _scheiben_geplant


## Rechnet bis zur Zielzeit (nicht, solange die Frist sperrt, siehe [method nachholen_scheibe]): das echte
## [Nachholen] läuft Scheibe für Scheibe zu Ende (mit denselben
## Ereignissen und Kommandos wie live). Gibt false zurück, wenn der Kern nicht rechnet, pausiert ist
## oder die Spielzeit sich nicht bewegt. Der Host rechnet je Bild mit [method nachholen_scheibe].
func auf_zielzeit_vorruecken() -> bool:
	if not _rechnet or _zustand.zustand() == KernZustand.PAUSIERT or _frist_sperrt():
		return false
	_maschine_bauen()
	var vorher: int = _spielzeit.sekunden()
	if not _nachholen.laeuft():
		if zielzeit_s() <= vorher:
			return false
		_nachholen_gestartet = true
		_strom_bemessen()
		_nachholen.starten(zielzeit_s())
	# Wartet der Abnehmer (Puffer voll oder t_lauf erreicht), endet die Schleife; sonst käme sie nie zurück.
	while _nachholen.laeuft() and not _nachholen.wartet_auf_abnehmer():
		_nachholen.scheibe_rechnen()
	_nachholen_ende_sichern(true)
	return _spielzeit.sekunden() != vorher


## Rechnet eine Scheibe des laufenden [Nachholen] und gibt die Zahl der gelaufenen Ereignisse und
## Kommandos zurück; 0, wenn nichts nachzuholen ist. Nach der letzten Scheibe steht der Kern in Live.
func nachholen_scheibe() -> int:
	if _nachholen == null or _zustand.zustand() != KernZustand.NACHHOLEN or _frist_sperrt():
		return 0
	var war_laufend: bool = _nachholen.laeuft()
	var gelaufen: int = _nachholen.scheibe_rechnen()
	_nachholen_ende_sichern(war_laufend)
	return gelaufen


## Setzt [code]frist_bild_max_ms[/code] (Klasse B): So viele ms zählt eine Meldung der sichtbaren Zeit höchstens auf
## `journal_frist_ms` (ADR-0003 §6, Nachtrag „Lange Bilder“). Gilt für die Frist, die der Kern selbst baut, auch nach
## einem neuen Aufbau; `nachhol_sicherung_s` zählt weiter voll. Ohne Aufruf zählt jede Meldung voll.
func frist_bild_max_setzen(ms: int) -> void:
	_frist_bild_max_ms = ms
	if _eigene_frist != null:
		_eigene_frist.bild_max_setzen(ms)


## Setzt [code]nachhol_sicherung_s[/code] (Klasse B, Sekunden). VORLÄUFIG wie [method rueckstand_max_setzen].
## Der Kern hängt den Sicherungs-Haken selbst an das [Nachholen]; ohne Wert (0) sichert er nicht.
func nachhol_sicherung_setzen(sekunden: int) -> void:
	_nachhol_sicherung_s = maxi(0, sekunden)
	_sicherung_binden()


## Bindet die Regel `platz_faellig` des Spielstands für Live (GDD Spielstand Regel 7):
## [code]func(t_uhr_s: int, t_platz_ok_s: int, journal_ungesichert: int) -> bool[/code]. Der Kern fragt sie nur in Live bei
## sichtbarem Tab am Ereignisrand; offene Einträge, offene Plätze und die Schwellen kennt der Spielstand. Ohne Regel
## sichert der Kern in Live nicht.
func platz_regel_setzen(regel: Callable) -> void:
	_platz_regel = regel


## Setzt [code]ereignisse_je_sekunde_max[/code] (Klasse A) für den [EreignisLauf] von Hand; wirkt auf Läufe,
## die danach entstehen. Nur für Tests, deren Regeldaten den Abschnitt `kern` nicht tragen: Im Produkt nimmt der Kern den
## Wert im Konstruktor aus den [Regeldaten] ([method Regeldaten.ereignisse_je_sekunde_max]).
func ereignisse_je_sekunde_setzen(anzahl: int) -> void:
	_ereignisse_je_sekunde_max = maxi(0, anzahl)


## Geltendes [code]ereignisse_je_sekunde_max[/code]; 0, wenn weder Regeldaten noch Setter einen Wert gaben. [HostStart]
## lehnt den Start dann ab; ohne ihn ließe der [EreignisLauf] nur ein Ereignis je Spielsekunde laufen.
func ereignisse_je_sekunde_max() -> int:
	return _ereignisse_je_sekunde_max


## Beginnt das Laden (Schritt 1 bis 6 liegen beim Spielstand). [param stand_quelle]
## ([code]func() -> LadeStand[/code]) liefert bei L1 den gelesenen Stand. Danach übernimmt der Kern die
## Schritte 7 bis 11: Zustand, Abgeleitetes, [code]nach_laden[/code], Invarianten, Wechsel nach Nachholen,
## erst dann wirkt das Journal. Bei L2 und L4 bis L9 bleibt der Kern in Laden und ändert und schreibt
## nichts. Gibt false zurück, wenn der Kern nicht gestartet ist.
func laden_starten(stand_quelle: Callable) -> bool:
	if not _gestartet:
		return false
	_stand_quelle = stand_quelle
	_lade_grund = &""
	_laden_holen().starten(_regeln)
	return true


## Die Besitz-Zähler des laufenden Verlaufs.
func besitz() -> Besitz:
	_maschine_bauen()
	return _besitz


## Die Warteschlange des laufenden Verlaufs.
func warteschlange() -> EreignisWarteschlange:
	_maschine_bauen()
	return _schlange


## Der [Laden]-Ablauf des Kerns; null vor [method laden_starten].
func laden() -> Laden:
	return _laden


## Grund, warum die Übernahme eines gelesenen Stands scheiterte; leer sonst. Der Kern blieb dann in Laden.
func lade_grund() -> StringName:
	return _lade_grund


## Zeitstempel, den ein angenommenes Kommando trägt: die Spielzeit, nie die Uhr (Regel 3).
func kommando_zeitstempel() -> int:
	return _spielzeit.sekunden()


## Meldet den Nachweis an (ADR-0001 Entscheidung 3); vom Host bzw. Testgerüst vor dem Laden,
## höchstens einmal. Eine zweite Anmeldung ist ein Programmfehler ([method startfehler]).
## Die Logik dahinter kommt in den Kontroll-Stories.
func nachweis_anmelden(port: NachweisPort) -> void:
	if _nachweis != null:
		_fehler_merken("nachweis_anmelden: zweite Anmeldung")
		return
	_nachweis = port


## Diagnosen `folgeplan_verlegung_verworfen` des Testbaus, je Meldung ein Text mit Art und Quelle (Story 064).
## Leer im Spieler- und Messbau. Kein Teil von E, Prüfsumme oder Spielstand. Die Liste leert sich, wenn der Kern die
## Maschine neu baut (Start, Gründung, Laden), und ist je Lauf auf [constant EreignisLauf.DIAGNOSE_MAX] begrenzt.
## Meldungen aus einem Fork tragen den Zusatz `fork`. Hauptverlauf und Forks teilen sich dieselbe Liste und damit
## dasselbe Cap von [constant EreignisLauf.DIAGNOSE_MAX]; ein Fork kann es für den Hauptverlauf aufbrauchen.
## Liefert eine Kopie.
func folgeplan_diagnosen() -> Array[String]:
	return _folgeplan_diagnosen.duplicate()


## Die eingefrorenen Bauschalter; dieselbe Instanz, die Fachsysteme nur lesen.
func einstellungen() -> KernEinstellungen:
	return _einstellungen


## Meldet ein Fachsystem an. Speichert nur: ob jede Stelle der Systemordnung genau einmal
## besetzt ist und ob der Schlüssel in der Ordnung steht, prüft [method starten]. Nach dem
## Start ist die Anmeldung ein Startfehler.
func modul_registrieren(modul: Fachsystem) -> void:
	if _gestartet:
		_fehler_merken("modul_registrieren nach dem Start")
		return
	modul.fehler_port_setzen(_fehler_port)
	_registriert.append(modul)


## Einzige Meldestelle für Fehlaufrufe (GDD Regel 7, ADR-0005 §8): E steigt um 1, der Zustand bleibt.
## Die erste Meldung merkt Art und Schlüssel ([method erster_fehler_art]). Fachsysteme rufen
## [method Fachsystem.fehler_melden], das hierher führt.
func fehler_melden(art: StringName, schluessel: int) -> void:
	_fehler_port.melden(art, schluessel)


## Fehlerzähler E des Hauptverlaufs.
func fehler_wert() -> int:
	return _fehler_port.wert()


## Der Fehler-Port des Hauptverlaufs.
func fehler_port() -> FehlerPort:
	return _fehler_port


## Art der ersten Meldung, leer ohne Meldung. Verwaltungsdatum, nicht in der Prüfsumme.
func erster_fehler_art() -> StringName:
	return _fehler_port.erste_art()


## Schlüssel der ersten Meldung, 0 ohne Meldung. Verwaltungsdatum, nicht in der Prüfsumme.
func erster_fehler_schluessel() -> int:
	return _fehler_port.erster_schluessel()


## Schreibt E in den Abschnitt `kern` (Ganzzahl); weitere Felder des Kerns hängen andere Stories an.
func fehler_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(_fehler_port.wert())


## Meldet ein API- oder Port-Objekt des Systems [param anbieter] an (zum Beispiel
## [code]&"engpass"[/code], [code]&"EngpassApi"[/code]); Host bzw. Testgerüst rufen das vor
## [method starten]. Das ApiRegister gibt es nur an Aufrufer heraus, die die Matrix erlaubt.
## Eine Anmeldung außerhalb der Matrix oder eine doppelte ist ein Startfehler.
func api_anmelden(anbieter: StringName, rolle: StringName, objekt: RefCounted) -> void:
	if _gestartet:
		_fehler_merken("api_anmelden nach dem Start")
		return
	if not ApiRegister.ist_in_matrix(anbieter, rolle):
		_fehler_merken("api_anmelden(%s, %s): nicht in der Matrix (ADR-0005 §8)" % [anbieter, rolle])
		return
	var schluessel: String = ApiRegister.angebot_schluessel(anbieter, rolle)
	if _angebot.has(schluessel):
		_fehler_merken("api_anmelden(%s, %s): doppelt angemeldet" % [anbieter, rolle])
		return
	_angebot[schluessel] = objekt


## Prüft die Systemordnung und verdrahtet die Systeme; gibt true bei Erfolg. Die Prüfung
## geht vor: jede Stelle der Ordnung genau einmal, kein Schlüssel außerhalb. Danach ruft der
## Kern in Systemordnung bei jedem System genau einmal [method Fachsystem.apis_verdrahten],
## vor Laden und Gründung. Ein zweiter Aufruf ist ein Startfehler und ruft keinen Hook mehr.
func starten() -> bool:
	if _gestartet:
		_fehler_merken("zweiter Start: apis_verdrahten läuft genau einmal je System")
		return false
	if not _startfehler.is_empty() or not _ordnung_pruefen():
		return false
	_gestartet = true
	if not _verdrahten():
		_gestartet = false
		_geordnet.clear()
		return false
	_zufall_binden()
	return true


## Erster Startfehler; leer, wenn keiner auftrat.
func startfehler() -> String:
	return _startfehler


## Die Fachsysteme in Systemordnung; leer, solange der Kern nicht erfolgreich gestartet ist.
func module_in_ordnung() -> Array[Fachsystem]:
	return _geordnet


## Lässt jedes System seinen Abschnitt schreiben, in Systemordnung. Je System ein Schreiber mit
## Schlüssel und Version. Vorn steht der Abschnitt `kern` mit E, Besitz und Warteschlange
## ([KernAbschnitt], Story spielstand/044). Leer vor dem Start.
##
## Mit [param mit_log_grenzen] hängt der Abschnitt `kern` `log_ende` und `log_beginn` des Platzes an
## (Platz-Sicht, [method _abschnitte_werte]) und davor Seed samt Zufallszustand. Ohne sie ist es die
## Prüfsummen-Sicht: das Log zählt nicht, der Seed auch nicht (Eingabe), die Indexliste des Zufalls
## ([method ZufallZustand.als_liste]) aber schon (Story simulationskern/055 AC-B7). Ohne Ziehung entfällt sie.
func abschnitte_schreiben(mit_log_grenzen: bool = false) -> Array[AbschnittSchreiber]:
	var abschnitte: Array[AbschnittSchreiber] = []
	if _geordnet.is_empty():
		return abschnitte
	abschnitte.append(_kern_schreiber(mit_log_grenzen))
	for modul: Fachsystem in _geordnet:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		abschnitte.append(schreiber)
	return abschnitte


## Ruft [method Fachsystem.nach_laden_ableiten] in Systemordnung; nach Laden, Gründung und Fork.
func ableiten(lesesichten: LesesichtRegister) -> void:
	for modul: Fachsystem in _geordnet:
		modul.nach_laden_ableiten(lesesichten)


## Ruft [method Fachsystem.nach_laden] in Systemordnung. Nur beim Laden, nach [method ableiten];
## nach Gründung und Fork wird er nicht gerufen.
func nach_laden(ladekontext: Ladekontext) -> void:
	for modul: Fachsystem in _geordnet:
		modul.nach_laden(ladekontext)


## Sammelt die Invarianten aller Systeme in Systemordnung.
func invarianten_sammeln() -> Array[Invariante]:
	var alle: Array[Invariante] = []
	for modul: Fachsystem in _geordnet:
		alle.append_array(modul.invarianten())
	return alle


# Liest die Uhr genau einmal und merkt Uhr, Gültigkeit, Grund und geplante Scheiben; ohne Zustandswechsel.
func _uhr_lesen() -> void:
	_uhr_s = _uhr.jetzt_s()
	_uhr_ungueltig = not Spielzeit.ist_gueltig(_uhr_s)
	_rechnet = not _uhr_ungueltig
	# „Sichern hängt“ und „woanders geöffnet“ behalten ihren Grund (AC-B6, Sperre über [code]haengt()[/code]).
	if _uhr_ungueltig:
		if not _zustand.haengt():
			_status.grund = &"ungueltige_geraeteuhr"
		_scheiben_geplant = 0
		return
	if not _uhr_pruefung.auswerten(_spielzeit.abwesenheit(_uhr_s)):
		# Uhr unplausibel (Story 020): nicht rechnen, nach Laden und fragen.
		_rechnet = false
		if not _zustand.haengt():
			_status.grund = UhrPruefung.GRUND
		_scheiben_geplant = 0
		_zustand.zur_rueckfrage()
		return
	# „Sichern hängt“ behält seinen Grund: nur Neuladen oder Gründung löst ihn (Story 052, AC-4).
	if not _zustand.haengt():
		_status.grund = &""
	_scheiben_geplant = 0 if _spielzeit.abwesenheit(_uhr_s) == 0 else -1


# Sicherung beim Verstecken: ein zusätzlicher Platzversuch über den Ablauf [Laden] (Regel 9 zählt ihn bei
# Bestätigung) und zuletzt_aktiv (Uhr), beide über den SpeicherPort. t_platz_ok ändert sich erst mit der
# Bestätigung; bleibt sie aus, schreibt der Kern nach dem Zeigen am ersten Ereignisrand (Regel 7).
func _sichern() -> void:
	_nachsichern = true
	_kodieren_verwerfen()
	_nachhol_sichern(_spielzeit.sekunden())
	var uhr_s: int = _uhr.jetzt_s()
	if Spielzeit.ist_gueltig(uhr_s):
		_speicher.klein_schreiben(&"zuletzt_aktiv", uhr_s)


func _ordnung_pruefen() -> bool:
	var nach_schluessel: Dictionary = {}
	for modul: Fachsystem in _registriert:
		var schluessel: StringName = modul.schluessel()
		if not SYSTEMORDNUNG.has(schluessel):
			return _fehler_merken("Schlüssel %s steht nicht in der Systemordnung" % schluessel)
		if nach_schluessel.has(schluessel):
			return _fehler_merken("Schlüssel %s ist doppelt registriert" % schluessel)
		nach_schluessel[schluessel] = modul
	var geordnet: Array[Fachsystem] = []
	for schluessel: StringName in SYSTEMORDNUNG:
		if not nach_schluessel.has(schluessel):
			return _fehler_merken("Stelle %s der Systemordnung ist nicht besetzt" % schluessel)
		geordnet.append(nach_schluessel[schluessel])
	if not _arten_pruefen(geordnet):
		return false
	# assign statt Zuweisung: Das Lesesicht-Register hält den Verweis auf diese Liste.
	_geordnet.assign(geordnet)
	return true


# Jede Kommando- und jede Ereignisart gehört genau einem System (ADR-0005, Kommandoarten): eine doppelte
# Art ist ein Startfehler, der die Art und beide Systeme nennt. Die Dienste behalten nie still das erste.
func _arten_pruefen(geordnet: Array[Fachsystem]) -> bool:
	var kommando_besitzer: Dictionary = {}
	var ereignis_besitzer: Dictionary = {}
	for modul: Fachsystem in geordnet:
		for art: StringName in modul.kommandoarten():
			if kommando_besitzer.has(art):
				return _fehler_merken("Kommandoart %s doppelt: Systeme %s und %s" % [
						art, kommando_besitzer[art], modul.schluessel()])
			kommando_besitzer[art] = modul.schluessel()
		for art: StringName in modul.ereignisarten():
			if ereignis_besitzer.has(art):
				return _fehler_merken("Ereignisart %s doppelt: Systeme %s und %s" % [
						art, ereignis_besitzer[art], modul.schluessel()])
			ereignis_besitzer[art] = modul.schluessel()
	return true


func _verdrahten() -> bool:
	for modul: Fachsystem in _geordnet:
		var register: ApiRegister = ApiRegister.new(modul.schluessel(), _angebot)
		modul.apis_verdrahten(register)
		if not register.fehler().is_empty():
			return _fehler_merken(register.fehler())
	return true


# Merkt den ersten Fehler; gibt immer false zurück, damit Aufrufer es direkt weitergeben.
func _fehler_merken(text: String) -> bool:
	if _startfehler.is_empty():
		_startfehler = text
	return false


# Der Abschnitt `kern`. Die Platz-Sicht trägt zusätzlich Welt-Seed und Zufallszustand (Story 054, AC-B13); die
# Prüfsummen-Sicht nur die Indexliste des Zufalls ohne Seed (Story 055, AC-B7).
func _kern_schreiber(mit_log_grenzen: bool) -> AbschnittSchreiber:
	var kern_schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	kern_schreiber.schluessel = KernAbschnitt.SCHLUESSEL
	kern_schreiber.version = KernAbschnitt.VERSION
	# Vor dem ersten Verlauf gilt der Anfangszustand: frische Zähler, leere Warteschlange.
	KernAbschnitt.schreiben(kern_schreiber, _fehler_port.wert(),
			_besitz if _besitz != null else Besitz.new(),
			_schlange if _schlange != null else EreignisWarteschlange.new(),
			_platz_log_ende if mit_log_grenzen else -1, _platz_log_beginn,
			_welt_seed if mit_log_grenzen else -1, _zufall)
	return kern_schreiber


# Abschnitte als Tabelle Schlüssel (Text) -> Werte, wie der SpeicherPort sie schreibt.
func _abschnitte_werte() -> Dictionary:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in abschnitte_schreiben(true):
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	return abschnitte


# Baut Warteschlange, Log, Lauf, Dienst und Nachholen, einmal je Verlauf; [param neu] verwirft sie.
func _maschine_bauen(neu: bool = false, besitz: Besitz = null, schlange: EreignisWarteschlange = null) -> void:
	if _nachholen != null and not neu:
		return
	_journal_loesen()
	_folgeplan_diagnosen.clear()
	_schlange = schlange if schlange != null else EreignisWarteschlange.new()
	_besitz = besitz if besitz != null else Besitz.new()
	_log = KommandoLog.new()
	_lesesichten.log_binden(_log)
	_besuch_log_beginn = 0
	_lesesichten.besuch_log_beginn_setzen(0)
	_lauf = EreignisLauf.new(_schlange, _spielzeit, _fehler_port.zaehler(), _geordnet,
			_ereignisse_je_sekunde_max)
	_lauf.strom_setzen(_strom)
	_lauf.zusammenfassungen_setzen(_zusammenfassungen)
	_lauf.sonde_setzen(_sonde)
	_lauf.folgeplan_setzen(_plan_schluessel)
	_lauf.phasen_setzen(_regeln.ereignisphasen() if _regeln != null else {}, _phase_fehlt_melden)
	if _einstellungen.testbau:
		_lauf.verlegung_diagnose_setzen(_verlegung_diagnose_melden)
	_verlauf = _verlauf_bauen()
	_journal_verdrahten()
	_nachholen = Nachholen.new(_lauf, _spielzeit, _scheiben, _zustand, _einstellungen,
			invarianten_sammeln(), _lesesichten)
	_nachholen_gestartet = false
	if _sichtbar_bekannt:
		_nachholen.sichtbare_zeit_setzen(_sichtbar_ms)
	_nachholen.strom_setzen(_strom)
	if _zwischenstand != null:
		_nachholen.fenster_anbinden(_zwischenstand.fenster_grenze_s, _zwischenstand.fenster_beenden)
	_sicherung_binden()
	_planer_verdrahten()


# Baut den Dienst; mit Klasse-B-Wert journal_frist_ms verdrahtet der Kern JournalWeg und JournalFrist selbst.
func _journal_verdrahten() -> void:
	if _journal_frist_ms < 0:
		_dienst = KommandoDienst.new(_geordnet, _lauf, _spielzeit, _besitz, _log,
				_fehler_port.zaehler(), _zustand, _uhr, _rueckstand_max_s)
		return
	_journal_weg = JournalWeg.new(_speicher)
	_dienst = KommandoDienst.new(_geordnet, _lauf, _spielzeit, _besitz, _log,
			_fehler_port.zaehler(), _zustand, _uhr, _rueckstand_max_s, _journal_weg)
	# Nach dem Dienst gebunden, damit das Kommando vor dem Nachlauf wirkt.
	_eigene_frist = JournalFrist.new(_journal_frist_ms, _zustand, _journal_weg, _speicher, zeit_pruefen)
	_eigene_frist.bild_max_setzen(_frist_bild_max_ms)
	_journal_frist = _eigene_frist
	_frist_weiterreichen(_eigene_frist)
	if _sichtbar_bekannt:
		_eigene_frist.zeit_setzen(_sichtbar_ms)
	_besuch_verdrahten()


# Die Teile des Hauptverlaufs für Forks. Der Zufall ist der des Kerns, nicht ein frischer: zwei Forks vom selben
# Stand ziehen damit denselben Zufall (Story 050, AC-B1).
func _verlauf_bauen() -> KernFork.Verlauf:
	var verlauf: KernFork.Verlauf = KernFork.Verlauf.new()
	verlauf.systeme = _geordnet
	verlauf.schlange = _schlange
	verlauf.lauf = _lauf
	verlauf.spielzeit = _spielzeit
	verlauf.fehler = _fehler_port.zaehler()
	verlauf.besitz = _besitz
	verlauf.log = _log
	verlauf.besuch_log_beginn = _besuch_log_beginn
	verlauf.zufall = _zufall
	verlauf.welt_seed = _welt_seed
	verlauf.angebot = _angebot
	return verlauf


# Baut Besuch, Fenster, Verwaltung und ZwischenstandAblauf über denselben Verlauf wie der Dienst; Fenster und
# Ablauf erhalten dieselbe Frist wie der Kern (Story 052, AC-1). VORLÄUFIG ohne Welt-Seed: Zufall und Seed des
# Hauptverlaufs legt Story 050 an; ein Zwischenstand-Fork zieht nicht.
func _besuch_verdrahten() -> void:
	_verwaltung = _verwaltung_behalten if _verwaltung_behalten != null \
			else KontrollVerwaltung.new(_zwischenstand_max, _kontroll_versuche_max, _nachweis, _speicher)
	# Der Speicher verwirft laufende Schreibvorgänge beim Laden: Eine Marke ohne Antwort schreibt der nächste
	# Versuch mit demselben Zählerstand neu (ADR-0015 Lücke 4, Regel 3).
	_verwaltung.ausstehende_marken_verwerfen()
	_besuch = Besuch.new(_speicher, _besuch_pause_s, _takt_s)
	_fenster = Fenster.new(_speicher, _nachweis, _fenster_min_s)
	_fenster.frist_anbinden(_journal_frist)
	_zwischenstand = ZwischenstandAblauf.new(_verlauf, _dienst, _verwaltung, _nachweis, _lesesichten, _besuch,
			_fenster, _fenster_max_s)
	_zwischenstand.frist_anbinden(_journal_frist)
	_zwischenstand.planer_anbinden(_kontroll_planer)
	_zwischenstand.datensatz_schreiber_anbinden(_zwischenstand_schreiben)
	# Prognose Story 011: Das Bestätigen eines Kandidaten erreicht die Prognose über den Port (die Quelle liest `prognose`
	# bei jeder Meldung, der Host setzt das Feld auch nach dem Bau). Methoden-Callable statt Lambda: Ein Lambda mit `self`
	# hielte den Kern stark und bildete mit `_zwischenstand` einen Zyklus; die Methoden-Callable trägt nur die Objekt-ID.
	_zwischenstand.prognose_anbinden(_prognose_port)


# Schreibt den Datensatz eines neuen Zwischenstands einmal (ADR-0015 Lücke 4, Regel 1). Das Eingriffs-Kommando wartet
# nicht auf die Bestätigung; scheitert das Schreiben, fehlt der Datensatz beim Laden und gilt `zwischenstand_fehlt`.
func _zwischenstand_schreiben(t_z: int, fork: KernFork) -> void:
	if _speicher == null:
		return
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = t_z
	kopf.gruendungszeit_s = _gruendungszeit_s
	kopf.regeldaten_version = _regeln.version() if _regeln != null else 0
	_speicher.zwischenstand_schreiben_in_scheiben(t_z, fork.platz_abschnitte(), kopf, _c_max_us if _tab_sichtbar else 0)


# true, solange ein Schreiben auf Bestätigung wartet oder „Sichern hängt“ gilt: dann rechnet der Kern nicht.
func _frist_sperrt() -> bool:
	return _journal_frist != null and (_journal_frist.offen() or _journal_frist.haengt())


# Ein Öffnen (Rückkehr aus Pausiert): Besuch feststellen, dann das Fenster öffnen lassen; die Zielzeit geht über die
# Frist in den kleinen Eintrag, und bis zu seiner Bestätigung rechnet der Kern nicht.
func _oeffnen_pruefen() -> void:
	if _vorlauf != null:
		_vorlauf.oeffnen()
	if _besuch == null or not _besuch.oeffnen_feststellen(_uhr_s):
		return
	_status.oeffnen_seit = _uhr_s
	_besuch_log_beginn_setzen(_log.groesse())
	if _nachweis != null:
		_nachweis.besuch_begonnen(spielzeit_s())
	_fenster.oeffnen(zielzeit_s())


# Löst Weg und Frist des alten Aufbaus vom Speicher, damit eine späte Antwort nichts mehr bewirkt.
func _journal_loesen() -> void:
	if _journal_weg != null:
		_journal_weg.loesen()
		_journal_weg = null
	if _eigene_frist != null:
		_eigene_frist.loesen()
		if _journal_frist == _eigene_frist:
			_journal_frist = null
		_eigene_frist = null
	_besuch = null
	_fenster = null
	# Eine ersetzte Verwaltung hört nicht weiter auf den Speicher; die behaltene bleibt angebunden.
	if _verwaltung != null and _verwaltung != _verwaltung_behalten:
		_verwaltung.trennen()
	_verwaltung = null
	_zwischenstand = null


# Verwerfen der alten Welt bei der Gründung: Warteschlange, Kommandos des Laufs, Log, Besitz, Fehlerzähler und
# Spielzeit gehen auf Anfang. Der Zufall startet neu: Seed der neuen Welt, kein letzter Index (Story 054, AC-B13).
func _gruendung_verwerfen(start_s: int) -> void:
	# Regel 6: Die Datensätze der alten Welt gehen mit ihr.
	if _verwaltung != null:
		_verwaltung.datensaetze_loeschen()
	# Vor dem Neubau, weil der Verlauf Seed und Zufall festhält.
	welt_seed_setzen(_gruendung.welt_seed())
	_zufall = ZufallZustand.new()
	_platz_log_ende = 0
	_platz_log_beginn = 0
	# Die neue Welt beginnt mit zwei bestätigten Plätzen, ihr Takt in Live zählt ab der Gründung.
	# Das ist eine Wanduhrzeit: Sie fällt nicht um den Vorlauf zurück.
	_t_platz_ok_s = start_s + _gruendung.vorlauf_s()
	_platz_ok_log_ende = 0
	_platz_geprueft_s = -1
	if _lauf != null:
		_lauf.kommandos_leeren()
	# ADR-0007 §3a Punkt 10: Die neue Welt beginnt mit leerem Ring und Folgenummer 0.
	_zusammenfassungen.leeren()
	_spielzeit.zuruecksetzen(start_s)
	_gruendungszeit_s = start_s
	_fehler_port.zuruecksetzen()
	_stand = null
	_stand_quelle = Callable()
	_lade_grund = &""
	_wiedergabe_offen = false
	_maschine_bauen(true)
	_gruendung.nachholen_setzen(_nachholen)
	_rechnet = true
	_scheiben_geplant = 0
	_vorlauf_offen = false


# Werte des Abschnitts `kern` für den ersten Platz einer neuen Welt (Platz-Sicht mit Seed und Zufall).
func _gruendung_kern_werte() -> Array:
	return _kern_schreiber(true).werte()


# Der Kern hängt den Sicherungs-Seam selbst an (Story 048); ohne Frist bleibt er ungebunden.
func _sicherung_binden() -> void:
	if _nachholen == null:
		return
	if _rand_offen:
		_nachholen.sicherung_anbinden(_nachhol_haken, 1)
		return
	if _nachhol_sicherung_s < 1:
		return
	_nachholen.sicherung_anbinden(_nachhol_haken, _nachhol_sicherung_s * 1000)


## Wanduhr (Sekunden) der letzten bestätigten Platzsicherung; 0, solange keine bestätigt ist. Nur der Kern
## setzt sie (Spielstand Regel 7); sie ändert sich erst mit der Bestätigung von [code]oncomplete[/code].
func t_platz_ok_s() -> int:
	return _t_platz_ok_s


## true, solange das Verstecken keinen bestätigten Platz brachte und der Kern am ersten Ereignisrand nach dem
## Wiedersichtbarwerden einen neuen schreibt.
func platz_nachzusichern() -> bool:
	return _nachsichern


# Haken des Nachholens: der erste Ereignisrand nach dem Zeigen ist fällig, auch vor Ablauf der Frist.
func _nachhol_haken(zeit_s: int) -> void:
	if _rand_offen:
		if _speicher.schreibt():
			return
		_rand_offen = false
		_nachholen.sicherung_anbinden(_nachhol_haken, _nachhol_sicherung_s * 1000)
	_nachhol_sichern(zeit_s)


# Nach dem Wiedersichtbarwerden: war das Verstecken unbestätigt, wird der Platz am ersten Ereignisrand geschrieben.
func _rand_sicherung_vormerken() -> void:
	if not _nachsichern:
		return
	_rand_offen = true
	_sicherung_binden()


# Antwort des Speichers: bestätigt ein Platzauftrag, wird t_platz_ok gesetzt und „nicht gesichert“ endet.
func _auf_platz_beantwortet(ok: bool) -> void:
	if not _platz_wartet:
		return
	_platz_wartet = false
	if _verwaltung != null:
		_verwaltung.platz_beantwortet(ok)
	if ok:
		_t_platz_ok_s = _platz_kandidat_s
		_platz_ok_log_ende = _platz_log_ende
		_nachsichern = false


# Meldet das Ende des Vorlaufs, sobald das Nachholen der neuen Welt fertig ist; unabhängig davon, ob ein Platz folgt.
func _vorlauf_ende_melden() -> void:
	if _vorlauf_offen and not _nachholen.laeuft() and _zustand.zustand() == KernZustand.LIVE:
		_vorlauf_offen = false
		vorlauf_beendet.emit()


# Ende des Nachholens (Regel 7): ein Platz, sofern die Frist gebunden ist und kein Eintrag offen ist.
func _nachholen_ende_sichern(war_laufend: bool) -> void:
	_vorlauf_ende_melden()
	if not war_laufend or _nachholen.laeuft() or _nachhol_sicherung_s < 1 or _frist_sperrt():
		return
	# Läuft noch ein Platz (auch in Scheiben), nimmt der Speicher keinen zweiten an; kein Fehlversuch (wie _nachhol_haken).
	if _speicher.schreibt():
		return
	_nachhol_sichern(_spielzeit.sekunden())


# Beim Verstecken laufen keine Bilder mehr. Ein offenes Kodieren in Scheiben wird verworfen, und der aktuelle Stand geht in
# einem Zug hinaus (Ausnahme von `c_max_us`, ADR-0002 §10): Ein abgebrochener letzter Platz wiegt schwerer als ein langes
# Ereignis beim Verstecken. Blockiert ein offener Journal-Eintrag oder eine Sperre das Schreiben, bleibt das Kodieren
# offen und läuft nach dem Zeigen weiter; ein neuer Platz würde ohnehin abgelehnt.
func _kodieren_verwerfen() -> void:
	_speicher.kodieren_verwerfen()


# Sicherungs-Haken am Ereignisrand: schreibt einen Platz über den Ablauf [Laden], damit das Journal
# erst nach zwei bestätigten Plätzen gekürzt wird. Einträge mit Zeitstempel bis [param zeit_s] gelten
# als eingearbeitet; die übrigen bleiben offen (ihre Generation bestimmt [code]journal_basis[/code]).
# Ein Eintrag, der noch in der Warteschlange wartet, gilt als offen, auch mit Zeitstempel [param zeit_s].
func _nachhol_sichern(zeit_s: int) -> void:
	# log_ende ist der nächste freie Log-Index (GDD Spielstand, Formel `log_beginn`): Der Platz enthält jedes angenommene
	# Kommando, auch die aus Live (Regel 9, AC-18; Story spielstand/051). Sonst wirkte ein Live-Kommando beim Laden ein
	# zweites Mal aus dem Journal. Mit offenem Journal-Eintrag endet es vor dem ersten; Kommandos der KI davor zählen mit,
	# denn sie sind gelaufen und stehen in keinem Journal.
	_laufende_sekunde_abschliessen()
	var log_ende: int = _log.naechster_index() if _log != null else 0
	var offene: Array[int] = []
	if _stand != null:
		var gewaehlt: Array[JournalWiedergabe.Eintrag] = JournalWiedergabe.auswaehlen(
				_stand.eintraege, _stand.log_ende, _stand.kopf.journal_basis)
		for eintrag: JournalWiedergabe.Eintrag in gewaehlt:
			var kommando: Kommando = JournalWiedergabe.kommando_lesen(eintrag.baum)
			if _wiedergabe_offen or kommando.zeitstempel > zeit_s \
					or (not _regeln_gewechselt and _lauf.wartendes_kommando(eintrag.log_index) != null):
				offene.append(eintrag.generation)
				log_ende = mini(log_ende, eintrag.log_index)
	var version: int = _regeln.version() if _regeln != null else 0
	var kopf: PlatzKopf = Nachholen.sicherung_kopf(zeit_s, _speicher.generation(), offene, version)
	kopf.gruendungszeit_s = _gruendungszeit_s
	_platz_wartet = true
	_platz_kandidat_s = _uhr.jetzt_s()
	var log_beginn: int = _log_beginn_bestimmen(log_ende)
	_platz_log_ende = log_ende
	_platz_log_beginn = log_beginn
	var abschnitte: Dictionary = _abschnitte_werte()
	abschnitte[String(LOG_SCHLUESSEL)] = _log_abschnitt(log_beginn, log_ende)
	_fenster_abschnitt_anhaengen(abschnitte)
	if _verwaltung != null:
		_verwaltung.platz_begonnen()
	# Nur bei sichtbarem Tab in Scheiben: Ein versteckter Tab bekommt keine Bilder mehr, dort bleibt der Weg in einem Zug.
	_laden_holen().platz_sichern(abschnitte, kopf, log_ende, _c_max_us if _tab_sichtbar else 0)


# Live: Ein bestätigtes Kommando wirkt erst mit dem nächsten Bild. Vor einem Platz läuft die laufende Sekunde deshalb zu
# Ende, sonst enthielte der Platz den Log-Eintrag, aber nicht seine Wirkung.
func _laufende_sekunde_abschliessen() -> void:
	if _lauf == null or _nachholen == null or _nachholen.laeuft() or _frist_sperrt() or _wiedergabe_offen:
		return
	if _zwischenstand != null:
		_zwischenstand.rechnen_bis(_spielzeit.sekunden())
	else:
		_lauf.bis(_spielzeit.sekunden())


# Der Abschnitt `fenster` des Platzes, Version 2 (Story 067): `kern` ist der Fensterzustand des Kerns (leer ohne
# offenes Fenster), `nachweis` die opaken Fensterdaten des Nachweises (leere Liste, wenn er keine liefert). Der
# Abschnitt fehlt nur, wenn weder ein offenes Fenster noch Fensterdaten vorliegen; ein Platz ohne ihn lädt wie bisher.
func _fenster_abschnitt_anhaengen(abschnitte: Dictionary) -> void:
	var daten: Variant = _nachweis.fensterdaten_lesen() if _nachweis != null else null
	var zustand: Array = _fenster.zustand_lesen() if _fenster != null else []
	var kontrolle: Dictionary = _verwaltung.verwaltung_lesen() if _verwaltung != null \
			else {"zwischenstaende": [], "auftraege": [], "fensterenden": []}
	var kontrolle_leer: bool = true
	for liste: Variant in kontrolle.values():
		kontrolle_leer = kontrolle_leer and (liste as Array).is_empty()
	if not daten is Dictionary and zustand.is_empty() and kontrolle_leer:
		return
	abschnitte[String(FENSTER_SCHLUESSEL)] = {
		"kern": zustand,
		"nachweis": (daten as Dictionary).duplicate(true) if daten is Dictionary else [],
		"kontrolle": kontrolle,
	}


# Der Abschnitt `log` des Platzes: die Kommandos von [param beginn] bis [param ende] (ausschließlich) als Wertbaum.
# Die Kommandoart steht als Text (Befund K1). Fehlt ein Eintrag im laufenden Log, endet der Abschnitt dort.
func _log_abschnitt(beginn: int, ende: int) -> Array:
	return _log.ab(beginn, ende) if _log != null else []


# `log_beginn` nach GDD Regel 14: min(log_ende, kleinster Start eines Zwischenstands, kleinster Start eines
# offenen Auftrags). Nicht unter dem ersten echten Eintrag des geladenen Logs: davor stehen nur Platzhalter.
# Mit [member log_voll] bleibt es bei dieser Untergrenze.
func _log_beginn_bestimmen(log_ende: int) -> int:
	var untergrenze: int = _stand.log_beginn if _stand != null else 0
	var starts: Array[int] = _verwaltung.log_starts() if _verwaltung != null else ([] as Array[int])
	return KernAbschnitt.log_beginn_berechnen(log_voll, log_ende, starts, untergrenze)


# Nach dem Laden: meldet das Ergebnis dem Gründungsablauf; bei L11 sperrt er jede Gründung.
func _auf_laden_abgeschlossen(_bereit: bool) -> void:
	_lade_ergebnis = _laden.ergebnis()
	if _gruendung != null:
		_gruendung.laden_ausgewertet(_lade_ergebnis)


# Der Laden-Ablauf des Kerns, einmal angelegt und an die Übernahme gebunden.
func _laden_holen() -> Laden:
	if _laden == null:
		_laden = Laden.new(_speicher)
		_laden.uebernahme_anbinden(_auf_laden_bereit)
		_laden.abgeschlossen.connect(_auf_laden_abgeschlossen)
		_laden.platz_beantwortet.connect(_auf_platz_beantwortet)
	return _laden


# Schritte 7 bis 11 bei L1 (ADR-0002 §9). Scheitert Schritt 7, ändert der Kern nichts.
func _auf_laden_bereit() -> void:
	var stand: LadeStand = null
	if _stand_quelle.is_valid():
		stand = _stand_quelle.call()
	var grund: StringName = _stand_pruefen(stand)
	if grund == &"":
		grund = _phasen_pruefen(stand)
	if grund != &"":
		_lade_grund = grund
		return
	var gewechselt: bool = _regeln != null and stand.kopf.regeldaten_version != _regeln.version()
	var schlange: EreignisWarteschlange = _schlange_fuer_laden(stand, gewechselt)
	if gewechselt and stand.schlange != null and schlange == null:
		_lade_grund = _schlange_nicht_planbar()
		return
	var alte_verwaltung: KontrollVerwaltung = _verwaltung
	# Vor dem Lesen der Abschnitte (siehe _stand_ist_laufender_verlauf).
	var behalten: bool = not gewechselt and alte_verwaltung != null and _stand_ist_laufender_verlauf(stand)
	# Schritt 7: Zustand übernehmen, Maschine bauen, Nachweis, Log und Journal.
	_stand = stand
	_regeln_gewechselt = gewechselt
	_zustand_uebernehmen(stand)
	# Dieselbe Verwaltung nur, wenn der Kern genau den Stand neu lädt, auf dem er läuft (TD 2026-12-14, AC-B6).
	_verwaltung_behalten = alte_verwaltung if behalten else null
	_maschine_bauen(true, stand.besitz, schlange)
	_verwaltung_behalten = null
	_nachweis_nach_laden(stand, gewechselt, alte_verwaltung, behalten)
	_laden_zeiten_uebernehmen(stand)
	_log_aus_stand_fuellen(stand)
	_besuch_log_beginn_ableiten()
	if stand.termine.is_valid():
		stand.termine.call(_lauf)
	# Schritt 8 bis 10.
	_nach_laden_ableiten(gewechselt)
	_gruendungszeit_uebernehmen(stand)
	# Schritt 11: Wechsel nach Nachholen, danach wirkt das Journal.
	_wiedergabe_offen = true
	_uhr_lesen()
	if _rechnet:
		_zustand.geladen()
		if _woanders_sperren():
			return
		_nachholen_beginnen()


# Die Gründungszeit des Kopfes. Fehlt sie (Platz einer Formatversion vor 2), rechnet sie ein Fachsystem einmal aus den
# gelesenen Abschnitten zurück (ADR-0002 §7); 0 bleibt „unbekannt“. Die nächste Sicherung schreibt den Wert.
func _gruendungszeit_uebernehmen(stand: LadeStand) -> void:
	_gruendungszeit_s = stand.kopf.gruendungszeit_s
	if _gruendungszeit_s != 0:
		return
	for system: Fachsystem in _geordnet:
		_gruendungszeit_s = system.gruendungszeit_zurueckrechnen(_spielzeit.sekunden())
		if _gruendungszeit_s != 0:
			return


# Ohne Phasentabelle bliebe die Warteschlange mit den alten Schlüsseln stehen (Story 054, AC-B20).
# Liefert den Grund einer Ablehnung oder leer.
func _phasen_pruefen(stand: LadeStand) -> StringName:
	var gewechselt: bool = _regeln != null and stand.kopf.regeldaten_version != _regeln.version()
	var phasen: Dictionary = _regeln.ereignisphasen() if _regeln != null else {}
	if gewechselt and phasen.is_empty():
		_fehler_merken("laden: regeldaten_version geändert, aber die Regeldaten tragen keine Ereignisphasen")
		return &"phasen_fehlen"
	return &""


# Die Warteschlange des Standes; bei geänderten Regeldaten mit den neuen Phasen aufgebaut. Null heißt: Unter den
# neuen Phasen ist ein Ereignis nicht planbar (Story 055 AC-B4); der Aufrufer bricht das Laden dann ab.
func _schlange_fuer_laden(stand: LadeStand, gewechselt: bool) -> EreignisWarteschlange:
	if stand.schlange == null:
		return null
	var schlange: EreignisWarteschlange = _ohne_kommandos(stand.schlange)
	return RegelWechsel.schlange_neu(schlange, _regeln.ereignisphasen()) if gewechselt else schlange


# Wartende Kommandos stehen im Platz nur als Termin ohne Inhalt; die Wiedergabe des Journals reiht sie neu ein. Bliebe der
# alte Termin, liefe er zusätzlich ins Leere und erhöhte den Fehlerzähler (Story spielstand/051).
func _ohne_kommandos(schlange: EreignisWarteschlange) -> EreignisWarteschlange:
	var phasen: PackedInt64Array = schlange.phasen()
	if not phasen.has(EreignisSchluessel.PHASE_KOMMANDO):
		return schlange
	var ohne: EreignisWarteschlange = EreignisWarteschlange.new()
	var eintraege: Array[Ereignis] = schlange.eintraege_kopieren()
	for i: int in eintraege.size():
		if phasen[i] != EreignisSchluessel.PHASE_KOMMANDO:
			ohne.planen(eintraege[i], phasen[i], _fehler_port.zaehler())
	var laufend: EreignisSchluessel = schlange.laufender_schluessel()
	if laufend != null:
		ohne.laufenden_setzen(laufend.hoch, laufend.tief)
	return ohne


# Startfehler "Schlange nicht planbar": Er steht in [method startfehler] und zählt als Meldung am FehlerPort
# (Story 055 AC-B4). Der Kern fällt nicht still auf die alte Schlange zurück; das Laden bleibt ohne Wirkung.
func _schlange_nicht_planbar() -> StringName:
	_fehler_merken("laden: ein Ereignis ist unter den neuen Ereignisphasen nicht planbar")
	_fehler_port.melden(&"laden_schlange_nicht_planbar", 0)
	return &"schlange_nicht_planbar"


# Welt-Seed und Zufall aus dem Platz (ab Version 3 des Abschnitts `kern`); ein älterer Platz lässt den Seed
# stehen und beginnt den Zufall frisch. Vor dem Neubau, weil der Verlauf beide festhält (Story 054, AC-B13).
# Dazu Spielzeit, Abschnitte der Fachsysteme und Fehlerzähler.
func _zustand_uebernehmen(stand: LadeStand) -> void:
	if stand.welt_seed >= 0:
		welt_seed_setzen(stand.welt_seed)
	_zufall = stand.zufall if stand.zufall != null else ZufallZustand.new()
	_spielzeit.uebernehmen(stand.kopf.spielzeit_s)
	for modul: Fachsystem in _geordnet:
		var abschnitt: LadeStand.Abschnitt = stand.abschnitte[String(modul.schluessel())]
		modul.abschnitt_lesen(AbschnittLeser.new(abschnitt.werte), abschnitt.version)
	if stand.fehler_wert >= 0:
		_fehler_port.zaehler().wert = stand.fehler_wert


# Der Nachweis nach dem Neubau: bei geänderten Regeldaten fallen die Aufträge weg, sonst ersetzt der Neubau die
# Fenster immer, auch mit null (älterer Platz ohne Fensterdaten).
func _nachweis_nach_laden(stand: LadeStand, gewechselt: bool, alte_verwaltung: KontrollVerwaltung,
		behalten: bool) -> void:
	if gewechselt:
		RegelWechsel.auftraege_verwerfen(alte_verwaltung, _nachweis, stand.fensterdaten)
		# Regel 6: Die Datensätze gehören zu den alten Regeldaten; der Grund bleibt `regeldaten_geaendert`.
		if _speicher != null:
			for t_z: Variant in stand.zwischenstaende:
				_speicher.zwischenstand_loeschen(t_z as int)
		return
	if _nachweis != null and (stand.fensterdaten != null or not behalten):
		_nachweis.zuruecksetzen(stand.fensterdaten)
	if not behalten:
		_verwaltung_aus_stand(stand)
	if _nachweis != null:
		_auftraege_nach_laden_melden(stand.fensterdaten)


# Baut die Verwaltung aus dem Platz (ADR-0015 Lücke 4, Regeln 4 und 8): nach dem Zurücksetzen des Nachweises, damit
# `kontrolle_gestartet` den Zustand "Wird gerechnet" wieder setzt.
func _verwaltung_aus_stand(stand: LadeStand) -> void:
	if _verwaltung == null:
		return
	_verwaltung.laden_vorbereiten(stand.zwischenstand_lesen, _verlauf, _fehler_port, stand.log_beginn)
	_verwaltung.verwaltung_laden(stand.fenster_kontrolle, stand.zwischenstaende, stand.kontroll_versuche)
	_verwaltung.gestartet_nach_laden_melden()


# Schritt 8 bis 10: ableiten, nach_laden der Module, Invarianten.
func _nach_laden_ableiten(gewechselt: bool) -> void:
	ableiten(_lesesichten)
	var kontext: Ladekontext = Ladekontext.new()
	kontext.lesesichten = _lesesichten
	kontext.regeldaten_gewechselt = gewechselt
	kontext.schlange = _schlange
	nach_laden(kontext)
	_invarianten_nach_laden_pruefen()


# Ist der Stand der, auf dem der Kern läuft? Spielzeit, Log-Ende und der Inhalt der Fachsystem-Abschnitte
# stimmen überein (AC-B6). Nur dann sind die Zwischenstände der Verwaltung Forks derselben Zeitlinie. Die
# Abschnitte `kern` und `verwaltung` gehen nicht ein; verglichen werden Version und Werte, die das System
# schreibt (dieselbe kanonische Sicht wie die Prüfsumme). Muss vor dem Lesen der Abschnitte laufen.
func _stand_ist_laufender_verlauf(stand: LadeStand) -> bool:
	if _log == null or stand.kopf.spielzeit_s != _spielzeit.sekunden() or stand.log_ende != _log.groesse():
		return false
	for modul: Fachsystem in _geordnet:
		var abschnitt: LadeStand.Abschnitt = stand.abschnitte[String(modul.schluessel())]
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		if schreiber.version != abschnitt.version or schreiber.werte() != abschnitt.werte:
			return false
	return true


# Gekürztes Log (log_beginn > 0): Platzhalter halten die Log-Indizes fest, damit Position und Index übereinstimmen.
func _log_aus_stand_fuellen(stand: LadeStand) -> void:
	for _vor_beginn: int in stand.log_beginn:
		_log.anhaengen(Kommando.platzhalter_neu())
	for eingearbeitet: Kommando in stand.log:
		_log.anhaengen(KommandoLog.kopiere_kommando(eingearbeitet))


# Schritt 10: ein Verstoß erhöht E, das Laden gelingt (ADR-0005 §9).
func _invarianten_nach_laden_pruefen() -> void:
	var nummer: int = 0
	for invariante: Invariante in invarianten_sammeln():
		nummer += 1
		if not bool(invariante.pruefung.call(_lesesichten)):
			_fehler_port.melden(invariante.name, nummer)


# Nach dem Laden mit unveränderten Regeldaten bleibt die Verwaltung bestehen (siehe _verwaltung_behalten):
# Zwischenstände, offene Aufträge und ihr Log gehen nicht verloren (Story 054, AC-B21). Ein Auftrag, der nur in
# den Fensterdaten des Nachweises steht (Schlüssel `auftraege`, Liste von [t_z, eingriff_id], siehe NachweisPort),
# hat in der Verwaltung keinen Zwischenstand und endet darum mit `zwischenstand_fehlt` (AC-B15). Seit Version 3 des
# Abschnitts `fenster` steht die Verwaltung im Platz (`kontrolle`): Gemeldet wird nur, was dort fehlt (Platz der Version 2).
func _auftraege_nach_laden_melden(fensterdaten: Variant) -> void:
	if not fensterdaten is Dictionary or not (fensterdaten as Dictionary).get("auftraege") is Array:
		return
	for eintrag: Variant in (fensterdaten as Dictionary)["auftraege"] as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2 \
				or not (eintrag as Array)[0] is int or not (eintrag as Array)[1] is int:
			_fehler_port.melden(&"fensterdaten_auftrag_unlesbar", 0)
			continue
		var t_z: int = (eintrag as Array)[0] as int
		var eingriff_id: int = (eintrag as Array)[1] as int
		if _verwaltung != null and _verwaltung.auftrag_finden(t_z, eingriff_id) != null:
			continue
		_nachweis.kontrolle_nicht_ermittelt(t_z, eingriff_id, KontrollVerwaltung.GRUND_ZWISCHENSTAND_FEHLT)


# Besuch und Fenster aus dem kleinen Eintrag (Story spielstand/030): zuletzt_aktiv, letzter Eingriff im Log, Zielzeit.
# Das Fenster ist nach dem Neubau geschlossen; die Zielzeit wirkt erst, wenn der Fensterzustand im Platz steht.
func _laden_zeiten_uebernehmen(stand: LadeStand) -> void:
	_besuch_setzt_fort = false
	var ergebnis: LadeErgebnis = _laden.ergebnis() if _laden != null else null
	if ergebnis == null:
		return
	var letzter_eingriff_s: int = -1
	for kommando: Kommando in stand.log:
		if kommando.besitzer == KommandoDienst.BESITZER_SPIELER:
			letzter_eingriff_s = maxi(letzter_eingriff_s, kommando.zeitstempel)
	if _besuch != null:
		_besuch.laden(ergebnis.zuletzt_aktiv, letzter_eingriff_s)
		_besuch_setzt_fort = not _besuch.ist_oeffnen(_uhr.jetzt_s())
		_zuletzt_aktiv_geladen_s = ergebnis.zuletzt_aktiv
	# Das Fenster baut der Kern in Schritt 7 aus dem Platz auf; bei geänderten Regeldaten bleibt es geschlossen
	# (Nachweis zurückgesetzt, Story 041). Zielzeit und Öffnen folgen erst nach der Wiedergabe (Schritt 11).
	if _fenster != null and not _regeln_gewechselt:
		_fenster.zustand_setzen(stand.fenster_kern)


# Schritt 11, nach der Wiedergabe des Journals (Story 067, ADR-0001 Entscheidung 3): die bestätigte Zielzeit an das
# offene Fenster, dann das Feststellen des Öffnens. Erst danach fragt der Kern die Grenze und holt nach.
func _laden_nach_wiedergabe() -> void:
	var ergebnis: LadeErgebnis = _laden.ergebnis() if _laden != null else null
	if ergebnis == null:
		return
	if _fenster != null:
		_fenster.zielzeit_uebernehmen(ergebnis.zielzeit)
	_laden_oeffnen_feststellen()


# Ein Laden ist ein Weg des Öffnens (Story simulationskern/065, Besuch.oeffnen_feststellen): Liegt die Uhr mindestens
# `besuch_pause_s` nach `zuletzt_aktiv`, beginnt ein neuer Besuch und `zuletzt_aktiv` wird geschrieben. Danach
# wird `Fenster.oeffnen` mit der Zielzeit gerufen, nach der Wiedergabe, `zielzeit_uebernehmen` und dem Aufbau des
# Fensters aus dem Platz (Story 067): Ein offenes Fenster endet an der Zielzeit. Die Besuchsgrenze setzt
# _besuch_log_beginn_ableiten schon in Schritt 7. Eine ungültige Uhr schreibt nichts; setzt derselbe Besuch fort,
# geschieht nichts.
func _laden_oeffnen_feststellen() -> void:
	if _besuch == null or _besuch_setzt_fort:
		return
	var uhr_s: int = _uhr.jetzt_s()
	if not Spielzeit.ist_gueltig(uhr_s) or not _besuch.oeffnen_feststellen(uhr_s):
		return
	_status.oeffnen_seit = uhr_s
	if _nachweis != null:
		_nachweis.besuch_begonnen(_spielzeit.sekunden())
	if _fenster != null:
		_fenster.oeffnen(_spielzeit.zielzeit(uhr_s))


# Setzt die Besuchsgrenze und reicht sie an Register und Verlauf weiter (Forks lesen den Wert beim Erzeugen).
func _besuch_log_beginn_setzen(index: int) -> void:
	_besuch_log_beginn = index
	_lesesichten.besuch_log_beginn_setzen(index)
	if _verlauf != null:
		_verlauf.besuch_log_beginn = index


# Nach dem Laden: ein Öffnen setzt die Grenze auf die Länge des Logs, derselbe Besuch leitet sie aus dem Log ab.
func _besuch_log_beginn_ableiten() -> void:
	if _besuch == null:
		return
	if _besuch_setzt_fort:
		_besuch_log_beginn_setzen(_log.besuch_beginn_ableiten(_zuletzt_aktiv_geladen_s, _besuch_pause_s,
				KommandoDienst.BESITZER_SPIELER))
	else:
		_besuch_log_beginn_setzen(_log.groesse())


## Der [LesesichtPort] des Hauptverlaufs (ADR-0005 §7): Snapshot, Status, Log und Besuchsgrenze. Der Kern hält die
## Instanz nicht; jeder Aufruf liefert eine neue Sicht auf denselben Stand. Angemeldete Sichten
## ([method LesesichtPort.sichten_anmelden]) hält der Kern, damit sie für jede Instanz gelten.
func lesesicht_port() -> LesesichtPort:
	return KernLesesichtPort.new(self, _lesesichten, _sichten_angemeldet)


## Schreibgeschützte Sicht auf das [LesesichtRegister] des Hauptverlaufs ([LesesichtRegisterLesend]). Der Host baut
## darüber die Adapter von Brennpunkte (einstieg/006); das volle Register mit seinen Schreibmethoden gibt der Kern
## nicht heraus. Jeder Aufruf liefert eine neue Fassade auf denselben Verlauf.
func lesesicht_register() -> LesesichtRegister:
	return LesesichtRegisterLesend.new(_lesesichten)


## Nächste Snapshot-ID für den [LesesichtPort]; streng steigend je Kern.
func snapshot_id_vergeben() -> int:
	var id: int = _naechste_snapshot_id
	_naechste_snapshot_id += 1
	return id


## Spielzeit in Sekunden für den [LesesichtPort].
func lesesicht_spielzeit_s() -> int:
	return _spielzeit.sekunden()


# Prüft den Stand vor jeder Änderung: ohne Stand, ohne gültige Spielzeit oder mit einem Abschnitt,
# den ein System auf einer Kopie nicht lesen kann, bleibt alles unberührt (kein halb geladener Zustand).
func _stand_pruefen(stand: LadeStand) -> StringName:
	if stand == null:
		return &"kein_stand"
	if stand.log_beginn < 0 or stand.log_beginn > stand.log_ende \
			or stand.log.size() != stand.log_ende - stand.log_beginn:
		return &"log_ende_unstimmig"
	var zeit: int = stand.kopf.spielzeit_s
	if not Spielzeit.ist_gueltig(zeit) or zeit < _spielzeit.sekunden():
		return &"spielzeit_ungueltig"
	if not Fenster.zustand_gueltig(stand.fenster_kern):
		return &"fenster_unlesbar"
	for modul: Fachsystem in _geordnet:
		var schluessel: String = String(modul.schluessel())
		if not stand.abschnitte.has(schluessel):
			return &"abschnitt_fehlt"
		var abschnitt: LadeStand.Abschnitt = stand.abschnitte[schluessel]
		var kopie: Fachsystem = modul.kopieren()
		if not kopie.abschnitt_lesen(AbschnittLeser.new(abschnitt.werte.duplicate(true)), abschnitt.version):
			return &"abschnitt_unlesbar"
	return &""


# t_z des offenen Fensters, sonst -1.
func _fenster_t_z_offen() -> int:
	return _fenster.t_z() if _fenster != null and _fenster.ist_offen() else -1


## Log-Index des ersten Journal-Eintrags, den das letzte Laden wegen einer Lücke oder als nicht planbar nicht anwenden
## konnte; er und alle dahinter fehlen im Spiel. -1 ohne Abbruch. Verwaltungsdatum, nicht in der Prüfsumme.
func wiedergabe_abbruch() -> int:
	return _wiedergabe_abbruch


# Spielt nach dem Wechsel das Journal ein und beginnt das Nachholen bis zur Zielzeit.
func _nachholen_beginnen() -> void:
	_vorlauf_offen = false
	_maschine_bauen()
	if _vorlauf != null:
		_vorlauf.oeffnen()
	if _wiedergabe_offen and _stand != null:
		_wiedergabe_offen = false
		if _regeln_gewechselt:
			_wiedergabe_abbruch = RegelWechsel.journal_anwenden(_stand.eintraege, _stand.log_ende,
					_stand.kopf.journal_basis, _dienst, _lauf, _log, _geordnet, _nachweis, _stand.loeschen_ab,
					_fenster_t_z_offen()).abbruch_index
		elif _zwischenstand != null:
			# Wertet die Marke `zwischenstand_hier` aus wie live (Story 067, B11-F); fragt die Grenze nicht.
			_zwischenstand.wiedergeben(_stand.eintraege, _stand.log_ende, _stand.kopf.journal_basis,
					_stand.loeschen_ab)
			_wiedergabe_abbruch = _zwischenstand.wiedergabe_abbruch()
		else:
			_wiedergabe_abbruch = JournalWiedergabe.anwenden(_stand.eintraege, _stand.log_ende,
					_stand.kopf.journal_basis, _dienst, _lauf, _stand.loeschen_ab).abbruch_index
		if _wiedergabe_abbruch >= 0:
			# Kein FehlerPort: E steht in der Prüfsumme.
			push_warning("Kern: Journal-Wiedergabe endet an Log-Index %d; dieses und spätere Kommandos fehlen"
					% _wiedergabe_abbruch)
		_laden_nach_wiedergabe()
	_nachholen_gestartet = true
	_scheiben_geplant = -1
	_strom_bemessen()
	if not _nachholen.starten(zielzeit_s()):
		_scheiben_geplant = 0
