## Fake des Audio-Busses für die Integration Fracht (Story 028, AC-54): protokolliert jeden Ton, der darüber
## gespielt würde. Fracht und Nachfrage hat keine Audio-Abhängigkeit; der Test hängt den Bus ins Angebot des Verlaufs
## und prüft, dass nach dem Lauf kein Ton im Protokoll steht.
class_name AudioBusProtokoll
extends RefCounted

## Jeder gespielte Ton als Name.
var toene: Array[StringName] = []


## Spielt einen Ton: nur Protokoll.
func ton_spielen(name: StringName) -> void:
	toene.append(name)
