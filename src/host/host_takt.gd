## Takt der Hauptschleife nach offener Arbeit (ADR-0003 §5).
##
## Mit offener Arbeit gilt `max_fps = 0`: jede Iteration bekommt eine Scheibe. Ohne offene Arbeit gilt
## Leerlauf: `max_fps = leerlauf_takt_fps` (Startwert 0, kein Deckel). Leerlauf gilt nur, wenn
## `arbeit_offen` falsch ist. Die Engine-Schnittstelle liegt hinter [HostTakt.MaxFps]; der Test setzt
## einen Fake ein und läuft ohne `Engine`.
class_name HostTakt
extends RefCounted


## Schnittstelle zu `max_fps`. Die Grundklasse ist ein Speicher ohne Wirkung auf die Engine (Fake).
class MaxFps extends RefCounted:
	var _fps: int = 0

	## Setzt die Obergrenze der Bilder je Sekunde; 0 heißt kein Deckel.
	func setzen(fps: int) -> void:
		_fps = fps

	## Zuletzt gesetzte Obergrenze.
	func lesen() -> int:
		return _fps


## Schnittstelle zur echten Engine ([member Engine.max_fps]).
class EngineMaxFps extends MaxFps:
	func setzen(fps: int) -> void:
		Engine.max_fps = fps

	func lesen() -> int:
		return Engine.max_fps


var _leerlauf_fps: int
var _schnittstelle: MaxFps
## Zuletzt gesetzter Wert; -1 vor dem ersten Setzen.
var _gesetzt: int = -1


## [param leerlauf_takt_fps] kommt aus der Klasse-B-Datei ([HostWerte]). [param schnittstelle] ersetzt
## die Engine (Tests); `null` gilt [HostTakt.EngineMaxFps].
func _init(leerlauf_takt_fps: int, schnittstelle: MaxFps = null) -> void:
	_leerlauf_fps = maxi(leerlauf_takt_fps, 0)
	_schnittstelle = schnittstelle if schnittstelle != null else EngineMaxFps.new()


## Obergrenze für den Zustand: 0 bei offener Arbeit, sonst `leerlauf_takt_fps`.
func ziel_fps(arbeit_offen: bool) -> int:
	return 0 if arbeit_offen else _leerlauf_fps


## Setzt `max_fps` für [param arbeit_offen] und liefert den Wert. Schreibt nur bei Änderung.
func anwenden(arbeit_offen: bool) -> int:
	var ziel: int = ziel_fps(arbeit_offen)
	if ziel != _gesetzt:
		_schnittstelle.setzen(ziel)
		_gesetzt = ziel
	return ziel
