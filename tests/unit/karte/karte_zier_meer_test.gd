## Wellen und Brandung (Karte Regeln 17 und 18; Story karte/029): nur auf dem Meer, Abstand `zier_luft` der ganzen Bahn,
## Deckkraft-Grenze der Brandung in jeder Phase, keine Brandung an Routen, Ton gegen den Petrol-Grund.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const LAGEN: Dictionary = {1: Vector2(100, 150), 2: Vector2(150, 650), 3: Vector2(225, 380)}

var _w: KarteWerte = null
var _messungen: int = 0


func before_test() -> void:
	_w = KarteFakes.werte()
	_messungen = 0


# Küste als Rechteck mit enger Bucht von rechts.
func _ecken() -> PackedVector2Array:
	return PackedVector2Array([Vector2(230, 300), Vector2(340, 300), Vector2(340, 390), Vector2(260, 394), Vector2(340, 400),
			Vector2(340, 480), Vector2(230, 480)])


func _kuesten() -> Array:
	var ecken: PackedVector2Array = _ecken()
	var stuecke: Array = []
	for i: int in ecken.size():
		var z: Vector2 = ecken[(i + 1) % ecken.size()]
		stuecke.append([ecken[i], (ecken[i] + z) * 0.5, z])
	return [{Darstellung.UMRISS_STUECKE: stuecke}]


func _karte(nah: bool = false, mit_kuesten: bool = true) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	netz.linie_dazu(20, KI, [2, 3])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(LAGEN.keys()), func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "Hafen %d" % h, SPIELER, _kuesten if mit_kuesten else Callable()))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	for i: int in 10:
		karte._process(0.05)
	if nah:
		karte.nah()
		for i: int in 20:
			karte._process(0.05)
	return karte


func _abstand(r: Rect2, a: Vector2, b: Vector2) -> float:
	return KarteKielwasser.Sperre.eckig(r).abstand(a, b)


func test_wellen_stehen_nur_auf_dem_meer() -> void:
	var karte: Karte = _karte()
	var bahnen: Array[Rect2] = karte.meer_zier().wellen_bahnen()
	assert_int(bahnen.size()).is_between(50, int(_w.wellen_zahl))
	var land: PackedVector2Array = _ecken()
	for r: Rect2 in bahnen:
		assert_bool(Geometry2D.is_point_in_polygon(r.get_center(), land)).is_false()
		for i: int in land.size():
			assert_float(_abstand(r, land[i], land[(i + 1) % land.size()])).is_greater(0.0)


func test_wellen_halten_abstand_zu_namen_und_bahnenband() -> void:
	for nah: bool in [false, true]:
		var karte: Karte = _karte(nah)
		var t: KarteTransform = karte.bild().transform
		var bahnen: Array[Rect2] = karte.meer_zier().wellen_bahnen()
		assert_int(bahnen.size()).is_greater(20)
		var band: PackedVector2Array = Karte.versetzt(PackedVector2Array([t.nach_bild(LAGEN[1]), t.nach_bild(LAGEN[2])]),
				(_w.eigene_strich + _w.bahnenband) * 0.5)
		for r: Rect2 in bahnen:
			var b: Rect2 = Rect2(t.nach_bild(r.position), r.size * t.massstab)
			assert_float(_abstand(b, band[0], band[1])).is_greater_equal(_w.bahnenband * 0.5 + _w.zier_luft - 0.1)
			for h: int in karte.platzwahl().ergebnisse:
				var ort: Vector2 = t.nach_bild(LAGEN[h])
				for p: Rect2 in karte.platzwahl().ergebnisse[h].plaetze:
					assert_bool(b.grow(_w.zier_luft - 0.1).intersects(Rect2(p.position + ort, p.size))).is_false()


# Die Bahn einer Welle umfasst jede Phase: Drift und Hub bleiben darin, und zurück springt sie nur unsichtbar.
func test_welle_bleibt_in_ihrer_bahn_und_springt_unsichtbar() -> void:
	var vorher: Vector2 = KarteMeerZier.welle(0.0, 1.0, 0.7, _w)
	for i: int in range(1, 2000):
		var jetzt: Vector2 = KarteMeerZier.welle(float(i) * 20.0, 1.0, 0.7, _w)
		assert_float(jetzt.x).is_between(0.0, _w.wellen_drift)
		assert_float(absf(jetzt.y)).is_less_equal(1.0)
		if absf(jetzt.x - vorher.x) > 1.0:
			assert_float(KarteMeerZier.wellen_alpha(jetzt.y, _w)).is_equal(0.0)
			assert_float(KarteMeerZier.wellen_alpha(vorher.y, _w)).is_equal(0.0)
		vorher = jetzt


func test_brandung_bleibt_in_jeder_phase_unter_der_grenze() -> void:
	var hoechste: float = 0.0
	for i: int in 700:
		for s: Vector2 in KarteMeerZier.saeume(float(i) * 10.0, _w):
			hoechste = maxf(hoechste, s.y)
			assert_float(s.x).is_between(0.0, _w.brandung_b * 0.5)
	assert_float(hoechste).is_between(_w.brandung_max * 0.98, _w.brandung_max + 0.000001)
	assert_float(_w.brandung_max).is_equal(0.34)


# Jede Stelle der Brandung wird höchstens einmal gemalt; sonst addierte sich die Deckkraft in Buchten.
func test_brandung_ueberlappt_sich_nicht() -> void:
	var zellen: Dictionary[Vector2, bool] = {}
	var felder: Array[Rect2] = _karte().meer_zier().brandung_felder()
	assert_int(felder.size()).is_greater(50)
	for r: Rect2 in felder:
		assert_vector(r.size).is_equal(Vector2.ONE * KarteMeerZier.RASTER)
		assert_vector(r.position).is_equal(r.position.snapped(Vector2.ONE * KarteMeerZier.RASTER))
		assert_bool(zellen.has(r.position)).is_false()
		zellen[r.position] = true


# Eigene und fremde Routen: Wo die Brandung sichtbar ist, liegt keine Route näher als `zier_luft`.
func test_brandung_fehlt_an_routen() -> void:
	for nah: bool in [false, true]:
		var karte: Karte = _karte(nah)
		var m: float = karte.bild().transform.massstab
		var sichtbar: int = 0
		for r: Rect2 in karte.meer_zier().brandung_felder(true):
			sichtbar += 1
			for paar: Array in [[1, 2], [2, 3]]:
				assert_float(_abstand(r, LAGEN[paar[0]], LAGEN[paar[1]]) * m).is_greater_equal(_w.zier_luft - 0.01)
		assert_int(sichtbar).is_greater(30)
		assert_int(sichtbar).is_less(karte.meer_zier().brandung_felder().size())


func test_ton_bleibt_leiser_als_die_kuestenlinie() -> void:
	for f: Color in [_w.petrol.lerp(_w.kueste, _w.wellen_deckkraft), _w.petrol.lerp(_w.kueste, _w.brandung_max)]:
		assert_float(_kontrast(f, _w.petrol)).is_between(1.2, 3.14)


func _kontrast(a: Color, b: Color) -> float:
	var x: float = a.srgb_to_linear().get_luminance()
	var y: float = b.srgb_to_linear().get_luminance()
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)


# Ohne Küsten-Daten ist unbekannt, wo Meer ist: keine Wellen, keine Brandung, kein Takt.
func test_ohne_kuesten_keine_zier() -> void:
	var karte: Karte = _karte(false, false)
	assert_int(karte.meer_zier().wellen_bahnen().size()).is_equal(0)
	assert_int(karte.bildrate_milli()).is_equal(0)


func test_gleiche_eingaben_gleiche_wellen() -> void:
	assert_array(_karte().meer_zier().wellen_bahnen()).is_equal(_karte().meer_zier().wellen_bahnen())


# Die Suche hält das Budget: Bei teurer Uhr rechnet jeder Schritt nur ein Stück, das Ergebnis ist dasselbe.
func test_suche_in_schritten_ergibt_dasselbe() -> void:
	var weit: KarteWeltdaten = KarteWeltdaten.neu(PackedInt64Array(), Callable(), Callable(), Callable(), Callable(), SPIELER,
			_kuesten)
	var routen: Array[PackedVector2Array] = [PackedVector2Array([LAGEN[1], LAGEN[2]])]
	var sperren: Array[Rect2] = [Rect2(20, 100, 60, 12)]
	var ergebnisse: Array = []
	for kosten: int in [0, 1000]:
		_messungen = 0
		var s: KarteMeerZier.Suche = KarteMeerZier.Suche.starten(KarteMeerZier.Grund.neu(weit.land_umrisse()), routen, routen,
				sperren, 0.8, _w)
		var schritte: int = 0
		while not s.fertig():
			s.schritt(_w, 4000, func() -> int:
				_messungen += 1
				return _messungen * kosten)
			schritte += 1
		ergebnisse.append(s.wellen)
		assert_bool(schritte > 5).is_equal(kosten > 0)
	assert_array(ergebnisse[0]).is_equal(ergebnisse[1])
	assert_int((ergebnisse[0] as Array).size()).is_greater(50)
