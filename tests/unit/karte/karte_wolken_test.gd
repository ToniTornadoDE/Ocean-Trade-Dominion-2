## Wolken (Karte Regeln 17 und 18; Story karte/030): Lesbarkeit in 12 Phasen, Dauer und Weg des Zugs, keine Überlagerung,
## Stillstand bei reduzierter Bewegung und unter einem Sheet.
extends GdUnitTestSuite

const FELD: Rect2 = Rect2(-60, -120, 520, 1120)
const HAUSFARBEN: String = "res://assets/data/darstellung/hausfarben.json"

var _w: KarteWerte = null
var _reduziert: bool = false


func before_test() -> void:
	_w = KarteFakes.werte()
	_reduziert = false


func _wolken() -> KarteWolken:
	var k: KarteWolken = auto_free(KarteWolken.new())
	k.einrichten(_w)
	k.feld_setzen(FELD, 0.8)
	return k


func _karte() -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new()}
	var karte: Karte = auto_free(Karte.new())
	var kuesten: Callable = func() -> Array:
		return [{Darstellung.UMRISS_STUECKE: [[Vector2(250, 300), Vector2(300, 300), Vector2(350, 300)],
				[Vector2(350, 300), Vector2(350, 400), Vector2(300, 480)], [Vector2(300, 480), Vector2(270, 400), Vector2(250, 300)]]}]
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array([1]), func(_h: int) -> Variant: return Vector2(100, 200),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(_h: int) -> String: return "Hafen", 1, kuesten))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	_bilder(karte, 20)
	return karte


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		karte._process(0.05)


func _kontrast(a: Color, b: Color) -> float:
	var x: float = a.srgb_to_linear().get_luminance()
	var y: float = b.srgb_to_linear().get_luminance()
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)


# Farbe des Grunds an [param p] unter allen Wolken.
func _unter_wolken(k: KarteWolken, grund: Color, p: Vector2, phase: float, hell: float) -> Color:
	var d: Vector2 = k.deckung(p, phase)
	return grund.lerp(_w.petrol_tief, d.y * _w.wolken_schatten).lerp(_w.wolken_farbe, d.x * hell)


func test_lesbarkeit_in_zwoelf_phasen() -> void:
	var k: KarteWolken = _wolken()
	var karte: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/weltkarte.json"))
	var routen: Array[Color] = [_w.fremd_1, _w.hausfarbe_rueckfall]
	for wort: String in _hausfarben():
		routen.append(Color.html(wort))
	assert_int(routen.size()).is_greater(4)
	var getroffen: int = 0
	for i: int in 12:
		var phase: float = 290000.0 * float(i) / 12.0
		for h: Dictionary in karte["haefen"]:
			for ab: Vector2 in [Vector2(-40, 0), Vector2.ZERO, Vector2(40, 0)]:
				var p: Vector2 = Vector2(float(h["karte_x"]), float(h["karte_y"])) + ab
				var d: Vector2 = k.deckung(p, phase)
				getroffen += int(d.x > 0.5)
				assert_float(d.x).is_between(0.0, 1.0)
				assert_float(d.y).is_between(0.0, 1.0)
				for grund: Color in [_w.petrol, _w.petrol_hoch, _w.petrol.lerp(_w.kueste, _w.brandung_max)]:
					var g: Color = _unter_wolken(k, grund, p, phase, _w.wolken_hell)
					var kontur: Color = g.lerp(Color(_w.petrol, 1.0), _w.text_kontur_deckkraft)
					assert_float(_kontrast(_w.knochen_2, kontur)).is_greater_equal(4.5)
				for f: Color in routen:
					assert_float(_kontrast(f, _unter_wolken(k, _w.petrol, p, phase, _w.wolken_hell))).is_greater_equal(3.0)
	# Die Phasen treffen Namen wirklich mit dem hellen Kern einer Wolke.
	assert_int(getroffen).is_greater(5)


func _hausfarben() -> Array[String]:
	var aus: Array[String] = []
	var suche: RegEx = RegEx.create_from_string("#[0-9A-Fa-f]{6}")
	for t: RegExMatch in suche.search_all(FileAccess.get_file_as_string(HAUSFARBEN)):
		aus.append(t.get_string())
	return aus


func test_grenzen_der_aufhellung() -> void:
	assert_float(_w.wolken_hell).is_less_equal(0.12)
	assert_float(_w.wolken_schatten).is_less_equal(0.15)
	assert_float(KarteWolken.hell(1.0, _w)).is_equal(_w.wolken_hell)
	assert_float(KarteWolken.hell(_w.nah_faktor, _w)).is_equal_approx(_w.wolken_hell * 0.5, 0.0001)


func test_zug_dauert_150_bis_290_sekunden_und_beginnt_ausserhalb() -> void:
	var k: KarteWolken = _wolken()
	assert_int(k.zahl()).is_equal(6)
	for i: int in k.zahl():
		var dauer: float = k.dauer_ms(i)
		assert_float(dauer).is_between(150000.0, 290000.0)
		var spruenge: int = 0
		var vorher: Rect2 = k.huelle(i, 0.0)
		for s: int in range(1, int(dauer / 100.0) + 2):
			var jetzt: Rect2 = k.huelle(i, float(s) * 100.0)
			if jetzt.position.x < vorher.position.x:
				spruenge += 1
				# In einem Schritt von 100 ms zieht eine Wolke weniger als eine Einheit weit.
				assert_bool(jetzt.intersects(FELD.grow(-1.0))).is_false()
				assert_bool(vorher.intersects(FELD.grow(-1.0))).is_false()
			vorher = jetzt
		assert_int(spruenge).is_equal(1)


func test_keine_wolke_ueberlagert_eine_andere() -> void:
	for zahl: float in [6.0, 12.0]:
		_w.wolken_zahl = zahl
		var k: KarteWolken = _wolken()
		for s: int in 600:
			for i: int in k.zahl():
				for j: int in i:
					assert_bool(k.huelle(i, float(s) * 1000.0).intersects(k.huelle(j, float(s) * 1000.0))).is_false()


# Außerhalb der Hülle ist eine Wolke unsichtbar; so gilt „außerhalb des Bildes“ und „überlagert nie“ für alles Sichtbare.
func test_huelle_fasst_die_ganze_wolke() -> void:
	var k: KarteWolken = _wolken()
	for x: int in range(-60, 460, 7):
		for y: int in range(-120, 1000, 11):
			var p: Vector2 = Vector2(x, y)
			if k.deckung(p, 40000.0) != Vector2.ZERO:
				var drin: bool = false
				for i: int in k.zahl():
					drin = drin or k.huelle(i, 40000.0).grow(0.01).has_point(p)
				assert_bool(drin).is_true()


func test_wolken_ziehen_in_ruhe_und_stehen_unter_dem_sheet() -> void:
	var karte: Karte = _karte()
	var orte: PackedVector2Array = karte.wolken().orte()
	assert_int(orte.size()).is_equal(6)
	_bilder(karte, 40)
	assert_array(karte.wolken().orte()).is_not_equal(orte)
	karte.sheet_oberkante(400.0)
	_bilder(karte, 2)
	orte = karte.wolken().orte()
	_bilder(karte, 40)
	assert_array(karte.wolken().orte()).is_equal(orte)


func test_reduzierte_bewegung_haelt_die_wolken_sichtbar_an() -> void:
	var karte: Karte = _karte()
	_reduziert = true
	_bilder(karte, 2)
	var orte: PackedVector2Array = karte.wolken().orte()
	_bilder(karte, 40)
	assert_array(karte.wolken().orte()).is_equal(orte)
	assert_bool(karte.wolken().visible).is_true()


func test_im_lauf_fehlen_die_wolken() -> void:
	var karte: Karte = _karte()
	karte.lauf(true)
	_bilder(karte, 2)
	assert_bool(karte.wolken().visible).is_false()
