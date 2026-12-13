## Der Simulationskern (ADR-0001).
##
## GERÜST: Diese Story (Simulationskern 008) legt nur die Registrierung der Fachsysteme, die
## Startprüfung und die Hook-Läufe in Systemordnung an. Den Rest (Spielzeit, Warteschlange,
## Zustandsmaschine) baut Story 013 ff.; deren [method _init] erweitert die Parameter laut
## ADR-0001 Key Interfaces.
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
var _registriert: Array[Fachsystem] = []
# Fachsysteme in Systemordnung; leer bis zu einem erfolgreichen Start.
var _geordnet: Array[Fachsystem] = []
# Angebot des Hosts: "angerufener:rolle" -> RefCounted. Nur nachgeschlagen, nie durchlaufen.
var _angebot: Dictionary = {}
var _gestartet: bool = false
var _startfehler: String = ""


## [param einstellungen] sind die Bauschalter. Der Kern friert sie ein (nur lesbar nach dem Start).
## Sind testbau und messbau zugleich gesetzt, ist das ein Programmfehler: [method startfehler]
## nennt ihn, [method starten] gibt false zurück und es entsteht kein lauffähiger Kern.
## Story 013 erweitert die Parameter.
func _init(einstellungen: KernEinstellungen) -> void:
	_einstellungen = einstellungen
	_einstellungen.einfrieren()
	if not _einstellungen.ist_gueltig():
		_fehler_merken("testbau und messbau zugleich gesetzt (ADR-0001 Entscheidung 1)")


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
	_registriert.append(modul)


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
