## `FAKE_19` (GDD Entscheidungs-Oberfläche AC-42): Double des Einstiegs (System 19). Es meldet einen stehenden Schritt und
## ruft „Hervorheben“ und „Brennpunkt-Sheet öffnen“ an der [Oberflaeche], wie es der Einstieg nach seinem GDD (Interactions,
## Zeile Entscheidungs-Oberfläche) tut.
class_name EoFake19
extends RefCounted

var _oberflaeche: Oberflaeche = null


func _init(oberflaeche: Oberflaeche) -> void:
	_oberflaeche = oberflaeche


## Meldet, dass ein Schritt steht ([param steht]) oder endet.
func schritt_melden(steht: bool) -> void:
	_oberflaeche.einstieg_schritt(steht)


## Ruft „Hervorheben“ für [param ziel].
func hervorheben(ziel: StringName) -> void:
	_oberflaeche.hervorheben(ziel)


## Ruft „Brennpunkt-Sheet öffnen“ für [param kennung].
func brennpunkt_sheet_oeffnen(kennung: int) -> void:
	_oberflaeche.brennpunkt_sheet_oeffnen(kennung)
