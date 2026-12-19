## Hauptszene des Presets "Messbau" (host/027; Entscheidung S20-A3, ADR-0003 §1). Sie leitet je nach
## Startparameter (`location.search`) in eine Messszene unter `src/host/messbau/` oder in den Host. Ohne
## Parameter läuft das Spiel wie im Spieler-Preset, nur mit dem Feature-Tag `messbau`.
## Gesetzt wird sie über `run/main_scene.messbau` in `project.godot`; im Spieler- und Testbau-Preset
## ist sie nicht die Hauptszene.
extends Node

## Der Host, das Spiel.
const HOST_SZENE: String = "res://src/host/host.tscn"
## Diese Szene (Wert von `run/main_scene.messbau`).
const START_SZENE: String = "res://src/host/messbau/messbau_start.tscn"
## Messszene der Klasse-B-Werte und der Kostensonde, erreichbar über `?szene=klasse_b`.
const KLASSE_B_SZENE: String = "res://src/host/messbau/messbau_klasse_b_szene.tscn"
## Startparameter, der die Klasse-B-Szene wählt.
const PARAMETER_KLASSE_B: String = "szene=klasse_b"


func _ready() -> void:
	var suche: String = ""
	if OS.has_feature("web"):
		suche = str(JavaScriptBridge.eval("location.search", true))
	get_tree().change_scene_to_file.call_deferred(waehle_szene(suche))


## Liefert die Szene zum Startparameter [param suche] (etwa `?szene=klasse_b`); sonst den Host.
static func waehle_szene(suche: String) -> String:
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil == PARAMETER_KLASSE_B:
			return KLASSE_B_SZENE
	return HOST_SZENE
