## Fake der [LiniennetzApi] für die Schiffe-Tests: alle Aufrufe tun nichts.
extends LiniennetzApi


func abfahrt_reservieren(_linie: int, _richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
	var r: Reservierung = Reservierung.new()
	r.t_abfahrt = t_bereit
	return r


func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
	return


func abfahrten_neu(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
	var leer: Array[int] = []
	return leer


func abfahrt_storniert(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
	var leer: Array[int] = []
	return leer


func linie_anlegen_pruefen(_besitzer: int, _haefen: Array[int], _stufe: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func linie_anlegen(_quelle: int, _besitzer: int, _haefen: Array[int], _stufe: int, _t_jetzt: int) -> void:
	return


func linie_aufloesen_pruefen(_linie: int, _besitzer: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func linie_aufloesen(_linie: int) -> void:
	return
