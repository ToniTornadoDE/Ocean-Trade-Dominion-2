## Hülle um den Lesesicht-Port des Kerns: ein Snapshot je Bild (ADR-0007 §1).
##
## [method snapshot] merkt sich den Snapshot zur Bildnummer aus der Bildquelle (Standard
## `Engine.get_process_frames()`) und gibt innerhalb desselben Bildes immer dieselbe Instanz zurück. So lesen Karte,
## Entscheidungs-Oberfläche und Zeitraffer im selben Bild denselben Stand, gleich in welcher Reihenfolge ihre Knoten
## laufen, und keiner muss vom anderen wissen. Alle übrigen Methoden gehen unverändert an den Port des Kerns. Die Hülle
## baut nie öfter als der Kern; ob und wann echt gebaut wird, entscheidet weiter der erste Leser des Bildes.
class_name BildLesesichtPort
extends LesesichtPort

var _innen: LesesichtPort = null
var _bild_quelle: Callable = Callable()
var _gemerkt: Snapshot = null
var _gemerkt_bild: int = -1


## [param innen] ist der Port des Kerns; [param bild_quelle] liefert die Bildnummer (für Tests ersetzbar).
func _init(innen: LesesichtPort, bild_quelle: Callable = Callable()) -> void:
	_innen = innen
	_bild_quelle = bild_quelle if bild_quelle.is_valid() else func() -> int: return Engine.get_process_frames()


## Der umhüllte Port des Kerns.
func innen() -> LesesichtPort:
	return _innen


## Snapshot des laufenden Bildes; der erste Aufruf im Bild holt ihn beim Kern, jeder weitere liefert dieselbe Instanz.
func snapshot() -> Snapshot:
	var bild: int = _bild_quelle.call()
	if _gemerkt == null or bild != _gemerkt_bild:
		_gemerkt = _innen.snapshot()
		_gemerkt_bild = bild
	return _gemerkt


## Verwirft den gemerkten Snapshot; der nächste [method snapshot] holt einen neuen. Der Host ruft es, nachdem er den Kern
## im Bild weitergerechnet hat.
func verwerfen() -> void:
	_gemerkt = null


## Reicht die Anmeldung durch und verwirft den gemerkten Snapshot: Er hielte sonst die alten Sichten bis zum Bildende.
func sichten_anmelden(schluessel: Array[StringName]) -> void:
	_innen.sichten_anmelden(schluessel)
	verwerfen()


## Durchgereicht.
func kern_status() -> KernStatus:
	return _innen.kern_status()


## Durchgereicht.
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	return _innen.log_lesen(ab_index, max_n)


## Durchgereicht.
func zusammenfassungen_lesen(ab_folge: int, max_n: int) -> PackedInt64Array:
	return _innen.zusammenfassungen_lesen(ab_folge, max_n)


## Durchgereicht.
func zusammenfassungen_ende() -> int:
	return _innen.zusammenfassungen_ende()


## Durchgereicht.
func zusammenfassungen_verworfen() -> int:
	return _innen.zusammenfassungen_verworfen()


## Durchgereicht.
func besuch_log_beginn() -> int:
	return _innen.besuch_log_beginn()


## Durchgereicht.
func prognose_lesen(snapshot_: Snapshot) -> Lesesicht:
	return _innen.prognose_lesen(snapshot_)


## Durchgereicht.
func nachweis_lesen(snapshot_: Snapshot) -> Lesesicht:
	return _innen.nachweis_lesen(snapshot_)


## Durchgereicht.
func verdraengt_bei_naechstem_eingriff() -> int:
	return _innen.verdraengt_bei_naechstem_eingriff()
