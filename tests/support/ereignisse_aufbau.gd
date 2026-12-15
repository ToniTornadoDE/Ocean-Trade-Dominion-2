## Gemeinsames Setup der Ereignisse-Integrationstests (`tests/integration/ereignisse/`): Regeldaten laden,
## Hafenregionen, Laufzeit-Register und die Verdrahtung [Ereignisse] gegen [Fracht]. Die Tests behalten ihre
## eigenen Spys, Zufallsquellen und Läufe; hier liegt nur, was in allen Dateien gleich war.
class_name EreignisseAufbau
extends RefCounted

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"


## Register, dessen Laufzeit die Spielzeit des Laufs ist.
class ZeitRegister extends LesesichtRegister:
	var spielzeit: Spielzeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


## Lädt die Regeldaten ([param text] leer: die ausgelieferte Datei) und gibt den Befund zurück.
## Der Aufrufer prüft `ist_gueltig()` mit seiner eigenen Assertion.
static func regeln_befund(text: String = "") -> LadeBefund:
	var roh: String = text if text != "" else FileAccess.get_file_as_string(REGELDATEN_PFAD)
	return RegeldatenLader.new().laden(roh, "", "", "")


## Hafen zu Region für alle Häfen der Testwelt [FnWelt12].
static func regionen() -> Dictionary[int, int]:
	var ergebnis: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		ergebnis[h] = FnWelt12.region(h)
	return ergebnis


## Meldet die [FrachtApi] von [param fracht] bei [param haus] an (Register `ereignisse`).
static func ereignisse_verdrahten(haus: Ereignisse, fracht: Fracht) -> void:
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht.api()}
	haus.apis_verdrahten(ApiRegister.new(&"ereignisse", angebot))
