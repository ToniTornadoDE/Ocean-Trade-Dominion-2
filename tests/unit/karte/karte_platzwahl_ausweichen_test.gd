## Karte Story 026 (Engpass AC-37) und Befund zu Story 005: Name und Frachtpunkte weichen am vollen Knoten nach ihren
## Dichte-Stufen aus, statt über die Engpass-Marke zu fallen; der Platz der Frachtpunkte ist ein Bogen von etwa 54°.
extends GdUnitTestSuite

const ORT: Vector2 = Vector2(200, 400)
const BILD: Rect2 = Rect2(0, 0, 390, 844)

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


# Knoten mit genau einer Route je Sektor (12 Linien, unregelmäßig um ±8° versetzt), Engpass, Name 60 dp breit.
func _knoten(eigene: int) -> PlatzwahlHafen.Eingabe:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.kennung = 3
	e.ort = ORT
	e.rand = BILD
	e.engpass = true
	e.name_breite = 60.0
	e.name_kurz_breite = 24.0
	e.name_umbruch_breite = 32.0
	for s: int in PlatzwahlHafen.SEKTOREN:
		var d: Vector2 = PlatzwahlHafen.mitte(s).rotated(deg_to_rad(-8.0 + 8.0 * float(s % 3)))
		if s < eigene:
			e.eigene_routen.append(d)
			e.eigene_hin.append(true)
		else:
			e.fremde_routen.append(d)
	return e


# Kleinster Abstand Kante zu Kante zweier Rechtecke (negativ bei Überlappung in beiden Achsen).
func _abstand(a: Rect2, b: Rect2) -> float:
	var dx: float = maxf(b.position.x - a.end.x, a.position.x - b.end.x)
	var dy: float = maxf(b.position.y - a.end.y, a.position.y - b.end.y)
	return maxf(dx, dy) if dx < 0.0 or dy < 0.0 else Vector2(dx, dy).length()


# AC-37: Name und alle Plätze der Frachtpunkte halten mindestens `marke_luft_platz` (6 dp) zur Marke, auch wenn jeder Sektor
# eine Route hat (vorher −1,0 und −3,5 dp).
func test_ac37_voller_knoten_name_und_fracht_halten_6_dp_zur_marke() -> void:
	for eigene: int in [1, 12]:
		var e: PlatzwahlHafen.Eingabe = _knoten(eigene)
		var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
		var marke: Rect2 = PlatzwahlHafen.marke_rechteck(erg, ORT, _w)
		assert_bool(marke.has_area()).is_true()
		for r: Rect2 in EbeneFracht.platz(ORT, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, _w):
			assert_float(_abstand(r, marke)).is_greater_equal(_w.marke_luft_platz)
		var mass: Vector2 = {PlatzwahlHafen.NAME_VOLL: Vector2(60, _w.zeile_h),
				PlatzwahlHafen.NAME_UMBRUCH: Vector2(32, 2.0 * _w.zeile_h),
				PlatzwahlHafen.NAME_GEKUERZT: Vector2(24, _w.zeile_h)}[erg.name_form]
		var name: Rect2 = Rect2(ORT + PlatzwahlHafen.mitte(erg.name_sektor) * erg.name_abstand - mass * 0.5, mass)
		assert_float(_abstand(name, marke)).is_greater_equal(_w.marke_luft_platz)
		# Name außerhalb des Viererstapels (R_STAPEL + platz_luft).
		assert_float(erg.name_abstand).is_greater_equal(PlatzwahlHafen.r_aussen(erg.name_sektor, mass, _w) - 0.001)


# Die Stufen gelten der Reihe nach: am vollen Knoten ist der Frachtplatz auf einen Punkt verkleinert oder nach außen
# gerückt, bevor er neben der Marke liegt; ohne Routen bleibt alles in voller Form am Grundradius.
func test_ac37_stufen_erst_am_vollen_knoten() -> void:
	var leer: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	leer.ort = ORT
	leer.rand = BILD
	leer.engpass = true
	leer.name_breite = 60.0
	leer.name_kurz_breite = 24.0
	var erg_leer: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(leer, _w)
	assert_str(String(erg_leer.fracht_form)).is_equal(String(PlatzwahlHafen.FRACHT_FUENF))
	assert_float(erg_leer.fracht_radius).is_equal(EbeneFracht.radius(_w))
	assert_str(String(erg_leer.name_form)).is_equal(String(PlatzwahlHafen.NAME_VOLL))
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(_knoten(12), _w)
	assert_bool(erg.fracht_form == PlatzwahlHafen.FRACHT_EINS or erg.fracht_radius > EbeneFracht.radius(_w)).is_true()


# Befund Story 005: Der Platz ist ein Bogen um die Winkelhalbierende; die gezeichneten Punkte liegen genau auf den Plätzen,
# 5 Punkte spannen etwa 54° (Schritt (fracht_d + fracht_abstand) / r).
func test_frachtplatz_ist_bogen_von_etwa_54_grad_wie_gezeichnet() -> void:
	var r: float = EbeneFracht.radius(_w)
	var plaetze: Array[Rect2] = EbeneFracht.platz(ORT, 3, PlatzwahlHafen.FRACHT_FUENF, r, _w)
	assert_int(plaetze.size()).is_equal(6)
	var a0: float = (plaetze[0].get_center() - ORT).angle()
	var a4: float = (plaetze[4].get_center() - ORT).angle()
	assert_float(rad_to_deg(absf(a4 - a0))).is_equal_approx(53.5, 1.0)
	assert_float((plaetze[2].get_center() - ORT).angle()).is_equal_approx(PlatzwahlHafen.mitte(3).angle(), 0.001)
	var punkte: Array[Zeichenliste.Element] = EbeneFracht.bauen(3, ORT, 3, PlatzwahlHafen.FRACHT_FUENF,
			int(_w.teu_je_punkt) * 5, 0, 0, _w, r)
	for i: int in 5:
		assert_vector(punkte[i].punkte[0]).is_equal_approx(plaetze[i].get_center(), Vector2.ONE * 0.001)
	# Element-Rechteck (System 19) ist die Hülle, unabhängig von der Menge (AC-40).
	var huelle: Rect2 = EbeneFracht.platz_huelle(ORT, 3, PlatzwahlHafen.FRACHT_FUENF, r, _w)
	for p: Rect2 in plaetze:
		assert_bool(huelle.encloses(p)).is_true()


# Fracht AC-60: Am vollen Knoten rückt der Frachtpunkt (die Zahl steht direkt dahinter) höchstens so weit nach außen, dass er
# näher am eigenen Hafen liegt als an jedem anderen; sonst liest man die Menge beim Nachbarn ab (vorher 116 dp).
func test_ac60_frachtpunkt_bleibt_beim_eigenen_hafen() -> void:
	for eigene: int in [0, 1, 12]:
		for abstand: float in [80.0, 110.0, 150.0]:
			var e: PlatzwahlHafen.Eingabe = _knoten(eigene)
			for r: Vector2 in e.eigene_routen + e.fremde_routen:
				e.andere_kerne.append(ORT + r.normalized() * abstand)
			var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
			var punkt: Vector2 = EbeneFracht.platz(ORT, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, _w)[0].get_center()
			for k: Vector2 in e.andere_kerne:
				assert_float(punkt.distance_to(ORT)).override_failure_message(
						"eigene=%d abstand=%.0f r=%.0f" % [eigene, abstand, erg.fracht_radius]).is_less(punkt.distance_to(k))


func test_name_zeilen_je_form() -> void:
	assert_array(Array(PlatzwahlHafen.name_zeilen("Port Said", PlatzwahlHafen.NAME_UMBRUCH))).is_equal(["Port", "Said"])
	assert_array(Array(PlatzwahlHafen.name_zeilen("Hongkong", PlatzwahlHafen.NAME_UMBRUCH))).is_equal(["Hong-", "kong"])
	assert_array(Array(PlatzwahlHafen.name_zeilen("Hongkong", PlatzwahlHafen.NAME_GEKUERZT))).is_equal(["Hon."])
	assert_array(Array(PlatzwahlHafen.name_zeilen("Hongkong", PlatzwahlHafen.NAME_VOLL))).is_equal(["Hongkong"])


# AC-37, Hafen nah am Bildrand (20 dp und Umgebung): Die Marke bleibt an jedem Rand und bei jedem Routenwinkel 12 dp
# (`platz_rand`) im Bild, 4 dp vom Ringstapel und von der Route. Vorher galt der Sektor bei `platz_abstand` (30 dp) als
# frei, die Marke stand aber erst ab [method PlatzwahlHafen.marke_r_min] (32 dp) und lief nach außen aus dem Bild.
func test_ac37_marke_bleibt_am_bildrand_im_bild() -> void:
	var fehler: Array[String] = []
	for abstand: float in [14.0, 20.0, 24.0, 28.0, 34.0, 40.0]:
		for ort: Vector2 in [Vector2(abstand, 400), Vector2(BILD.end.x - abstand, 400), Vector2(200, abstand),
				Vector2(200, BILD.end.y - abstand)]:
			for grad: int in range(0, 360, 15):
				var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
				e.kennung = 1
				e.ort = ort
				e.rand = BILD
				e.engpass = true
				e.name_breite = 60.0
				e.name_kurz_breite = 24.0
				var route: Vector2 = Vector2.from_angle(deg_to_rad(float(grad)))
				if not BILD.has_point(ort + route * 100.0):
					continue
				e.eigene_routen.append(route)
				e.eigene_hin.append(true)
				var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
				var marke: Rect2 = PlatzwahlHafen.marke_rechteck(erg, ort, _w)
				var mitte: Vector2 = marke.get_center()
				if not BILD.grow(-_w.platz_rand + 0.001).encloses(marke) \
						or mitte.distance_to(ort) < PlatzwahlHafen.marke_r_min(_w) - 0.001 \
						or PlatzwahlHafen.marke_routen_luft(ort, mitte, e.eigene_routen, _w) < _w.marke_luft - 0.001:
					fehler.append("ort=%s grad=%d marke=%s" % [ort, grad, marke])
	assert_array(fehler).is_empty()
