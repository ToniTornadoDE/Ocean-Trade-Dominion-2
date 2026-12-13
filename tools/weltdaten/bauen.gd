## Einstieg des Bauwerkzeugs (Weltdaten Story 022, ADR-0004 Abschnitt 7).
##
## Aufruf: `godot --headless --path . --script res://tools/weltdaten/bauen.gd -- [Optionen]`.
## Optionen und Quelldaten: `tools/weltdaten/README.md`. Exit-Code 0 bei Erfolg, 1 bei jedem
## Verstoß; dann ist keine Datei geschrieben.
extends SceneTree


func _init() -> void:
	var erg: WerkzeugLauf.LaufErgebnis = WerkzeugLauf.starten(OS.get_cmdline_user_args())
	for zeile: String in erg.ausgabe():
		print(zeile)
	quit(erg.exit_code())
