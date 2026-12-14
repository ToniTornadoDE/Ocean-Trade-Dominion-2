## Testgeruest-Szene des Golden-Runs (Story simulationskern/043; nur im Preset `testbau`).
## Rechnet [GoldenRun] und gibt das Ergebnis-JSON als eine Zeile mit Praefix GOLDEN_RUN_JSON aus.
## Im Browser holt Playwright die Zeile aus der Konsole; am iPhone laedt die Seite sie per POST hoch.
extends Node

## Umgebungsname im Ergebnis; der Browser-Treiber setzt ihn vor _ready ueber Metadaten.
@export var umgebung: StringName = &"headless"


func _ready() -> void:
	if get_tree().root.has_meta(&"golden_umgebung"):
		umgebung = StringName(get_tree().root.get_meta(&"golden_umgebung") as String)
	print("GOLDEN_RUN_JSON ", JSON.stringify(GoldenRun.ergebnis(umgebung)))
