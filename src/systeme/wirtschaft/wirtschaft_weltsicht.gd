## Weltdaten-Sicht von Wirtschaft über einen [WeltLeser] (Befund B1, Story 027). Wirtschaft ruft
## `klassen`, `klasse_bekannt`, `kaufpreis`, `betriebskosten_tag` und `distanz`; der [WeltLeser]
## kennt
## `kaufpreis` und `klasse_bekannt` nicht unter diesem Namen. Die Sicht übersetzt nur und hält
## keinen Zustand.
class_name WirtschaftWeltsicht
extends RefCounted

var _welt: WeltLeser


## [param welt] ist der Leser der Weltdaten; er bleibt unverändert.
func _init(welt: WeltLeser) -> void:
	_welt = welt


## Kennungen der Schiffsklassen, aufsteigend.
func klassen() -> Array[int]:
	var liste: Array[int] = []
	for klasse: int in _welt.klassen():
		liste.append(klasse)
	return liste


## Wahr, wenn die Klasse in den Weltdaten steht.
func klasse_bekannt(klasse: int) -> bool:
	return _welt.hat_kennung(WeltLeser.ART_KLASSE, klasse)


## Kaufpreis der Klasse (Geld); 0 für eine unbekannte Klasse.
func kaufpreis(klasse: int) -> int:
	return _welt.feld(WeltLeser.ART_KLASSE, klasse, &"kaufpreis")


## Betriebskosten je Tag der Klasse (Geld); 0 für eine unbekannte Klasse.
func betriebskosten_tag(klasse: int) -> int:
	return _welt.betriebskosten_tag(klasse)


## Distanz in sm; 0 für ein unbekanntes Paar.
func distanz(herkunft: int, ziel: int) -> int:
	return _welt.distanz(herkunft, ziel)
