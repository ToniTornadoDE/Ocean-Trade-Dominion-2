## Wirtschaft-Double für `erloes_je_teu` (Engpass Story 004, GDD "Testvoraussetzungen"). Das
## `WA-Double` von Fracht protokolliert nur `fracht_abgeliefert` und deckt `erloes_je_teu` nicht ab.
##
## `erloes_je_teu(herkunft, ziel) = erloes_grund + erloes_je_sm * sm`, mit `sm` aus den Distanzen
## `W1` (symmetrisch). Fehlendes Paar, gleicher Hafen oder unbekannter Hafen liefern 0, wie das
## `WeltdatenW1` von Fracht. Alle anderen Aufrufe tun nichts; Käufe werden abgelehnt.
class_name WaErloesDouble
extends WirtschaftApi

## Erlösgrundbetrag je TEU.
var erloes_grund: int = 0
## Erlös je TEU und Seemeile.
var erloes_je_sm: int = 0

# Vector2i(kleinerer Hafen, größerer Hafen) -> sm.
var _distanzen: Dictionary[Vector2i, int] = {}


## Baut das Double. [param distanzen] als [a, b, sm]; Standard sind die Distanzen `W1` der Schiffe.
func _init(grund: int = 0, je_sm: int = 0, distanzen: Array[Array] = SchiffeFixture.W1) -> void:
	erloes_grund = grund
	erloes_je_sm = je_sm
	for d: Array in distanzen:
		var a: int = d[0]
		var b: int = d[1]
		_distanzen[Vector2i(mini(a, b), maxi(a, b))] = d[2]


## Distanz in sm; 0 bei fehlendem Paar oder gleichem Hafen.
func distanz(herkunft: int, ziel: int) -> int:
	return _distanzen.get(Vector2i(mini(herkunft, ziel), maxi(herkunft, ziel)), 0)


func kauf_pruefen(_besitzer: int, _betrag: int) -> bool:
	return false


func kauf_buchen(_besitzer: int, _betrag: int, _art: int, _klasse: int) -> bool:
	return false


func erloes_je_teu(herkunft: int, ziel: int) -> int:
	var sm: int = distanz(herkunft, ziel)
	if sm == 0:
		return 0
	return erloes_grund + erloes_je_sm * sm


func fracht_abgeliefert(_besitzer: int, _herkunft: int, _ziel: int, _menge: int) -> int:
	return 0
