## Konkreter Test-Nachweis (Story 033): implementiert [NachweisPort] und merkt sich die Aufrufe von
## [method kontrolle_am_halt]. Kein [code]mock()[/code] auf der Basisklasse. Alle anderen Aufrufe
## tun nichts.
class_name TestNachweis
extends NachweisPort

## Ein Aufruf von [method kontrolle_am_halt].
class HaltAufruf extends RefCounted:
	var t_z: int = 0
	var ohne_eingriff: int = 0
	var t_ende: int = 0
	var sichten: LesesichtRegister

## Alle Aufrufe von [method kontrolle_am_halt] in Aufrufreihenfolge.
var halt_aufrufe: Array[HaltAufruf] = []
## Alle Aufrufe von [method kontrolle_nicht_ermittelt] (Story 036) als [code]{t_z, ohne_eingriff, grund}[/code].
var nicht_ermittelt_aufrufe: Array[Dictionary] = []
## Alle Aufrufe von [method kontrolle_gestartet] (ADR-0015) als [code]{t_z, ohne_eingriff, versuch}[/code].
var gestartet_aufrufe: Array[Dictionary] = []
## Alle Aufrufe von [method besuch_begonnen]: die gemeldete Spielzeit je Besuch.
var besuch_aufrufe: Array[int] = []
## Namen von [method besuch_begonnen], [method kontrolle_gestartet], [method kontrolle_am_halt] und [method zielzeit_bestaetigt] in
## Aufrufreihenfolge, zum Prüfen der Reihenfolge gegen die Meldungen aus Fenster.oeffnen.
var reihenfolge: Array[StringName] = []


func naechste_grenze_s() -> int:
	return -1


func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
	return


func zielzeit_bestaetigt(_t_ziel: int) -> void:
	reihenfolge.append(&"zielzeit_bestaetigt")


func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
	return


func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
	return []


func kontrolle_gestartet(t_z: int, ohne_eingriff: int, versuch: int) -> void:
	gestartet_aufrufe.append({"t_z": t_z, "ohne_eingriff": ohne_eingriff, "versuch": versuch})
	reihenfolge.append(&"kontrolle_gestartet")


func besuch_begonnen(spielzeit_s: int) -> void:
	besuch_aufrufe.append(spielzeit_s)
	reihenfolge.append(&"besuch_begonnen")


func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
	var aufruf: HaltAufruf = HaltAufruf.new()
	aufruf.t_z = t_z
	aufruf.ohne_eingriff = ohne_eingriff
	aufruf.t_ende = t_ende
	aufruf.sichten = sichten
	halt_aufrufe.append(aufruf)
	reihenfolge.append(&"kontrolle_am_halt")


## Die Werte aller Aufrufe von [method zuruecksetzen] in Reihenfolge.
var zuruecksetzungen: Array = []


func kontrolle_nicht_ermittelt(t_z: int, ohne_eingriff: int, grund: StringName) -> void:
	nicht_ermittelt_aufrufe.append({"t_z": t_z, "ohne_eingriff": ohne_eingriff, "grund": grund})


func zuruecksetzen(fensterdaten: Variant) -> void:
	zuruecksetzungen.append(fensterdaten)


func fensterdaten_lesen() -> Variant:
	return null
