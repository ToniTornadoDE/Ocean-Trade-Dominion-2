## Karte Story 007: Gesten mit dem ersten Finger, Tipp gegen Ziehen (AC-11), Tipp im Übergang (AC-22), kein Nachlauf
## (AC-39), gesperrte Ränder und verworfene nachgebildete Maus.
extends GdUnitTestSuite

## AC-11: Touch-ID der Fake-Eingabe (iOS liefert IDs ungleich 0).
const FINGER: int = -160538692
const ZWEITER: int = 7
## `KN_REF`-Kartenfläche: 390 × 844, Safe Area 47 und 34, `leiste_h` 72 → x 20 bis 370, y 71 bis 738.
const KF: Rect2 = Rect2(20, 71, 350, 667)
## Nahsicht `s_n` = 2 · 0,790.
const S_N: float = 1.58
const START: Vector2 = Vector2(200, 400)
const START_VERSATZ: Vector2 = Vector2(-100, -200)
## Bild bei 60 Bildern je Sekunde.
const BILD_MS: int = 16
## Langes Bild nach langer Abwesenheit (Tipplauf b4c7a06f: 180 bis 440 ms).
const LANGES_BILD_MS: int = 300

var _ms: int = 0
var _w: KarteWerte = null
var _ausschnitt: KarteAusschnitt = null
var _eingabe: KarteEingabe = null
var _tipps: Array[Vector2] = []
var _versaetze: Array[Vector2] = []
# Lief beim Tipp noch ein Wechsel (AC-22)?
var _lief_beim_tipp: Array[bool] = []


func before_test() -> void:
	_ms = 0
	_w = KarteFakes.werte()
	_ausschnitt = KarteAusschnitt.new()
	_tipps = []
	_versaetze = []
	_lief_beim_tipp = []
	_eingabe = KarteEingabe.new(_w, _ausschnitt, func() -> Rect2: return KF, func() -> float: return S_N,
			func() -> int: return _ms)
	_eingabe.tipp.connect(func(p: Vector2) -> void:
		_tipps.append(p)
		_lief_beim_tipp.append(_ausschnitt.laeuft()))
	_eingabe.versatz_geaendert.connect(func(v: Vector2) -> void: _versaetze.append(v))


func _touch(index: int, pos: Vector2, gedrueckt: bool) -> bool:
	var t: InputEventScreenTouch = InputEventScreenTouch.new()
	t.index = index
	t.position = pos
	t.pressed = gedrueckt
	return _eingabe.verarbeiten(t)


func _drag(index: int, pos: Vector2) -> bool:
	var d: InputEventScreenDrag = InputEventScreenDrag.new()
	d.index = index
	d.position = pos
	return _eingabe.verarbeiten(d)


# [param dauer_ms] vergehen in Bildern zu höchstens [param bild_ms]; die Karte meldet jedes Bild an die Eingabe.
func _bilder(dauer_ms: int, bild_ms: int = BILD_MS) -> void:
	var rest: int = dauer_ms
	while rest > 0:
		_ms += mini(rest, bild_ms)
		rest -= bild_ms
		_eingabe.bild()


# Eine Geste: aufsetzen, auf [param weg] ziehen, nach [param dauer_ms] loslassen.
func _geste(weg: Vector2, dauer_ms: int, index: int = FINGER) -> void:
	_touch(index, START, true)
	_drag(index, START + weg)
	_bilder(dauer_ms)
	_touch(index, START + weg, false)


func _nah() -> void:
	_ausschnitt.nah = true
	_ausschnitt.versatz_nah = START_VERSATZ


# AC-11: Nur 11 dp bei 499 ms ist ein Tipp; 12 dp oder 500 ms nicht.
func test_ac11_tipp_unter_12_dp_und_500_ms() -> void:
	_geste(Vector2(11, 0), 499)
	assert_int(_tipps.size()).is_equal(1)
	assert_vector(_tipps[0]).is_equal(START)
	_geste(Vector2(12, 0), 499)
	_geste(Vector2(11, 0), 500)
	_geste(Vector2(0, 12), 100)
	assert_int(_tipps.size()).is_equal(1)


# Regel 14: Bei langen Bildern kommt das Loslassen erst nach dem Bild an. Ein kurzer Tipp erscheint dann als 600 ms (im
# Browser gemessen: 80 ms Haltezeit als 595 und 671 ms) und zählt trotzdem.
func test_regel14_kurzer_tipp_zaehlt_auch_bei_langen_bildern() -> void:
	_touch(FINGER, START, true)
	_bilder(2 * LANGES_BILD_MS, LANGES_BILD_MS)
	_touch(FINGER, START, false)
	assert_int(_tipps.size()).is_equal(1)


# Regel 14: Dasselbe, wenn zwischen Aufsetzen und Loslassen gar kein Bild lag.
func test_regel14_kurzer_tipp_zaehlt_ohne_bild_dazwischen() -> void:
	_touch(FINGER, START, true)
	_ms += 2 * LANGES_BILD_MS
	_touch(FINGER, START, false)
	assert_int(_tipps.size()).is_equal(1)


# Regel 14: Ein Langdruck bleibt auch bei langen Bildern ohne Wirkung, und die Zeit einer Geste zählt nicht für die nächste.
func test_regel14_langdruck_bei_langen_bildern_ist_kein_tipp() -> void:
	_touch(FINGER, START, true)
	_bilder(6 * LANGES_BILD_MS, LANGES_BILD_MS)
	_touch(FINGER, START, false)
	assert_int(_tipps.size()).is_equal(0)
	_geste(Vector2.ZERO, 80)
	assert_int(_tipps.size()).is_equal(1)


# AC-11: Wer einmal 12 dp weit war, tippt nicht mehr, auch wenn er zurückkehrt.
func test_ac11_zurueckgekehrter_finger_tippt_nicht() -> void:
	_touch(FINGER, START, true)
	_drag(FINGER, START + Vector2(20, 0))
	_drag(FINGER, START)
	_ms += 100
	_touch(FINGER, START, false)
	assert_int(_tipps.size()).is_equal(0)


# AC-11: In der Übersicht ändert Ziehen den Ausschnitt nicht.
func test_ac11_uebersicht_ziehen_aendert_nichts() -> void:
	_ausschnitt.versatz_nah = START_VERSATZ
	_geste(Vector2(-100, 0), 300)
	assert_vector(_ausschnitt.versatz_nah).is_equal(START_VERSATZ)
	assert_int(_versaetze.size()).is_equal(0)
	assert_int(_tipps.size()).is_equal(0)


# AC-11: In der Nahsicht folgt der Ausschnitt 1:1 ohne Nachlauf.
func test_ac11_nahsicht_folgt_1_zu_1() -> void:
	_nah()
	_geste(Vector2(-100, 30), 300)
	assert_vector(_ausschnitt.versatz_nah).is_equal(START_VERSATZ + Vector2(-100, 30))
	assert_int(_tipps.size()).is_equal(0)


# AC-11: Ein zweiter Finger ändert nichts; der erste bleibt maßgeblich.
func test_ac11_zweiter_finger_aendert_nichts() -> void:
	_nah()
	_touch(FINGER, START, true)
	assert_bool(_touch(ZWEITER, START + Vector2(50, 50), true)).is_false()
	assert_bool(_drag(ZWEITER, START + Vector2(150, 150))).is_false()
	assert_vector(_ausschnitt.versatz_nah).is_equal(START_VERSATZ)
	assert_bool(_touch(ZWEITER, START + Vector2(150, 150), false)).is_false()
	_ms += 100
	_touch(FINGER, START, false)
	assert_int(_tipps.size()).is_equal(1)
	assert_vector(_ausschnitt.versatz_nah).is_equal(START_VERSATZ)
	assert_bool(_ausschnitt.nah).is_true()


# Regel 14: Ziehen über den Rand der Welt bleibt am Rand stehen (`nah_versatz`, ohne Gummiband).
func test_ziehen_klemmt_am_rand_der_welt() -> void:
	_nah()
	_geste(Vector2(400, 0), 300)
	assert_float(_ausschnitt.versatz_nah.x).is_equal_approx(KF.position.x, 0.001)


# AC-22: Tipp nach 100 von 250 ms eines Wechsels auf Nahsicht: sofort das Endbild, der Tipp wird darin bewertet.
func test_ac22_tipp_im_wechsel_springt_ans_ende() -> void:
	_ausschnitt.wechsel_beginnen(true, 250)
	_ausschnitt.fortschreiten(100)
	assert_bool(_ausschnitt.laeuft()).is_true()
	_geste(Vector2(3, 0), 120)
	assert_int(_tipps.size()).is_equal(1)
	assert_bool(_lief_beim_tipp[0]).is_false()
	assert_bool(_ausschnitt.laeuft()).is_false()
	assert_bool(_ausschnitt.nah).is_true()
	assert_float(_ausschnitt.anteil()).is_equal(1.0)


# AC-39: Ziehen von 100 dp in der Nahsicht; im selben Ereignis folgt der Versatz dem Finger, nach dem Loslassen ändert er
# sich im nächsten Bild nicht mehr.
func test_ac39_kein_schwung_und_kein_verzug() -> void:
	_nah()
	_touch(FINGER, START, true)
	for i: int in range(1, 11):
		_ms += 16
		_drag(FINGER, START + Vector2(-10.0 * i, 0))
		if 10.0 * i >= _w.tipp_weg:
			assert_vector(_ausschnitt.versatz_nah).is_equal(START_VERSATZ + Vector2(-10.0 * i, 0))
	_touch(FINGER, START + Vector2(-100, 0), false)
	var nach_loslassen: Vector2 = _ausschnitt.versatz_nah
	_ms += 16
	_ausschnitt.fortschreiten(16)
	assert_vector(_ausschnitt.versatz_nah).is_equal(nach_loslassen)
	assert_vector(nach_loslassen).is_equal(START_VERSATZ + Vector2(-100, 0))
	assert_int(_tipps.size()).is_equal(0)


# Regel 14: Ein Tipp genau auf der Grenze gehört dem Rand; die ganze Geste wird verworfen.
func test_grenze_gehoert_dem_rand() -> void:
	for p: Vector2 in [Vector2(KF.position.x, 300), Vector2(KF.end.x, 300), Vector2(200, KF.position.y),
			Vector2(200, KF.end.y), Vector2(5, 300), Vector2(200, 800)]:
		assert_bool(_touch(FINGER, p, true)).is_false()
		_ms += 10
		_touch(FINGER, p, false)
	assert_int(_tipps.size()).is_equal(0)
	assert_bool(_touch(FINGER, Vector2(KF.position.x + 0.5, 300), true)).is_true()


# Langdruck und Doppeltipp: keine eigene Wirkung (kein Zoom); ein Doppeltipp sind zwei Tipps.
func test_langdruck_und_doppeltipp_ohne_wirkung() -> void:
	_geste(Vector2.ZERO, 800)
	assert_int(_tipps.size()).is_equal(0)
	_geste(Vector2.ZERO, 80)
	_ms += 60
	_geste(Vector2.ZERO, 80)
	# Regel 14 (Nutzerentscheid 8d): Der erste Tipp zählt, der zweite des Doppeltipps wird verworfen.
	assert_int(_tipps.size()).is_equal(1)
	assert_bool(_ausschnitt.nah).is_false()


# Zwei Tipps an [param zweiter] (relativ zu START), deren Loslassen [param abstand_ms] auseinanderliegt.
func _zwei_tipps(abstand_ms: int, zweiter: Vector2 = Vector2.ZERO) -> void:
	_touch(FINGER, START, true)
	_ms += 50
	_touch(FINGER, START, false)
	_ms += abstand_ms - 50
	_touch(FINGER, START + zweiter, true)
	_ms += 50
	_touch(FINGER, START + zweiter, false)


# Regel 14, AC-35 (8d): Zweiter Tipp 250 ms nach dem ersten an derselben Stelle wird verworfen; es zählt der erste.
func test_ac35_doppeltipp_in_250_ms_meldet_nur_den_ersten() -> void:
	_zwei_tipps(250)
	assert_array(_tipps).is_equal([START])


# Regel 14 (8d): Nach `doppeltipp_ms` 300 zählt der zweite Tipp wieder.
func test_zwei_tipps_im_abstand_350_ms_zaehlen_beide() -> void:
	_zwei_tipps(350)
	assert_int(_tipps.size()).is_equal(2)


# Regel 14 (8d): Liegt der zweite Tipp `tipp_weg` 12 dp oder weiter weg, zählt er auch innerhalb von 300 ms.
func test_zwei_tipps_in_250_ms_ueber_12_dp_auseinander_zaehlen_beide() -> void:
	_zwei_tipps(250, Vector2(13, 0))
	assert_array(_tipps).is_equal([START, START + Vector2(13, 0)])


# ADR-0007 §7: nachgebildete Maus (`DEVICE_ID_EMULATION`) wird verworfen; ein abgebrochener Finger tippt nicht.
func test_nachgebildete_maus_und_abbruch() -> void:
	var m: InputEventMouseButton = InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_index = MOUSE_BUTTON_LEFT
	m.position = START
	m.pressed = true
	assert_bool(_eingabe.verarbeiten(m)).is_false()
	m.pressed = false
	assert_bool(_eingabe.verarbeiten(m)).is_false()
	assert_int(_tipps.size()).is_equal(0)
	_touch(FINGER, START, true)
	var t: InputEventScreenTouch = InputEventScreenTouch.new()
	t.index = FINGER
	t.position = START
	t.canceled = true
	_ms += 50
	assert_bool(_eingabe.verarbeiten(t)).is_true()
	assert_int(_tipps.size()).is_equal(0)
	assert_bool(_eingabe.aktiv()).is_false()


# An der echten Karte: die gesperrte Fläche folgt `kartenflaeche()`; mit stehendem Hinweisband (Karte.hinweisband_steht)
# gilt `rand_oben_band` 44 statt 24.
func test_karte_sperrt_oben_nach_hinweisband() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	var karte: Karte = auto_free(Karte.new()) as Karte
	karte.einrichten(port, func() -> PlattformLage: return null, NachweisSchliesszeiten.new(400, 1000, 1600), Callable(),
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.leiste_h_setzen(72.0)
	karte.zeit_quelle_setzen(func() -> int: return _ms)
	var tipps: Array[Vector2] = []
	karte.eingabe().tipp.connect(func(p: Vector2) -> void: tipps.append(p))
	karte._process(0.0)
	var p: Vector2 = Vector2(200, 30)
	assert_bool(karte.eingabe().verarbeiten(_neu_touch(p, true))).is_true()
	karte.eingabe().verarbeiten(_neu_touch(p, false))
	assert_int(tipps.size()).is_equal(1)
	karte.hinweisband_steht(true)
	karte._process(0.0)
	assert_float(karte.kartenflaeche().position.y).is_equal(44.0)
	assert_bool(karte.eingabe().verarbeiten(_neu_touch(p, true))).is_false()
	karte._gui_input(_neu_touch(p, false))
	assert_int(tipps.size()).is_equal(1)
	assert_object(karte.ausschnitt()).is_not_null()


func _neu_touch(p: Vector2, gedrueckt: bool) -> InputEventScreenTouch:
	var t: InputEventScreenTouch = InputEventScreenTouch.new()
	t.index = FINGER
	t.position = p
	t.pressed = gedrueckt
	return t
