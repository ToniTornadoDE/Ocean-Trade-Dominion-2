## `EG-Double` von Investitionen und Netzstile (Story investitionen/004): ersetzt Engpass und Grundsätze für Prüfung
## und Wirkung von `kais_setzen`. Der Prüfgrund ist einstellbar (Standard `ok`), die Wirkung ist leer; beide Aufrufe
## stehen im gemeinsamen Aufrufprotokoll. Die Kaizahl je Hafen ist [member kais] (Standard 1), weil `kai_kaufen`
## die aktuelle Zahl braucht. Die Kai-Anfragen von Schiffe und Reisen beantwortet es mit `AM_KAI`.
extends EngpassApi

## Grund der Prüfung; `ok` lässt zu.
var pruefgrund: StringName = &"ok"
## Aktuelle Kaizahl je Hafen; fehlt ein Hafen, gilt 1.
var kais: Dictionary[int, int] = {}
## Protokoll, in das dieses Double schreibt.
var protokoll: RefCounted = null


## [param protokoll_] ist das gemeinsame Aufrufprotokoll.
func _init(protokoll_: RefCounted) -> void:
	protokoll = protokoll_


## Aktuelle Kaizahl am Hafen [param hafen] (Standard 1).
func kais_von(hafen: int) -> int:
	return kais.get(hafen, 1)


## Zuwachs `zahl − aktuell` für `kai_kaufen` (Story 009): [method kais_von] des Hafens, unabhängig vom Besitzer.
func kais_setzen_zuwachs(besitzer: int, hafen: int, zahl: int) -> int:
	protokoll.eintragen(&"kais_setzen_zuwachs", [besitzer, hafen, zahl])
	return zahl - kais_von(hafen)


func kai_anfragen(_schiff: int, _hafen: int) -> Antwort:
	return Antwort.AM_KAI


func kai_freigeben(_schiff: int, _hafen: int) -> void:
	return


func kai_verlassen(_schiff: int, _hafen: int) -> void:
	return


func kais_setzen_pruefen(besitzer: int, hafen: int, zahl: int) -> PruefErgebnis:
	protokoll.eintragen(&"kais_setzen_pruefen", [besitzer, hafen, zahl])
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = pruefgrund == &"ok"
	e.grund = &"" if e.angenommen else pruefgrund
	return e


## Leere Wirkung: protokolliert nur; die Kaizahl in [member kais] ändert sich nicht.
func kais_setzen(besitzer: int, hafen: int, zahl: int) -> void:
	protokoll.eintragen(&"kais_setzen", [besitzer, hafen, zahl])


func lade_regeln(_besitzer: int, _hafen: int) -> LadeRegeln:
	return LadeRegeln.new()


func wert_ersatz(_herkunft: int, _ziel: int) -> int:
	return 0
