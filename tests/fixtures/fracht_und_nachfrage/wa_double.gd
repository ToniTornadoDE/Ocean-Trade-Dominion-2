## `WA-Double`: Ersatz für Wirtschaft und Abrechnung in den Logic-ACs von Fracht und Nachfrage (Fracht
## Story 005, GDD "Doubles"). Protokolliert jeden Aufruf `fracht_abgeliefert(besitzer, herkunft, ziel,
## menge)`; alle anderen Aufrufe tun nichts (Käufe werden abgelehnt, Erlös ist 0 oder [member erloes]).
class_name WaDouble
extends WirtschaftApi

## Eine Ablieferung: Besitzer, Herkunft, Ziel, Menge.
class Ablieferung extends RefCounted:
	var besitzer: int = 0
	var herkunft: int = 0
	var ziel: int = 0
	var menge: int = 0

	static func neu(besitzer_: int, herkunft_: int, ziel_: int, menge_: int) -> Ablieferung:
		var a: Ablieferung = Ablieferung.new()
		a.besitzer = besitzer_
		a.herkunft = herkunft_
		a.ziel = ziel_
		a.menge = menge_
		return a

## Alle Aufrufe von `fracht_abgeliefert` in Reihenfolge.
var abgeliefert: Array[Ablieferung] = []
## Erlös, den `fracht_abgeliefert` zurückgibt.
var erloes: int = 0


func kauf_pruefen(_besitzer: int, _betrag: int) -> bool:
	return false


func kauf_buchen(_besitzer: int, _betrag: int, _art: int, _klasse: int) -> bool:
	return false


func erloes_je_teu(_herkunft: int, _ziel: int) -> int:
	return 0


func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int:
	abgeliefert.append(Ablieferung.neu(besitzer, herkunft, ziel, menge))
	return erloes


## Summe der abgelieferten TEU von `besitzer`.
func summe_teu(besitzer: int) -> int:
	var s: int = 0
	for a: Ablieferung in abgeliefert:
		if a.besitzer == besitzer:
			s += a.menge
	return s
