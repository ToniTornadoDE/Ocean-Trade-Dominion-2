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
var _ereignisphasen: Dictionary = {}


## Baut die Regeldaten aus Version, Weltleser und Phasen je Ereignisart ([param p_ereignisphasen]: Art als
## [StringName] auf Phase 0 bis 254, ADR-0004 §4). Ein Eintrag mit anderem Schlüsseltyp oder einer Phase
## außerhalb von 0 bis 254 wird nicht übernommen; 255 gehört den Kommandos.
func _init(p_version: int = 0, p_welt: WeltLeser = null, p_ereignisphasen: Dictionary = {}) -> void:
	_version = p_version
	_welt = p_welt
	for art: Variant in p_ereignisphasen:
		var phase: Variant = p_ereignisphasen[art]
		if art is StringName and phase is int and (phase as int) >= 0 and (phase as int) < 255:
			_ereignisphasen[art] = phase


## Phase je Ereignisart (Art als Name auf Phase 0 bis 254) als frische Kopie; leer, wenn die Daten keine tragen.
func ereignisphasen() -> Dictionary:
	return _ereignisphasen.duplicate()


## `regeldaten_version` des Bündels.
func version() -> int:
	return _version


## Leser des Abschnitts `schluessel`; `null` für einen unbekannten oder noch nicht geladenen Abschnitt.
func abschnitt(schluessel: StringName) -> RegelLeser:
	if schluessel == &"welt":
		return _welt
	return null
