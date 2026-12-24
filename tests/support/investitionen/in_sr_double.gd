## `SR-Double` von Investitionen und Netzstile (Story investitionen/004): ersetzt Schiffe und Reisen für Prüfung und
## Wirkung von `schiff_anlegen`. Der Prüfgrund ist einstellbar (Standard `ok`), die Wirkung ist leer; beide
## Aufrufe stehen mit Argumenten im gemeinsamen Aufrufprotokoll. Alle anderen Rückrufe tun nichts.
extends SchiffeApi

## Grund der Prüfung; `ok` lässt zu, jeder andere lehnt mit diesem Grund ab (zum Beispiel `flotte_max`).
var pruefgrund: StringName = &"ok"
## Protokoll, in das dieses Double schreibt.
var protokoll: RefCounted = null


## [param protokoll_] ist das gemeinsame Aufrufprotokoll.
func _init(protokoll_: RefCounted) -> void:
	protokoll = protokoll_


func kai_zugewiesen(_schiff: int) -> void:
	return


func takt_geaendert(_linie: int) -> void:
	return


func linie_aufgeloest(_linie: int) -> void:
	return


func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
	protokoll.eintragen(&"schiff_anlegen_pruefen", [besitzer, hafen, klasse])
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = pruefgrund == &"ok"
	e.grund = &"" if e.angenommen else pruefgrund
	return e


func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void:
	protokoll.eintragen(&"schiff_anlegen", [quelle, besitzer, hafen, klasse])


func startzuteilung_setzen(besitzer: int, linie: int, soll: int, posten: Posten = null) -> void:
	var argumente: Array = [besitzer, linie, soll]
	# Der Posten der Startladung steht nur im Protokoll, wenn es ihn gibt.
	if posten != null:
		argumente.append(posten)
	protokoll.eintragen(&"startzuteilung_setzen", argumente)
