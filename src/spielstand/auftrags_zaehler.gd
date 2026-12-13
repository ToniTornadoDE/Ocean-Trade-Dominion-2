## Zähler der Auftrags-IDs eines Spielstands (ADR-0002 §3; Story 013).
##
## Alle Aufträge an einen [SpeicherAdapter] laufen über dessen eines [signal SpeicherAdapter.fertig].
## Zwei Schreiber mit eigenen Zählern würden dieselbe ID vergeben und gegenseitig ihre
## Antworten annehmen. Deshalb gibt es je [Spielstand] genau einen Zähler.
##
## Festlegung (Review von Story 012, Sprint 6):
## [br]- Start: 1. Die 0 bleibt frei („kein Auftrag“), die -1 heißt „abgelehnt“.
## [br]- Lebensdauer: so lang wie der [Spielstand], also eine Tab-Sitzung. Ein neuer
## [PlatzSchreiber] oder [Journal] (zum Beispiel nach Gründung oder Ersetzen) setzt den Zähler
## nicht zurück, die IDs steigen weiter.
## [br]- Grenze: die ID bleibt unter 2^31, damit sie als JS-Zahl über die Brücke geht (§3).
class_name AuftragsZaehler
extends RefCounted

## Größte vergebene ID; danach liefert [method naechste] -1.
const MAX_ID: int = 2147483647

var _naechste: int


## [param erste] ist die erste ID, die der Zähler vergibt.
func _init(erste: int = 1) -> void:
	_naechste = erste


## Die ID, die [method naechste] als Nächstes vergibt; ändert nichts.
func vorschau() -> int:
	return _naechste


## Vergibt die nächste ID. -1, wenn [constant MAX_ID] überschritten wäre.
func naechste() -> int:
	if _naechste > MAX_ID:
		return -1
	var id: int = _naechste
	_naechste += 1
	return id
