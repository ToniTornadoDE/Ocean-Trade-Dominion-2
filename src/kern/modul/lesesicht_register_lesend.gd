## Schreibgeschützte Sicht auf ein [LesesichtRegister] (einstieg/006, ADR-0005 §3 und §8).
## Der Host baut darüber die Adapter von Brennpunkte, ohne das volle Register herauszugeben: Die Lesemethoden
## ([method sicht], [method laufzeit_s], [method log_lesen], [method besuch_log_beginn]) gehen an das Register des
## Verlaufs, die Schreibmethoden ([method log_binden], [method besuch_log_beginn_setzen]) tun nichts. Die Fassade
## hält nur einen Verweis und keinen Zustand; sie ist ein [LesesichtRegister], damit die Adapter sie ohne Änderung nehmen.
class_name LesesichtRegisterLesend
extends LesesichtRegister

var _quelle: LesesichtRegister


## [param quelle] ist das Register des Verlaufs, das die Fassade liest.
func _init(quelle: LesesichtRegister) -> void:
	super._init()
	_quelle = quelle


func sicht(schluessel: StringName) -> Lesesicht:
	return _quelle.sicht(schluessel)


func laufzeit_s() -> int:
	return _quelle.laufzeit_s()


## Ohne Wirkung: Die Fassade bindet kein Log.
func log_binden(_log: KommandoLog) -> void:
	pass


## Ohne Wirkung: Die Fassade setzt keine Besuchsgrenze.
func besuch_log_beginn_setzen(_index: int) -> void:
	pass


func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	return _quelle.log_lesen(ab_index, max_n)


func besuch_log_beginn() -> int:
	return _quelle.besuch_log_beginn()
