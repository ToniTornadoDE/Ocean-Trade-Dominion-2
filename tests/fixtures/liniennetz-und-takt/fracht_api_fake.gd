## Fake der [FrachtApi] für die Liniennetz-Tests: zeichnet die Meldungen von Liniennetz auf
## (`linie_angelegt`, `linie_aufgeloest`); alle anderen Aufrufe tun nichts.
extends FrachtApi

## Gemeldete `quelle`-Werte von `linie_angelegt`, in Reihenfolge.
var gemeldet: Array[int] = []
## Gemeldete `quelle`-Werte von `linie_aufgeloest`, in Reihenfolge.
var aufgeloest: Array[int] = []
## Zustand, gegen den beim Melden geprüft wird, ob die Linie schon steht (optional).
var zustand: LiniennetzZustand = null
## true, wenn die Linie bei der letzten Meldung `linie_angelegt` schon im [member zustand] stand.
var sah_linie: bool = false


func linie_angelegt(linie: int) -> void:
	gemeldet.append(linie)
	sah_linie = zustand != null and zustand.hat(linie)


func linie_aufgeloest(linie: int) -> void:
	aufgeloest.append(linie)


func ladung_holen(_hafen: int, _linie: int, _richtung: Linie.Richtung, _frei: int) -> Array[Posten]:
	var leer: Array[Posten] = []
	return leer


func ladung_abgeben(_hafen: int, _posten: Array[Posten]) -> void:
	return


func ladung_zurueck(_hafen: int, _posten: Array[Posten]) -> void:
	return


func linie_bedient(_linie: int, _bedient: bool) -> void:
	return


func nachfrage_faktor(_hafen: int, _faktor_pm: int, _dauer_s: int) -> bool:
	return false
