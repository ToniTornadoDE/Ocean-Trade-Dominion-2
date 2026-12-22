## Karte Story 004: Formel `rumpf_ort` auf der Bogenlänge (AC-9), Ebenen der Rümpfe und Phase der Heckwelle (Schiffe AC-53).
extends GdUnitTestSuite

const TOL: float = 0.01
## AC-9: Abschnitt 10 000 s auf einem Bogen von 120 dp.
const T_START: int = 1000
const T_ANKUNFT: int = 11000
const BOGEN_120: PackedVector2Array = [Vector2(10, 20), Vector2(130, 20)]
const SPIELER: int = 1
const KI: int = 2

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


# AC-9: 3600 s nach der Abfahrt steht der Rumpf 43,2 dp hinter dem Start.
func test_ac9_nach_3600_s_steht_der_rumpf_43_2_dp_hinter_dem_start() -> void:
	var p: Vector2 = EbeneRumpf.ort(float(T_START + 3600), T_START, T_ANKUNFT, BOGEN_120)
	assert_float(p.distance_to(BOGEN_120[0])).is_equal_approx(43.2, TOL)


# AC-9: t_ankunft = t_start → Ziel; t < t_start → Start; t > t_ankunft → Ziel.
func test_ac9_klemmung_am_start_und_am_ziel() -> void:
	assert_vector(EbeneRumpf.ort(float(T_START), T_START, T_START, BOGEN_120)).is_equal(BOGEN_120[1])
	assert_vector(EbeneRumpf.ort(float(T_START - 500), T_START, T_ANKUNFT, BOGEN_120)).is_equal(BOGEN_120[0])
	assert_vector(EbeneRumpf.ort(float(T_ANKUNFT + 500), T_START, T_ANKUNFT, BOGEN_120)).is_equal(BOGEN_120[1])
	assert_float(EbeneRumpf.anteil(5.0, 10, 3)).is_equal(1.0)


# Regel 9: Auf einem gekrümmten Bogen folgt der Ort der Bogenlänge, nicht dem Kurvenparameter.
func test_ort_folgt_der_bogenlaenge_nicht_dem_parameter() -> void:
	# Kontrollpunkt nahe am Ende: Parameter und Bogenlänge liegen weit auseinander.
	var bogen: PackedVector2Array = KarteBogen.polylinie(Vector2(0, 0), Vector2(190, 0), Vector2(200, 100))
	var gesamt: float = KarteBogen.laenge(bogen)
	var mitte_zeit: Vector2 = EbeneRumpf.ort(6000.0, T_START, T_ANKUNFT, bogen)
	var bis_mitte: float = 0.0
	var vor: Vector2 = bogen[0]
	# Bogenlänge bis zum Ort: entlang der Polylinie bis zum nächsten Punkt messen.
	var n: int = 2000
	var naechste: float = INF
	for i: int in range(1, n + 1):
		var q: Vector2 = KarteBogen.punkt_bei(bogen, gesamt * float(i) / float(n))
		bis_mitte += vor.distance_to(q)
		vor = q
		var d: float = q.distance_to(mitte_zeit)
		if d < naechste:
			naechste = d
			if d < 0.2:
				break
	assert_float(bis_mitte).is_equal_approx(gesamt * 0.5, 0.5)
	# Parameter t = 0,5 läge woanders (Gegenprobe).
	var q_param: Vector2 = 0.25 * Vector2(0, 0) + 0.5 * Vector2(190, 0) + 0.25 * Vector2(200, 100)
	assert_float(q_param.distance_to(mitte_zeit)).is_greater(5.0)


# Weltdaten Example: Hamburg–Rotterdam mit K (160, 120) ist 67,1 dp lang (64 Teilstücke).
func test_bogenlaenge_hamburg_rotterdam_ist_67_1() -> void:
	var bogen: PackedVector2Array = KarteBogen.polylinie(Vector2(192, 102), Vector2(160, 120), Vector2(175, 160))
	assert_int(bogen.size()).is_equal(KarteBogen.SEGMENTE + 1)
	assert_float(KarteBogen.laenge(bogen)).is_equal_approx(67.1, 0.05)


# Schiffe AC-53: Phase der Heckwelle je Rumpf ist `quelle mod 1600` ms.
func test_heckwelle_versatz_ist_quelle_mod_1600() -> void:
	for quelle: int in [0, 1, 1599, 1600, 8388611, 16777219]:
		assert_int(EbeneRumpf.heckwelle_versatz_ms(quelle, int(_w.heckwelle_ms))).is_equal(quelle % 1600)
	assert_float(EbeneRumpf.heckwelle_phase(400, 0, 1600)).is_equal_approx(0.25, 0.0001)
	assert_float(EbeneRumpf.heckwelle_phase(400, 1200, 1600)).is_equal_approx(0.0, 0.0001)


func _rumpf(quelle: int, besitzer: int, faehrt: bool) -> EbeneRumpf.Rumpf:
	var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
	r.quelle = quelle
	r.besitzer = besitzer
	r.faehrt = faehrt
	r.hafen = 1
	r.ziel_hafen = 2
	r.t_start = T_START
	r.t_ankunft = T_ANKUNFT
	return r


func _lage(hafen: int) -> Variant:
	return {1: BOGEN_120[0], 2: BOGEN_120[1]}.get(hafen)


func _ohne_bogen(_von: int, _nach: int) -> PackedVector2Array:
	return PackedVector2Array()


# Regel 8 und 9: stehende auf Ebene 7 (fremde unter eigenen), fahrende fremde auf 8, fahrende eigene auf 9 mit Heckwelle;
# ohne Bogen fährt der Rumpf auf der Geraden; reduzierte Bewegung lässt die Heckwelle weg.
func test_ebenen_der_ruempfe_und_heckwelle() -> void:
	var ruempfe: Array[EbeneRumpf.Rumpf] = [_rumpf(5, SPIELER, true), _rumpf(9, KI, true), _rumpf(6, SPIELER, false),
			_rumpf(10, KI, false)]
	var mit: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(ruempfe, float(T_START + 3600), SPIELER, _w,
			_ohne_bogen, _lage, true, 0)
	# Story 018: drei Marken je fahrendem eigenem Rumpf.
	assert_int(mit.heckwellen.size()).is_equal(3)
	assert_int(mit.heckwellen[0].ebene).is_equal(Zeichenliste.EBENE_FAHRENDE_EIGENE)
	var liste: Zeichenliste = Zeichenliste.bauen(mit.elemente(), KarteTransform.new(), 1)
	var ebenen: Array[int] = []
	var quellen: Array[int] = []
	for e: Zeichenliste.Eintrag in liste.eintraege():
		ebenen.append(e.ebene)
		quellen.append(e.quelle)
	assert_array(ebenen).is_equal([7, 7, 8, 9, 9, 9, 9])
	# Fremder stehender Rumpf (10) unter dem eigenen (6).
	assert_int(quellen[0]).is_equal(10)
	assert_float(mit.ruempfe[0].punkte[0].distance_to(BOGEN_120[0])).is_equal_approx(43.2, TOL)
	assert_object(mit.ruempfe[1].farbe).is_equal(_w.fremd_1)
	var ohne: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(ruempfe, float(T_START + 3600), SPIELER, _w,
			_ohne_bogen, _lage, false, 0)
	assert_int(ohne.heckwellen.size()).is_equal(0)
	assert_int(ohne.ruempfe.size()).is_equal(4)


# Edge Case „Daten“: Fehlt die Lage eines Hafens, entfällt der Rumpf.
func test_ohne_hafenlage_entfaellt_der_rumpf() -> void:
	var r: EbeneRumpf.Rumpf = _rumpf(5, SPIELER, true)
	r.ziel_hafen = 99
	var ruempfe: Array[EbeneRumpf.Rumpf] = [r]
	var erg: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(ruempfe, 0.0, SPIELER, _w, _ohne_bogen, _lage, true, 0)
	assert_int(erg.elemente().size()).is_equal(0)
