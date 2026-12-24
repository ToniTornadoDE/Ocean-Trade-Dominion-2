## Gibt einem Fachsystem in [method Fachsystem.apis_verdrahten] die APIs und Port-Objekte
## anderer Systeme desselben Verlaufs heraus, nur in den Richtungen der Matrix
## (ADR-0005 §1 und §8, Nachtrag 2026-12-12).
##
## Der Kern erzeugt je Aufrufer ein Register. Eine Anfrage außerhalb der Matrix, oder eine
## erlaubte Anfrage, für die der Host nichts angemeldet hat, ist ein Programmfehler: [method api]
## gibt null zurück und [method fehler] nennt den Grund; der Kern lässt den Start scheitern.
## Befüllt wird das Angebot vom Host bzw. Testgerüst über [method Kern.api_anmelden].
class_name ApiRegister
extends RefCounted

## Erlaubte Pfade der Matrix (ADR-0005 §8), nur die Zeilen mit API- oder Port-Objekt, als
## [code]aufrufer>angerufener>rolle[/code]. Lesewege über Lesesichten laufen über das
## [LesesichtRegister], nicht hier.
const MATRIX: PackedStringArray = [
	"schiffe>liniennetz>LiniennetzApi",
	"liniennetz>schiffe>SchiffeApi",
	"liniennetz>schiffe>UmlaufQuelle",
	"liniennetz>fracht>FrachtApi",
	"schiffe>fracht>FrachtApi",
	"fracht>engpass>EngpassApi",
	"schiffe>engpass>EngpassApi",
	"engpass>schiffe>SchiffeApi",
	"fracht>wirtschaft>WirtschaftApi",
	"ereignisse>fracht>FrachtApi",
	"investitionen>wirtschaft>WirtschaftApi",
	"investitionen>liniennetz>LiniennetzApi",
	"investitionen>schiffe>SchiffeApi",
	"investitionen>engpass>EngpassApi",
	"investitionen>identitaet>IdentitaetApi",
	"investitionen>fracht>FrachtApi",
	"engpass>wirtschaft>WirtschaftApi",
]

var _aufrufer: StringName
var _angebot: Dictionary
var _fehler: String = ""


## [param aufrufer] ist der Schlüssel des fragenden Systems, [param angebot] das Angebot des
## Verlaufs (Schlüssel aus [method angebot_schluessel]); es wird nur gelesen.
func _init(aufrufer: StringName, angebot: Dictionary) -> void:
	_aufrufer = aufrufer
	_angebot = angebot


## Schlüssel eines Angebots: [code]angerufener:rolle[/code].
static func angebot_schluessel(angerufener: StringName, rolle: StringName) -> String:
	return "%s:%s" % [angerufener, rolle]


## true, wenn die Matrix einem Aufrufer diese Rolle bei diesem System erlaubt.
static func ist_erlaubt(aufrufer: StringName, angerufener: StringName, rolle: StringName) -> bool:
	return MATRIX.has("%s>%s>%s" % [aufrufer, angerufener, rolle])


## true, wenn irgendein Aufrufer diese Rolle bei diesem System anfragen darf.
static func ist_in_matrix(angerufener: StringName, rolle: StringName) -> bool:
	var ende: String = ">%s>%s" % [angerufener, rolle]
	for zeile: String in MATRIX:
		if zeile.ends_with(ende):
			return true
	return false


## API (zum Beispiel [code]&"EngpassApi"[/code]) oder Port (zum Beispiel [code]&"UmlaufQuelle"[/code])
## des Systems [param angerufener]; null und ein Eintrag in [method fehler] bei einer Anfrage
## außerhalb der Matrix oder ohne angemeldetes Objekt.
func api(angerufener: StringName, rolle: StringName) -> RefCounted:
	if not ist_erlaubt(_aufrufer, angerufener, rolle):
		_fehler_merken("%s fragt %s von %s an: außerhalb der Matrix (ADR-0005 §8)"
				% [_aufrufer, rolle, angerufener])
		return null
	var objekt: Variant = _angebot.get(angebot_schluessel(angerufener, rolle))
	if objekt == null:
		_fehler_merken("%s fragt %s von %s an: vom Host nicht angemeldet"
				% [_aufrufer, rolle, angerufener])
		return null
	return objekt


## Wie [method api], aber ein nicht angemeldetes Angebot ist kein Fehler: es liefert null und merkt nichts.
## Für Ports, die ein System nur zum Bau einer Lesesicht braucht; ohne sie liefert die Sicht null. Die
## Matrix gilt unverändert: eine Anfrage außerhalb der Matrix ist ein Fehler.
func api_wenn_angemeldet(angerufener: StringName, rolle: StringName) -> RefCounted:
	if not _angebot.has(angebot_schluessel(angerufener, rolle)):
		if not ist_erlaubt(_aufrufer, angerufener, rolle):
			return api(angerufener, rolle)
		return null
	return api(angerufener, rolle)


## Erster Fehler dieses Registers; leer, wenn keiner auftrat.
func fehler() -> String:
	return _fehler


func _fehler_merken(text: String) -> void:
	if _fehler.is_empty():
		_fehler = text
