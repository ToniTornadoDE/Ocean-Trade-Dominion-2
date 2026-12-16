## Double der [SchiffeApi] für Tests, die Engpass im echten Kern starten (engpass/037): Engpass holt die API in
## `apis_verdrahten`, der Test meldet sie an. Alle Rückrufe tun nichts, Prüfungen lassen zu.
extends SchiffeApi


func kai_zugewiesen(_schiff: int) -> void:
	return


func takt_geaendert(_linie: int) -> void:
	return


func linie_aufgeloest(_linie: int) -> void:
	return


func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
	return
