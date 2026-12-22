## Karte Story 018 / Schiffe AC-62 (Draw-Calls je Bild steigen mit Heckwelle um höchstens 1): Die Karte zeichnet alle
## Marken der Heckwellen eines Bildes mit genau einem Zeichenaufruf (ein Dreiecks-Array), unabhängig von der Zahl der
## Rümpfe. Die Marken bleiben einzelne Einträge der Zeichenliste (Abdeckung, Treffer und Zählung je Rumpf).
extends GdUnitTestSuite

const BILD_S: float = 1.0 / 60.0
const SPIELER: int = 1
const TOL: float = 0.001
const LAGEN: Dictionary = {1: Vector2(40, 120), 2: Vector2(340, 700)}

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _lage(hafen: int) -> Variant:
	return LAGEN.get(hafen)


func _ohne_bogen(_von: int, _nach: int) -> PackedVector2Array:
	return PackedVector2Array()


# Zeichenliste mit [param n] eigenen fahrenden Rümpfen; jeder dritte ist eine Überführung (Punkte statt Striche).
func _liste(n: int) -> Zeichenliste:
	var ruempfe: Array[EbeneRumpf.Rumpf] = []
	for i: int in n:
		var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
		r.quelle = i + 1
		r.besitzer = SPIELER
		r.faehrt = true
		r.hafen = 1
		r.ziel_hafen = 2
		r.t_start = -100 - i
		r.t_ankunft = 100 + i
		r.ueberfuehrung = i % 3 == 2
		ruempfe.append(r)
	var erg: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(ruempfe, 0.0, SPIELER, _w, _ohne_bogen, _lage, true, 0)
	return Zeichenliste.bauen(erg.elemente(), KarteTransform.new(), 1)


func _eins(e: Zeichenliste.Eintrag) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = [e]
	return aus


func _karte(n: int) -> Karte:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for i: int in n:
		schiffe.fahrend_dazu(i + 1, SPIELER, 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new(), Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({1: Vector2(100, 100), 2: Vector2(300, 700)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	add_child(karte)
	return karte


# Lässt die Karte ein Bild aufbauen und wartet, bis `_draw` gelaufen ist.
func _bild_zeichnen(karte: Karte) -> void:
	karte._process(BILD_S)
	karte.queue_redraw()
	await await_idle_frame()
	await await_idle_frame()


func test_geruest_haelt_alle_marken_in_einer_geometrie() -> void:
	for n: int in [1, 10, 150]:
		var liste: Zeichenliste = _liste(n)
		var marken: int = 0
		for e: Zeichenliste.Eintrag in liste.eintraege():
			if e.form == Zeichenliste.FORM_WELLE_STRICH or e.form == Zeichenliste.FORM_WELLE_PUNKT:
				marken += 1
		assert_int(marken).is_equal(3 * n)
		var g: KarteWellen = KarteWellen.bauen(liste.eintraege(), _w.petrol)
		assert_int(g.marken).is_equal(3 * n)
		assert_int(g.farben.size()).is_equal(g.punkte.size())
		assert_int(g.indizes.size() % 3).is_equal(0)
		assert_bool(g.indizes.size() > 0).is_true()
		for i: int in g.indizes:
			assert_bool(i >= 0 and i < g.punkte.size()).is_true()


func test_strich_ist_ein_rechteck_wie_draw_line() -> void:
	var e: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	e.form = Zeichenliste.FORM_WELLE_STRICH
	e.punkte = PackedVector2Array([Vector2(100, 50), Vector2(-10, 0)])
	e.groesse = 4.0
	e.strich = 2.0
	e.farbe = Color(0.1, 0.2, 0.3, 0.5)
	var g: KarteWellen = KarteWellen.bauen(_eins(e), _w.petrol)
	assert_int(g.marken).is_equal(1)
	assert_int(g.punkte.size()).is_equal(4)
	assert_int(g.indizes.size()).is_equal(6)
	# Mitte (90, 50), Richtung −x, halbe Länge 2, halbe Breite 1.
	var r: Rect2 = Rect2(g.punkte[0], Vector2.ZERO)
	for p: Vector2 in g.punkte:
		r = r.expand(p)
	assert_vector(r.position).is_equal_approx(Vector2(88, 49), Vector2.ONE * TOL)
	assert_vector(r.size).is_equal_approx(Vector2(4, 2), Vector2.ONE * TOL)
	for c: Color in g.farben:
		assert_object(c).is_equal(e.farbe)


func test_punkt_ist_ein_kreis_mit_durchmesser_groesse() -> void:
	var e: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	e.form = Zeichenliste.FORM_WELLE_PUNKT
	e.punkte = PackedVector2Array([Vector2(10, 10), Vector2(0, 5)])
	e.groesse = 2.0
	e.farbe = _w.knochen_2
	var g: KarteWellen = KarteWellen.bauen(_eins(e), _w.petrol)
	assert_int(g.marken).is_equal(1)
	for i: int in range(1, g.punkte.size()):
		assert_float(g.punkte[i].distance_to(Vector2(10, 15))).is_equal_approx(1.0, TOL)
	assert_vector(g.punkte[0]).is_equal_approx(Vector2(10, 15), Vector2.ONE * TOL)


func test_abdeckung_mischt_die_farbe_wie_der_einzelne_eintrag() -> void:
	var e: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	e.form = Zeichenliste.FORM_WELLE_STRICH
	e.punkte = PackedVector2Array([Vector2(0, 0), Vector2(5, 0)])
	e.groesse = 4.0
	e.strich = 2.0
	e.farbe = Color(_w.knochen_1, 0.6)
	e.abdeckung = 0.25
	var g: KarteWellen = KarteWellen.bauen(_eins(e), _w.petrol)
	var soll: Color = Color(_w.knochen_1.lerp(_w.petrol, 0.25), 0.6)
	for c: Color in g.farben:
		assert_float(c.r).is_equal_approx(soll.r, TOL)
		assert_float(c.g).is_equal_approx(soll.g, TOL)
		assert_float(c.b).is_equal_approx(soll.b, TOL)
		assert_float(c.a).is_equal_approx(soll.a, TOL)


func test_andere_formen_gehoeren_nicht_dazu() -> void:
	var e: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	e.form = Zeichenliste.FORM_RUMPF
	e.punkte = PackedVector2Array([Vector2(0, 0), Vector2(1, 0)])
	var g: KarteWellen = KarteWellen.bauen(_eins(e), _w.petrol)
	assert_int(g.marken).is_equal(0)
	assert_int(g.punkte.size()).is_equal(0)


# Schiffe AC-62: ein Zeichenaufruf für alle Heckwellen des Bildes, bei 1, 10 und 150 Rümpfen.
func test_ac62_ein_zeichenaufruf_fuer_alle_heckwellen() -> void:
	for n: int in [1, 10, 150]:
		var karte: Karte = _karte(n)
		await _bild_zeichnen(karte)
		assert_int(karte.wellen_marken()).is_equal(3 * n)
		assert_int(karte.wellen_aufrufe()).is_equal(1)
		remove_child(karte)


# Ohne Heckwelle (reduzierte Bewegung) kein Zeichenaufruf für Wellen.
func test_ohne_heckwelle_kein_zeichenaufruf() -> void:
	var karte: Karte = _karte(5)
	karte.bewegung_reduziert_setzen(true)
	await _bild_zeichnen(karte)
	assert_int(karte.wellen_marken()).is_equal(0)
	assert_int(karte.wellen_aufrufe()).is_equal(0)
	remove_child(karte)


# Die Phase der Heckwelle folgt der Zeitquelle der Karte (`zeit_quelle_setzen`), nicht der Wanduhr (Review vor dem Push
# 2026-12-22, Befund d): Zwei Bilder zur selben Wanduhr, aber mit Zeitquelle 0 und 800 ms (halbe Periode `heckwelle_ms`),
# zeigen die Marken anders; zwei Bilder zur selben Zeitquelle gleich.
func test_heckwelle_folgt_der_zeitquelle_der_karte() -> void:
	var jetzt: Array[int] = [0]
	var karte: Karte = _karte(1)
	karte.zeit_quelle_setzen(func() -> int: return jetzt[0])
	var marken: Callable = func() -> Array:
		karte._process(BILD_S)
		var aus: Array = []
		for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
			if e.form == Zeichenliste.FORM_WELLE_STRICH or e.form == Zeichenliste.FORM_WELLE_PUNKT:
				aus.append([e.punkte, e.farbe])
		return aus
	var a: Array = marken.call()
	var a2: Array = marken.call()
	jetzt[0] = int(_w.heckwelle_ms) / 2
	var b: Array = marken.call()
	assert_int(a.size()).is_greater(0)
	assert_array(a2).is_equal(a)
	assert_array(b).is_not_equal(a)
