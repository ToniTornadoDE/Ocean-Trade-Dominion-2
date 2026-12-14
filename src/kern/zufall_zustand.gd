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


## Der Zustand als flache Liste der Tripel [code][quelle, ereignisart, letzter_index, ...][/code], aufsteigend
## nach (Quelle, Ereignisart). Gegenstück zu [method aus_liste]; Form im Abschnitt `kern` (Story 054, AC-B13).
func als_liste() -> Array:
	var liste: Array = []
	for k: int in range(_letzte.size()):
		liste.append(_quellen[k])
		liste.append(_arten[k])
		liste.append(_letzte[k])
	return liste


## Liest die Liste aus [method als_liste]. Gibt null zurück, wenn sie beschädigt ist: Länge kein Vielfaches von 3,
## ein Wert kein [int] oder außerhalb von 0 bis 2^32−1, oder die Tripel nicht streng aufsteigend nach
## (Quelle, Ereignisart).
static func aus_liste(liste: Array) -> ZufallZustand:
	if liste.size() % 3 != 0:
		return null
	var zustand: ZufallZustand = ZufallZustand.new()
	for k: int in range(0, liste.size(), 3):
		for j: int in 3:
			var wert: Variant = liste[k + j]
			if not wert is int or (wert as int) < 0 or (wert as int) > Zufall.MASKE_32:
				return null
		var q: int = liste[k]
		var a: int = liste[k + 1]
		var n: int = zustand._letzte.size()
		if n > 0 and (zustand._quellen[n - 1] > q or (zustand._quellen[n - 1] == q and zustand._arten[n - 1] >= a)):
			return null
		zustand._quellen.append(q)
		zustand._arten.append(a)
		zustand._letzte.append(liste[k + 2])
	return zustand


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
