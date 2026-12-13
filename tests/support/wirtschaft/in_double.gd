## `IN-Double`: echtes Testkommando des Kerns (Stelle `investitionen`), kein zweites
## Wirtschafts-Kommando (Story 007). In der Prüfung ruft es [member pruefer] (später
## `kauf_pruefen`), in der Wirkung [member buchen] (später `kauf_buchen`) und protokolliert die
## Antworten. Keine Fachlogik.
class_name InDouble
extends TestSystemBasis

## Kommandoart des Doubles.
const ART: StringName = &"test_kauf"

## Prüfung: (kommando: Kommando) -> bool. Ohne Callable gilt "angenommen".
var pruefer: Callable = Callable()
## Wirkung: (kommando: Kommando) -> int (Betrag). Ohne Callable gilt 0.
var buchen: Callable = Callable()
## Antworten in Reihenfolge: `phase` (&"pruefen" oder &"anwenden"), `antwort`.
var antworten: Array[Dictionary] = []


## [param version_] ist die Modulversion des Doubles.
func _init(version_: int = 1) -> void:
	super._init(&"investitionen", version_)


## Die Kommandoart [constant ART].
func kommandoarten() -> Array[StringName]:
	return [ART]


## Ruft [member pruefer] und protokolliert die Antwort.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	var ok: bool = true
	if pruefer.is_valid():
		ok = pruefer.call(kommando)
	ergebnis.angenommen = ok
	antworten.append({&"phase": &"pruefen", &"antwort": ok})
	return ergebnis


## Ruft [member buchen] und protokolliert den Betrag.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	var wirkung: Wirkung = Wirkung.new()
	var betrag: int = 0
	if buchen.is_valid():
		betrag = buchen.call(kommando)
	wirkung.betrag = betrag
	antworten.append({&"phase": &"anwenden", &"antwort": betrag})
	return wirkung
