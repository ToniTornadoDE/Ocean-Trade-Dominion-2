## Ein Platzwahl-Lauf in Schritten über mehrere Bilder (Karte Regel 11; ADR-0007 §6; Story karte/006).
##
## Der Lauf rechnet die Häfen in der festen Reihenfolge von [method Platzwahl.reihenfolge], je Schritt ganze Häfen, bis die
## Summe der gemessenen Kosten das Budget erreicht; der Hafen, mit dem die Grenze erreicht ist, wird fertig gerechnet. Ein
## Hafen wird nie geteilt. Nach dem letzten Hafen setzt der Lauf die Ringstapel wie der Lauf am Stück. Darum gleicht das
## Ergebnis jeder Aufteilung dem von [method Platzwahl.lauf]. Die Zeit misst ein eingespeistes Messgerät
## (`func() -> int` in µs), damit Tests ohne Wanduhr laufen.
class_name PlatzwahlLauf
extends RefCounted

var _folge: Array[PlatzwahlHafen.Eingabe] = []
var _index: int = 0
var _ergebnis: Platzwahl = Platzwahl.new()
var _schritte: int = 0
# Plätze (Name, Frachtpunkte) der schon gerechneten Häfen; jeder folgende Hafen weicht ihnen aus (Story 017 AC-32).
var _belegt: Array[Rect2] = []


## Beginnt einen Lauf über [param haefen]; gerechnet wird erst mit [method schritt].
static func starten(haefen: Array[PlatzwahlHafen.Eingabe]) -> PlatzwahlLauf:
	var l: PlatzwahlLauf = PlatzwahlLauf.new()
	l._folge = Platzwahl.reihenfolge(haefen)
	return l


## Rechnet einen Schritt: Häfen in fester Reihenfolge, bis die gemessenen Kosten [param budget_us] erreichen (mindestens ein
## Hafen). [param messgeraet] ist `func() -> int` mit der Zeit in µs. Nach dem letzten Hafen setzt der Schritt die Ringstapel.
func schritt(w: KarteWerte, budget_us: int, messgeraet: Callable) -> void:
	if fertig():
		return
	_schritte += 1
	var summe: int = 0
	while _index < _folge.size():
		var vorher: int = messgeraet.call() as int
		var e: PlatzwahlHafen.Eingabe = _folge[_index]
		e.belegt_vorher = _belegt.duplicate()
		var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, w)
		_belegt.append_array(PlatzwahlHafen.belegte_plaetze(erg, e, w))
		_ergebnis.ergebnisse[e.kennung] = erg
		if erg.name_form == PlatzwahlHafen.NAME_GEKUERZT:
			_ergebnis.gekuerzt.append(e.kennung)
		_index += 1
		summe += maxi(0, (messgeraet.call() as int) - vorher)
		if summe >= budget_us:
			break
	if _index >= _folge.size():
		Platzwahl.ringe_setzen(_ergebnis, _folge, w)


## `true`, wenn alle Häfen gerechnet sind.
func fertig() -> bool:
	return _index >= _folge.size()


## Zahl der bisher gerechneten Schritte.
func schritte() -> int:
	return _schritte


## Ergebnis des Laufs; vollständig erst nach [method fertig].
func ergebnis() -> Platzwahl:
	return _ergebnis


## Eingaben des Laufs in seiner festen Reihenfolge (für die Zier, die nach allen Häfen wählt; Story 027).
func eingaben() -> Array[PlatzwahlHafen.Eingabe]:
	return _folge
