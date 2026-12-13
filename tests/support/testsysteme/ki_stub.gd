## KI-Stub (Story 011, ADR-0005 §7: höchstens ein Kommando je Zug, Eingriffs-ID immer 0).
##
## Belegt die Stelle [code]ki[/code]. Jedes Ereignis der Art [constant ART_ZUG] ist ein Zug und
## sendet genau ein Kommando über den [KommandoPort]. Ist [member reagiert_auf_eingriff] gesetzt,
## wählt der Zug nach [method eingriff_melden] einmalig [constant ART_REAKTION] statt
## [constant ART_STANDARD]. Die Eingriffs-ID des Kommandos bleibt auch dann 0.
## Abschnitt: Zugzähler und das Merkzeichen "Eingriff offen" (0 oder 1).
class_name KiStub
extends TestSystemBasis

## Ereignisart eines Zugs.
const ART_ZUG: StringName = &"ki_zug"
## Kommandoart des gewöhnlichen Zugs.
const ART_STANDARD: StringName = &"test_ki_standard"
## Kommandoart des Zugs nach einem Eingriff.
const ART_REAKTION: StringName = &"test_ki_reaktion"
## Besitzer der KI-Kommandos (KI-Reedereien: 2 bis 4).
const BESITZER: int = 2

## Wenn wahr, ändert ein gemeldeter Eingriff die Kommandoart des nächsten Zugs.
var reagiert_auf_eingriff: bool = false
## Anzahl der Züge; steht im Abschnitt.
var zuege_anzahl: int = 0

var _port: KommandoPort
var _eingriff_offen: bool = false


## [param port] nimmt die Kommandos des Stubs entgegen.
func _init(port: KommandoPort, version_: int = 1) -> void:
	super._init(&"ki", version_)
	_port = port


## Verdrahtet den Stub auf einen anderen Port, etwa den [member KernFork.kommandos] eines Forks
## (die Kopie aus [method kopieren] sendet sonst weiter an den Port des Originals).
func port_setzen(port: KommandoPort) -> void:
	_port = port


## Fork-Hook: sendet die Kopie im Fork an den Port des Forks.
func fork_verdrahten(port: KommandoPort) -> void:
	_port = port


## Meldet einen Eingriff des Spielers. Wirkt nur, wenn [member reagiert_auf_eingriff] gesetzt ist.
func eingriff_melden(_eingriff_id: int) -> void:
	if reagiert_auf_eingriff:
		_eingriff_offen = true


func ereignisarten() -> Array[StringName]:
	return [ART_ZUG]


func kommandoarten() -> Array[StringName]:
	return [ART_STANDARD, ART_REAKTION]


func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art != ART_ZUG:
		return
	zuege_anzahl += 1
	var kommando: Kommando = Kommando.new()
	kommando.zeitstempel = ereignis.zeit
	kommando.besitzer = BESITZER
	kommando.art = ART_REAKTION if _eingriff_offen else ART_STANDARD
	kommando.eingriff_id = 0
	_eingriff_offen = false
	_port.kommando_senden(kommando)


func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(zuege_anzahl)
	schreiber.ganzzahl(1 if _eingriff_offen else 0)


func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ > _version:
		return false
	var zuege: int = leser.ganzzahl()
	var offen: int = leser.ganzzahl()
	if not leser.ok() or not leser.am_ende():
		return false
	zuege_anzahl = zuege
	_eingriff_offen = offen != 0
	return true


func kopieren() -> Fachsystem:
	var kopie: KiStub = KiStub.new(_port, _version)
	kopie.reagiert_auf_eingriff = reagiert_auf_eingriff
	kopie.zuege_anzahl = zuege_anzahl
	kopie._eingriff_offen = _eingriff_offen
	kopie.zustandswert = zustandswert
	kopie._fehler = _fehler
	return kopie
