## Port-Hülle für Tests (Story ki/011, AC-28): reicht [method kommando_pruefen] und [method kommando_senden] an den echten
## Port durch und ruft nach dem ersten angenommenen `kommando_senden` den Seam [member nach_senden] auf. So steht der Seam
## in der Sekunde des Zugs nach Phase 60 und vor Phase 255 (Anwendung am Sekundenende). Kein Zustand außer dem Zähler.
extends KommandoPort

## Der echte Port.
var _innen: KommandoPort
## Seam ohne Argument, einmal nach dem ersten angenommenen Senden.
var nach_senden: Callable = Callable()
## Wie oft der Seam lief.
var seam_zaehler: int = 0


func _init(innen: KommandoPort) -> void:
	_innen = innen


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	return _innen.kommando_pruefen(kommando)


func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	var e: PruefErgebnis = _innen.kommando_senden(kommando)
	if e != null and e.angenommen and seam_zaehler == 0 and nach_senden.is_valid():
		seam_zaehler += 1
		nach_senden.call()
	return e
