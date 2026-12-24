## Karte Regel 8 und 16: Meer (Ebene 1) und Land (Ebene 2) liegen in eigenen CanvasItems hinter der Karte. Dazwischen und
## darüber ist Platz für bewegte Zier, die im eigenen Takt zeichnet, ohne dass Karte, Meer oder Land neu zeichnen. Die
## [Zeichenliste] und die Bildrate-Regel bleiben davon unberührt.
extends GdUnitTestSuite

const SPIELER: int = 1
const LINIE: int = 10
const BILD_S: float = 0.05
const TAKT_S: float = 0.1
const BILD: Vector2 = Vector2(390, 844)

var _gezeichnet: Dictionary[String, int] = {}


# Karte, die ihre gezeichneten Einträge mit dem Ziel sammelt statt zu zeichnen.
class SpionKarte extends Karte:
	var folge: Array = []

	func _eintrag_zeichnen(e: Zeichenliste.Eintrag, _schrift: Font, ziel: CanvasItem) -> void:
		folge.append([e.ebene, ziel])


func before_test() -> void:
	_gezeichnet = {}


func _kuesten() -> Array:
	var ecken: Array[Vector2i] = [Vector2i(250, 400), Vector2i(330, 400), Vector2i(330, 480), Vector2i(250, 480)]
	var stuecke: Array = []
	for i: int in ecken.size():
		var a: Vector2i = ecken[i]
		var b: Vector2i = ecken[(i + 1) % ecken.size()]
		var stueck: Array[Vector2i] = [a, (a + b) / 2, b]
		stuecke.append(stueck)
	return [{Darstellung.UMRISS_NAME: "ostland", Darstellung.UMRISS_STUECKE: stuecke}]


# Karte mit einer Linie und einem fahrenden eigenen Rumpf, also `welle_fps`.
func _karte(karte: Karte) -> Karte:
	var lagen: Dictionary = {1: Vector2(190, 100), 2: Vector2(150, 600)}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, SPIELER, [1, 2])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(1, SPIELER, 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	karte.size = BILD
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(lagen.keys()), func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "H%d" % h, SPIELER, _kuesten))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	add_child(karte)
	# Nach dem Einhängen: Vorher schaltet Godot `_process` wieder ein. Die Tests rufen es selbst.
	karte.set_process(false)
	for i: int in 5:
		karte._process(BILD_S)
	return karte


func _knoten(karte: Karte, name_: String) -> Node2D:
	return karte.get_node(name_) as Node2D


func _mitzaehlen(name_: String, ziel: CanvasItem) -> void:
	_gezeichnet[name_] = 0
	ziel.draw.connect(func() -> void: _gezeichnet[name_] += 1)


# Zählt ab jetzt die Zeichenvorgänge von Karte, Meer und Land.
func _zaehlen(karte: Karte) -> void:
	await _bild_abwarten()
	_mitzaehlen("Karte", karte)
	_mitzaehlen("Meer", _knoten(karte, "Meer"))
	_mitzaehlen("Land", _knoten(karte, "Land"))


func _bild_abwarten() -> void:
	await await_idle_frame()
	await await_idle_frame()


func test_folge_von_unten_nach_oben_liegt_hinter_der_karte() -> void:
	var karte: Karte = _karte(auto_free(Karte.new()))
	var namen: Array[String] = []
	for kind: Node in karte.get_children():
		namen.append(String(kind.name))
		assert_bool((kind as CanvasItem).show_behind_parent).is_true()
	assert_array(namen).contains_exactly(["Meer", "ZierUeberMeer", "Land", "ZierUeberLand"])
	assert_object(karte.zier_ueber_meer()).is_same(_knoten(karte, "ZierUeberMeer"))
	assert_object(karte.zier_ueber_land()).is_same(_knoten(karte, "ZierUeberLand"))


func test_jede_ebene_zeichnet_genau_ein_canvasitem() -> void:
	var karte: SpionKarte = auto_free(SpionKarte.new())
	_karte(karte)
	await _bild_abwarten()
	var ziele: Dictionary = {}
	for paar: Array in karte.folge:
		var ebene: int = paar[0]
		assert_object(ziele.get_or_add(ebene, paar[1])).is_same(paar[1])
	assert_object(ziele[Zeichenliste.EBENE_MEER]).is_same(_knoten(karte, "Meer"))
	assert_object(ziele[Zeichenliste.EBENE_LAND]).is_same(_knoten(karte, "Land"))
	assert_object(ziele[Zeichenliste.EBENE_EIGENE_ROUTEN]).is_same(karte)
	assert_object(ziele[Zeichenliste.EBENE_BESCHRIFTUNG]).is_same(karte)


func test_bewegte_zier_laesst_karte_meer_und_land_ruhen() -> void:
	var karte: Karte = _karte(auto_free(Karte.new()))
	var zier: Array[Node2D] = [Node2D.new(), Node2D.new()]
	karte.zier_ueber_meer().add_child(zier[0])
	karte.zier_ueber_land().add_child(zier[1])
	await _zaehlen(karte)
	_mitzaehlen("Zier", zier[0])
	_mitzaehlen("ZierLand", zier[1])
	var anforderungen: int = karte.zeichen_anforderungen()
	for i: int in 5:
		zier[0].queue_redraw()
		zier[1].queue_redraw()
		await _bild_abwarten()
	assert_dict(_gezeichnet).is_equal({"Karte": 0, "Meer": 0, "Land": 0, "Zier": 5, "ZierLand": 5})
	assert_int(karte.zeichen_anforderungen()).is_equal(anforderungen)


func test_takt_der_ruempfe_zeichnet_meer_und_land_nicht_neu() -> void:
	var karte: Karte = _karte(auto_free(Karte.new()))
	await _zaehlen(karte)
	for i: int in 5:
		karte._process(TAKT_S)
		await _bild_abwarten()
	assert_int(_gezeichnet["Karte"]).is_equal(5)
	assert_int(_gezeichnet["Meer"]).is_equal(0)
	assert_int(_gezeichnet["Land"]).is_equal(0)


func test_neues_bildmass_zeichnet_meer_und_land_neu() -> void:
	var karte: Karte = _karte(auto_free(Karte.new()))
	await _zaehlen(karte)
	karte.size = Vector2(320, 568)
	# Mehrere Bilder: Bis zum Ende der Platzwahl zeigt die Karte das alte Bild.
	for i: int in 5:
		karte._process(BILD_S)
	await _bild_abwarten()
	assert_int(_gezeichnet["Meer"]).is_greater(0)
	assert_int(_gezeichnet["Land"]).is_greater(0)


func test_lauf_faerbt_das_meer_neu() -> void:
	var karte: Karte = _karte(auto_free(Karte.new()))
	await _zaehlen(karte)
	karte.lauf(true)
	karte._process(BILD_S)
	await _bild_abwarten()
	assert_int(_gezeichnet["Meer"]).is_greater(0)
