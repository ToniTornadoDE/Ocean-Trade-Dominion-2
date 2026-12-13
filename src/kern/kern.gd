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
## hinter Laden und Nachholen. Die Felder kommandos, prognose, lesesichten und ereignisstrom aus
## ADR-0001 sind noch nicht angelegt; die Story, die sie anlegt, ist offen.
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

var _einstellungen: KernEinstellungen
var _uhr: UhrPort
var _scheiben: ScheibenPort
var _speicher: SpeicherPort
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
	_regeln = regeln
	_hausfarben = hausfarben
	_einstellungen = einstellungen
	_einstellungen.einfrieren()
	if not _einstellungen.ist_gueltig():
		_fehler_merken("testbau und messbau zugleich gesetzt (ADR-0001 Entscheidung 1)")


## Aktueller Zustand: &"laden", &"nachholen", &"live" oder &"pausiert". Anfangswert &"laden".
## Die Regeln stehen in [KernZustand] (Story 019).
func zustand() -> StringName:
	return _status.zustand


## Setzt [code]live_rueckstand_max_s[/code] (Klasse B, Sekunden). VORLÄUFIG: Die ADR sagt nicht, wie
## Klasse-B-Werte den Kern erreichen; bis dahin setzt sie der Host bzw. das Testgerüst.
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
	if _zustand.haengt():
		return
	if _journal_frist != null and _journal_frist.sichtbarkeit_melden(sichtbar, sichtbarkeit_setzen):
		return
	if not sichtbar:
		if _zustand.verstecken():
			_sichern()
		return
	if _zustand.zustand() != KernZustand.PAUSIERT:
		return
	_uhr_lesen()
	if _rechnet:
		_zustand.zeigen()


## Bindet die Frist auf Journal und kleine Einträge (Story 028). Mit ihr hält der Kern ein Verstecken
## bei offenem Eintrag zurück; nach „Sichern hängt“ nimmt er keine Sichtbarkeit mehr an.
func journal_frist_anbinden(frist: JournalFrist) -> void:
	_journal_frist = frist


## Der Host meldet den Stand der sichtbaren Zeit in ms (ADR-0003 §6, Fristmessung); ohne Frist ohne Wirkung.
func sichtbare_zeit_setzen(ms: int) -> void:
	if _journal_frist != null:
		_journal_frist.zeit_setzen(ms)


## Status für die Darstellung (Zustand, Grund). Dieselbe Instanz bei jedem Aufruf.
func kern_status() -> KernStatus:
	return _status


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
	if not _rechnet:
		return
	var rueckstand: int = _spielzeit.abwesenheit(_uhr_s)
	# Laden → Nachholen: Uhr gültig und plausibel (Review 020: sonst bliebe Laden nach einer Uhrkorrektur hängen).
	_zustand.geladen()
	if rueckstand == 0:
		# Nachholen → Live; Nachholen ohne Scheiben dauert keinen Durchlauf.
		_zustand.uhr_erreicht()
	elif rueckstand > _rueckstand_max_s:
		_zustand.rueckstand_ueberschritten()


## Spielzeit in Sekunden; läuft nie rückwärts.
func spielzeit_s() -> int:
	return _spielzeit.sekunden()


## Zielzeit nach der letzten [method zeit_pruefen]: Maximum aus Spielzeit und Uhr; bei
## ungültiger Uhr die Spielzeit.
func zielzeit_s() -> int:
	return _spielzeit.zielzeit(_uhr_s)


## Abwesenheit nach der letzten [method zeit_pruefen]: max(0, Uhr - Spielzeit); 0 bei ungültiger Uhr.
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
## oder die Uhr ungültig ist; -1, solange die Planung fehlt (Story 023).
func scheiben_geplant() -> int:
	return _scheiben_geplant


## Rückt die Spielzeit auf die Zielzeit vor, ohne Ereignisse (Platzhalter für das Nachholen,
## Story 023). Gibt false zurück, wenn der Kern nicht rechnet oder nichts vorzurücken ist.
func auf_zielzeit_vorruecken() -> bool:
	if not _rechnet or _zustand.zustand() == KernZustand.PAUSIERT:
		return false
	return _spielzeit.vorruecken_auf(zielzeit_s())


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
	return true


## Erster Startfehler; leer, wenn keiner auftrat.
func startfehler() -> String:
	return _startfehler


## Die Fachsysteme in Systemordnung; leer, solange der Kern nicht erfolgreich gestartet ist.
func module_in_ordnung() -> Array[Fachsystem]:
	return _geordnet


## Lässt jedes System seinen Abschnitt schreiben, in Systemordnung. Je System ein Schreiber mit
## Schlüssel und Version. Leer vor dem Start.
func abschnitte_schreiben() -> Array[AbschnittSchreiber]:
	var abschnitte: Array[AbschnittSchreiber] = []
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
	if _uhr_ungueltig:
		_status.grund = &"ungueltige_geraeteuhr"
		_scheiben_geplant = 0
		return
	if not _uhr_pruefung.auswerten(_spielzeit.abwesenheit(_uhr_s)):
		# Uhr unplausibel (Story 020): nicht rechnen, nach Laden und fragen.
		_rechnet = false
		_status.grund = UhrPruefung.GRUND
		_scheiben_geplant = 0
		_zustand.zur_rueckfrage()
		return
	_status.grund = &""
	_scheiben_geplant = 0 if _spielzeit.abwesenheit(_uhr_s) == 0 else -1


# Sicherung beim Verstecken: ein Platz und zuletzt_aktiv (Uhr), beide über den SpeicherPort.
func _sichern() -> void:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = _spielzeit.sekunden()
	if _regeln != null:
		kopf.regeldaten_version = _regeln.version()
	_speicher.platz_schreiben(abschnitte, kopf)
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
	_geordnet = geordnet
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
