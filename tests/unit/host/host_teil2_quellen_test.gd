## Nachweis und Kern-Zustand als Quelle der Führung (einstieg/015, 018; GDD Einstieg Regel 9).
extends GdUnitTestSuite


class Port extends LesesichtPort:
	var sicht: NachweisLesesicht = NachweisLesesicht.new()
	var status: KernStatus = KernStatus.new()


	func snapshot() -> Snapshot:
		return null


	func kern_status() -> KernStatus:
		return status


	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		return []


	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()


	func zusammenfassungen_ende() -> int:
		return 0


	func zusammenfassungen_verworfen() -> int:
		return 0


	func nachweis_lesen(_snapshot: Snapshot) -> Lesesicht:
		return sicht


func test_nur_ein_nachweis_in_bereit_haelt_die_fuehrung_auf() -> void:
	var port: Port = Port.new()
	var q: HostTeil2Quellen = HostTeil2Quellen.new(null, null, port, null, Callable())
	assert_bool(q.nachweis_bereit()).is_false()
	for wert: int in NachweisZustand.Wert.values():
		var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
		f.zustand = wert
		port.sicht.fenster = [NachweisLesesicht.FensterSicht.new(), f]
		assert_bool(q.nachweis_bereit()).is_equal(wert == NachweisZustand.Wert.BEREIT)


func test_nur_live_zaehlt_als_live() -> void:
	var port: Port = Port.new()
	var q: HostTeil2Quellen = HostTeil2Quellen.new(null, null, port, null, Callable())
	port.status.zustand = KernZustand.NACHHOLEN
	assert_bool(q.kern_ist_live()).is_false()
	port.status.zustand = KernZustand.LIVE
	assert_bool(q.kern_ist_live()).is_true()
