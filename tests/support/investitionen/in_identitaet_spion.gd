## Stellt für Investitionen die Lesesicht von Reederei-Identität bereit (Story investitionen/006): ein Fachsystem mit dem
## Schlüssel `identitaet`, das einen festen Heimathafen meldet. Ohne Hafen (0) liefert es keine Sicht.
extends Fachsystem

var _hafen: int = 0


func _init(hafen: int) -> void:
	_hafen = hafen


func schluessel() -> StringName:
	return &"identitaet"


func version() -> int:
	return 1


func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
	sicht.heimathafen = _hafen
	return sicht


func abschnitt_schreiben(_schreiber: AbschnittSchreiber) -> void:
	return


func abschnitt_lesen(_leser: AbschnittLeser, _version: int) -> bool:
	return true


func kopieren() -> Fachsystem:
	return get_script().new(_hafen) as Fachsystem


func ereignisarten() -> Array[StringName]:
	return []


func kommandoarten() -> Array[StringName]:
	return []


func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	return PruefErgebnis.new()


func kommando_anwenden(_kommando: Kommando) -> Wirkung:
	return Wirkung.new()


func ereignis_behandeln(_ereignis: Ereignis) -> void:
	return
