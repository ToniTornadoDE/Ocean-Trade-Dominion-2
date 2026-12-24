## Dunkle Kontur um alle Kartentexte (Karte Regel 24, AC-62; Story karte/038): Kontrast jedes Texts gegen seine Kontur über
## jedem Grund, Breite der Kontur und unveränderte Größe und Lage.
extends GdUnitTestSuite

const KONTRAST_MIN: float = 4.5
const LAGEN: Dictionary = {1: Vector2(120, 250), 2: Vector2(260, 600), 3: Vector2(320, 200)}

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


func _linear(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)


func _leuchtdichte(c: Color) -> float:
	return 0.2126 * _linear(c.r) + 0.7152 * _linear(c.g) + 0.0722 * _linear(c.b)


func _kontrast(a: Color, b: Color) -> float:
	var x: float = _leuchtdichte(a)
	var y: float = _leuchtdichte(b)
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)


# [param oben] mit seiner Deckkraft über dem deckenden [param grund].
func _ueber(oben: Color, grund: Color) -> Color:
	return Color(grund.lerp(Color(oben, 1.0), oben.a), 1.0)


# Meer, Land, Brandung mit 34 % und beide Flächen unter einer Wolke mit 12 % (reines Weiß als hellster Fall).
func _gruende() -> Dictionary[String, Color]:
	var brandung: Color = _ueber(Color(_w.kueste, 0.34), _w.petrol)
	var aus: Dictionary[String, Color] = {"Meer": _w.petrol, "Land": _w.petrol_hoch, "Brandung": brandung}
	for name: String in aus.keys():
		aus[name + " unter Wolke"] = _ueber(Color(1.0, 1.0, 1.0, 0.12), aus[name])
	return aus


# Karte mit Namen, Zahl der Frachtpunkte, Ziffer einer stehenden Gruppe und Ziffern der Hafenwahl.
func _karte(werte: KarteWerte) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, 1, [1, 2])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for q: int in 5:
		schiffe.fahrend_dazu(q + 1, 1, 1, 2)
		schiffe.liste.back().linie = 10
		schiffe.liste.back().zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	fracht.je_ziel = {1: {2: 900}}
	fracht.wege = {Vector2i(1, 2): true}
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe, Karte.SICHT_FRACHT: fracht}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return true,
			KarteSeams.new(), KarteHostPort.new(), werte)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(LAGEN.keys()), func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "Hafen %d" % h, 1))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	add_child(karte)
	karte.set_process(false)
	karte.hafenwahl(PackedInt64Array([1, 2]))
	for i: int in 8:
		karte._process(0.05)
	return karte


func _texte(karte: Karte) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_TEXT:
			aus.append(e)
	return aus


# AC-62: Jeder Text hat gegen seine Kontur mindestens 4,5:1, über jedem Grund.
func test_ac62_kontrast_gegen_die_kontur() -> void:
	var texte: Array[Zeichenliste.Eintrag] = _texte(_karte(_w))
	var inhalte: Array = texte.map(func(e: Zeichenliste.Eintrag) -> String: return e.text)
	assert_array(inhalte).contains(["Hafen 1", "Hafen 2", "Hafen 3", "900", "5", "1", "2"])
	var gruende: Dictionary[String, Color] = _gruende()
	for e: Zeichenliste.Eintrag in texte:
		for name: String in gruende:
			var kontur: Color = _ueber(Karte.textkontur_farbe(1.0, _w), gruende[name])
			assert_float(_kontrast(e.farbe, kontur)).override_failure_message("%s über %s: %.2f" % [e.text, name,
					_kontrast(e.farbe, kontur)]).is_greater_equal(KONTRAST_MIN)


# Regel 24: Petrol-Grund mit 85 % Deckkraft; ein Text mit eigener Deckkraft (Einblenden) nimmt seine Kontur mit.
func test_farbe_der_kontur() -> void:
	assert_that(Karte.textkontur_farbe(1.0, _w)).is_equal(Color(_w.petrol, 0.85))
	assert_float(Karte.textkontur_farbe(0.5, _w).a).is_equal_approx(0.425, 0.001)
	assert_float(Karte.textkontur_farbe(0.0, _w).a).is_equal(0.0)


# Regel 24: Die Kontur ragt an jeder Seite 1,5 dp über das Zeichen (gemessen am gerasterten Zeichen, das auf ganze Pixel
# rundet).
func test_breite_der_kontur() -> void:
	assert_float(_w.text_kontur).is_equal(1.5)
	var schrift: Font = ThemeDB.fallback_font
	var ts: TextServer = TextServerManager.get_primary_interface()
	var rid: RID = schrift.get_rids()[0]
	# Große Schrift, damit das Runden auf ganze Pixel nicht zählt.
	var groesse: int = 64
	var zeichen: int = ts.font_get_glyph_index(rid, groesse, "H".unicode_at(0), 0)
	var masse: Array[Vector2] = []
	for kontur: int in [0, Karte.textkontur_groesse(_w)]:
		ts.font_render_glyph(rid, Vector2i(groesse, kontur), zeichen)
		masse.append(ts.font_get_glyph_size(rid, Vector2i(groesse, kontur), zeichen))
	assert_float((masse[1].x - masse[0].x) * 0.5).is_equal_approx(_w.text_kontur, 0.5)
	assert_float((masse[1].y - masse[0].y) * 0.5).is_equal_approx(_w.text_kontur, 0.5)


# Größe und Lage: Texte, ihre Rechtecke und die Platzwahl sind mit und ohne Kontur gleich.
func test_groesse_lage_und_platzwahl_bleiben() -> void:
	var ohne_kontur: KarteWerte = KarteFakes.werte()
	ohne_kontur.text_kontur = 0.0
	var mit: Karte = _karte(_w)
	var ohne: Karte = _karte(ohne_kontur)
	var a: Array[Zeichenliste.Eintrag] = _texte(mit)
	var b: Array[Zeichenliste.Eintrag] = _texte(ohne)
	assert_int(a.size()).is_equal(b.size())
	var schrift: Font = ThemeDB.fallback_font
	for i: int in a.size():
		assert_array([a[i].text, a[i].punkte, a[i].groesse, a[i].farbe]).is_equal([b[i].text, b[i].punkte, b[i].groesse, b[i].farbe])
		assert_that(mit._eintrag_rechteck(a[i], schrift)).is_equal(ohne._eintrag_rechteck(b[i], schrift))
	for h: int in LAGEN:
		assert_array(mit.platzwahl().ergebnisse[h].plaetze).is_equal(ohne.platzwahl().ergebnisse[h].plaetze)
