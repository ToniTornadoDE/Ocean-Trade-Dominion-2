## Karte Story 015: Rückkehr-Einsetzen nach „Ende“ von 16 (States „Rückkehr-Einsetzen“; AC-42; ADR-0013). Rufe wie von
## `FAKE_16` (`lauf`, `ende`), Host-Double über [KarteHostPort], Lesesicht des Nachweises über den Fake-Port.
extends GdUnitTestSuite

const KnM := preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")
const NF := preload("res://tests/fixtures/karte/nachweis_fenster.gd")

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const L_HR: int = 10
const F1: int = 100
const BILD_S: float = 0.05
const BILD_MS: int = 50

var _reduziert: bool = false
var _gemeldet: Array[int] = []
var _ende_bilder: Array[int] = []
var _bild_nr: int = 0
var _port: KarteFakes.FakePort = null


func before_test() -> void:
	_reduziert = false
	_gemeldet.clear()
	_ende_bilder.clear()
	_bild_nr = 0


func _karte_welt() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	_port = KarteFakes.FakePort.new()
	_port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	var karte: Karte = auto_free(Karte.new())
	_einrichten(karte)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250),
			DAKAR: Vector2(120, 600)}))
	_bilder(karte, 5)
	return karte


func _karte_kn_m() -> Karte:
	var karte: KarteFakes.KarteMitElementen = auto_free(KarteFakes.KarteMitElementen.new())
	karte.elemente = KnM.elemente()
	_port = KarteFakes.FakePort.new()
	_einrichten(karte)
	_bilder(karte, 2)
	return karte


func _einrichten(karte: Karte) -> void:
	var host: KarteHostPort = KarteHostPort.new()
	host.nachweis_folge_begonnen_ziel = func(t_z: int) -> void: _gemeldet.append(t_z)
	karte.einrichten(_port, Callable(), NF.schliesszeiten(), func() -> bool: return _reduziert, KarteSeams.new(), host,
			KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	karte.einsetz_folge_beendet.connect(func() -> void: _ende_bilder.append(_bild_nr))


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		_bild_nr += 1
		karte._process(BILD_S)


# Bilder bis zur Meldung, höchstens [param max_n]; Zahl der Bilder.
func _bis_meldung(karte: Karte, max_n: int = 100) -> int:
	var start: int = _bild_nr
	while _ende_bilder.is_empty() and _bild_nr - start < max_n:
		_bilder(karte, 1)
	return _bild_nr - start


func _engpass_alpha(karte: Karte) -> float:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_ENGPASS:
			return e.farbe.a
	return -1.0


func test_ac42_mit_bereitem_nachweis_meldet_im_bild_des_schlussbilds_der_letzten_bahn() -> void:
	var karte: Karte = _karte_welt()
	_port.nachweis = NF.sicht({F1: L_HR})
	karte.lauf(true)
	_bilder(karte, 3)
	assert_array(_gemeldet).is_empty()
	karte.ende()
	var vorher: float = -2.0
	while _ende_bilder.is_empty() and _bild_nr < 200:
		vorher = karte.folgen().fortschritt(F1)
		_bilder(karte, 1)
	assert_array(_ende_bilder).has_size(1)
	# Im Bild der Meldung steht das Schlussbild, im Bild davor noch nicht.
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)
	assert_float(vorher).is_less(1.0)
	assert_array(_gemeldet).contains_exactly([F1])
	_bilder(karte, 20)
	assert_array(_ende_bilder).has_size(1)
	assert_array(_gemeldet).contains_exactly([F1])


func test_ac42_tipp_waehrend_der_folge_meldet_im_bild_des_schlussbilds() -> void:
	var karte: Karte = _karte_welt()
	_port.nachweis = NF.sicht({F1: L_HR})
	karte.ende()
	# 200 ms Einsetzen, dann Halten.
	_bilder(karte, 7)
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_NACHWEIS)
	assert_float(karte.folgen().fortschritt(F1)).is_equal(0.0)
	assert_array(_ende_bilder).is_empty()
	karte.eingabe().tipp.emit(Vector2(30, 800))
	var bild_tipp: int = _bild_nr
	_bilder(karte, 1)
	assert_array(_ende_bilder).contains_exactly([bild_tipp + 1])
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)


func test_ac42_ohne_bereiten_nachweis_meldet_nach_200_ms_wenn_die_marken_stehen() -> void:
	var karte: Karte = _karte_kn_m()
	karte.ende()
	_bilder(karte, 1)
	assert_float(_engpass_alpha(karte)).is_equal(0.0)
	_bilder(karte, 3)
	assert_array(_ende_bilder).is_empty()
	assert_float(_engpass_alpha(karte)).is_between(0.5, 0.99)
	_bilder(karte, 1)
	assert_array(_ende_bilder).has_size(1)
	assert_float(_engpass_alpha(karte)).is_equal(1.0)
	assert_array(_gemeldet).is_empty()


func test_ac42_nach_lauf_ohne_nachweis_meldet_nach_breite_und_marken() -> void:
	var karte: Karte = _karte_kn_m()
	karte.lauf(true)
	_bilder(karte, 2)
	karte.ende()
	# 150 ms Breite (Bilder 2 bis 4), dann 200 ms Einsetzen (Bilder 5 bis 8).
	assert_int(_bis_meldung(karte)).is_equal(8)
	assert_float(karte.bild().transform.stauchung_x).is_equal(1.0)
	assert_float(_engpass_alpha(karte)).is_equal(1.0)


func test_ac42_reduzierte_bewegung_meldet_im_ersten_bild_auch_mit_nachweis() -> void:
	_reduziert = true
	var karte: Karte = _karte_welt()
	_port.nachweis = NF.sicht({F1: L_HR})
	karte.lauf(true)
	_bilder(karte, 2)
	karte.ende()
	_bilder(karte, 1)
	assert_array(_ende_bilder).has_size(1)
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)
	assert_array(_gemeldet).contains_exactly([F1])


func test_ac42_ende_ohne_lauf_mit_nachweis_meldet_genau_einmal() -> void:
	var karte: Karte = _karte_welt()
	_port.nachweis = NF.sicht({F1: L_HR})
	karte.ende()
	var n: int = _bis_meldung(karte)
	# 200 ms Einsetzen + 400 ms Halten + 400 ms Schließen (eine Bahn: 280 + 120).
	assert_int(n).is_equal(1 + 4 + NF.HALTEN_MS / BILD_MS + 400 / BILD_MS)
	_bilder(karte, 10)
	assert_array(_ende_bilder).has_size(1)


func test_neuer_lauf_waehrend_der_folge_meldet_nichts() -> void:
	var karte: Karte = _karte_kn_m()
	karte.ende()
	_bilder(karte, 2)
	karte.lauf(true)
	_bilder(karte, 10)
	assert_array(_ende_bilder).is_empty()
