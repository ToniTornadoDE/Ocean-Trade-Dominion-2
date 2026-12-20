## `LT-Double` des Nachweises (Story nachweis/002): Lesesicht des Liniennetzes mit Umlauf, Bahn und dem Zustand
## Aufgelöst je Linie und Verlauf. Beim Anlegen trägt es Linie A und B aus NW-1 ein. Per `preload` laden; kein
## `class_name`.
##
## Abweichung von der echten Sicht: [LiniennetzLesesicht] liefert `linie(quelle)` als LinienSicht, den Umlauf liefert die UmlaufQuelle. `umlauf_s`, `bahn` und `aufgeloest` sind Leseformen des Nachweises, die der echte Nachweis selbst bildet.
extends Lesesicht

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")

# Gemeinsame Daten: Verlauf -> Linie -> {"umlauf_s": int, "bahn": Array[int], "aufgeloest": bool}.
var _daten: Dictionary = {}
var _verlauf: int = Nw1.VERLAUF_HAUPT


## Ansicht auf einen Verlauf; teilt die Daten mit dem Double.
func ansicht(verlauf: int) -> Lesesicht:
	var a: Lesesicht = (get_script() as GDScript).new()
	a.set("_daten", _daten)
	a.set("_verlauf", verlauf)
	return a


## Trägt die Linien A und B aus NW-1 für den Verlauf ein.
func nw1_eintragen(verlauf: int) -> void:
	for linie: int in [Nw1.LINIE_A, Nw1.LINIE_B]:
		linie_setzen(verlauf, linie, Nw1.umlauf_s(linie), Nw1.bahn(linie), false)


## Stellt Umlauf, Bahn und Aufgelöst einer Linie im Verlauf ein.
func linie_setzen(verlauf: int, linie: int, umlauf_s_: int, bahn_: Array[int], aufgeloest_: bool) -> void:
	if not _daten.has(verlauf):
		_daten[verlauf] = {}
	(_daten[verlauf] as Dictionary)[linie] = {"umlauf_s": umlauf_s_, "bahn": bahn_.duplicate(), "aufgeloest": aufgeloest_}


## Löst die Linie im Verlauf auf (oder nimmt es zurück).
func aufgeloest_setzen(verlauf: int, linie: int, aufgeloest_: bool) -> void:
	if (_daten.get(verlauf, {}) as Dictionary).has(linie):
		((_daten[verlauf] as Dictionary)[linie] as Dictionary)["aufgeloest"] = aufgeloest_


## Ob der Verlauf der Ansicht die Linie kennt.
func hat(linie: int) -> bool:
	return (_daten.get(_verlauf, {}) as Dictionary).has(linie)


## Umlauf der Linie in Sekunden; 0 für eine unbekannte Linie.
func umlauf_s(linie: int) -> int:
	return _feld(linie, "umlauf_s", 0)


## Bahn (Häfen in Folge) der Linie als Kopie; leer für eine unbekannte Linie.
func bahn(linie: int) -> Array[int]:
	var b: Array[int] = []
	b.assign(_feld(linie, "bahn", [] as Array[int]))
	return b


## Ob die Linie aufgelöst ist; false für eine unbekannte Linie.
func aufgeloest(linie: int) -> bool:
	return _feld(linie, "aufgeloest", false)


func _feld(linie: int, name: String, vorgabe: Variant) -> Variant:
	var je_verlauf: Dictionary = _daten.get(_verlauf, {})
	if not je_verlauf.has(linie):
		return vorgabe
	return (je_verlauf[linie] as Dictionary)[name]
