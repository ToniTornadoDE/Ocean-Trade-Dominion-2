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
var _ereignisart_ids: Dictionary = {}
var _kommandoart_nummern: Dictionary = {}
var _ereignisse_je_sekunde_max: int = 0


## Baut die Regeldaten aus Version, Weltleser und Phasen je Ereignisart ([param p_ereignisphasen]: Art als
## [StringName] auf Phase 0 bis 254, ADR-0004 §4). Ein Eintrag mit anderem Schlüsseltyp oder einer Phase
## außerhalb von 0 bis 254 wird nicht übernommen; 255 gehört den Kommandos. [param p_ereignisart_ids] (Art auf ID 0 bis
## 65 534) und [param p_kommandoart_nummern] (Kommandoart auf Nummer 0 bis 65 535) sind die Tabellen des Ereignisstroms
## (ADR-0005 §4 und §5, ADR-0007 §3); Einträge mit anderem Schlüsseltyp oder außerhalb des Bereichs fallen weg.
## [param p_ereignisse_je_sekunde_max] stammt aus dem Abschnitt `kern`; 0 heißt, die Daten tragen ihn nicht.
func _init(p_version: int = 0, p_welt: WeltLeser = null, p_ereignisphasen: Dictionary = {},
		p_ereignisart_ids: Dictionary = {}, p_kommandoart_nummern: Dictionary = {},
		p_ereignisse_je_sekunde_max: int = 0) -> void:
	_version = p_version
	_welt = p_welt
	for art: Variant in p_ereignisphasen:
		var phase: Variant = p_ereignisphasen[art]
		if art is StringName and phase is int and (phase as int) >= 0 and (phase as int) < 255:
			_ereignisphasen[art] = phase
	_ereignisart_ids = _tabelle(p_ereignisart_ids, WeltSchema.EREIGNISART_ID_MAX)
	_kommandoart_nummern = _tabelle(p_kommandoart_nummern, WeltSchema.KOMMANDOART_NUMMER_MAX)
	_ereignisse_je_sekunde_max = maxi(0, p_ereignisse_je_sekunde_max)


## Phase je Ereignisart (Art als Name auf Phase 0 bis 254) als frische Kopie; leer, wenn die Daten keine tragen.
func ereignisphasen() -> Dictionary:
	return _ereignisphasen.duplicate()


## Ereignisart (Name) auf ID als frische Kopie; leer, wenn die Daten keine Liste `ereignisarten` tragen.
func ereignisart_ids() -> Dictionary:
	return _ereignisart_ids.duplicate()


## Kommandoart (Name) auf Nummer als frische Kopie; leer, wenn die Daten keine Liste `kommandoarten` tragen.
func kommandoart_nummern() -> Dictionary:
	return _kommandoart_nummern.duplicate()


## Höchstzahl der Ereignisse je Spielsekunde (Abschnitt `kern`, GDD simulationskern Tuning Knobs); 0, wenn die Daten
## den Abschnitt nicht tragen.
func ereignisse_je_sekunde_max() -> int:
	return _ereignisse_je_sekunde_max


## `regeldaten_version` des Bündels.
func version() -> int:
	return _version


## Leser des Abschnitts `schluessel`; `null` für einen unbekannten oder noch nicht geladenen Abschnitt.
func abschnitt(schluessel: StringName) -> RegelLeser:
	if schluessel == &"welt":
		return _welt
	return null


# Übernimmt nur Einträge [StringName] auf int von 0 bis [param hoechstwert].
static func _tabelle(roh: Dictionary, hoechstwert: int) -> Dictionary:
	var ergebnis: Dictionary = {}
	for name: Variant in roh:
		var wert: Variant = roh[name]
		if name is StringName and wert is int and (wert as int) >= 0 and (wert as int) <= hoechstwert:
			ergebnis[name] = wert
	return ergebnis
