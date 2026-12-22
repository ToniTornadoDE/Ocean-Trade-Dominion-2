## Bahnen der Karte (Story karte/021; Prognose AC-44/AC-45, Nachweis AC-61/AC-62): Muster, Stärke und Lage der
## Prognose-Strichelung, Sprung ohne Tween, keine Töne, Nachweislinie mit Kerbe am Platz der Strichelung, „nicht ermittelt“
## ohne Strich und Kerbe.
extends GdUnitTestSuite

const SPIELER: int = 1
const HEIM: int = 3
const LINIE: int = 10
const T_Z: int = 1000

var _w: KarteWerte


func before_test() -> void:
	_w = KarteFakes.werte()


func test_staerke_und_muster_je_stufe() -> void:
	assert_array([EbeneBahnen.staerke(1, _w), EbeneBahnen.staerke(-2, _w), EbeneBahnen.staerke(3, _w)]).is_equal([1.5, 2.0, 3.0])
	assert_float(EbeneBahnen.staerke(0, _w)).is_equal(0.0)
	assert_array(Array(EbeneBahnen.muster(2, _w))).is_equal([6.0, 4.0])
	assert_array(Array(EbeneBahnen.muster(-1, _w))).is_equal([6.0, 2.0, 2.0, 2.0])
	assert_int(EbeneBahnen.muster(0, _w).size()).is_equal(0)


# Teilung entlang der Bogenlänge, auch über einen Knick der Polylinie.
func test_striche_plus_und_minus_nach_bogenlaenge() -> void:
	var gerade: PackedVector2Array = PackedVector2Array([Vector2(0, 0), Vector2(15, 0), Vector2(15, 15)])
	var plus: Array[PackedVector2Array] = EbeneBahnen.striche(gerade, EbeneBahnen.muster(1, _w))
	assert_array(plus.map(func(s: PackedVector2Array) -> float: return snappedf(EbeneBahnen.laenge(s), 0.01))) \
			.is_equal([6.0, 6.0, 6.0])
	assert_vector(plus[1][0]).is_equal(Vector2(10, 0))
	assert_vector(plus[1][plus[1].size() - 1]).is_equal(Vector2(15, 1))
	var minus: Array[PackedVector2Array] = EbeneBahnen.striche(PackedVector2Array([Vector2.ZERO, Vector2(30, 0)]),
			EbeneBahnen.muster(-1, _w))
	assert_array(minus.map(func(s: PackedVector2Array) -> Array: return [s[0].x, s[s.size() - 1].x])) \
			.is_equal([[0.0, 6.0], [8.0, 10.0], [12.0, 18.0], [20.0, 22.0], [24.0, 30.0]])
	# Schluss 1: die ganze Linie; Schluss 0,5: Lücken halb so lang.
	assert_int(EbeneBahnen.striche(gerade, EbeneBahnen.muster(1, _w), 1.0).size()).is_equal(1)
	var halb: Array[PackedVector2Array] = EbeneBahnen.striche(PackedVector2Array([Vector2.ZERO, Vector2(20, 0)]),
			EbeneBahnen.muster(1, _w), 0.5)
	assert_float(halb[1][0].x).is_equal_approx(8.0, 0.001)


func test_kerbe_spitze_zeigt_von_der_route_weg_und_mit_kerben_enthaelt_sie() -> void:
	# Bahn links der Route in Laufrichtung +x: „weg von der Route“ ist −y.
	var bahn: PackedVector2Array = PackedVector2Array([Vector2(0, 0), Vector2(100, 0)])
	var ks: PackedFloat32Array = EbeneBahnen.kerben_s(bahn, 2, _w)
	assert_array(Array(ks)).is_equal([42.0, 58.0])
	var spitze: Vector2 = EbeneBahnen.kerbe_spitze(bahn, ks[0], EbeneBahnen.SEITE_AUSSEN, _w)
	assert_vector(spitze).is_equal(Vector2(42, -6))
	var mit: PackedVector2Array = EbeneBahnen.mit_kerben(bahn, ks, EbeneBahnen.SEITE_AUSSEN, _w)
	assert_bool(mit.has(Vector2(42, -6)) and mit.has(Vector2(37, 0)) and mit.has(Vector2(47, 0))).is_true()
	assert_vector(mit[0]).is_equal(Vector2.ZERO)
	assert_vector(mit[mit.size() - 1]).is_equal(Vector2(100, 0))


# Prognose AC-44: +1, +2, −2 bestätigt, +3 gewählt: Stärken 2/3/3/4, Plätze innen nach Eingriffs-ID, gewählte außen,
# Messing; Grundsatz-Bogen am Heimathafen; keine Pfeile (nur Linien in Ebene 6).
func test_ac44_bahnen_im_band_und_grundsatz_bogen() -> void:
	var port: KarteFakes.FakePort = _port()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE})
	port.log_dazu(6, &"schiffszahl_setzen", {"linie": LINIE})
	port.log_dazu(7, &"takt_setzen", {"linie": LINIE})
	port.log_dazu(8, &"grundsatz_setzen", {"fach": "am_kai"})
	port.prognose = _prognose([[5, 1], [6, 2], [7, -2], [8, 2]])
	var karte: Karte = _karte(port)
	karte.prognose_wahl(Karte.WAHL_LINIE, LINIE, 3)
	_bilder(karte)
	var route_y: float = karte.bild().transform.nach_bild(Vector2(100, 150)).y
	var je: Dictionary = _bahnen(karte)
	for q: int in [5, 6, 7, 0]:
		assert_bool(je.has(q)).is_true()
	assert_float(je[5]["strich"]).is_equal(1.5)
	assert_float(je[6]["strich"]).is_equal(2.0)
	assert_float(je[7]["strich"]).is_equal(2.0)
	assert_float(je[0]["strich"]).is_equal(3.0)
	for i: int in 4:
		var q: int = [5, 6, 7, 0][i]
		assert_float(route_y - (je[q]["punkte"][0] as Vector2).y).is_equal_approx(EbeneBahnen.abstand(i, _w), 0.01)
		# Entscheidung 8a: Mitten 4 dp auseinander (5,5 / 9,5 / 13,5 / 17,5 dp von der Routenmitte bei eigene_strich 3).
		assert_float(EbeneBahnen.abstand(i, _w)).is_equal_approx(_w.eigene_strich * 0.5 + 4.0 * float(i + 1), 0.001)
		assert_str((je[q]["farbe"] as Color).to_html(false)).is_equal(_w.messing.to_html(false))
	# Plus gleichmäßig (Striche 6 dp), Minus mit Punkten (2 dp).
	assert_bool(je[7]["laengen"].has(2.0)).is_true()
	assert_bool(je[6]["laengen"].has(2.0)).is_false()
	var kern: Vector2 = karte.bild().transform.nach_bild(Vector2(100, 600))
	for p: Vector2 in je[8]["punkte"]:
		assert_float(p.distance_to(kern)).is_equal_approx(KarteFormeln.R_STAPEL + _w.bogen_luft, 0.01)
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BAHNEN:
			assert_str(e.form).is_equal(Zeichenliste.FORM_LINIE)


# Prognose AC-45: +2 an 4 h, dann −1 an 12 h: Stärke und Muster springen im nächsten Bild ohne Zwischenstand; die Karte
# spielt keine Töne (Audio-Double zählt 0).
func test_ac45_sprung_ohne_tween_und_ohne_ton() -> void:
	var port: KarteFakes.FakePort = _port()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE})
	port.prognose = _prognose([[5, 2]])
	var karte: Karte = _karte(port)
	assert_float(_bahnen(karte)[5]["strich"]).is_equal(2.0)
	port.prognose = _prognose([[5, -1]])
	karte._process(0.016)
	var je: Dictionary = _bahnen(karte)
	assert_float(je[5]["strich"]).is_equal(1.5)
	assert_bool(je[5]["laengen"].has(2.0)).is_true()
	assert_array(karte.find_children("*", "AudioStreamPlayer", true, false)).is_empty()
	assert_array(karte.find_children("*", "AudioStreamPlayer2D", true, false)).is_empty()


# Nachweis AC-61: offen ohne Strich (1 800 s), offen mit Strich +2 (7 200 s), Bereit: knochenweiße Linie mit Kerbe am Platz
# der Strichelung.
func test_ac61_ohne_strich_strichelung_dann_linie_mit_kerbe_am_selben_platz() -> void:
	var port: KarteFakes.FakePort = _port()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE})
	port.nachweis = _fenster(NachweisZustand.Wert.OFFEN, true)
	port.prognose = _prognose([])
	var karte: Karte = _karte(port)
	assert_dict(_bahnen(karte)).is_empty()
	port.prognose = _prognose([[5, 2]])
	karte._process(0.016)
	var strich: Dictionary = _bahnen(karte)[5]
	assert_float(strich["strich"]).is_equal(2.0)
	port.nachweis = _fenster(NachweisZustand.Wert.BEREIT, true)
	karte.ende()
	_bilder(karte)
	var linie: Dictionary = _bahnen(karte)[T_Z]
	assert_str((linie["farbe"] as Color).to_html(false)).is_equal(_w.knochen_1.to_html(false))
	assert_float(linie["strich"]).is_equal(_w.nachweis_strich)
	# Entscheidung 8a: beim Schließen wechselt die Stärke (+2: 2 dp) auf `nachweis_strich` 3 dp, die Höchststärke.
	assert_float(_w.nachweis_strich).is_equal(_w.staerke_gross)
	assert_bool(_bahnen(karte).has(5)).is_false()
	var route_y: float = karte.bild().transform.nach_bild(Vector2(100, 150)).y
	assert_float(route_y - (linie["punkte"][0] as Vector2).y).is_equal_approx(EbeneBahnen.abstand(0, _w), 0.01)
	assert_int(karte.kerben().size()).is_equal(1)
	assert_int(karte.kerben()[0].kennung).is_equal(0)


# Nachweis AC-62: „nicht ermittelt“: weder Strichelung noch Kerbe.
func test_ac62_nicht_ermittelt_ohne_strich_und_kerbe() -> void:
	var port: KarteFakes.FakePort = _port()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE})
	port.prognose = _prognose([[5, 2]])
	port.nachweis = _fenster(NachweisZustand.Wert.GESEHEN, false)
	var karte: Karte = _karte(port)
	assert_dict(_bahnen(karte)).is_empty()
	assert_int(karte.kerben().size()).is_equal(0)


# Nachweis AC-72 (Karten-Teil, Logik Story 008): 21 dp entlang der Bahn neben der Mitte der Kerbe trifft die Kerbe, auch
# über einem Rumpf; 23 dp nicht.
func test_ac72_kerbe_trifft_bei_21_dp_nicht_bei_23() -> void:
	var port: KarteFakes.FakePort = _port()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE})
	port.nachweis = _fenster(NachweisZustand.Wert.GESEHEN, true)
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(70, SPIELER, 1, 2)
	(port.sichten as Dictionary)[Karte.SICHT_SCHIFFE] = schiffe
	var karte: Karte = _karte(port)
	assert_int(karte.kerben().size()).is_equal(1)
	var mitte: Vector2 = karte.kerben()[0].mitte
	var nah: KarteTreffer.Ergebnis = karte.treffer_bewerten(mitte + Vector2(21, 0))
	assert_str(nah.art).is_equal(Karte.TREFFER_KERBE)
	assert_array(Array(nah.kennungen)).is_equal([0])
	assert_str(karte.treffer_bewerten(mitte + Vector2(23, 0)).art).is_not_equal(Karte.TREFFER_KERBE)


func _port() -> KarteFakes.FakePort:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, SPIELER, [1, 2])
	netz.linie_dazu(20, 2, [2, 4])
	var ident: IdentitaetLesesicht = KarteFakes.identitaet("#40D0B0")
	ident.heimathafen = HEIM
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new(),
			Karte.SICHT_IDENTITAET: ident}
	return port


func _karte(port: KarteFakes.FakePort) -> Karte:
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({1: Vector2(100, 150), 2: Vector2(300, 150), HEIM: Vector2(100, 600),
			4: Vector2(300, 600)}))
	_bilder(karte)
	return karte


func _bilder(karte: Karte) -> void:
	karte._process(0.0)
	var n: int = 0
	while (karte.platzwahl_laeuft() or karte.folgen().laeuft()) and n < 80:
		karte._process(0.02)
		n += 1


static func _prognose(striche: Array) -> PrognoseLesesicht:
	var liste: Array[PrognoseLesesicht.Strich] = []
	for s: Array in striche:
		liste.append(PrognoseLesesicht.Strich.neu(int(s[0]), int(s[1]), 2))
	return PrognoseLesesicht.mit_strichen(PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 0), liste)


# Ein Fenster mit einer Zeile `takt_setzen` (Eingriff 5) auf der Linie; offen ohne Ergebnisse und Zeilen.
static func _fenster(zustand: int, ermittelt: bool) -> NachweisLesesicht:
	var s: NachweisLesesicht = NachweisLesesicht.new()
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = T_Z
	f.zustand = zustand
	s.fenster.append(f)
	if zustand == NachweisZustand.Wert.OFFEN:
		return s
	f.ergebnisse_da = true
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = 5
	z.art = &"takt_setzen"
	z.ziel = LINIE
	z.zustand = zustand
	z.hat_bahn = true
	z.ermittelt = ermittelt
	z.abstand_da = ermittelt
	z.sp = 2 if ermittelt else 0
	f.zeilen.append(z)
	return s


# Je Quelle der Ebene 6: Stärke, Farbe, alle Punkte und die Längen der Striche (auf 0,01 gerundet).
func _bahnen(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_BAHNEN:
			continue
		if not aus.has(e.quelle):
			aus[e.quelle] = {"strich": e.strich, "farbe": e.farbe, "punkte": [], "laengen": []}
		(aus[e.quelle]["punkte"] as Array).append_array(Array(e.punkte))
		(aus[e.quelle]["laengen"] as Array).append(snappedf(EbeneBahnen.laenge(e.punkte), 0.01))
	return aus
