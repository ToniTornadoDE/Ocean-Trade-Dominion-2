## Port-Hülle für Tests (Story ki/012): reicht [method kommando_pruefen] und [method kommando_senden] an den echten Port
## durch und schreibt jedes Ergebnis von `kommando_pruefen` mit (Art und Grund), ohne etwas zu ändern. So zeigt ein Test,
## welche Prüfung der Kern abgelehnt hat und mit welchem Grund. Kein Zustand außer dem Protokoll.
extends KommandoPort

## Der echte Port.
var _innen: KommandoPort
## Jede Prüfung in Reihenfolge: `{art, angenommen, grund}`.
var protokoll: Array[Dictionary] = []


func _init(innen: KommandoPort) -> void:
	_innen = innen


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var e: PruefErgebnis = _innen.kommando_pruefen(kommando)
	protokoll.append({"art": kommando.art, "angenommen": e != null and e.angenommen,
			"grund": e.grund if e != null else &""})
	return e


func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	return _innen.kommando_senden(kommando)
