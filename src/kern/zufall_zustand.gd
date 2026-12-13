## Zufallszustand des Kerns: letzter Ziehungsindex je (Quelle, Ereignisart)
## (GDD Regel 9, Story 004).
##
## Baut auf der reinen Funktion [method Zufall.zufall_wert] auf und prüft, dass der Index je
## (Quelle, Ereignisart) streng steigt; das gilt auch im Spielerbetrieb. Der letzte Index
## beginnt bei −1, 0 ist also ein gültiger erster Index. Ein Verstoß liefert trotzdem den Wert
## der Funktion, erhöht den Fehlerzähler und lässt den letzten Index unverändert.
##
## Die Einträge liegen in drei gleich langen Feldern, aufsteigend nach (Quelle, Ereignisart)
## geordnet und über binäre Suche gefunden: Es gibt keine Durchläufe über ein `Dictionary`,
## und die Reihenfolge hängt nicht davon ab, in welcher Folge Schlüssel entstanden.
## Der Zustand gehört einem Verlauf; ein Fork braucht seine eigene Instanz.
class_name ZufallZustand
extends RefCounted

## Letzter Index, solange (Quelle, Ereignisart) noch nie gezogen hat.
const KEIN_INDEX: int = -1

var _quellen: PackedInt64Array = PackedInt64Array()
var _arten: PackedInt64Array = PackedInt64Array()
var _letzte: PackedInt64Array = PackedInt64Array()


## Zieht den Zufallswert für (`quelle`, `ereignisart`, `index`) mit `welt_seed`.
## Der Wert ist immer [method Zufall.zufall_wert] des maskierten Index.
## Fehlerzähler `fehler` steigt je Verstoß um 1:
## - `index` liegt außerhalb von 0 bis 2^32−1: Bereichsfehler, der Index wird maskiert.
## - der (maskierte) Index ist nicht größer als der letzte Index: Indexverstoß.
## Beide Fälle zählen getrennt, ein Aufruf kann also E um 2 erhöhen. Bei jedem Verstoß
## bleibt der letzte Index unverändert; sonst wird er `index`.
func ziehen(welt_seed: int, quelle: int, ereignisart: int, index: int, fehler: Fehlerzaehler) -> int:
	var q: int = quelle & Zufall.MASKE_32
	var a: int = ereignisart & Zufall.MASKE_32
	var i: int = index & Zufall.MASKE_32
	var gueltig: bool = true
	if i != index:
		fehler.erhoehen()
		gueltig = false
	var position: int = _position(q, a)
	var vorhanden: bool = _ist_eintrag(position, q, a)
	var letzter: int = _letzte[position] if vorhanden else KEIN_INDEX
	if i <= letzter:
		fehler.erhoehen()
		gueltig = false
	if gueltig:
		if vorhanden:
			_letzte[position] = i
		else:
			_quellen.insert(position, q)
			_arten.insert(position, a)
			_letzte.insert(position, i)
	return Zufall.zufall_wert(welt_seed, q, a, i)


## Letzter gezogener Index von (`quelle`, `ereignisart`); −1 ohne bisherige Ziehung.
func letzter_index(quelle: int, ereignisart: int) -> int:
	var q: int = quelle & Zufall.MASKE_32
	var a: int = ereignisart & Zufall.MASKE_32
	var position: int = _position(q, a)
	if _ist_eintrag(position, q, a):
		return _letzte[position]
	return KEIN_INDEX


## Schreibt den Zustand in `schreiber`: erst die Anzahl der Einträge, dann je Eintrag
## Quelle, Ereignisart und letzter Index, aufsteigend nach Quelle, dann Ereignisart.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(_letzte.size())
	for k: int in range(_letzte.size()):
		schreiber.ganzzahl(_quellen[k])
		schreiber.ganzzahl(_arten[k])
		schreiber.ganzzahl(_letzte[k])


# Erste Position, deren Schlüssel nicht kleiner als (q, a) ist.
func _position(q: int, a: int) -> int:
	var unten: int = 0
	var oben: int = _letzte.size()
	while unten < oben:
		var mitte: int = (unten + oben) >> 1
		if _quellen[mitte] < q or (_quellen[mitte] == q and _arten[mitte] < a):
			unten = mitte + 1
		else:
			oben = mitte
	return unten


func _ist_eintrag(position: int, q: int, a: int) -> bool:
	return position < _letzte.size() and _quellen[position] == q and _arten[position] == a


## Unabhängige Kopie der letzten Indizes (Fork, Story 026).
func duplizieren() -> ZufallZustand:
	var kopie: ZufallZustand = ZufallZustand.new()
	kopie._quellen = _quellen.duplicate()
	kopie._arten = _arten.duplicate()
	kopie._letzte = _letzte.duplicate()
	return kopie
