## Aufbauhilfe des Nachweis-Testgerüsts (Story nachweis/002): hält die Doubles WA, FN, SR, LT und PG und baut je Verlauf
## ein [LesesichtRegister], in dem die Doubles unter den Schlüsseln der echten Systeme stehen (wirtschaft, fracht,
## schiffe, liniennetz). Der Nachweis liest sie dort über [method LesesichtRegister.sicht] wie die echten Sichten.
## Per `preload` laden; kein `class_name`.
extends RefCounted

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwFn = preload("res://tests/support/nachweis/nw_fn_double.gd")
const NwSr = preload("res://tests/support/nachweis/nw_sr_double.gd")
const NwLt = preload("res://tests/support/nachweis/nw_lt_double.gd")
const NwPg = preload("res://tests/support/nachweis/nw_pg_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")

## Schlüssel von Wirtschaft im Register.
const SCHLUESSEL_WA: StringName = Wirtschaft.SCHLUESSEL
## Schlüssel von Fracht im Register.
const SCHLUESSEL_FN: StringName = Fracht.SCHLUESSEL
## Schlüssel von Schiffe im Register.
const SCHLUESSEL_SR: StringName = SchiffeSystem.SCHLUESSEL
## Schlüssel des Liniennetzes im Register.
const SCHLUESSEL_LT: StringName = LiniennetzAbschnitt.SCHLUESSEL

var wa: NwWa = NwWa.new()
var fn: NwFn = NwFn.new()
var sr: NwSr = NwSr.new()
var lt: NwLt = NwLt.new()
var pg: NwPg = NwPg.new()


## Ein Register für den Verlauf mit der Spielzeit [param t_s]; die Sichten sind Ansichten der Doubles auf diesen Verlauf.
func register(verlauf: int, t_s: int = 0) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(SCHLUESSEL_WA, wa.ansicht(verlauf)),
		NwSichtSystem.new(SCHLUESSEL_FN, fn.ansicht(verlauf)),
		NwSichtSystem.new(SCHLUESSEL_SR, sr.ansicht(verlauf)),
		NwSichtSystem.new(SCHLUESSEL_LT, lt.ansicht(verlauf)),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)
