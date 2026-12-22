## Taktringe, Ring plus Ziffer und Stundenmarken der Karte (Story karte/017, KN AC-31 und AC-32 Logik-Teil; Liniennetz AC-84,
## AC-85; Art Bible „Taktring“, „Stundenmarke“). Fixtures `KN_M` und `KN_S1` aus `tests/fixtures/karte/kn_s1.gd`.
extends GdUnitTestSuite

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")

var _w: KarteWerte


func before_test() -> void:
	_w = KarteFakes.werte()


func test_ring_radien_aussenkante_des_vierten_rings_ist_r_stapel() -> void:
	assert_float(EbeneHafen.ring_radius(1, _w) - _w.taktring_strich * 0.5).is_equal_approx(_w.hafen_d * 0.5 + 2.0, 0.001)
	assert_float(EbeneHafen.ring_radius(4, _w) + _w.taktring_strich * 0.5).is_equal_approx(KarteFormeln.R_STAPEL, 0.5)


func test_abfahrten_aus_lesesicht_sonst_aus_takt_sonst_eins() -> void:
	assert_int(EbeneHafen.abfahrten(3, -1)).is_equal(3)
	assert_int(EbeneHafen.abfahrten(-1, 21600)).is_equal(4)
	assert_int(EbeneHafen.abfahrten(-1, -1)).is_equal(1)
	assert_int(EbeneHafen.abfahrten(9, -1)).is_equal(4)


# Liniennetz AC-84: Bedarf 14 → 7 Stücke mit 6 Marken, Bedarf 2 → 1 Stück ohne Marke, unter 8 dp keine Marke.
func test_stundenmarken_nach_schiffsbedarf_und_mindestabstand() -> void:
	var route: PackedVector2Array = PackedVector2Array([Vector2(0, 100), Vector2(140, 100)])
	var sechs: Array[Zeichenliste.Element] = EbeneHafen.stundenmarken(7, route, 14, Color.RED, _w)
	assert_int(sechs.size()).is_equal(6)
	assert_vector(sechs[0].punkte[0]).is_equal_approx(Vector2(20, 100), Vector2(0.01, 0.01))
	# Rechts in Laufrichtung (Bild-y nach unten), Länge halbe Route plus 6 dp, 1,5 dp stark, Ebene 5, Quelle = Linie.
	assert_vector(sechs[0].punkte[1]).is_equal_approx(Vector2(20, 100 + _w.eigene_strich * 0.5 + 6.0), Vector2(0.01, 0.01))
	assert_float(sechs[0].strich).is_equal(1.5)
	assert_int(sechs[0].ebene).is_equal(Zeichenliste.EBENE_HAFEN)
	assert_int(sechs[0].quelle).is_equal(7)
	assert_array(EbeneHafen.stundenmarken(7, route, 2, Color.RED, _w)).is_empty()
	var kurz: PackedVector2Array = PackedVector2Array([Vector2(0, 0), Vector2(50, 0)])
	assert_array(EbeneHafen.stundenmarken(7, kurz, 14, Color.RED, _w)).is_empty()


# Ringe nur an Wendehäfen eigener Linien, Anzahl = höchste Abfahrtenzahl; Zwischenhäfen und fremde Linien ohne Ring.
func test_ringe_nur_an_wendehaefen_eigener_linien() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, 1, [1, 2, 3], 3, 4)
	netz.linie_dazu(11, 1, [3, 4], 4, 2)
	netz.linie_dazu(20, 2, [5, 4], 4, 8)
	var karte: Karte = _karte(netz, {1: Vector2(60, 100), 2: Vector2(200, 100), 3: Vector2(320, 300), 4: Vector2(200, 600),
			5: Vector2(60, 700)}, Vector2(390, 844), Callable())
	var ringe: Dictionary = _ringe(karte)
	assert_int(ringe.get(1, 0)).is_equal(3)
	assert_int(ringe.get(2, 0)).is_equal(0)
	assert_int(ringe.get(3, 0)).is_equal(4)
	assert_int(ringe.get(4, 0)).is_equal(4)
	assert_int(ringe.get(5, 0)).is_equal(0)
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_RING:
			assert_float(e.strich).is_equal(1.5)
			assert_str(e.farbe.to_html(false)).is_equal(_w.hausfarbe_rueckfall.to_html(false))


# KN AC-31 (Logik-Teil): `KN_M` auf 320 × 568 (Maßstab 0,536): Hamburg und Rotterdam je ein Ring und die Ziffer.
func test_kn_m_klein_ring_und_ziffer_an_hamburg_und_rotterdam() -> void:
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 20.0, &"safe_u": 0.0})
	var karte: Karte = _karte(KN.netz(KN.LINIEN_M), KN.LAGEN_M, Vector2(320, 568), func() -> PlattformLage: return lage)
	assert_float(karte.bild().massstab).is_equal_approx(0.536, 0.001)
	var ringe: Dictionary = _ringe(karte)
	assert_int(ringe.get(KN.HAMBURG, 0)).is_equal(1)
	assert_int(ringe.get(KN.ROTTERDAM, 0)).is_equal(1)
	var ziffern: Dictionary = _ziffern(karte)
	assert_str(ziffern.get(KN.HAMBURG, "")).is_equal("3")
	# Rotterdam: nur Linie 102 wendet dort (2 Abfahrten); Linie 101 läuft durch.
	assert_str(ziffern.get(KN.ROTTERDAM, "")).is_equal("2")
	# Die Ziffer bleibt im reservierten Viererstapel (Mitte höchstens R_STAPEL vom Kern) und berührt den Ring nicht.
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and ziffern.has(e.quelle) and e.text == ziffern[e.quelle]:
			var kern: Vector2 = karte.bild().transform.nach_bild(KN.LAGEN_M[e.quelle] as Vector2)
			var mitte: Vector2 = e.punkte[0] + Vector2(_w.zeile_h * 0.3, -_w.zeile_h * 0.35)
			assert_float(mitte.distance_to(kern)).is_less_equal(KarteFormeln.R_STAPEL)
			assert_float(mitte.distance_to(kern)).is_greater(EbeneHafen.ring_radius(1, _w) + 1.0)


# Gegenprobe: dasselbe auf 390 × 844 (0,790) zeigt volle Stapel ohne Ziffer.
func test_kn_m_referenz_volle_stapel_ohne_ziffer() -> void:
	var karte: Karte = _karte(KN.netz(KN.LINIEN_M), KN.LAGEN_M, Vector2(390, 844), Callable())
	var ringe: Dictionary = _ringe(karte)
	assert_int(ringe.get(KN.HAMBURG, 0)).is_equal(3)
	assert_int(ringe.get(KN.ROTTERDAM, 0)).is_equal(2)
	assert_dict(_ziffern(karte)).is_empty()


# KN AC-32 (Logik-Teil): `KN_S1` mit 3 Engpässen auf 390 × 844: jede Marke steht, kein Name überdeckt eine Route, einen
# Ring oder eine Marke; gekürzte Namen stehen im Protokoll der Platzwahl.
func test_kn_s1_marken_stehen_und_namen_frei() -> void:
	var port_sichten: Dictionary = {Karte.SICHT_ENGPASS: KN.engpass()}
	var karte: Karte = _karte(KN.netz(KN.LINIEN_S1), KN.lagen_s1(), Vector2(390, 844), Callable(), port_sichten)
	assert_array(Array(karte.marken())).is_equal([2, 9, 15])
	var marken: Array[Rect2] = []
	var routen: Array[PackedVector2Array] = []
	var ringe: Array[Vector3] = []
	var namen: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_ENGPASS:
			marken.append(karte._eintrag_rechteck(e, karte.get_theme_default_font()))
		elif e.ebene == Zeichenliste.EBENE_EIGENE_ROUTEN:
			routen.append(e.punkte)
		elif e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_RING:
			ringe.append(Vector3(e.punkte[0].x, e.punkte[0].y, e.groesse * 0.5 + e.strich * 0.5))
		elif e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.text.length() > 1:
			namen.append(e)
	assert_int(marken.size()).is_equal(3)
	var fehler: Array[String] = []
	for n: Zeichenliste.Eintrag in namen:
		var r: Rect2 = Rect2(n.punkte[0] - Vector2(0, _w.zeile_h * 0.85), Vector2(_text_breite(karte, n.text), _w.zeile_h))
		for m: Rect2 in marken:
			if r.intersects(m):
				fehler.append("%s über Marke" % n.text)
		for ring: Vector3 in ringe:
			if _rect_kreis(r, Vector2(ring.x, ring.y), ring.z):
				fehler.append("%s über Ring" % n.text)
		for route: PackedVector2Array in routen:
			for i: int in range(1, route.size()):
				if _rect_strecke(r, route[i - 1], route[i], _w.eigene_strich * 0.5):
					fehler.append("%s über Route" % n.text)
					break
		# Namen benachbarter Häfen überdecken einander nicht (Zeilen desselben Namens ausgenommen).
		for n2: Zeichenliste.Eintrag in namen:
			if n2.quelle > n.quelle and r.intersects(Rect2(n2.punkte[0] - Vector2(0, _w.zeile_h * 0.85),
					Vector2(_text_breite(karte, n2.text), _w.zeile_h))):
				fehler.append("%s über %s" % [n.text, n2.text])
	assert_array(fehler).is_empty()
	for h: int in karte.platzwahl().gekuerzt:
		assert_str(karte.platzwahl().ergebnisse[h].name_form).is_equal(PlatzwahlHafen.NAME_GEKUERZT)


func _karte(netz: KarteFakes.FakeLinien, lagen: Dictionary, groesse: Vector2, lage: Callable,
		dazu: Dictionary = {}) -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	port.sichten.merge(dazu)
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, lage, NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = groesse
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KN.weltdaten(lagen))
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 80:
		karte._process(0.0)
		n += 1
	karte._process(0.0)
	return karte


func _ringe(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_RING:
			aus[e.quelle] = int(aus.get(e.quelle, 0)) + 1
	return aus


func _ziffern(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.text.is_valid_int():
			aus[e.quelle] = e.text
	return aus


func _text_breite(karte: Karte, text: String) -> float:
	var f: Font = karte.get_theme_default_font()
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(_w.zeile_h)).x if f != null \
			else float(text.length()) * _w.zeile_h * 0.6


func _rect_kreis(r: Rect2, m: Vector2, radius: float) -> bool:
	var nah: Vector2 = Vector2(clampf(m.x, r.position.x, r.end.x), clampf(m.y, r.position.y, r.end.y))
	return nah.distance_to(m) < radius


func _rect_strecke(r: Rect2, a: Vector2, b: Vector2, halb: float) -> bool:
	var g: Rect2 = r.grow(halb)
	if g.has_point(a) or g.has_point(b):
		return true
	var ecken: Array[Vector2] = [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]
	for i: int in 4:
		if Geometry2D.segment_intersects_segment(a, b, ecken[i], ecken[(i + 1) % 4]) != null:
			return true
	return false
