## Kommando-Port der Oberfläche, der bei jedem Aufruf den aktuellen [KommandoDienst] des Kerns nimmt.
##
## Der Kern baut seine Maschine bei Gründung, Laden und Ersetzen neu und legt dabei einen neuen Dienst an
## ([method Kern.kommando_dienst]). Wer den Dienst beim Start festhält, sendet danach an einen verwaisten Dienst,
## dessen Journal-Antwort nie kommt. Dieser Verweis holt den Dienst je Aufruf und reicht dessen Signal
## `kommando_entschieden` weiter (EO-Story 023, Einhängen).
class_name HostKommandoVerweis
extends KommandoPort

## Endgültige Antwort des Journals des jeweils aktuellen Dienstes.
signal kommando_entschieden(ergebnis: PruefErgebnis)

var _dienst_holen: Callable
var _verbunden: KommandoDienst = null


## [param dienst_holen] liefert den aktuellen Dienst (`func() -> KommandoDienst`), etwa `kern.kommando_dienst`.
func _init(dienst_holen: Callable) -> void:
	_dienst_holen = dienst_holen


## Prüft am aktuellen Dienst; ohne Dienst ein Ergebnis mit Grund `kein_dienst`.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var d: KommandoDienst = _dienst()
	return d.kommando_pruefen(kommando) if d != null else _ohne_dienst()


## Sendet an den aktuellen Dienst; ohne Dienst ein Ergebnis mit Grund `kein_dienst`.
func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	var d: KommandoDienst = _dienst()
	return d.kommando_senden(kommando) if d != null else _ohne_dienst()


func _dienst() -> KommandoDienst:
	var d: KommandoDienst = _dienst_holen.call() as KommandoDienst if _dienst_holen.is_valid() else null
	if d != _verbunden:
		if _verbunden != null and _verbunden.kommando_entschieden.is_connected(_weiter):
			_verbunden.kommando_entschieden.disconnect(_weiter)
		_verbunden = d
		if d != null:
			d.kommando_entschieden.connect(_weiter)
	return d


func _weiter(ergebnis: PruefErgebnis) -> void:
	kommando_entschieden.emit(ergebnis)


func _ohne_dienst() -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	e.grund = &"kein_dienst"
	return e
