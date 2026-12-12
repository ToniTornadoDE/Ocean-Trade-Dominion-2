## Konkrete Grundlage der Testsysteme (Story 011, ADR-0005 §1, ADR-0008 §3).
##
## Als Instanz ist sie der Leerstub für eine Stelle der Systemordnung, die ein Test nicht
## braucht: ein Zustandswert, keine Ereignis- und Kommandoarten, Kommandos werden angenommen.
## Die Testsysteme [TestSystemTermine], [TestSystemKommandos] und [KiStub] leiten von ihr ab.
## Kein Dictionary-Durchlauf im Zustand: der Abschnitt besteht nur aus Ganzzahlen und Listen.
class_name TestSystemBasis
extends Fachsystem

## Zustandswert des Leerstubs; steht als einzige Ganzzahl im Abschnitt.
var zustandswert: int = 0

var _schluessel: StringName
var _version: int
var _fehler: int = 0


## [param schluessel_] ist die Stelle der Systemordnung, [param version_] die Abschnittsversion.
func _init(schluessel_: StringName, version_: int = 1) -> void:
	_schluessel = schluessel_
	_version = version_


## Stellt den Wert ein, den [method fehlerzaehler] liefert (ADR-0008 §4, "erwartet_fehler").
func fehler_setzen(anzahl: int) -> void:
	_fehler = anzahl


func schluessel() -> StringName:
	return _schluessel


func version() -> int:
	return _version


func fehlerzaehler() -> int:
	return _fehler


func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(zustandswert)


func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ > _version:
		return false
	var gelesen: int = leser.ganzzahl()
	if not leser.ok() or not leser.am_ende():
		return false
	zustandswert = gelesen
	return true


func kopieren() -> Fachsystem:
	var kopie: TestSystemBasis = TestSystemBasis.new(_schluessel, _version)
	kopie.zustandswert = zustandswert
	kopie._fehler = _fehler
	return kopie


func ereignisarten() -> Array[StringName]:
	return []


func kommandoarten() -> Array[StringName]:
	return []


func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = true
	return ergebnis


func kommando_anwenden(_kommando: Kommando) -> Wirkung:
	return Wirkung.new()


func ereignis_behandeln(_ereignis: Ereignis) -> void:
	return
