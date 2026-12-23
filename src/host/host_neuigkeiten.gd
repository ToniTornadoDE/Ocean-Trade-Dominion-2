## „Was ist neu“ nach einem Update (einstieg/022; GDD Einstieg Regel 14, AC-26 bis AC-29).
##
## Legt je Laden einmal fest, welche Versionen anstehen, und öffnet sie beim ersten Eintritt in Ruhe über der
## [Oberflaeche]. Die Version wird vor dem Öffnen gemerkt; gelingt das nicht, öffnet nichts von selbst. Solange etwas
## ansteht, beginnt kein Teil der Führung ([member HostTeil2Quellen.neuigkeiten_stehen_an]).
class_name HostNeuigkeiten
extends Node

var _neuigkeiten: Neuigkeiten
var _einstieg: Einstieg
var _oberflaeche: Oberflaeche
var _geraete: Callable
var _beginn: HostBeginn
var _festgelegt: bool = false
var _anstehend: Array[Neuigkeiten.Version] = []


## [param geraete] ist `func() -> GeraeteEinstellungen` (`null`, solange sie fehlen); [param beginn] wartet auf die Ruhe.
func _init(neuigkeiten: Neuigkeiten, einstieg: Einstieg, oberflaeche: Oberflaeche, geraete: Callable,
		beginn: HostBeginn) -> void:
	name = "Neuigkeiten"
	_neuigkeiten = neuigkeiten
	_einstieg = einstieg
	_oberflaeche = oberflaeche
	_geraete = geraete
	_beginn = beginn


## `true`, solange „Was ist neu“ noch öffnen soll.
func steht_an() -> bool:
	_festlegen()
	return not _anstehend.is_empty()


func _process(_delta: float) -> void:
	if not _beginn.darf(steht_an()):
		return
	var versionen: Array[Neuigkeiten.Version] = _anstehend
	_anstehend = []
	if (_geraete.call() as GeraeteEinstellungen).neu_gesehen_merken(_neuigkeiten.aktuelle()):
		_oberflaeche.neuigkeiten_oeffnen(versionen)


# Einmal je Laden, sobald Ladeergebnis und Geräte-Speicher da sind (Tabelle in Regel 14).
func _festlegen() -> void:
	if _festgelegt or _einstieg.wahl() == null or _geraete.call() == null:
		return
	_festgelegt = true
	var geraete: GeraeteEinstellungen = _geraete.call()
	match _einstieg.wahl().code:
		&"L1":
			if _einstieg.fortschritt.teil1_fertig():
				_anstehend = _neuigkeiten.seit(geraete.neu_gesehen())
			else:
				geraete.neu_gesehen_merken(_neuigkeiten.aktuelle())
		&"L2", &"L3":
			geraete.neu_gesehen_merken(_neuigkeiten.aktuelle())
