## `FN-Double` des Nachweises (Story nachweis/002): Lesesicht von Fracht und Nachfrage mit `bestand_wartend` je Verlauf
## und Besitzer am Fensterende. Die echte [FrachtLesesicht] hat diese Summe nicht; der Nachweis addiert sie später
## aus ihren Häfen. Das Double liefert die fertige Zahl. Per `preload` laden; kein `class_name`.
##
## Abweichung von der echten Sicht: [method FrachtLesesicht.wartend_besitzer] liest je Hafen und Besitzer; `bestand_wartend(besitzer)` ist die Leseform des Nachweises (Summe über alle Häfen), die der echte Nachweis selbst bildet.
extends Lesesicht

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")

# Gemeinsame Daten aller Ansichten: Verlauf -> Besitzer -> wartende TEU.
var _daten: Dictionary = {}
var _verlauf: int = Nw1.VERLAUF_HAUPT


## Ansicht auf einen Verlauf; teilt die Daten mit dem Double.
func ansicht(verlauf: int) -> Lesesicht:
	var a: Lesesicht = (get_script() as GDScript).new()
	a.set("_daten", _daten)
	a.set("_verlauf", verlauf)
	return a


## Stellt die wartenden TEU des Besitzers im Verlauf ein.
func bestand_setzen(verlauf: int, besitzer: int, teu: int) -> void:
	if not _daten.has(verlauf):
		_daten[verlauf] = {}
	(_daten[verlauf] as Dictionary)[besitzer] = teu


## Wartende TEU des Besitzers im Verlauf der Ansicht; 0, wenn nichts eingestellt ist.
func bestand_wartend(besitzer: int) -> int:
	return (_daten.get(_verlauf, {}) as Dictionary).get(besitzer, 0)
