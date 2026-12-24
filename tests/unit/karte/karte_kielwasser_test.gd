## Kielwasser neben fahrenden eigenen Rümpfen (Karte Regel 20, AC-54; Story karte/028): Grenzen, Hafenpunkt, Abstand zu
## Zeichen, Takt und Aus-Zustände. Es ist Zier und steht nie in der Zeichenliste.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const TOL: float = 0.01
const BILD_S: float = 0.05
const TAKT_S: float = 0.1
const LAGEN: Dictionary = {1: Vector2(100, 100), 2: Vector2(300, 700)}

var _w: KarteWerte = null
var _zeit: int = 0
var _gezeichnet: Dictionary[String, int] = {}


func before_test() -> void:
	_w = KarteFakes.werte()
	_zeit = 0
	_gezeichnet = {}


# Striche eines Küstenfrachters (14 × 6 dp) bei (0, 0) mit Bug nach rechts, [param weg] dp hinter dem Starthafen.
func _striche(phase: float, weg: float = 500.0, sperren: Array[KarteKielwasser.Sperre] = []) -> Array[KarteKielwasser.Strich]:
	return KarteKielwasser.striche(Vector2.ZERO, Vector2.RIGHT, 14.0, 6.0, phase, weg, sperren, _w)


func _schiffe() -> KarteFakes.FakeSchiffe:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(1, SPIELER, 1, 2)
	return schiffe


func _stehend(quelle: int) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = SPIELER
	s.hafen = 1
	s.ziel_hafen = 1
	s.zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	return s


func _karte(schiffe: KarteFakes.FakeSchiffe) -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new(), Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
	karte.zeit_quelle_setzen(func() -> int: return _zeit)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	add_child(karte)
	karte.set_process(false)
	for i: int in 5:
		karte._process(BILD_S)
	return karte


func _rumpf(karte: Karte, quelle: int) -> Zeichenliste.Eintrag:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_RUMPF and e.quelle == quelle:
			return e
	return null


func _bild_abwarten() -> void:
	await await_idle_frame()
	await await_idle_frame()


func _mitzaehlen(name_: String, ziel: CanvasItem) -> void:
	_gezeichnet[name_] = 0
	ziel.draw.connect(func() -> void: _gezeichnet[name_] += 1)


# AC-54: samt Strichbreite höchstens 6 dp neben der Rumpfkante (3 dp) und 8 dp hinter dem Heck (−7 dp), in jeder Phase.
func test_ac54_striche_bleiben_in_den_grenzen() -> void:
	for schritt: int in 20:
		var alle: Array[KarteKielwasser.Strich] = _striche(float(schritt) / 20.0)
		assert_int(alle.size()).is_equal(6)
		var g: KarteZierNetz = KarteKielwasser.netz(alle, 1.0, _w)
		assert_int(g.punkte.size()).is_equal(6 * 4)
		for p: Vector2 in g.punkte:
			assert_float(absf(p.y)).is_between(3.0, 9.0 + TOL)
			assert_float(p.x).is_between(-15.0 - TOL, 7.0 + 0.5)


# Je Seite gleich viele, vom Bug schräg nach hinten außen; je weiter hinten, desto blasser, am Bug höchstens 50 %.
func test_striche_laufen_schraeg_nach_hinten_und_blenden_aus() -> void:
	var frueh: Array[KarteKielwasser.Strich] = _striche(0.0)
	var spaet: Array[KarteKielwasser.Strich] = _striche(0.5)
	for i: int in 3:
		assert_vector(frueh[i].a).is_equal_approx(Vector2(frueh[i + 3].a.x, -frueh[i + 3].a.y), Vector2.ONE * TOL)
		assert_float(frueh[i].b.x).is_less(frueh[i].a.x)
		assert_float(absf(frueh[i].b.y)).is_greater(absf(frueh[i].a.y))
		assert_float(spaet[i].a.x).is_less(frueh[i].a.x)
		assert_float(spaet[i].deckkraft).is_less(frueh[i].deckkraft)
	assert_float(frueh[0].deckkraft).is_equal_approx(_w.kiel_deckkraft, TOL)


# AC-54, Regel wie AC-47: Kein Strich liegt auf oder hinter dem Hafenpunkt (Halbmesser 5 dp) des Starthafens.
func test_ac54_kein_strich_auf_dem_hafenpunkt() -> void:
	assert_int(_striche(0.0, 0.0).size()).is_equal(0)
	var gesehen: Dictionary[int, bool] = {}
	for weg: int in range(0, 40):
		var alle: Array[KarteKielwasser.Strich] = _striche(0.0, float(weg))
		gesehen[alle.size()] = true
		for s: KarteKielwasser.Strich in alle:
			assert_float(float(weg) + s.b.x).is_greater_equal(5.0)
	assert_array(gesehen.keys()).contains_exactly_in_any_order([0, 2, 4, 6])


# Abstand (AC-51): Ein Strich näher als 12 dp an einem Zeichen entfällt, die anderen bleiben.
func test_strich_nahe_an_einem_zeichen_entfaellt() -> void:
	var name_: KarteKielwasser.Sperre = KarteKielwasser.Sperre.eckig(Rect2(-40, 18, 80, 12))
	var punkt: KarteKielwasser.Sperre = KarteKielwasser.Sperre.rund(Vector2(-20, 0), 2.5)
	for sperre: KarteKielwasser.Sperre in [name_, punkt]:
		var alle: Array[KarteKielwasser.Strich] = _striche(0.0, 500.0, [sperre] as Array[KarteKielwasser.Sperre])
		assert_int(alle.size()).is_between(1, 5)
		for s: KarteKielwasser.Strich in alle:
			assert_float(sperre.abstand(s.a, s.b)).is_greater_equal(12.0)
	var fern: KarteKielwasser.Sperre = KarteKielwasser.Sperre.eckig(Rect2(-40, 30, 80, 12))
	assert_int(_striche(0.0, 500.0, [fern] as Array[KarteKielwasser.Sperre]).size()).is_equal(6)


func test_abstand_der_sperre() -> void:
	var r: KarteKielwasser.Sperre = KarteKielwasser.Sperre.eckig(Rect2(0, 0, 10, 10))
	assert_float(r.abstand(Vector2(13, 14), Vector2(20, 14))).is_equal_approx(5.0, TOL)
	assert_float(r.abstand(Vector2(-5, 5), Vector2(15, 5))).is_equal_approx(0.0, TOL)
	assert_float(r.abstand(Vector2(4, 4), Vector2(6, 6))).is_equal_approx(0.0, TOL)
	assert_float(KarteKielwasser.Sperre.rund(Vector2.ZERO, 2.0).abstand(Vector2(5, -9), Vector2(5, 9))).is_equal_approx(3.0, TOL)


# AC-54 auf der Karte: nur der fahrende eigene Rumpf; die drei Marken der Heckwelle bleiben, die Zeichenliste kennt die
# Striche nicht.
func test_ac54_nur_der_fahrende_eigene_rumpf() -> void:
	var schiffe: KarteFakes.FakeSchiffe = _schiffe()
	schiffe.liste.append(_stehend(2))
	schiffe.fahrend_dazu(3, KI, 2, 1)
	schiffe.liste[2].t_start = -50
	var karte: Karte = _karte(schiffe)
	var alle: Array[KarteKielwasser.Strich] = karte.kielwasser()
	assert_int(alle.size()).is_equal(6)
	var rumpf: Vector2 = _rumpf(karte, 1).punkte[0]
	for s: KarteKielwasser.Strich in alle:
		assert_float(rumpf.distance_to(s.a.lerp(s.b, 0.5))).is_less(20.0)
	var wellen: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		wellen += 1 if KarteWellen.ist_welle(e.form) else 0
	assert_int(wellen).is_equal(3)
	schiffe.liste.remove_at(0)
	karte._process(BILD_S)
	assert_array(karte.kielwasser()).is_empty()


# Eine Zahl neben dem Rumpf (Name von Hafen 3) nimmt Striche weg.
func test_name_neben_dem_rumpf_nimmt_striche_weg() -> void:
	var karte: Karte = _karte(_schiffe())
	var rumpf: Zeichenliste.Eintrag = _rumpf(karte, 1)
	var text: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	text.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
	text.form = Zeichenliste.FORM_TEXT
	text.text = "Hafen"
	text.groesse = 12.0
	text.punkte = PackedVector2Array([rumpf.punkte[0]])
	karte.bild().zeichenliste.dazu(text)
	assert_array(karte.kielwasser()).is_empty()


# Takt (Regel 20): genau die Bilder des Bewegungstakts; Karte und Kielwasser zeichnen gemeinsam.
func test_takt_bleibt_welle_fps_und_beide_zeichnen_gemeinsam() -> void:
	var karte: Karte = _karte(_schiffe())
	assert_int(karte.bildrate_milli()).is_equal(int(_w.welle_fps) * 1000)
	await _bild_abwarten()
	_mitzaehlen("Karte", karte)
	_mitzaehlen("Kielwasser", karte.zier_ueber_land().get_node("Kielwasser") as CanvasItem)
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 20:
		_zeit += 50
		karte._process(TAKT_S * 0.5)
		await _bild_abwarten()
	assert_int(karte.zeichen_anforderungen() - vorher).is_equal(10)
	assert_dict(_gezeichnet).is_equal({"Karte": 10, "Kielwasser": 10})


# Phase der Heckwelle: Nach einer halben Periode wandert der erste Strich, nach einer ganzen steht das gleiche Bild.
func test_phase_folgt_der_heckwelle() -> void:
	var karte: Karte = _karte(_schiffe())
	var a: Array[KarteKielwasser.Strich] = karte.kielwasser()
	_zeit = int(_w.heckwelle_ms) / 2
	karte._process(BILD_S)
	var b: Array[KarteKielwasser.Strich] = karte.kielwasser()
	assert_float(a[0].a.distance_to(b[0].a)).is_greater(1.0)
	_zeit = int(_w.heckwelle_ms)
	karte._process(BILD_S)
	assert_vector(karte.kielwasser()[0].a).is_equal_approx(a[0].a, Vector2.ONE * TOL)


# Aus: reduzierte Bewegung wirkt im nächsten Bild ohne Takt, ebenso das Einschalten; im Lauf fehlt es.
func test_aus_bei_reduzierter_bewegung_und_im_lauf() -> void:
	var karte: Karte = _karte(_schiffe())
	assert_array(karte.kielwasser()).is_not_empty()
	for an: bool in [true, false]:
		var vorher: int = karte.zeichen_anforderungen()
		karte.bewegung_reduziert_setzen(an)
		karte._process(0.001)
		assert_int(karte.zeichen_anforderungen()).is_equal(vorher + 1)
		assert_bool(karte.kielwasser().is_empty()).is_equal(an)
	karte.lauf(true)
	karte._process(BILD_S)
	assert_array(karte.kielwasser()).is_empty()


# Fokus (Regel 17, 20): Die Deckkraft gleitet mit der Abdeckung auf 30 % und danach zurück.
func test_deckkraft_unter_der_abdeckung() -> void:
	var karte: Karte = _karte(_schiffe())
	assert_float(karte.zier_deckkraft()).is_equal_approx(1.0, TOL)
	karte.hafenauswahl(2)
	karte._process(BILD_S)
	karte._process(BILD_S * 2.0)
	assert_float(karte.zier_deckkraft()).is_between(0.31, 0.99)
	for i: int in 5:
		karte._process(BILD_S)
	assert_float(karte.zier_deckkraft()).is_equal_approx(0.3, TOL)
	assert_array(karte.kielwasser()).is_not_empty()
	var g: KarteZierNetz = KarteKielwasser.netz(karte.kielwasser(), karte.zier_deckkraft(), _w)
	assert_float(g.farben[0].a).is_less_equal(0.5 * 0.3 + TOL)
	karte.hafenauswahl(-1)
	for i: int in 6:
		karte._process(BILD_S)
	assert_float(karte.zier_deckkraft()).is_equal_approx(1.0, TOL)
