## Karte Story 005: Platzwahl je Hafen nach `platz_kosten` (AC-4), Dichte-Stufe mit Hysterese (AC-5), Bahnenband (AC-16),
## Ringstapel-Überlappung und feste Reihenfolge eines Laufs.
extends GdUnitTestSuite

## Rotterdam im Bild (Fixture, Bild-dp) im Bild 390 × 844.
const ORT: Vector2 = Vector2(200, 400)
const BILD: Rect2 = Rect2(0, 0, 390, 844)
## GDD Example: Routen in den Sektoren 0, 1, 3, 4, 10; Land in 2, 5, 6.
const ROUTEN: Array[int] = [0, 1, 3, 4, 10]
const LAND: Array[int] = [2, 5, 6]

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _keil(s: int) -> PackedVector2Array:
	var a0: float = deg_to_rad(30.0 * s)
	return PackedVector2Array([ORT, ORT + Vector2.from_angle(a0) * 60.0, ORT + PlatzwahlHafen.mitte(s) * 60.0,
			ORT + Vector2.from_angle(a0 + deg_to_rad(30.0)) * 60.0])


func _rotterdam(engpass: bool, alle_eigen: bool = false) -> PlatzwahlHafen.Eingabe:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.kennung = 3
	e.ort = ORT
	e.rand = BILD
	# Wie das GDD-Beispiel AC-4: eine eigene Route (Sektor 0, Linie nach Dakar, Hin ab Rotterdam: Korridor zur Route in
	# Sektor 1), vier fremde in 1, 3, 4 und 10. Fünf eigene Korridore würden die Lücke von Sektor 2 sperren (Regel 10).
	for s: int in ROUTEN:
		if s == 0 or alle_eigen:
			e.eigene_routen.append(PlatzwahlHafen.mitte(s))
			e.eigene_hin.append(not alle_eigen)
		else:
			e.fremde_routen.append(PlatzwahlHafen.mitte(s))
	for s: int in LAND:
		e.land.append(_keil(s))
	e.namen_seite = PlatzwahlHafen.SEITE_LAND
	e.engpass = engpass
	return e


# Hindernisse (4 × 4 dp) auf der Winkelhalbierenden von Sektor [param s] von [param von] bis [param bis] dp.
func _sperren(e: PlatzwahlHafen.Eingabe, s: int, von: float, bis: float) -> void:
	var r: float = von
	while r <= bis:
		e.hindernisse.append(Rect2(ORT + PlatzwahlHafen.mitte(s) * r - Vector2(2, 2), Vector2(4, 4)))
		r += 4.0


func test_sektor_zaehlt_im_uhrzeigersinn_ab_rechts() -> void:
	assert_int(PlatzwahlHafen.sektor(Vector2(1, 0.01))).is_equal(0)
	assert_int(PlatzwahlHafen.sektor(Vector2(0, 1))).is_equal(3)
	assert_int(PlatzwahlHafen.sektor(Vector2(-1, 0.01))).is_equal(5)
	assert_int(PlatzwahlHafen.sektor(Vector2(-0.01, -1))).is_equal(8)
	assert_float(PlatzwahlHafen.platz_kosten(0, 5, 2)).is_equal_approx(50.02, 0.0001)


# Feld innerhalb von `platz_rand`: bei normaler Größe genau `grow(-rand)`, bei zu kleiner Fläche nie negativ (Größe 0).
func test_innenfeld_nie_negativ() -> void:
	assert_that(PlatzwahlHafen.innenfeld(BILD, 12.0)).is_equal(BILD.grow(-12.0))
	assert_that(PlatzwahlHafen.innenfeld(Rect2(8, 16, 48, 10), 12.0)).is_equal(Rect2(20, 21, 24, 0))
	assert_that(PlatzwahlHafen.innenfeld(Rect2(8, 16, 10, -40), 12.0).size).is_equal(Vector2.ZERO)
	var e: PlatzwahlHafen.Eingabe = _rotterdam(false)
	assert_that(e.innen(12.0)).is_equal(BILD.grow(-12.0))
	e.rand = Rect2(0, 0, 100, 100)
	assert_that(e.innen(12.0)).is_equal(Rect2(12, 12, 76, 76))
	assert_that(e.innen(10.0)).is_equal(Rect2(10, 10, 80, 80))


# AC-4: Marke in Sektor 7 (Mitte der größten routenfreien Folge 5 bis 9), Name in Sektor 2 (Land, Kosten 0,02).
func test_ac4_marke_in_sektor_7_und_name_in_sektor_2() -> void:
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(_rotterdam(true), _w)
	assert_int(erg.marke_sektor).is_equal(7)
	assert_str(String(erg.marke_rueckfall)).is_empty()
	assert_int(erg.name_sektor).is_equal(2)
	assert_str(String(erg.name_form)).is_equal("voll")
	assert_int(erg.reede_sektor).is_not_equal(7)
	assert_int(erg.reede_sektor).is_greater_equal(0)


# AC-4: Ohne Engpass gewinnt unter den Landsektoren 2, 5 und 6 der nähere Platz in Sektor 6; das Reede-Feld behält Platz.
func test_ac4_ohne_engpass_name_in_sektor_6() -> void:
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(_rotterdam(false), _w)
	assert_int(erg.marke_sektor).is_equal(-1)
	assert_int(erg.name_sektor).is_equal(6)
	assert_int(erg.reede_sektor).is_greater_equal(0)


# Vorzug der Marke: größte routenfreie Folge, bei gerader Länge die kleinere Mitte.
func test_groesste_freie_mitte() -> void:
	var belegt: Array[bool] = []
	for s: int in 12:
		belegt.append(ROUTEN.has(s))
	assert_int(PlatzwahlHafen.groesste_freie_mitte(belegt)).is_equal(7)
	belegt[9] = true
	assert_int(PlatzwahlHafen.groesste_freie_mitte(belegt)).is_equal(6)
	var alle: Array[bool] = []
	alle.resize(12)
	alle.fill(true)
	assert_int(PlatzwahlHafen.groesste_freie_mitte(alle)).is_equal(-1)


# AC-4 Rückfall 1: Kollidiert die Marke in allen Sektoren, rückt sie auf der Winkelhalbierenden von Sektor 7 nach außen.
func test_ac4_rueckfall_marke_rueckt_in_sektor_7_nach_aussen() -> void:
	var e: PlatzwahlHafen.Eingabe = _rotterdam(true)
	for s: int in [2, 5, 6, 7, 8, 9, 11]:
		_sperren(e, s, _w.platz_abstand, _w.platz_abstand)
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_int(erg.marke_sektor).is_equal(7)
	assert_str(String(erg.marke_rueckfall)).is_equal("aussen")
	assert_float(erg.marke_abstand).is_greater(_w.platz_abstand)


# AC-4 Rückfall 2: Scheitert das Rücken in Sektor 7, nimmt sie den nächstgrößeren routenfreien Sektor (Folge {2}).
func test_ac4_rueckfall_naechstgroesserer_sektor() -> void:
	var e: PlatzwahlHafen.Eingabe = _rotterdam(true)
	for s: int in [2, 5, 6, 8, 9, 11]:
		_sperren(e, s, _w.platz_abstand, _w.platz_abstand)
	_sperren(e, 7, _w.platz_abstand, 200.0)
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_int(erg.marke_sektor).is_equal(2)
	assert_str(String(erg.marke_rueckfall)).is_equal("naechster")


# AC-4 Rückfall 3: Scheitert beides, steht die Marke im Sektor mit den wenigsten Kollisionen und entfällt nie.
func test_ac4_rueckfall_wenigste_kollisionen() -> void:
	# Alle fünf Routen eigen: Route, Bahnenband und Korridor belegen ihre Sektoren mehrfach.
	var e: PlatzwahlHafen.Eingabe = _rotterdam(true, true)
	for s: int in [5, 6, 8, 9]:
		_sperren(e, s, _w.platz_abstand, _w.platz_abstand)
	for s: int in [2, 7, 11]:
		_sperren(e, s, _w.platz_abstand, 200.0)
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_str(String(erg.marke_rueckfall)).is_equal("wenigste")
	# Mindestens `marke_r_min` (4 dp zum Ringstapel, Engpass AC-37; Story 026).
	assert_float(erg.marke_abstand).is_greater_equal(PlatzwahlHafen.marke_r_min(_w))
	# Sektor 8: nur sein eigenes Hindernis; die Sektoren mit Strahl, Route oder zwei Hindernissen haben mehr, ebenso 5 und 6
	# (Bahnenband und Korridor der Route in Sektor 4 reichen hinein) und 9 (Route in Sektor 10), seit Band und Korridor
	# geometrisch zählen (GDD Regel 10).
	assert_int(erg.marke_sektor).is_equal(8)


# AC-4: Sind alle 12 Sektoren für den Namen kollidierend, wird er umgebrochen und erst dann gekürzt (protokolliert).
func test_ac4_name_wird_umgebrochen_dann_gekuerzt() -> void:
	var e: PlatzwahlHafen.Eingabe = _rotterdam(false)
	e.name_breite = 400.0
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_str(String(erg.name_form)).is_equal("umbruch")
	e.name_breite = 800.0
	var haefen: Array[PlatzwahlHafen.Eingabe] = [e]
	var lauf: Platzwahl = Platzwahl.lauf(haefen, _w)
	assert_str(String(lauf.ergebnisse[3].name_form)).is_equal("gekuerzt")
	assert_array(Array(lauf.gekuerzt)).is_equal([3])


func _korridor_hafen(fremde_y: float, vorher: int) -> PlatzwahlHafen.Eingabe:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.kennung = 9
	e.ort = ORT
	e.rand = BILD
	e.eigene_routen.append(Vector2.RIGHT)
	e.stufe_vorher = vorher
	if not is_nan(fremde_y):
		# Korridor (Route nach rechts in Zurück-Richtung, Seite der Stundenmarken): Mittelachse y = 391 von x 231 bis 301,
		# halbe Breite 4.
		e.fremde_strecken.append(PackedVector2Array([Vector2(225, fremde_y), Vector2(310, fremde_y)]))
	return e


# AC-5: Korridor berührt eine fremde Route → Stufe 2. Ohne die Route, frei nur ohne Puffer → Stufe 2 bleibt; mit Puffer
# frei → Stufe 1 beim nächsten Lauf.
func test_ac5_dichte_stufe_mit_hysterese() -> void:
	var korridor_y: float = ORT.y - _w.korridor_achse
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(korridor_y, 0), _w).stufe).is_equal(2)
	var knapp: float = korridor_y - _w.korridor_b * 0.5 - _w.dichte_puffer * 0.5
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(knapp, 0), _w).stufe).is_equal(1)
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(knapp, 2), _w).stufe).is_equal(2)
	var weit: float = korridor_y - _w.korridor_b * 0.5 - _w.dichte_puffer - 2.0
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(weit, 2), _w).stufe).is_equal(1)
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(NAN, 2), _w).stufe).is_equal(1)


# AC-5: Die Engpass-Marke im Korridor gibt ebenfalls Stufe 2.
func test_ac5_marke_im_korridor_gibt_stufe_2() -> void:
	var e: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
	var marke: Rect2 = Rect2(Vector2(260, 387), Vector2(8, 8))
	assert_int(PlatzwahlHafen.dichte_stufe(e, _w, marke, true)).is_equal(2)


# AC-5: Ohne Platz für Reihe und Reede ist die Stufe 3.
func test_ac5_ohne_platz_fuer_reihe_und_reede_stufe_3() -> void:
	var e: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
	e.rand = Rect2(ORT - Vector2(20, 20), Vector2(40, 40))
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_int(erg.reede_sektor).is_equal(-1)
	assert_int(erg.stufe).is_equal(3)


# AC-5: Die Stufe entsteht nur im Lauf; mit gleicher Geometrie und der eigenen Stufe als Eingabe bleibt sie gleich.
func test_ac5_stufe_bleibt_ohne_geaenderte_geometrie() -> void:
	var korridor_y: float = ORT.y - _w.korridor_achse
	var erste: int = PlatzwahlHafen.rechnen(_korridor_hafen(korridor_y, 0), _w).stufe
	assert_int(PlatzwahlHafen.rechnen(_korridor_hafen(korridor_y, erste), _w).stufe).is_equal(erste)


# AC-16: Ohne Prognose und mit 3 bestätigten und 1 gewählten Bahn stehen Marke, Frachtpunkte und Name im selben Sektor.
func test_ac16_bahnenband_haelt_die_sektoren() -> void:
	var ohne: PlatzwahlHafen.Eingabe = _rotterdam(true)
	var mit: PlatzwahlHafen.Eingabe = _rotterdam(true)
	mit.bahnen = 4
	var a: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(ohne, _w)
	var b: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(mit, _w)
	assert_int(b.marke_sektor).is_equal(a.marke_sektor)
	assert_int(b.fracht_sektor).is_equal(a.fracht_sektor)
	assert_int(b.name_sektor).is_equal(a.name_sektor)
	# Frachtpunkte wählen immer einen Sektor, nie den einer Route.
	assert_bool(ROUTEN.has(a.fracht_sektor)).is_false()


# Entscheidung 8b (Nutzer 2026-12-22, Variante A; GDD 0221679e): Der Korridor der Abfahrtsreihe liegt auf der Seite der
# Stundenmarken und berührt das Bahnenband der eigenen Route nie, für beide Laufrichtungen und alle Routenwinkel. Die Seite
# des Bands kommt aus der Zeichnung ([method Karte.versetzt] der Route in Hin-Richtung), die der Marken aus
# [method EbeneHafen.stundenmarken], die Rümpfe aus [method EbeneStehend.reihe_mitte].
func test_8b_korridor_beruehrt_das_eigene_bahnenband_nie() -> void:
	for grad: float in [0.0, 17.0, 45.0, 90.0, 133.0, 180.0, 222.0, 270.0, 301.0, 345.0]:
		var d: Vector2 = Vector2.from_angle(deg_to_rad(grad))
		for hin: bool in [true, false]:
			var weit: Vector2 = ORT + d * 200.0
			var route: PackedVector2Array = PackedVector2Array([ORT, weit] if hin else [weit, ORT])
			var n: Vector2 = PlatzwahlHafen.korridor_normale(d, hin)
			# Bahnenband: innerste und äußerste Bahn liegen auf der Gegenseite des Korridors.
			for platz: int in [0, 3]:
				var bahn: PackedVector2Array = Karte.versetzt(route, EbeneBahnen.abstand(platz, _w))
				assert_float((bahn[0] - route[0]).dot(n)).is_equal_approx(-EbeneBahnen.abstand(platz, _w), 0.01)
			# Stundenmarken: auf der Seite des Korridors.
			var marken: Array[Zeichenliste.Element] = EbeneHafen.stundenmarken(1, route, 8, Color.WHITE, _w)
			assert_int(marken.size()).is_greater(0)
			for m: Zeichenliste.Element in marken:
				assert_float((m.punkte[1] - m.punkte[0]).dot(n)).is_greater(0.0)
			# Rumpfkörper der Reihe (halbe Breite bis 4 dp): innen mindestens 5 dp neben der Routenmitte auf der Seite des
			# Korridors, also nie im Band (das auf der Gegenseite ab der Routenkante beginnt).
			var halb_max: float = _w.rumpf_mass(&"2").y * 0.5
			for i: int in 3:
				var innen: float = (EbeneStehend.reihe_mitte(ORT, d, hin, i, _w) - ORT).dot(n) - halb_max
				assert_float(innen).is_equal_approx(_w.korridor_achse - halb_max, 0.01)
				assert_float(innen).is_greater(0.0)


# Entscheidung 8b: Die Dichte-Stufe springt nicht allein wegen einer eigenen Bahn auf 2. Eine Route in beiden Laufrichtungen
# und zwei eigene Routen 45 Grad auseinander, deren Bänder vom jeweils anderen Korridor weg liegen: Stufe 1 mit und ohne
# Bahnen. Liegt das Band der zweiten Route zwischen beiden (Hin ab dem Hafen), zählt es weiter (Stufe 2).
func test_8b_eigene_bahn_hebt_die_stufe_nicht() -> void:
	for hin: bool in [true, false]:
		for bahnen: int in [0, 4]:
			var e: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
			e.eigene_hin.append(hin)
			e.bahnen = bahnen
			assert_int(PlatzwahlHafen.rechnen(e, _w).stufe).is_equal(1)
	for bahnen: int in [0, 4]:
		var paar: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
		paar.eigene_routen.append(Vector2.from_angle(deg_to_rad(45.0)))
		paar.eigene_hin.assign([true, false])
		paar.bahnen = bahnen
		assert_int(PlatzwahlHafen.rechnen(paar, _w).stufe).is_equal(1)
	var zwischen: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
	zwischen.eigene_routen.append(Vector2.from_angle(deg_to_rad(45.0)))
	zwischen.eigene_hin.assign([true, true])
	assert_int(PlatzwahlHafen.rechnen(zwischen, _w).stufe).is_equal(2)


# GDD Regel 10: Der Korridor der Abfahrtsreihe ist fest belegt. Name, Frachtpunkte und Engpass-Marke schneiden nie die
# Rumpfkörper der Reihe (3 Plätze, Hochsee 22 × 8 dp, längs der Route), für beide Laufrichtungen und mehrere Winkel, mit
# einer und mit zwei eigenen Routen (Befund aus dem 8b-Beleg: „Rotterdam“ lief in den Hochsee-Rumpf).
func test_name_fracht_und_marke_schneiden_die_reihe_nie() -> void:
	var mass: Vector3 = _w.rumpf_mass(&"2")
	for grad: float in [0.0, 30.0, 65.0, 100.0, 150.0, 200.0, 245.0, 290.0, 330.0]:
		for hin: bool in [true, false]:
			for zweite: bool in [false, true]:
				var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
				e.kennung = 4
				e.ort = ORT
				e.rand = BILD
				e.engpass = true
				e.name_breite = 60.0
				e.name_kurz_breite = 24.0
				var d: Vector2 = Vector2.from_angle(deg_to_rad(grad))
				e.eigene_routen.append(d)
				e.eigene_hin.append(hin)
				if zweite:
					e.eigene_routen.append(d.rotated(deg_to_rad(140.0)))
					e.eigene_hin.append(not hin)
				var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
				var rects: Array[Rect2] = PlatzwahlHafen.belegte_plaetze(erg, e, _w)
				rects.append(PlatzwahlHafen.marke_rechteck(erg, ORT, _w))
				for i: int in e.eigene_routen.size():
					var dr: Vector2 = e.eigene_routen[i].normalized()
					for platz: int in 3:
						var m: Vector2 = EbeneStehend.reihe_mitte(ORT, dr, e.eigene_hin[i], platz, _w)
						var l: Vector2 = dr * mass.x * 0.5
						var b: Vector2 = dr.orthogonal() * mass.y * 0.5
						var rumpf: PackedVector2Array = PackedVector2Array([m - l - b, m + l - b, m + l + b, m - l + b])
						for r: Rect2 in rects:
							var poly: PackedVector2Array = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
									r.end, Vector2(r.position.x, r.end.y)])
							assert_bool(Geometry2D.intersect_polygons(rumpf, poly).is_empty()) \
									.override_failure_message("Winkel %.0f hin=%s zweite=%s Route %d Platz %d trifft %s" % [
										grad, hin, zweite, i, platz, r]).is_true()


# GDD Regel 10: Das Bahnenband gilt immer als belegt, auf der Gegenseite des Korridors. Name und Marke schneiden es nie
# (vom Ringstapel bis zum Ende des Korridors), für beide Laufrichtungen und mehrere Winkel (Befund aus dem 8b-Beleg nach dem
# Korridor-Fix: „Rotterdam“ stand auf den Bahnen). Die Frachtpunkte sind ausgenommen (Durchgangshafen, Test unten).
func test_name_und_marke_schneiden_das_bahnenband_nie() -> void:
	for grad: float in [0.0, 30.0, 65.0, 100.0, 150.0, 200.0, 245.0, 290.0, 330.0]:
		for hin: bool in [true, false]:
			for zweite: bool in [false, true]:
				var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
				e.kennung = 4
				e.ort = ORT
				e.rand = BILD
				e.engpass = true
				e.name_breite = 60.0
				e.name_kurz_breite = 24.0
				var d: Vector2 = Vector2.from_angle(deg_to_rad(grad))
				e.eigene_routen.append(d)
				e.eigene_hin.append(hin)
				if zweite:
					e.eigene_routen.append(d.rotated(deg_to_rad(140.0)))
					e.eigene_hin.append(not hin)
				var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
				var rects: Array[Rect2] = [PlatzwahlHafen.belegte_plaetze(erg, e, _w).back()]
				rects.append(PlatzwahlHafen.marke_rechteck(erg, ORT, _w))
				for i: int in e.eigene_routen.size():
					var dr: Vector2 = e.eigene_routen[i].normalized()
					var seite: Vector2 = -PlatzwahlHafen.korridor_normale(dr, e.eigene_hin[i])
					var innen: float = _w.eigene_strich * 0.5
					var a: Vector2 = ORT + dr * KarteFormeln.R_STAPEL
					var b: Vector2 = ORT + dr * (_w.korridor_start + PlatzwahlHafen.KORRIDOR_L)
					var band: PackedVector2Array = PackedVector2Array([a + seite * innen, b + seite * innen,
							b + seite * (innen + _w.bahnenband), a + seite * (innen + _w.bahnenband)])
					for r: Rect2 in rects:
						var poly: PackedVector2Array = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
								r.end, Vector2(r.position.x, r.end.y)])
						assert_bool(Geometry2D.intersect_polygons(band, poly).is_empty()) \
								.override_failure_message("Winkel %.0f hin=%s zweite=%s Route %d trifft %s" % [
									grad, hin, zweite, i, r]).is_true()


# GDD Karte AC-46: Auf kurzer Strecke endet der Korridor 29 dp vom Kern (48 dp Abstand). Eine fremde
# Route quer bei 45 dp hebt die Stufe dann nicht mehr, eine bei 20 dp schon.
func test_ac46_korridor_auf_kurzer_strecke() -> void:
	for satz: Array in [[INF, 45.0, 2], [48.0, 45.0, 1], [48.0, 20.0, 2], [106.0, 45.0, 2]]:
		var e: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
		e.eigene_strecken.append(float(satz[0]))
		e.fremde_strecken.append(PackedVector2Array([ORT + Vector2(float(satz[1]), -60.0), ORT + Vector2(float(satz[1]), -1.0)]))
		assert_int(PlatzwahlHafen.rechnen(e, _w).stufe).override_failure_message(str(satz)).is_equal(int(satz[2]))


# AC-46: Name, Frachtpunkte und Marke schneiden den Rumpf der kurzen Strecke nie (beide Klassen).
func test_ac46_name_fracht_und_marke_halten_die_kurze_reihe_frei() -> void:
	for grad: float in [0.0, 30.0, 65.0, 100.0, 150.0, 200.0, 245.0, 290.0, 330.0]:
		for hin: bool in [true, false]:
			for strecke: float in [32.0, 48.0, 90.0]:
				var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
				e.kennung = 4
				e.ort = ORT
				e.rand = BILD
				e.engpass = true
				e.name_breite = 60.0
				e.name_kurz_breite = 24.0
				var d: Vector2 = Vector2.from_angle(deg_to_rad(grad))
				e.eigene_routen.append(d)
				e.eigene_hin.append(hin)
				e.eigene_strecken.append(strecke)
				var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
				var rects: Array[Rect2] = PlatzwahlHafen.belegte_plaetze(erg, e, _w)
				rects.append(PlatzwahlHafen.marke_rechteck(erg, ORT, _w))
				var n: Vector2 = PlatzwahlHafen.korridor_normale(d, hin)
				for klasse: StringName in [&"1", &"2"]:
					var mass: Vector3 = _w.rumpf_mass(klasse)
					var von: float = clampf(strecke * 0.5 - mass.x, 7.0, 31.0)
					var a: Vector2 = ORT + d * von + n * (_w.korridor_achse - mass.y * 0.5)
					var l: Vector2 = d * mass.x
					var q: Vector2 = n * mass.y
					var platz: PackedVector2Array = PackedVector2Array([a, a + l, a + l + q, a + q])
					for r: Rect2 in rects:
						var poly: PackedVector2Array = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
								r.end, Vector2(r.position.x, r.end.y)])
						assert_bool(Geometry2D.intersect_polygons(platz, poly).is_empty()).override_failure_message(
								"Winkel %.0f hin=%s Strecke %.0f Klasse %s trifft %s" % [grad, hin, strecke, klasse, r]).is_true()


# Durchgangshafen (eine eigene Linie läuft durch, zwei Routen gegenüber) ohne Engpass: Korridor und Bahnenband zählen
# geometrisch, lassen aber Platz für fünf Frachtpunkte samt Zahl (sonst fiele jeder Zwischenhafen auf einen Punkt).
func test_durchgangshafen_behaelt_fuenf_frachtpunkte() -> void:
	for grad: float in [0.0, 20.0, 45.0, 68.0, 90.0, 115.0, 150.0, 170.0]:
		for hin: bool in [true, false]:
			var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
			e.kennung = 4
			e.ort = ORT
			e.rand = BILD
			e.name_breite = 60.0
			e.name_kurz_breite = 24.0
			var d: Vector2 = Vector2.from_angle(deg_to_rad(grad))
			e.eigene_routen.append(d)
			e.eigene_hin.append(hin)
			e.eigene_routen.append(-d)
			e.eigene_hin.append(not hin)
			var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
			assert_str(String(erg.fracht_form)).override_failure_message("Winkel %.0f hin=%s: %s" % [
					grad, hin, erg.fracht_form]).is_equal(String(PlatzwahlHafen.FRACHT_FUENF))


# Ringstapel (Formel aus Story 003): Überlappen sie, zeigen beide Häfen einen Ring und die Ziffer.
func test_ringstapel_ueberlappen_beide_einzeln() -> void:
	var a: PlatzwahlHafen.Eingabe = _rotterdam(false)
	var b: PlatzwahlHafen.Eingabe = _korridor_hafen(NAN, 0)
	b.ort = ORT + Vector2(0, 39)
	a.wendet_eigene_linie = true
	var haefen: Array[PlatzwahlHafen.Eingabe] = [b, a]
	var lauf: Platzwahl = Platzwahl.lauf(haefen, _w)
	assert_bool(lauf.ergebnisse[3].ring_einzeln).is_true()
	assert_bool(lauf.ergebnisse[9].ring_einzeln).is_true()
	b.ort = ORT + Vector2(0, 41)
	lauf = Platzwahl.lauf(haefen, _w)
	assert_bool(lauf.ergebnisse[3].ring_einzeln).is_false()


# ADR-0007 §6: feste Reihenfolge nach Kennung; Hafen für Hafen gerechnet gleicht dem Lauf am Stück.
func test_lauf_am_stueck_gleich_hafen_fuer_hafen() -> void:
	var a: PlatzwahlHafen.Eingabe = _rotterdam(true)
	var b: PlatzwahlHafen.Eingabe = _korridor_hafen(ORT.y + 9.0, 0)
	b.ort = Vector2(100, 700)
	var haefen: Array[PlatzwahlHafen.Eingabe] = [b, a]
	var folge: Array[PlatzwahlHafen.Eingabe] = Platzwahl.reihenfolge(haefen)
	assert_int(folge[0].kennung).is_equal(3)
	var lauf: Platzwahl = Platzwahl.lauf(haefen, _w)
	for e: PlatzwahlHafen.Eingabe in folge:
		var einzeln: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
		var ganz: PlatzwahlHafen.Ergebnis = lauf.ergebnisse[e.kennung]
		assert_array([einzeln.marke_sektor, einzeln.fracht_sektor, einzeln.name_sektor, einzeln.reede_sektor, einzeln.stufe]) \
				.is_equal([ganz.marke_sektor, ganz.fracht_sektor, ganz.name_sektor, ganz.reede_sektor, ganz.stufe])


# Karte Regel 10, Direktplatz: Ohne Routen steht der Name auf Hafenhöhe direkt neben dem Hafen, auf der Landseite.
func test_regel10_direktplatz_steht_auf_hafenhoehe_an_der_landseite() -> void:
	for land_rechts: bool in [true, false]:
		var e: PlatzwahlHafen.Eingabe = _einzelhafen(land_rechts)
		var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
		var soll: float = _w.hafen_d * 0.5 + 2.0 * _w.platz_luft + e.name_breite * 0.5
		assert_vector(erg.name_versatz).is_equal_approx(Vector2(soll if land_rechts else -soll, 0.0), Vector2(0.01, 0.01))
		assert_str(String(erg.name_form)).is_equal("voll")
		assert_int(erg.reede_sektor).is_greater_equal(0)


# Ein fremder Hafen nahe am Direktplatz: Der Name liest sich nie wie dessen Name, jeder andere Kern liegt weiter weg.
func test_regel10_direktplatz_haelt_abstand_zum_nachbarhafen() -> void:
	var e: PlatzwahlHafen.Eingabe = _einzelhafen(true)
	var nachbar: Vector2 = e.ort + Vector2(_w.hafen_d * 0.5 + 4.0 * _w.platz_luft + e.name_breite, 0.0)
	e.andere_kerne.append(nachbar)
	e.hindernisse.append(Rect2(nachbar - Vector2.ONE * _w.hafen_d * 0.5, Vector2.ONE * _w.hafen_d))
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	assert_bool(is_zero_approx(erg.name_versatz.y) and erg.name_versatz.x > 0.0).is_false()


func _einzelhafen(land_rechts: bool) -> PlatzwahlHafen.Eingabe:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.kennung = 1
	e.ort = BILD.get_center()
	e.rand = BILD
	e.name_breite = 50.0
	e.name_umbruch_breite = 30.0
	e.name_kurz_breite = 24.0
	e.namen_seite = PlatzwahlHafen.SEITE_LAND
	var x: float = e.ort.x if land_rechts else BILD.position.x
	e.land.append(PackedVector2Array([Vector2(x, BILD.position.y), Vector2(x + BILD.size.x * 0.5, BILD.position.y),
			Vector2(x + BILD.size.x * 0.5, BILD.end.y), Vector2(x, BILD.end.y)]))
	return e
