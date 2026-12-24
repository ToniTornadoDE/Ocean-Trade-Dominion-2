## Vorschau der ersten Fernlinie (Karte Regel 22, AC-57; Story karte/037): stehende Messing-Strichelung auf Ebene 6, nur in
## Ruhe, ohne Tipp-Ziel, weg mit einer eigenen Linie zwischen beiden Häfen oder auf Ruf.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const HAMBURG: int = 1
const NEW_YORK: int = 2
const ROTTERDAM: int = 3
const BILD_S: float = 0.05
const LAGEN: Dictionary = {HAMBURG: Vector2(320, 250), NEW_YORK: Vector2(80, 420), ROTTERDAM: Vector2(300, 600)}

var _w: KarteWerte = null
var _netz: KarteFakes.FakeLinien = null
var _bogen: Array = []
var _gezeichnet: Dictionary[String, int] = {}
var _uhr: Dictionary[String, int] = {}


func before_test() -> void:
	_w = KarteFakes.werte()
	_bogen = []
	_gezeichnet = {"Karte": 0}
	_uhr = {"ms": 0}
	_netz = KarteFakes.FakeLinien.new()
	_netz.linie_dazu(10, SPIELER, [HAMBURG, ROTTERDAM])


func _karte(reduziert: bool = true) -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: _netz}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return reduziert,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(LAGEN.keys()), func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return _bogen, func(_h: int) -> StringName: return &"see",
			func(_h: int) -> String: return "", SPIELER))
	karte.zeit_quelle_setzen(func() -> int: return _uhr["ms"])
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	add_child(karte)
	karte.set_process(false)
	_bilder(karte, 5)
	return karte


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		_uhr["ms"] += int(BILD_S * 1000.0)
		karte._process(BILD_S)


# Striche der Vorschau im letzten Bild: Messing auf Ebene 6 (die Welt hat weder Prognose noch Nachweis).
func _striche(karte: Karte) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BAHNEN:
			aus.append(e)
	return aus


func _steht(karte: Karte) -> bool:
	return not _striche(karte).is_empty()


func _punkte(karte: Karte) -> Array[PackedVector2Array]:
	var aus: Array[PackedVector2Array] = []
	for e: Zeichenliste.Eintrag in _striche(karte):
		aus.append(e.punkte)
	return aus


func _bild_abwarten() -> void:
	await await_idle_frame()
	await await_idle_frame()


# AC-57: Messing-Strichelung in Maß und Stärke der kleinsten Prognose-Stufe, von Hafen zu Hafen.
func test_ac57_strichelung_der_kleinsten_stufe() -> void:
	var karte: Karte = _karte()
	assert_bool(_steht(karte)).is_false()
	karte.vorschau(HAMBURG, NEW_YORK)
	_bilder(karte, 1)
	var a: Vector2 = karte.bild().transform.nach_bild(LAGEN[HAMBURG])
	var z: Vector2 = karte.bild().transform.nach_bild(LAGEN[NEW_YORK])
	var striche: Array[Zeichenliste.Eintrag] = _striche(karte)
	assert_int(striche.size()).is_greater(10)
	assert_vector(striche[0].punkte[0]).is_equal_approx(a, Vector2.ONE * 0.01)
	assert_float(striche.back().punkte[-1].distance_to(z)).is_less_equal(_w.bahn_strich + _w.bahn_luecke)
	for i: int in striche.size():
		var e: Zeichenliste.Eintrag = striche[i]
		assert_that(e.farbe).is_equal(_w.messing)
		assert_float(e.strich).is_equal(EbeneBahnen.staerke(1, _w))
		if i > 0:
			assert_float(e.punkte[0].distance_to(striche[i - 1].punkte[-1])).is_equal_approx(_w.bahn_luecke, 0.05)


# AC-57: Jeder Strich liegt auf dem Bogen, den auch eine Route zwischen beiden Häfen nimmt, nicht auf der Geraden.
func test_ac57_folgt_dem_bogen() -> void:
	_bogen = [[LAGEN[HAMBURG], Vector2(200, 200), LAGEN[NEW_YORK]]]
	var karte: Karte = _karte()
	karte.vorschau(HAMBURG, NEW_YORK)
	_bilder(karte, 1)
	var bogen: PackedVector2Array = karte.bild().transform.punkte_nach_bild(karte.weltdaten().bogen(HAMBURG, NEW_YORK))
	assert_int(bogen.size()).is_greater(2)
	var a: Vector2 = bogen[0]
	var z: Vector2 = bogen[-1]
	var weg: float = 0.0
	for strich: PackedVector2Array in _punkte(karte):
		for q: Vector2 in strich:
			var nah: float = INF
			for i: int in range(1, bogen.size()):
				nah = minf(nah, q.distance_to(Geometry2D.get_closest_point_to_segment(q, bogen[i - 1], bogen[i])))
			assert_float(nah).is_less_equal(0.05)
			weg = maxf(weg, q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, z)))
	assert_float(weg).is_greater(20.0)


# AC-57: Die Striche laufen nicht, auch ohne reduzierte Bewegung.
func test_ac57_steht_zwischen_zwei_bildern() -> void:
	for reduziert: bool in [true, false]:
		var karte: Karte = _karte(reduziert)
		karte.vorschau(HAMBURG, NEW_YORK)
		_bilder(karte, 1)
		var vorher: Array[PackedVector2Array] = _punkte(karte)
		_bilder(karte, 7)
		assert_array(_punkte(karte)).is_equal(vorher)


# AC-57: Ein Tipp darauf trifft dasselbe wie ohne Vorschau.
func test_ac57_kein_tipp_ziel() -> void:
	var karte: Karte = _karte()
	var orte: Array[Vector2] = []
	for i: int in 11:
		orte.append(karte.bild().transform.nach_bild((LAGEN[HAMBURG] as Vector2).lerp(LAGEN[NEW_YORK], float(i) / 10.0)))
	var ohne: Array = orte.map(func(p: Vector2) -> Array: return _treffer(karte, p))
	karte.vorschau(HAMBURG, NEW_YORK)
	_bilder(karte, 1)
	assert_bool(_steht(karte)).is_true()
	assert_array(orte.map(func(p: Vector2) -> Array: return _treffer(karte, p))).is_equal(ohne)


func _treffer(karte: Karte, p: Vector2) -> Array:
	var t: KarteTreffer.Ergebnis = karte.treffer_bewerten(p)
	return [t.art, t.kennungen]


# AC-57: Eine eigene Linie zwischen beiden Häfen beendet die Anzeige, eine fremde nicht.
func test_ac57_weg_mit_eigener_linie() -> void:
	var karte: Karte = _karte()
	karte.vorschau(HAMBURG, NEW_YORK)
	_netz.linie_dazu(20, KI, [HAMBURG, NEW_YORK])
	# Eine neue Linie beginnt eine Platzwahl; bis zu ihrem Ende steht das alte Bild (Regel 11).
	_bilder(karte, 5)
	assert_bool(_steht(karte)).is_true()
	_netz.linie_dazu(30, SPIELER, [NEW_YORK, HAMBURG])
	_bilder(karte, 5)
	assert_bool(_steht(karte)).is_false()


# Unbekannter Hafen oder zweimal derselbe: keine Vorschau, kein Fehler.
func test_ungueltige_haefen_zeichnen_nichts() -> void:
	var karte: Karte = _karte()
	for paar: Array in [[HAMBURG, 99], [HAMBURG, HAMBURG], [0, 0]]:
		karte.vorschau(paar[0], paar[1])
		_bilder(karte, 1)
		assert_bool(_steht(karte)).is_false()


# Nur in Ruhe: Unter jeder Abdeckung fehlt sie, danach steht sie wieder da.
func test_fehlt_unter_jeder_abdeckung() -> void:
	var karte: Karte = _karte()
	karte.vorschau(HAMBURG, NEW_YORK)
	var rufe: Dictionary[String, Array] = {
		"fokus": [func() -> void: karte.fokus([HAMBURG]), func() -> void: karte.fokus([])],
		"linienfilter": [func() -> void: karte.linienfilter(10), func() -> void: karte.linienfilter(-1)],
		"hafenwahl": [func() -> void: karte.hafenwahl(PackedInt64Array([HAMBURG])),
				func() -> void: karte.hafenwahl(PackedInt64Array(), &"")],
		"hafenauswahl": [func() -> void: karte.hafenauswahl(HAMBURG), func() -> void: karte.hafenauswahl(-1)],
		"einstieg": [func() -> void: karte.einstieg({"art": Karte.EINSTIEG_HAFEN, "kennung": HAMBURG}),
				func() -> void: karte.einstieg({})],
	}
	for name: String in rufe:
		_bilder(karte, 10)
		assert_bool(_steht(karte)).override_failure_message("vor " + name).is_true()
		(rufe[name][0] as Callable).call()
		_bilder(karte, 1)
		assert_bool(_steht(karte)).override_failure_message("in " + name).is_false()
		(rufe[name][1] as Callable).call()
		_bilder(karte, 10)
		assert_bool(_steht(karte)).override_failure_message("nach " + name).is_true()


# Nur in Ruhe: Im Lauf und in der Folge danach fehlt sie; steht die Folge, ist sie wieder da.
func test_fehlt_im_lauf_und_in_der_folge() -> void:
	var karte: Karte = _karte(false)
	karte.vorschau(HAMBURG, NEW_YORK)
	_bilder(karte, 1)
	assert_bool(_steht(karte)).is_true()
	karte.lauf(true)
	_bilder(karte, 3)
	assert_bool(_steht(karte)).is_false()
	karte.ende()
	var folge: int = 0
	for i: int in 100:
		_bilder(karte, 1)
		if karte.folgen().phase == KarteFolgen.PHASE_KEINE:
			break
		folge += 1
		assert_bool(_steht(karte)).is_false()
	assert_int(folge).is_greater(0)
	_bilder(karte, 2)
	assert_bool(_steht(karte)).is_true()


# Nur in Ruhe: Während der Schließ-Folge eines Nachweises fehlt sie.
func test_fehlt_in_der_nachweis_folge() -> void:
	var karte: Karte = _karte()
	karte.vorschau(HAMBURG, NEW_YORK)
	karte.folgen().phase = KarteFolgen.PHASE_NACHWEIS
	assert_bool(karte.vorschau_sichtbar()).is_false()
	karte.folgen().phase = KarteFolgen.PHASE_KEINE
	assert_bool(karte.vorschau_sichtbar()).is_true()


# Ruf und Ende lösen je genau eine Neuzeichnung aus; ein gleicher Ruf und ein Ende ohne Vorschau keine.
func test_ruf_und_ende_zeichnen_je_einmal() -> void:
	var karte: Karte = _karte()
	_bilder(karte, 20)
	await _bild_abwarten()
	karte.draw.connect(func() -> void: _gezeichnet["Karte"] += 1)
	for satz: Array in [[func() -> void: karte.vorschau(HAMBURG, NEW_YORK), 1], [func() -> void: karte.vorschau(HAMBURG, NEW_YORK), 1],
			[karte.vorschau_beenden, 2], [karte.vorschau_beenden, 2]]:
		(satz[0] as Callable).call()
		for i: int in 4:
			_bilder(karte, 1)
			await _bild_abwarten()
		assert_int(_gezeichnet["Karte"]).is_equal(satz[1])
	assert_bool(_steht(karte)).is_false()
