## Container und stehender Kran am Kai (Karte Regeln 17 und 19, AC-52 und Teil von AC-48; Story karte/027): Zahl der Kisten,
## nur in der Nahsicht an Häfen eigener Linien, Platz nach allen Zeichen, keine Spur in Zeichenliste, Platzwahl und Treffern.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const TOL: float = 0.01
const BILD_S: float = 0.05
const LAGEN: Dictionary = {1: Vector2(120, 250), 2: Vector2(260, 600), 3: Vector2(320, 200)}

var _w: KarteWerte = null
var _fracht: KarteFakes.FakeFracht = null
var _gezeichnet: Dictionary[String, int] = {}


func before_test() -> void:
	_w = KarteFakes.werte()
	_gezeichnet = {}
	_fracht = KarteFakes.FakeFracht.new()
	_fracht.wege = {Vector2i(1, 2): true}


# Karte mit eigener Linie 1–2 und fremder Linie 2–3; steht in der Nahsicht, wenn [param nah].
func _karte(nah: bool = true, werte: KarteWerte = _w, mit_fracht: bool = true, reduziert: bool = true) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	netz.linie_dazu(20, KI, [2, 3])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	if mit_fracht:
		port.sichten[Karte.SICHT_FRACHT] = _fracht
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return reduziert,
			KarteSeams.new(), KarteHostPort.new(), werte)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	add_child(karte)
	karte.set_process(false)
	_bilder(karte, 5)
	if nah:
		karte.nah()
		_bilder(karte, 10)
	return karte


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		karte._process(BILD_S)


func _kai(karte: Karte, hafen: int) -> KarteKaiZier.Kai:
	for k: KarteKaiZier.Kai in karte.kai_zier():
		if k.hafen == hafen:
			return k
	return null


func _bild_abwarten() -> void:
	await await_idle_frame()
	await await_idle_frame()


# AC-52: 0, 29, 30, 120, 480 und 900 TEU mit Weg ergeben 0, 0, 1, 4, 16 und 16 Kisten.
func test_ac52_zahl_der_kisten() -> void:
	var karte: Karte = _karte()
	for satz: Array in [[0, 0], [29, 0], [30, 1], [120, 4], [480, 16], [900, 16]]:
		assert_int(KarteKaiZier.kisten(int(satz[0]), _w)).is_equal(satz[1])
		_fracht.je_ziel = {1: {2: satz[0]}}
		_bilder(karte, 1)
		assert_int(_kai(karte, 1).kisten).override_failure_message("%d TEU" % satz[0]).is_equal(satz[1])


# AC-52: TEU ohne Weg zählen nicht, auch nicht neben solchen mit Weg.
func test_ac52_ohne_weg_keine_kiste() -> void:
	var karte: Karte = _karte()
	_fracht.je_ziel = {1: {3: 120}}
	_bilder(karte, 1)
	assert_int(_kai(karte, 1).kisten).is_equal(0)
	_fracht.je_ziel = {1: {3: 120, 2: 60}}
	_bilder(karte, 1)
	assert_int(_kai(karte, 1).kisten).is_equal(2)


# AC-52: in der Übersicht nichts, in der Nahsicht nur an Häfen einer eigenen Linie, im Lauf nichts.
func test_ac52_nur_nahsicht_und_eigene_linie() -> void:
	_fracht.je_ziel = {1: {2: 300}, 3: {2: 300}}
	_fracht.wege[Vector2i(3, 2)] = true
	var karte: Karte = _karte(false)
	assert_array(karte.kai_zier()).is_empty()
	karte.nah()
	_bilder(karte, 10)
	assert_object(_kai(karte, 1)).is_not_null()
	assert_object(_kai(karte, 2)).is_not_null()
	assert_object(_kai(karte, 3)).is_null()
	karte.welt()
	_bilder(karte, 10)
	assert_array(karte.kai_zier()).is_empty()
	karte.nah()
	_bilder(karte, 10)
	karte.lauf(true)
	_bilder(karte, 1)
	assert_array(karte.kai_zier()).is_empty()


# Fehlt die Lesesicht der Fracht, steht nur der Kran.
func test_ohne_lesesicht_keine_kisten() -> void:
	var karte: Karte = _karte(true, _w, false)
	assert_int(_kai(karte, 1).kisten).is_equal(0)


# Platz: immer mit der Ausdehnung von 16 Kisten, darum derselbe Ort bei jeder Menge; frei von allen Plätzen, vom
# Reede-Feld, vom Ringstapel und von den Routen.
func test_platz_ist_frei_und_haengt_nicht_an_der_menge() -> void:
	var karte: Karte = _karte()
	var leer: Vector2 = _kai(karte, 1).mitte
	_fracht.je_ziel = {1: {2: 900}}
	_bilder(karte, 1)
	var k: KarteKaiZier.Kai = _kai(karte, 1)
	assert_vector(k.mitte).is_equal(leer)
	var mass: Vector2 = KarteKaiZier.ausdehnung(_w)
	var feld: Rect2 = Rect2(k.mitte - mass * 0.5, mass)
	for e: PlatzwahlHafen.Eingabe in karte.platzwahl_eingaben():
		var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[e.kennung]
		for r: Rect2 in erg.plaetze:
			assert_bool(feld.intersects(Rect2(r.position + e.ort, r.size))).is_false()
		if erg.reede_sektor >= 0:
			assert_bool(feld.intersects(PlatzwahlHafen.reede_feld(e.ort, erg.reede_sektor, _w))).is_false()
	var kern: Vector2 = karte.bild().transform.nach_bild(LAGEN[1])
	assert_float(KarteKielwasser.Sperre.eckig(feld).abstand(kern, kern)).is_greater_equal(KarteFormeln.R_STAPEL)
	assert_float(KarteKielwasser.Sperre.eckig(feld).abstand(kern, karte.bild().transform.nach_bild(LAGEN[2]))).is_greater(2.0)


# Die Suche gleicht in jeder Aufteilung dem Lauf am Stück.
func test_suche_in_schritten_gleicht_dem_lauf_am_stueck() -> void:
	var karte: Karte = _karte()
	var folge: Array[PlatzwahlHafen.Eingabe] = Platzwahl.reihenfolge(karte.platzwahl_eingaben())
	var p: Platzwahl = Platzwahl.lauf(folge, _w)
	var ganz: KarteKaiZier.Suche = KarteKaiZier.Suche.starten(p, folge, _w)
	ganz.schritt(_w, 1, func() -> int: return 0)
	assert_bool(ganz.fertig()).is_true()
	assert_int(ganz.plaetze.size()).is_equal(2)
	var uhr: Array[int] = [0]
	var geteilt: KarteKaiZier.Suche = KarteKaiZier.Suche.starten(p, folge, _w)
	var schritte: int = 0
	while not geteilt.fertig():
		geteilt.schritt(_w, 1, func() -> int:
			uhr[0] += 10
			return uhr[0])
		schritte += 1
	assert_int(schritte).is_equal(2)
	assert_dict(geteilt.plaetze).is_equal(ganz.plaetze)


# Alle Formen bleiben im Feld, bei jeder Zahl und auf beiden Seiten des Hafens.
func test_formen_bleiben_in_der_ausdehnung() -> void:
	var halb: Vector2 = KarteKaiZier.ausdehnung(_w) * 0.5 + Vector2.ONE * TOL
	for seite: float in [-1.0, 1.0]:
		for n: int in [0, 1, 16]:
			var k: KarteKaiZier.Kai = KarteKaiZier.Kai.new()
			k.kisten = n
			k.seite = seite
			var g: KarteZierNetz = KarteKaiZier.netz([k] as Array[KarteKaiZier.Kai], Color.RED, 1.0, _w)
			assert_bool(g.leer()).is_false()
			for p: Vector2 in g.punkte:
				assert_float(absf(p.x)).is_less_equal(halb.x)
				assert_float(absf(p.y)).is_less_equal(halb.y)
			assert_int(g.farben.count(Color(Color.RED, 0.7))).is_equal(4 * ceili(float(n) / 2.0))


# Kein Platz (Ausdehnung größer als das Feld): Kran und Kisten entfallen zusammen.
func test_kein_platz_dann_entfallen_beide() -> void:
	_fracht.je_ziel = {1: {2: 900}}
	assert_array(_karte(true, _ohne_platz()).kai_zier()).is_empty()


func _ohne_platz() -> KarteWerte:
	var w: KarteWerte = KarteFakes.werte()
	w.kran_h = 5000.0
	return w


# Teil von AC-48: Platzwahl, Zeichenliste und Treffer an 50 Punkten sind mit und ohne Kai-Zier gleich.
func test_ac48_nichts_anderes_aendert_sich() -> void:
	_fracht.je_ziel = {1: {2: 900}, 2: {1: 300}}
	var mit: Karte = _karte()
	var ohne: Karte = _karte(true, _ohne_platz())
	assert_int(mit.kai_zier().size()).is_equal(2)
	var a: Array[Zeichenliste.Eintrag] = mit.bild().zeichenliste.eintraege()
	var b: Array[Zeichenliste.Eintrag] = ohne.bild().zeichenliste.eintraege()
	assert_int(a.size()).is_equal(b.size())
	for i: int in a.size():
		assert_array([a[i].ebene, a[i].quelle, a[i].form, a[i].punkte, a[i].farbe, a[i].text]) \
				.is_equal([b[i].ebene, b[i].quelle, b[i].form, b[i].punkte, b[i].farbe, b[i].text])
	for h: int in LAGEN:
		var x: PlatzwahlHafen.Ergebnis = mit.platzwahl().ergebnisse[h]
		var y: PlatzwahlHafen.Ergebnis = ohne.platzwahl().ergebnisse[h]
		assert_array([x.name_versatz, x.fracht_sektor, x.fracht_radius, x.marke_sektor, x.reede_sektor, x.stufe, x.plaetze]) \
				.is_equal([y.name_versatz, y.fracht_sektor, y.fracht_radius, y.marke_sektor, y.reede_sektor, y.stufe, y.plaetze])
	var punkte: Array[Vector2] = [_kai(mit, 1).mitte, _kai(mit, 2).mitte]
	for i: int in 48:
		punkte.append(Vector2(float(i % 6) * 65.0 + 20.0, float(i / 6) * 95.0 + 60.0))
	for p: Vector2 in punkte:
		var t: KarteTreffer.Ergebnis = mit.treffer_bewerten(p)
		var u: KarteTreffer.Ergebnis = ohne.treffer_bewerten(p)
		assert_str(String(t.art)).is_equal(String(u.art))
		assert_array(t.kennungen).is_equal(u.kennungen)


# Neuzeichnung nur, wenn sich Zahl oder Platz ändern: 30 TEU mehr sind eine Kiste mehr, 10 TEU mehr ändern nichts. Die Karte
# zeichnet dafür nicht neu (kein neuer Frachtpunkt).
func test_neuzeichnung_nur_bei_neuer_zahl() -> void:
	_fracht.je_ziel = {1: {2: 130}}
	var karte: Karte = _karte()
	await _bild_abwarten()
	var knoten: CanvasItem = karte.zier_ueber_land().get_node("KaiZier") as CanvasItem
	_gezeichnet = {"Karte": 0, "Kai": 0}
	karte.draw.connect(func() -> void: _gezeichnet["Karte"] += 1)
	knoten.draw.connect(func() -> void: _gezeichnet["Kai"] += 1)
	for satz: Array in [[130, 0], [140, 0], [160, 1], [160, 1]]:
		_fracht.je_ziel = {1: {2: satz[0]}}
		_bilder(karte, 3)
		await _bild_abwarten()
		assert_dict(_gezeichnet).is_equal({"Karte": 0, "Kai": satz[1]})


# Regel 17: Unter einer Abdeckung fällt die Deckkraft auf 30 %; reduzierte Bewegung ändert nichts, beides steht ohnehin.
func test_abdeckung_und_reduzierte_bewegung() -> void:
	_fracht.je_ziel = {1: {2: 300}}
	var bewegt: Karte = _karte(true, _w, true, false)
	assert_int(_kai(bewegt, 1).kisten).is_equal(10)
	var karte: Karte = _karte()
	assert_vector(_kai(karte, 1).mitte).is_equal(_kai(bewegt, 1).mitte)
	await _bild_abwarten()
	var knoten: CanvasItem = karte.zier_ueber_land().get_node("KaiZier") as CanvasItem
	_gezeichnet = {"Kai": 0}
	knoten.draw.connect(func() -> void: _gezeichnet["Kai"] += 1)
	karte.hafenauswahl(1)
	_bilder(karte, 3)
	await _bild_abwarten()
	assert_float(karte.zier_deckkraft()).is_equal_approx(0.3, TOL)
	assert_int(_gezeichnet["Kai"]).is_equal(1)
	assert_int(_kai(karte, 1).kisten).is_equal(10)
