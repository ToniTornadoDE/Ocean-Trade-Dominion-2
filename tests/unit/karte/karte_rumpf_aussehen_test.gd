## Karte Story 018 (Schiffe und Reisen, Visual; AC-49 bis AC-52 als Logik): Farbe, Form je Zustand, Maße je Klasse und
## Heckwelle der Rümpfe. Kein Rumpf trägt Hausfarbe.
extends GdUnitTestSuite

const TOL: float = 0.01
const SPIELER: int = 1
const KI: int = 2
const T_START: int = 0
const T_ANKUNFT: int = 1000
const LAGEN: Dictionary = {1: Vector2(10, 20), 2: Vector2(210, 20)}

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _lage(hafen: int) -> Variant:
	return LAGEN.get(hafen)


func _ohne_bogen(_von: int, _nach: int) -> PackedVector2Array:
	return PackedVector2Array()


func _rumpf(quelle: int, besitzer: int, faehrt: bool, klasse: StringName = &"1") -> EbeneRumpf.Rumpf:
	var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
	r.quelle = quelle
	r.besitzer = besitzer
	r.faehrt = faehrt
	r.hafen = 1
	r.ziel_hafen = 2
	r.t_start = T_START
	r.t_ankunft = T_ANKUNFT
	r.klasse = klasse
	return r


func _bauen(ruempfe: Array[EbeneRumpf.Rumpf], heckwelle: bool = true, sicht_ms: int = 0) -> EbeneRumpf.Ergebnis:
	return EbeneRumpf.bauen(ruempfe, 500.0, SPIELER, _w, _ohne_bogen, _lage, heckwelle, sicht_ms)


# AC-49: eigene Rümpfe Knochenweiß, fremde Fremd 1; kein Rumpf in Hausfarbe.
func test_eigene_ruempfe_sind_knochenweiss_fremde_fremd_1() -> void:
	var erg: EbeneRumpf.Ergebnis = _bauen([_rumpf(5, SPIELER, true), _rumpf(6, SPIELER, false), _rumpf(9, KI, true)])
	assert_object(erg.ruempfe[0].farbe).is_equal(_w.knochen_1)
	assert_object(erg.ruempfe[1].farbe).is_equal(_w.knochen_1)
	assert_object(erg.ruempfe[2].farbe).is_equal(_w.fremd_1)
	for el: Zeichenliste.Element in erg.ruempfe:
		assert_bool(el.farbe == _w.hausfarbe_rueckfall).is_false()


# AC-49: Fährt und stehende Zustände gefüllt; Überführung, Unzugeteilt und `ausscheidend` als Umriss; fremde immer gefüllt.
func test_umriss_fuer_ueberfuehrung_unzugeteilt_und_ausscheidend() -> void:
	var faehrt: EbeneRumpf.Rumpf = _rumpf(1, SPIELER, true)
	var ueber: EbeneRumpf.Rumpf = _rumpf(2, SPIELER, true)
	ueber.ueberfuehrung = true
	var unzu: EbeneRumpf.Rumpf = _rumpf(3, SPIELER, false)
	unzu.unzugeteilt = true
	var aus: EbeneRumpf.Rumpf = _rumpf(4, SPIELER, true)
	aus.ausscheidend = true
	var kai: EbeneRumpf.Rumpf = _rumpf(5, SPIELER, false)
	var fremd_aus: EbeneRumpf.Rumpf = _rumpf(6, KI, true)
	fremd_aus.ausscheidend = true
	var erg: EbeneRumpf.Ergebnis = _bauen([faehrt, ueber, unzu, aus, kai, fremd_aus])
	var umriss: Dictionary = {}
	for el: Zeichenliste.Element in erg.ruempfe:
		umriss[el.quelle & (EbeneRumpf.EIGENE_OBEN - 1)] = el.umriss
		assert_float(el.strich).is_equal(_w.rumpf_kontur)
	assert_dict(umriss).is_equal({1: false, 2: true, 3: true, 4: true, 5: false, 6: false})


# Schiffe und Reisen: unzugeteilte fremde Schiffe werden nicht gezeichnet.
func test_unzugeteilte_fremde_entfallen() -> void:
	var r: EbeneRumpf.Rumpf = _rumpf(7, KI, false)
	r.unzugeteilt = true
	assert_int(_bauen([r]).ruempfe.size()).is_equal(0)


# Klasse: Küstenfrachter 14 × 6 dp mit 1 Segment, Hochseefrachter 22 × 8 dp mit 2; unbekannte Klasse wie der kürzeste.
func test_masse_je_klasse() -> void:
	var erg: EbeneRumpf.Ergebnis = _bauen([_rumpf(1, SPIELER, true, &"1"), _rumpf(2, SPIELER, true, &"2"),
			_rumpf(3, KI, false, &"99")])
	var m: Array = []
	for el: Zeichenliste.Element in erg.ruempfe:
		m.append([el.quelle & (EbeneRumpf.EIGENE_OBEN - 1), el.groesse, el.breite, el.segmente])
	m.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	assert_array(m).is_equal([[1, 14.0, 6.0, 1], [2, 22.0, 8.0, 2], [3, 14.0, 6.0, 1]])


# AC-51: drei Marken im Abstand von 8 dp hinter dem Heck; auf der Route Striche 2 × 4 dp in Petrol, auf der Überführung
# Punkte 2 dp in Knochen-Zwei; stehende und fremde Rümpfe ohne Marken.
func test_heckwelle_striche_und_punkte() -> void:
	var route: EbeneRumpf.Rumpf = _rumpf(1600, SPIELER, true)
	var ueber: EbeneRumpf.Rumpf = _rumpf(3200, SPIELER, true)
	ueber.ueberfuehrung = true
	var aus: EbeneRumpf.Rumpf = _rumpf(4800, SPIELER, true)
	aus.ausscheidend = true
	var erg: EbeneRumpf.Ergebnis = _bauen([route, ueber, aus, _rumpf(7, SPIELER, false), _rumpf(8, KI, true)])
	assert_int(erg.heckwellen.size()).is_equal(9)
	var je: Dictionary = {}
	for el: Zeichenliste.Element in erg.heckwellen:
		if not je.has(el.quelle):
			je[el.quelle] = []
		je[el.quelle].append(el)
	assert_array(je.keys()).contains_exactly_in_any_order([1600, 3200, 4800])
	for q: int in [1600, 4800]:
		for el: Zeichenliste.Element in je[q]:
			assert_str(el.form).is_equal(Zeichenliste.FORM_WELLE_STRICH)
			assert_float(el.groesse).is_equal(4.0)
			assert_float(el.strich).is_equal(2.0)
			assert_object(Color(el.farbe, 1.0)).is_equal(_w.petrol)
	for el: Zeichenliste.Element in je[3200]:
		assert_str(el.form).is_equal(Zeichenliste.FORM_WELLE_PUNKT)
		assert_float(el.groesse).is_equal(2.0)
		assert_object(Color(el.farbe, 1.0)).is_equal(_w.knochen_2)
	# Phase 0 (quelle mod 1600 = 0, sicht 0): Abstand hinter der Mitte 7 + 4, 7 + 12, 7 + 20 dp; Bug zeigt nach +x.
	var abstaende: Array[float] = []
	for el: Zeichenliste.Element in je[1600]:
		abstaende.append(el.punkte[1].length())
		assert_float(el.punkte[1].normalized().x).is_equal_approx(-1.0, TOL)
	assert_float(abstaende[1] - abstaende[0]).is_equal_approx(8.0, TOL)
	assert_float(abstaende[2] - abstaende[1]).is_equal_approx(8.0, TOL)
	assert_float(abstaende[0]).is_equal_approx(11.0, TOL)


# AC-51: In einer Periode wandern die Marken um 8 dp nach hinten und blenden aus.
func test_heckwelle_wandert_und_blendet_aus() -> void:
	var halb: EbeneRumpf.Ergebnis = _bauen([_rumpf(1600, SPIELER, true)], true, 800)
	assert_float(halb.heckwellen[0].punkte[1].length()).is_equal_approx(15.0, TOL)
	assert_float(halb.heckwellen[0].farbe.a).is_equal_approx(1.0 - 0.5 / 3.0, TOL)
	assert_float(halb.heckwellen[2].farbe.a).is_equal_approx(1.0 - 2.5 / 3.0, TOL)


# AC-52: Bei reduzierter Bewegung und im Lauf keine Marke, die Rümpfe bleiben.
func test_ohne_heckwelle_bleiben_die_ruempfe() -> void:
	var erg: EbeneRumpf.Ergebnis = _bauen([_rumpf(1, SPIELER, true), _rumpf(2, SPIELER, true)], false)
	assert_int(erg.heckwellen.size()).is_equal(0)
	assert_int(erg.ruempfe.size()).is_equal(2)


# Datengetrieben: `rumpf_klassen` muss ein Objekt mit gültigen Einträgen sein.
func test_rumpf_klassen_ungueltig_ergibt_null() -> void:
	var basis: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	for falsch: Variant in [{}, {"1": [14, 6]}, {"1": [14, 0, 1]}, {"1": [14, 6, 1.5]}, "x"]:
		var d: Dictionary = basis.duplicate()
		d["rumpf_klassen"] = falsch
		assert_object(KarteWerte.aus_text(JSON.stringify(d))).is_null()
	assert_object(KarteWerte.aus_text(JSON.stringify(basis))).is_not_null()


# Zeichnen: Umriss des Rumpfs mit spitzem Bug, geschlossen, Länge und Breite in dp.
func test_rumpf_punkte() -> void:
	var p: PackedVector2Array = Karte.rumpf_punkte(Vector2(100, 100), Vector2(2, 0), 22.0, 8.0)
	assert_int(p.size()).is_equal(6)
	assert_vector(p[0]).is_equal(Vector2(111, 100))
	assert_vector(p[5]).is_equal(p[0])
	# Normale `orthogonal()` von (1, 0) ist (0, −1): die erste Seite liegt bei y 96.
	assert_vector(p[2]).is_equal(Vector2(89, 96))
	assert_vector(p[3]).is_equal(Vector2(89, 104))
