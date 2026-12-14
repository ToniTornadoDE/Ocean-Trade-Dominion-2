## Fake der [SchiffeApi] für die Liniennetz-Tests: zeichnet die Meldungen von Liniennetz auf
## (`linie_aufgeloest`, `takt_geaendert`) und die Reihenfolge in einem geteilten Protokoll; alle
## anderen Aufrufe tun nichts.
extends SchiffeApi

## Gemeldete `quelle`-Werte von `linie_aufgeloest`, in Reihenfolge.
var aufgeloest: Array[int] = []
## Gemeldete `quelle`-Werte von `takt_geaendert`, in Reihenfolge.
var takt_gemeldet: Array[int] = []
## Geteiltes Protokoll der Empfänger (`&"schiffe"` je Meldung `linie_aufgeloest`); optional.
var protokoll: Array[StringName] = []


func kai_zugewiesen(_schiff: int) -> void:
	return


func takt_geaendert(linie: int) -> void:
	takt_gemeldet.append(linie)


func linie_aufgeloest(linie: int) -> void:
	aufgeloest.append(linie)
	protokoll.append(&"schiffe")


func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
	return
