## Stehende Rümpfe am Hafen (Story karte/018, Schiffe AC-50 Logik-Teil): Kai, Kette, Abfahrtsreihe, Reede und Ziffern nach
## Dichte-Stufe; 150 fahrende eigene Rümpfe sind alle gezeichnet.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const LINIE: int = 10
## Hafen 2 (Mitte) zwischen 1 (links) und 3 (rechts); Linie 1–2–3 in Hin-Richtung nach rechts.
const LAGEN: Dictionary = {1: Vector2(60, 400), 2: Vector2(200, 400), 3: Vector2(340, 400)}

var _w: KarteWerte
var _seams: KarteSeams


func before_test() -> void:
	_w = KarteFakes.werte()
	_seams = KarteSeams.new()


# Kette „Wartet auf Kai“: 3 Rümpfe, ab 4 plus Ziffer der Gesamtzahl; auf der ankommenden Route ab 31 dp, Bug zum Hafen.
func test_kette_drei_ruempfe_und_ziffer_der_gesamtzahl() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in [5, 1, 4, 3, 2]:
		_stehend(schiffe, q, SPIELER, 2, SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI, Linie.Richtung.HIN)
	var karte: Karte = _karte(schiffe)
	var r: Array = _ruempfe(karte)
	assert_int(r.size()).is_equal(3)
	var kern: Vector2 = _kern(karte, 2)
	for e: Zeichenliste.Eintrag in r:
		# Angekommen aus Hafen 1 (links): Kette links vom Kern, Bug nach rechts zum Hafen.
		assert_float(e.punkte[0].y).is_equal_approx(kern.y, 0.01)
		assert_float(kern.x - e.punkte[0].x).is_greater_equal(_w.korridor_start)
		assert_float(e.punkte[1].x).is_greater(0.0)
	# Gezeigt werden die kleinsten Kennungen 1, 2, 3.
	assert_array(r.map(func(e: Zeichenliste.Eintrag) -> int: return e.quelle - EbeneRumpf.EIGENE_OBEN)).contains_exactly_in_any_order([1, 2, 3])
	assert_array(_ziffern(karte)).is_equal(["5"])


# Am Kai höchstens ein Rumpf je Route, weitere als Ziffer; Bug 2 dp vor dem Kern.
func test_kai_ein_rumpf_je_route_und_ziffer() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	_stehend(schiffe, 1, SPIELER, 2, SchiffeLesesicht.ZUSTAND_AM_KAI, Linie.Richtung.HIN)
	_stehend(schiffe, 2, SPIELER, 2, SchiffeLesesicht.ZUSTAND_AM_KAI, Linie.Richtung.HIN)
	_stehend(schiffe, 3, SPIELER, 2, SchiffeLesesicht.ZUSTAND_AM_KAI, Linie.Richtung.ZURUECK)
	var karte: Karte = _karte(schiffe)
	var r: Array = _ruempfe(karte)
	assert_int(r.size()).is_equal(2)
	var kern: Vector2 = _kern(karte, 2)
	for e: Zeichenliste.Eintrag in r:
		var bug: float = absf(e.punkte[0].x - kern.x) - e.groesse * 0.5
		assert_float(bug).is_equal_approx(_w.hafen_d * 0.5 + PlatzwahlHafen.RUMPF_LUFT, 0.01)
	assert_array(_ziffern(karte)).is_equal(["2"])


# Abfahrtsreihe je Stufe: 1 → 3 Rümpfe plus Ziffer, 2 → 1 Rumpf plus Ziffer, 3 → nur Sammelziffer (mit der Reede).
func test_abfahrtsreihe_und_reede_je_dichte_stufe() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in range(1, 5):
		_stehend(schiffe, q, SPIELER, 2, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.HIN)
	for q: int in range(11, 13):
		_stehend(schiffe, q, SPIELER, 2, SchiffeLesesicht.ZUSTAND_UNZUGETEILT, Linie.Richtung.HIN).linie = 0
	_seams.stufe_erzwungen = 1
	var karte: Karte = _karte(schiffe)
	assert_int(_ruempfe(karte).size()).is_equal(5)
	assert_array(_ziffern(karte)).is_equal(["4"])
	# Reihe neben der abgehenden Route (nach rechts, Hin), Achse 9 dp, auf der Seite der Stundenmarken (rechts in Hin), dem
	# Bahnenband abgewandt: unten (Entscheidung 8b).
	var kern: Vector2 = _kern(karte, 2)
	for e: Zeichenliste.Eintrag in _ruempfe(karte):
		if e.quelle - EbeneRumpf.EIGENE_OBEN < 10:
			assert_float(e.punkte[0].y).is_equal_approx(kern.y + _w.korridor_achse, 0.01)
			assert_float(e.punkte[0].x).is_greater(kern.x + _w.korridor_start)
	_seams.stufe_erzwungen = 2
	karte = _karte(schiffe)
	assert_int(_ruempfe(karte).size()).is_equal(2)
	assert_array(_ziffern(karte)).contains_exactly_in_any_order(["4", "2"])
	_seams.stufe_erzwungen = 3
	karte = _karte(schiffe)
	assert_int(_ruempfe(karte).size()).is_equal(0)
	assert_array(_ziffern(karte)).is_equal(["6"])


# Fremde: unzugeteilte nicht gezeichnet, Reede (Wartet auf Abfahrt) höchstens ein Rumpf plus Ziffer, gefüllt in Fremd 1.
func test_fremde_reede_ein_rumpf_plus_ziffer() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in range(1, 4):
		_stehend(schiffe, q, KI, 2, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.HIN)
	_stehend(schiffe, 9, KI, 2, SchiffeLesesicht.ZUSTAND_UNZUGETEILT, Linie.Richtung.HIN).linie = 0
	_seams.stufe_erzwungen = 1
	var karte: Karte = _karte(schiffe)
	var r: Array = _ruempfe(karte)
	assert_int(r.size()).is_equal(1)
	assert_str((r[0] as Zeichenliste.Eintrag).farbe.to_html(false)).is_equal(_w.fremd_1.to_html(false))
	assert_bool((r[0] as Zeichenliste.Eintrag).umriss).is_false()
	assert_array(_ziffern(karte)).is_equal(["3"])


# Schiffe AC-50: 150 fahrende eigene Rümpfe sind alle gezeichnet (nie ausgedünnt).
func test_150_fahrende_eigene_ruempfe_alle_gezeichnet() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in range(1, 151):
		schiffe.fahrend_dazu(q, SPIELER, 1 + q % 2, 2 + q % 2)
		schiffe.liste[q - 1].linie = LINIE
	var karte: Karte = _karte(schiffe)
	var n: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE and e.form == Zeichenliste.FORM_RUMPF:
			n += 1
	assert_int(n).is_equal(150)


# Entscheidung des Nutzers 2026-12-22 (GDD 55a39666, Edge Case Bahnenband): Abfahrtsreihe und Stundenmarken liegen auf
# derselben Seite; die stehenden Rümpfe liegen über den Marken und dürfen sie teilweise verdecken. Geprüft an der
# tatsächlichen Folge der Zeichenaufrufe von `_draw` (Spion-Karte zeichnet nicht, sie zählt nur mit).
func test_reihe_liegt_ueber_der_stundenmarke() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in range(1, 4):
		_stehend(schiffe, q, SPIELER, 2, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.HIN)
	_seams.stufe_erzwungen = 1
	var spion: SpionKarte = SpionKarte.new()
	# Bedarf 12: 6 Stücke; die dritte Marke steht 42 dp hinter Hafen 2 unter dem innersten Rumpf der Reihe.
	_karte(schiffe, 12, spion)
	# Mindestens eine Stundenmarke liegt unter einem Rumpf der Reihe (Rechteck des Rumpfs, quer zur Route nach unten).
	var paare: Array = []
	for m: Zeichenliste.Eintrag in spion.bild().zeichenliste.eintraege():
		if m.ebene != Zeichenliste.EBENE_HAFEN or m.form != Zeichenliste.FORM_LINIE or m.quelle != LINIE:
			continue
		for r: Zeichenliste.Eintrag in _ruempfe(spion):
			var rumpf: Rect2 = Rect2(r.punkte[0] - Vector2(r.groesse, r.breite) * 0.5, Vector2(r.groesse, r.breite))
			if rumpf.grow(m.strich * 0.5).has_point(m.punkte[1]):
				paare.append([m, r])
	assert_int(paare.size()).is_greater(0)
	spion._draw()
	for p: Array in paare:
		var i_marke: int = spion.folge.find(p[0])
		var i_rumpf: int = spion.folge.find(p[1])
		assert_int(i_marke).is_greater_equal(0)
		assert_int(i_rumpf).is_greater(i_marke)


# Ziffern am Wendehafen (Befund aus `sr-dichte-1/2-lupe.png`: „4“ und „5“ lasen sich als „45“, „2“ und „5“ als „25“):
# Zwischen zwei Ziffern desselben Hafens bleibt in jeder Dichte-Stufe mindestens `ziffer_luft` Ziffernbreiten frei. Hafen 3 (Ende der Linie): 5 in der Kette, 4 eigene und 2 fremde in der Reihe, 4 unzugeteilt.
func test_ziffern_am_wendehafen_halten_eine_ziffernbreite_abstand() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var q: int = 1
	for satz: Array in [[5, SPIELER, SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI, Linie.Richtung.HIN],
			[4, SPIELER, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.ZURUECK],
			[2, KI, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.ZURUECK],
			[4, SPIELER, SchiffeLesesicht.ZUSTAND_UNZUGETEILT, Linie.Richtung.HIN]]:
		for i: int in int(satz[0]):
			var s: SchiffeLesesicht.SchiffSicht = _stehend(schiffe, q, int(satz[1]), 3, int(satz[2]), satz[3] as Linie.Richtung)
			if int(satz[2]) == SchiffeLesesicht.ZUSTAND_UNZUGETEILT:
				s.linie = 0
			q += 1
	var dw: float = _w.zeile_h * EbeneHafen.ZIFFER_BREITE
	for stufe: int in [1, 2, 3]:
		_seams.stufe_erzwungen = stufe
		var karte: Karte = _karte(schiffe)
		var rects: Array[Rect2] = []
		for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
			if e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.text.is_valid_int():
				var b: float = float(e.text.length()) * dw
				rects.append(Rect2(e.punkte[0] - Vector2(0.0, _w.zeile_h * 0.85), Vector2(b, _w.zeile_h)))
		assert_int(rects.size()).is_greater(1)
		for i: int in rects.size():
			for j: int in range(i + 1, rects.size()):
				var luft: Rect2 = rects[i].grow(dw * _w.ziffer_luft)
				assert_bool(luft.intersects(rects[j])).override_failure_message("Stufe %d: Ziffern %s und %s zu dicht" % [
						stufe, rects[i], rects[j]]).is_false()


# Karte, deren `_draw` die Einträge in Zeichenfolge sammelt statt zu zeichnen.
class SpionKarte extends Karte:
	var folge: Array = []

	func _eintrag_zeichnen(e: Zeichenliste.Eintrag, _schrift: Font) -> void:
		folge.append(e)


func _stehend(schiffe: KarteFakes.FakeSchiffe, q: int, besitzer: int, hafen: int, zustand: int,
		richtung: Linie.Richtung) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = q
	s.besitzer = besitzer
	s.zustand = zustand as SchiffZustand.Wert
	s.hafen = hafen
	s.linie = LINIE
	s.richtung = richtung
	s.klasse = &"1"
	schiffe.liste.append(s)
	return s


func _karte(schiffe: KarteFakes.FakeSchiffe, bedarf: int = 2, karte: Karte = null) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, SPIELER, [1, 2, 3], 2, bedarf)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	if karte == null:
		karte = Karte.new()
	auto_free(karte)
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			_seams, KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1
	karte._process(0.0)
	return karte


func _kern(karte: Karte, h: int) -> Vector2:
	return karte.bild().transform.nach_bild(LAGEN[h] as Vector2)


func _ruempfe(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_STEHENDE_RUEMPFE and e.form == Zeichenliste.FORM_RUMPF:
			aus.append(e)
	return aus


func _ziffern(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.text.is_valid_int():
			aus.append(e.text)
	return aus
