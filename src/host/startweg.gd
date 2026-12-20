## Startweg der Fachsysteme am Kern: die Verdrahtung, die der Host ruft, sobald er Systeme registriert
## (ereignisse/008 AC-B1, fracht/029 AC-B2). Zwei Schritte, weil der Kern die Anmeldung des Ereignisplans nur
## vor dem Start annimmt und die Module erst nach dem Start in Systemordnung vorliegen:
## [method vor_start] meldet die Ereignispläne an, [method nach_start] übergibt die Weltdaten.
## Der Startweg hält keinen Zustand; Kern und Weltdaten kommen als Parameter, damit ein Test beides setzen kann.
class_name Startweg
extends RefCounted

## Systemschlüssel, deren `geplante_ereignisse` der Kern bei der Gründung einreiht (Wirtschaft: die `stichtag` je Konto,
## ADR-0005 §1; ohne die Anmeldung liefe im Spielstart nie ein Stichtag, simulationskern/066).
const PLAN_SCHLUESSEL: Array[StringName] = [&"fracht", &"ereignisse", &"schiffe", &"wirtschaft", &"ki"]


## Meldet die Ereignispläne von Fracht, Ereignisse, Schiffe (schiffe/015 AC-B1) und Wirtschaft beim Kern an (`ereignisplan_anmelden`). Vor `Kern.starten`
## zu rufen; danach lehnt der Kern die Anmeldung als Startfehler ab. Mehrfaches Anmelden ist unschädlich.
static func vor_start(kern: Kern) -> void:
	if kern == null:
		return
	for schluessel: StringName in PLAN_SCHLUESSEL:
		kern.ereignisplan_anmelden(schluessel)


## Übergibt nach `Kern.starten` die Weltdaten über `module_in_ordnung()`: jedem Modul mit `haefen_setzen` die
## Häfen (aufsteigend), jedem Modul mit `regionen_setzen` die Region je Hafen (Feld `region_id`), jedem Modul mit
## `welt_setzen` die [WeltLeser] selbst (Fracht rechnet den Wegplan aus den Distanzen; ohne sie bleibt er leer, 066 B2).
## Liefert falsch und ändert nichts, wenn [param kern] oder [param welt] fehlt oder der Kern nicht gestartet ist.
static func nach_start(kern: Kern, welt: WeltLeser) -> bool:
	if kern == null or welt == null:
		return false
	var module: Array[Fachsystem] = kern.module_in_ordnung()
	if module.is_empty():
		return false
	var haefen: Array[int] = []
	var regionen: Dictionary[int, int] = {}
	for h: int in welt.haefen():
		haefen.append(h)
		regionen[h] = welt.feld(WeltLeser.ART_HAFEN, h, &"region_id")
	for modul: Fachsystem in module:
		if modul.has_method(&"haefen_setzen"):
			modul.call(&"haefen_setzen", haefen)
		if modul.has_method(&"regionen_setzen"):
			modul.call(&"regionen_setzen", regionen)
		if modul.has_method(&"welt_setzen"):
			modul.call(&"welt_setzen", welt)
	return true
