## BildLesesichtPort (ADR-0007 §1 „ein Snapshot je Bild“): Innerhalb eines Bildes liefert die Hülle dieselbe
## Snapshot-Instanz, im nächsten Bild eine neue; alle übrigen Methoden gehen unverändert an den Port des Kerns.
extends GdUnitTestSuite


## Zählt die echten Snapshot-Bauten und meldet, was durchgereicht wurde.
class ZaehlPort extends LesesichtPort:
	var bauten: int = 0
	var angemeldet: Array[StringName] = []
	func snapshot() -> Snapshot:
		bauten += 1
		return Snapshot.new()
	func sichten_anmelden(schluessel: Array[StringName]) -> void:
		angemeldet = schluessel.duplicate()
	func kern_status() -> KernStatus:
		return null
	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		return []
	func zusammenfassungen_lesen(_ab_folge: int, max_n: int) -> PackedInt64Array:
		return PackedInt64Array([max_n])
	func zusammenfassungen_ende() -> int:
		return 17
	func zusammenfassungen_verworfen() -> int:
		return 3
	func besuch_log_beginn() -> int:
		return 42
	func verdraengt_bei_naechstem_eingriff() -> int:
		return 9


var _bild: int = 0


func _port(innen: ZaehlPort) -> BildLesesichtPort:
	return BildLesesichtPort.new(innen, func() -> int: return _bild)


func test_bild_lesesicht_port_gleiches_bild_liefert_dieselbe_instanz_und_baut_einmal() -> void:
	_bild = 5
	var innen: ZaehlPort = ZaehlPort.new()
	var p: BildLesesichtPort = _port(innen)
	var a: Snapshot = p.snapshot()
	var b: Snapshot = p.snapshot()
	assert_object(b).is_same(a)
	assert_int(innen.bauten).is_equal(1)


func test_bild_lesesicht_port_naechstes_bild_baut_neu() -> void:
	_bild = 5
	var innen: ZaehlPort = ZaehlPort.new()
	var p: BildLesesichtPort = _port(innen)
	var a: Snapshot = p.snapshot()
	_bild = 6
	var b: Snapshot = p.snapshot()
	assert_object(b).is_not_same(a)
	assert_int(innen.bauten).is_equal(2)


func test_bild_lesesicht_port_reicht_die_uebrigen_methoden_durch() -> void:
	var innen: ZaehlPort = ZaehlPort.new()
	var p: BildLesesichtPort = _port(innen)
	var s: Array[StringName] = [&"wirtschaft"]
	p.sichten_anmelden(s)
	assert_array(innen.angemeldet).is_equal(s)
	assert_int(p.zusammenfassungen_lesen(0, 4)[0]).is_equal(4)
	assert_int(p.zusammenfassungen_ende()).is_equal(17)
	assert_int(p.zusammenfassungen_verworfen()).is_equal(3)
	assert_int(p.besuch_log_beginn()).is_equal(42)
	assert_int(p.verdraengt_bei_naechstem_eingriff()).is_equal(9)
	assert_object(p.innen()).is_same(innen)


## Neue Anmeldung der Sichten verwirft den gemerkten Snapshot: Er hielte sonst die alten Sichten bis zum Bildende.
func test_bild_lesesicht_port_sichten_anmelden_verwirft_den_gemerkten_snapshot() -> void:
	_bild = 5
	var innen: ZaehlPort = ZaehlPort.new()
	var p: BildLesesichtPort = _port(innen)
	var a: Snapshot = p.snapshot()
	var s: Array[StringName] = [&"wirtschaft"]
	p.sichten_anmelden(s)
	assert_object(p.snapshot()).is_not_same(a)


## Nach [method BildLesesichtPort.verwerfen] (Host nach der Kern-Scheibe) holt dasselbe Bild einen neuen Snapshot.
func test_bild_lesesicht_port_verwerfen_holt_im_selben_bild_neu() -> void:
	_bild = 5
	var innen: ZaehlPort = ZaehlPort.new()
	var p: BildLesesichtPort = _port(innen)
	var a: Snapshot = p.snapshot()
	p.verwerfen()
	assert_object(p.snapshot()).is_not_same(a)
	assert_int(innen.bauten).is_equal(2)
