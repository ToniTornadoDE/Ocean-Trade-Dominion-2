## Karte Story 023, KN AC-34 (headless): Mit `KN_S1` liegt jede Treffer-Meldung im selben Bild wie das Ende des Tipps (20
## Tipps über den Szenenbaum), und jeder Platzwahl-Schritt endet nach dem Hafen, mit dem `platzwahl_bild_us` erreicht ist
## (eingespeistes Messgerät statt Wanduhr). Die Dauer eines Laufs am Gerät (OQ-1) ist ein Messwert, kein Teil dieses Tests.
extends GdUnitTestSuite

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")
## Feste Kosten je Hafen, die das Messgerät meldet (µs), und das Budget je Bild: 3 Häfen je Schritt (400, 800, 1200).
const KOSTEN_JE_HAFEN: int = 400
const BUDGET_US: int = 1000
const TIPPS: int = 20

var _uhr_us: int = 0
var _aufrufe: int = 0
var _meldungen: Array[Array] = []


func before_test() -> void:
	_uhr_us = 0
	_aufrufe = 0
	_meldungen = []


# Messgerät: jeder Hafen misst genau KOSTEN_JE_HAFEN (zwei Aufrufe je Hafen: vorher und nachher).
func _messgeraet() -> int:
	_aufrufe += 1
	if _aufrufe % 2 == 0:
		_uhr_us += KOSTEN_JE_HAFEN
	return _uhr_us


func _karte() -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KN.netz(KN.LINIEN_S1), Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new(),
			Karte.SICHT_ENGPASS: KN.engpass()}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	add_child(karte)
	karte.position = Vector2.ZERO
	karte.size = Vector2(390, 844)
	karte.leiste_h_setzen(72.0)
	karte.platzwahl_bild_us_setzen(BUDGET_US)
	karte.platzwahl_messgeraet_setzen(_messgeraet)
	karte.weltdaten_setzen(KN.weltdaten(KN.lagen_s1()))
	return karte


func _spion(art: StringName, kennungen: PackedInt64Array, _bildpunkt: Vector2) -> void:
	_meldungen.append([Engine.get_process_frames(), art, kennungen])


# AC-34 (2): Schritt für Schritt rechnet die Karte genau so viele Häfen, bis das gemessene Budget erreicht ist; der Hafen,
# mit dem es erreicht ist, wird fertig gerechnet und nie geteilt. 25 Häfen: 8 Schritte zu 3 Häfen und einer mit 1.
func test_ac34_platzwahl_schritt_endet_nach_dem_hafen_der_das_budget_erreicht() -> void:
	var karte: Karte = _karte()
	var je_schritt: Array[int] = []
	var vorher: int = 0
	for i: int in 60:
		karte._process(0.0)
		var jetzt: int = _aufrufe / 2
		if jetzt > vorher:
			je_schritt.append(jetzt - vorher)
			vorher = jetzt
		if not karte.platzwahl_laeuft() and karte.platzwahl() != null:
			break
	var haefen: int = KN.lagen_s1().size()
	assert_int(vorher).is_equal(haefen)
	var soll: Array[int] = []
	for i: int in haefen / 3:
		soll.append(3)
	if haefen % 3 > 0:
		soll.append(haefen % 3)
	assert_array(je_schritt).is_equal(soll)


# AC-34 (1): 20 Tipps über den Szenenbaum (Druck und Loslassen als `InputEventScreenTouch`); die Meldung an den Spion
# (`FAKE_17`, Empfänger der Hafen-Panels) liegt jedes Mal im Bild des Loslassens und nennt den getippten Hafen.
func test_ac34_zwanzig_tipps_melden_im_selben_bild_wie_das_ende_des_tipps() -> void:
	var karte: Karte = _karte()
	var n: int = 0
	while (karte.platzwahl_laeuft() or karte.platzwahl() == null) and n < 80:
		await await_idle_frame()
		n += 1
	await await_idle_frame()
	karte.treffer.connect(_spion)
	var haefen: Array = KN.lagen_s1().keys()
	haefen.sort()
	var ende_bilder: Array[int] = []
	var ziele: Array[int] = []
	for i: int in TIPPS:
		var h: int = int(haefen[i % haefen.size()])
		var p: Vector2 = karte.bild().transform.nach_bild(KN.lagen_s1()[h] as Vector2)
		var druck: InputEventScreenTouch = InputEventScreenTouch.new()
		druck.position = p
		druck.pressed = true
		get_viewport().push_input(druck)
		await await_idle_frame()
		var los: InputEventScreenTouch = InputEventScreenTouch.new()
		los.position = p
		los.pressed = false
		ende_bilder.append(Engine.get_process_frames())
		ziele.append(h)
		get_viewport().push_input(los)
		await await_idle_frame()
	assert_int(_meldungen.size()).is_equal(TIPPS)
	for i: int in TIPPS:
		assert_int(int(_meldungen[i][0])).is_equal(ende_bilder[i])
		assert_str(String(_meldungen[i][1])).is_equal(String(Karte.EINSTIEG_HAFEN))
		assert_array(Array(_meldungen[i][2])).contains([ziele[i]])
