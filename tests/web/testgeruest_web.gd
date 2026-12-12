## Platzhalter der Testgerüst-Szene für das Web-Preset "Testbau" (Host-Story 002,
## ADR-0003 §1). Sie ist dort die Hauptszene, nicht `Host`. Sie meldet nur, dass
## das Gerüst gestartet ist. Kern, Spielstand-Adapter und Fakes baut sie erst, wenn
## die Epics Simulationskern und Spielstand sie liefern; dann setzt sie auch
## `KernEinstellungen.testbau = true` und `messbau = false`.
extends Node

## Die Zeile, die beim Start ausgegeben und angezeigt wird.
const MELDUNG: String = "Testgerüst bereit"

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	_anzeige.text = MELDUNG
	print(MELDUNG)
