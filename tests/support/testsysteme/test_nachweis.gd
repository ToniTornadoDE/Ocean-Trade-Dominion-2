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


func naechste_grenze_s() -> int:
	return -1


func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
	return


func zielzeit_bestaetigt(_t_ziel: int) -> void:
	return


func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
	return


func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung) -> Array[KontrollAuftrag]:
	return []


func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
	var aufruf: HaltAufruf = HaltAufruf.new()
	aufruf.t_z = t_z
	aufruf.ohne_eingriff = ohne_eingriff
	aufruf.t_ende = t_ende
	aufruf.sichten = sichten
	halt_aufrufe.append(aufruf)


func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
	return


func zuruecksetzen(_fensterdaten: Variant) -> void:
	return


func fensterdaten_lesen() -> Variant:
	return null
