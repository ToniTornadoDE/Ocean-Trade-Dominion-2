## Geprüfte, unveränderliche Regeldaten (ADR-0004 Key Interfaces; Epic weltdaten).
## Hält die Version des Bündels und je Abschnitt einen Leser. Es gibt keinen Setter; der Lader
## (Story 008) baut das Objekt einmal aus geprüften Daten. `Regeldaten.new()` ohne Argumente
## liefert ein leeres Objekt (Version 0, kein Abschnitt) für Tests der Fachsysteme.
class_name Regeldaten
extends RefCounted

## Leser des Abschnitts `welt`; `null` im leeren Objekt. Nur lesbar.
var welt: WeltLeser:
	get:
		return _welt

var _version: int = 0
var _welt: WeltLeser = null


## Baut die Regeldaten aus Version und Weltleser.
func _init(p_version: int = 0, p_welt: WeltLeser = null) -> void:
	_version = p_version
	_welt = p_welt


## `regeldaten_version` des Bündels.
func version() -> int:
	return _version


## Leser des Abschnitts `schluessel`; `null` für einen unbekannten oder noch nicht geladenen Abschnitt.
func abschnitt(schluessel: StringName) -> RegelLeser:
	if schluessel == &"welt":
		return _welt
	return null
