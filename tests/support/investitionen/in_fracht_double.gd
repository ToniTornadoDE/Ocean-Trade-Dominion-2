## Fracht-Double für den Startzustand von Investitionen (Story investitionen/018): protokolliert `startladung` und liefert
## je Aufruf mit Menge einen eigenen Posten. Alle anderen Aufrufe der [FrachtApi] tun nichts.
extends "res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd"

const AufrufprotokollKlasse := preload("res://tests/support/investitionen/in_aufrufprotokoll.gd")

var protokoll: AufrufprotokollKlasse = null
## Die gelieferten Posten in der Reihenfolge der Aufrufe.
var posten: Array[Posten] = []


func _init(protokoll_: AufrufprotokollKlasse) -> void:
	protokoll = protokoll_


func startladung(besitzer: int, hafen: int, ziel: int, menge: int) -> Posten:
	protokoll.eintragen(&"startladung", [besitzer, hafen, ziel, menge])
	var p: Posten = Posten.neu(besitzer, menge, ziel)
	posten.append(p)
	return p
