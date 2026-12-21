## Karte Story 011: Fokus mit Abdeckung und Auto-Versatz über Sheet (`FAKE_17`) und Rückkehr-Halbblatt (`FAKE_16`)
## (AC-24, AC-41). `KN_REF`: Bild 390 × 844, Safe Area 47 und 34, `leiste_h` 72. Die Rufe kommen wie von `FAKE_16`/`FAKE_17`
## direkt an die Karte. Rotterdam ist so gelegt, dass sein Fokus-Rechteck (Kern und Marke) von 160 bis 520 dp reicht.
extends GdUnitTestSuite

const ROTTERDAM: int = 2
const FREMDE_ROUTE: int = 99
const BILD_S: float = 0.05
const TOL: float = 0.01
const DY_REF: float = -66.0

var _reduziert: bool = false


func before_test() -> void:
	_reduziert = false


func _karte() -> KarteFakes.KarteMitElementen:
	var plattform: FestePlattform = FestePlattform.new(PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0}))
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	var karte: KarteFakes.KarteMitElementen = auto_free(KarteFakes.KarteMitElementen.new())
	karte.einrichten(port, func() -> PlattformLage: return plattform.lage(), NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return _reduziert, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.leiste_h_setzen(72.0)
	karte._process(0.0)
	var t: KarteTransform = karte.bild().transform
	karte.elemente = [
		_element(Zeichenliste.EBENE_LAND, 1, Zeichenliste.FORM_KREIS, t.nach_referenz(Vector2(100, 300)), 40.0),
		_element(Zeichenliste.EBENE_EIGENE_ROUTEN, FREMDE_ROUTE, Zeichenliste.FORM_KREIS, t.nach_referenz(Vector2(300, 300)), 4.0),
		_element(Zeichenliste.EBENE_HAFEN, ROTTERDAM, Zeichenliste.FORM_KREIS, t.nach_referenz(Vector2(195, 165)), 10.0),
		_element(Zeichenliste.EBENE_ENGPASS, ROTTERDAM, Zeichenliste.FORM_KREIS, t.nach_referenz(Vector2(195, 515)), 10.0),
	]
	_bilder(karte, 2)
	return karte


func _element(ebene: int, quelle: int, form: StringName, ref: Vector2, groesse: float) -> Zeichenliste.Element:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = ebene
	el.quelle = quelle
	el.form = form
	el.punkte = PackedVector2Array([ref])
	el.groesse = groesse
	return el


func _bilder(karte: Karte, n: int, delta: float = BILD_S) -> void:
	for i: int in n:
		karte._process(delta)


func _dy(karte: Karte) -> float:
	return karte.bild().versatz_dy


func _abdeckung_je_ebene(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		aus[[e.ebene, e.quelle]] = e.abdeckung
	return aus


func test_ac24_fokus_rotterdam_mit_sheet_470_verschiebt_um_minus_66_in_200_ms() -> void:
	var karte: KarteFakes.KarteMitElementen = _karte()
	assert_vector(karte.fokus_rechteck().position).is_equal(Vector2.ZERO)
	karte.sheet_oberkante(470.0)
	karte.fokus([PackedInt64Array([ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN])])
	_bilder(karte, 1)
	var r: Rect2 = karte.fokus_rechteck()
	assert_float(r.position.y).is_equal_approx(160.0, TOL)
	assert_float(r.end.y).is_equal_approx(520.0, TOL)
	_bilder(karte, 2)
	assert_float(_dy(karte)).is_between(DY_REF + 1.0, -1.0)
	_bilder(karte, 3)
	assert_float(_dy(karte)).is_equal_approx(DY_REF, TOL)
	var abd: Dictionary = _abdeckung_je_ebene(karte)
	assert_float(abd[[Zeichenliste.EBENE_EIGENE_ROUTEN, FREMDE_ROUTE]]).is_equal_approx(0.7, TOL)
	assert_float(abd[[Zeichenliste.EBENE_HAFEN, ROTTERDAM]]).is_equal(0.0)
	assert_float(abd[[Zeichenliste.EBENE_ENGPASS, ROTTERDAM]]).is_equal(0.0)
	assert_float(abd[[Zeichenliste.EBENE_LAND, 1]]).is_equal(0.0)
	# Schließen wie die EO: erst fokus([]), dann die Oberkante „kein Sheet“.
	karte.fokus([])
	karte.sheet_oberkante(844.0)
	_bilder(karte, 3)
	assert_float(_dy(karte)).is_between(DY_REF + 1.0, -1.0)
	_bilder(karte, 4)
	assert_float(_dy(karte)).is_equal(0.0)
	assert_str(String(karte.abdeckung().art)).is_empty()
	assert_float(_abdeckung_je_ebene(karte)[[Zeichenliste.EBENE_EIGENE_ROUTEN, FREMDE_ROUTE]]).is_equal(0.0)


func test_ac24_reduzierte_bewegung_ohne_uebergang() -> void:
	_reduziert = true
	var karte: KarteFakes.KarteMitElementen = _karte()
	karte.sheet_oberkante(470.0)
	karte.fokus([ROTTERDAM])
	_bilder(karte, 2)
	assert_float(_dy(karte)).is_equal_approx(DY_REF, TOL)
	assert_float(_abdeckung_je_ebene(karte)[[Zeichenliste.EBENE_EIGENE_ROUTEN, FREMDE_ROUTE]]).is_equal_approx(0.7, TOL)
	assert_bool(karte.abdeckung().laeuft()).is_false()
	karte.fokus([])
	karte.sheet_oberkante(844.0)
	_bilder(karte, 2)
	assert_float(_dy(karte)).is_equal(0.0)
	assert_str(String(karte.abdeckung().art)).is_empty()


func test_verschwindet_der_brennpunkt_bleiben_freistellung_und_versatz() -> void:
	var karte: KarteFakes.KarteMitElementen = _karte()
	karte.sheet_oberkante(470.0)
	karte.fokus([ROTTERDAM])
	_bilder(karte, 6)
	karte.elemente = karte.elemente.slice(0, 2)
	_bilder(karte, 6)
	assert_float(_dy(karte)).is_equal_approx(DY_REF, TOL)
	assert_str(String(karte.abdeckung().art)).is_equal("fokus")


func _bahn(karte: Karte) -> Array[PackedVector2Array]:
	var t: KarteTransform = karte.bild().transform
	return [PackedVector2Array([t.nach_referenz(Vector2(195, 160)), t.nach_referenz(Vector2(195, 520))])]


func test_ac41_halbblatt_470_mit_bahn_verschiebt_um_minus_66() -> void:
	var karte: KarteFakes.KarteMitElementen = _karte()
	var bahnen: Array[PackedVector2Array] = _bahn(karte)
	karte.nachweis_bahnen_quelle_setzen(func(_s: Snapshot) -> Array[PackedVector2Array]: return bahnen)
	karte.halbblatt_oberkante(470.0)
	_bilder(karte, 3)
	assert_float(_dy(karte)).is_between(DY_REF + 1.0, -1.0)
	_bilder(karte, 3)
	assert_float(_dy(karte)).is_equal_approx(DY_REF, TOL)
	karte.halbblatt_oberkante(844.0)
	_bilder(karte, 7)
	assert_float(_dy(karte)).is_equal(0.0)
	# Zum Logbuch hochgezogen (Oberkante 0): ebenfalls zurück.
	karte.halbblatt_oberkante(470.0)
	_bilder(karte, 7)
	karte.halbblatt_oberkante(0.0)
	_bilder(karte, 7)
	assert_float(_dy(karte)).is_equal(0.0)


func test_ac41_ohne_bahn_ist_dy_null() -> void:
	var karte: KarteFakes.KarteMitElementen = _karte()
	karte.nachweis_bahnen_quelle_setzen(func(_s: Snapshot) -> Array[PackedVector2Array]: return [])
	karte.halbblatt_oberkante(470.0)
	_bilder(karte, 7)
	assert_float(_dy(karte)).is_equal(0.0)


func test_ac41_reduzierte_bewegung_ohne_uebergang() -> void:
	_reduziert = true
	var karte: KarteFakes.KarteMitElementen = _karte()
	var bahnen: Array[PackedVector2Array] = _bahn(karte)
	karte.nachweis_bahnen_quelle_setzen(func(_s: Snapshot) -> Array[PackedVector2Array]: return bahnen)
	karte.halbblatt_oberkante(470.0)
	_bilder(karte, 2)
	assert_float(_dy(karte)).is_equal_approx(DY_REF, TOL)
	karte.halbblatt_oberkante(844.0)
	_bilder(karte, 2)
	assert_float(_dy(karte)).is_equal(0.0)
