## `SR-Double` des Nachweises (Story nachweis/002): Lesesicht von Schiffe und Reisen mit `n_c` je Klasse im Hauptverlauf
## und dem Zähler `wartezeit_kai_s` (GDD Schiffe und Reisen Regel 20). Die Signatur von [method wartezeit_kai_s] gleicht
## [SchiffeLesesicht] (nur der Besitzer; die Sekunde ist die der Sicht). Per `preload` laden; kein `class_name`.
##
## Abweichung von der echten Sicht: [method SchiffeLesesicht.flotte] liefert die Flotte als Dictionary; `n_c(besitzer, klasse)` ist die Leseform des Nachweises, die der echte Nachweis selbst bildet.
extends Lesesicht

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")

# Gemeinsame Daten: "flotte": Verlauf -> Besitzer -> Klasse -> n_c; "wartezeit": Verlauf -> Besitzer -> Sekunden.
var _daten: Dictionary = {"flotte": {}, "wartezeit": {}}
var _verlauf: int = Nw1.VERLAUF_HAUPT


## Ansicht auf einen Verlauf; teilt die Daten mit dem Double.
func ansicht(verlauf: int) -> Lesesicht:
	var a: Lesesicht = (get_script() as GDScript).new()
	a.set("_daten", _daten)
	a.set("_verlauf", verlauf)
	return a


## Stellt `n_c` (Schiffe der Klasse) für Besitzer und Verlauf ein.
func n_c_setzen(verlauf: int, besitzer: int, klasse: StringName, n: int) -> void:
	var f: Dictionary = _daten["flotte"]
	if not f.has(verlauf):
		f[verlauf] = {}
	if not (f[verlauf] as Dictionary).has(besitzer):
		(f[verlauf] as Dictionary)[besitzer] = {}
	((f[verlauf] as Dictionary)[besitzer] as Dictionary)[klasse] = n


## Stellt `wartezeit_kai_s` für Besitzer und Verlauf ein.
func wartezeit_setzen(verlauf: int, besitzer: int, sekunden: int) -> void:
	var w: Dictionary = _daten["wartezeit"]
	if not w.has(verlauf):
		w[verlauf] = {}
	(w[verlauf] as Dictionary)[besitzer] = sekunden


## `n_c`: Zahl der Schiffe der Klasse des Besitzers; 0 ohne Einstellung.
func n_c(besitzer: int, klasse: StringName) -> int:
	return flotte(besitzer).get(klasse, 0)


## Flotte des Besitzers: Klasse auf Zahl der Schiffe (neue Kopie), wie [method SchiffeLesesicht.flotte].
func flotte(besitzer: int) -> Dictionary:
	var je_verlauf: Dictionary = (_daten["flotte"] as Dictionary).get(_verlauf, {})
	return ((je_verlauf.get(besitzer, {}) as Dictionary)).duplicate()


## `wartezeit_kai_s` des Besitzers; 0 ohne Einstellung.
func wartezeit_kai_s(besitzer: int) -> int:
	return ((_daten["wartezeit"] as Dictionary).get(_verlauf, {}) as Dictionary).get(besitzer, 0)
