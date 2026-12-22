## Engpass-Marke der Karte (Stories karte/025 und 026; Engpass AC-33 bis AC-36, Logik-Teil): Form, Platz der Platzwahl, nur
## die Engpassliste des Spielers, keine neue Marke im Besuch, Ausblenden, Einsetzen mit Deckkraft und Größe, keine Marke im Lauf.
extends GdUnitTestSuite

const SPIELER: int = 1
const LAGEN: Dictionary = {1: Vector2(100, 150), 2: Vector2(300, 150), 3: Vector2(100, 450), 4: Vector2(300, 450),
		5: Vector2(200, 650)}

var _w: KarteWerte
var _reduziert: bool = true
var _ms: int = 0


func before_test() -> void:
	_w = KarteFakes.werte()
	_reduziert = true
	_ms = 0


func test_umriss_rhombus_16_dp_mit_kerbe_an_der_abgewandten_spitze() -> void:
	var u: PackedVector2Array = EbeneEngpass.umriss(Vector2(50, 50), Vector2.RIGHT, 16.0, 4.0)
	assert_int(u.size()).is_equal(7)
	assert_vector(u[0]).is_equal(Vector2(42, 50))
	assert_vector(u[u.size() - 1]).is_equal(u[0])
	assert_float(u[1].distance_to(u[5])).is_equal_approx(16.0, 0.001)
	# Einschnitt: der innerste Punkt der fernen Spitze liegt 4 dp vor ihr (58 − 4).
	assert_vector(u[3]).is_equal(Vector2(54, 50))


# Engpass AC-33 (Logik-Teil): genau eine Marke in Zinnober mit 2-dp-Rand im Sektor der Platzwahl, Abstand `platz_abstand`.
func test_marke_im_sektor_der_platzwahl() -> void:
	var karte: Karte = _karte({SPIELER: [1]})
	var marken: Array = _marken(karte)
	assert_int(marken.size()).is_equal(1)
	var e: Zeichenliste.Eintrag = marken[0]
	assert_int(e.quelle).is_equal(1)
	assert_str(e.farbe.to_html(false)).is_equal(_w.zinnober.to_html(false))
	assert_float(e.strich).is_equal(_w.marke_rand)
	var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[1]
	assert_int(erg.marke_sektor).is_greater_equal(0)
	var kern: Vector2 = karte.bild().transform.nach_bild(LAGEN[1] as Vector2)
	var mitte: Vector2 = (e.punkte[1] + e.punkte[5]) * 0.5
	assert_vector(mitte).is_equal_approx(kern + erg.marke_richtung * erg.marke_abstand,
			Vector2(0.01, 0.01))


# Engpass AC-35 (Logik-Teil): nur die Liste des Spielers (höchstens drei), fremder Stau ohne Marke.
func test_nur_drei_der_liste_und_kein_fremder_stau() -> void:
	var karte: Karte = _karte({SPIELER: [4, 2, 3, 1], 2: [5]})
	assert_array(Array(karte.marken())).is_equal([2, 3, 4])
	assert_array(_marken(karte).map(func(e: Zeichenliste.Eintrag) -> int: return e.quelle)).is_equal([2, 3, 4])


# Engpass AC-36: ein neuer Engpass im Besuch bekommt keine Marke; nach `ende()` von 16 setzt sie ein.
func test_neuer_engpass_im_besuch_erst_nach_ende() -> void:
	var sicht: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	sicht.je_besitzer = {SPIELER: [1]}
	var karte: Karte = _karte_mit(sicht)
	sicht.je_besitzer = {SPIELER: [1, 2]}
	_bilder(karte)
	assert_array(Array(karte.marken())).is_equal([1])
	karte.ende()
	_bilder(karte)
	assert_array(Array(karte.marken())).is_equal([1, 2])


# Engpass AC-36: ein endender Engpass blendet in 200 ms aus; bei reduzierter Bewegung sofort.
func test_endender_engpass_blendet_in_200_ms_aus() -> void:
	_reduziert = false
	var sicht: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	sicht.je_besitzer = {SPIELER: [1]}
	var karte: Karte = _karte_mit(sicht)
	sicht.je_besitzer = {SPIELER: []}
	karte._process(0.0)
	_ms += 100
	karte._process(0.1)
	var a: float = (_marken(karte)[0] as Zeichenliste.Eintrag).farbe.a
	assert_float(a).is_between(0.3, 0.7)
	_ms += 120
	karte._process(0.12)
	_bilder(karte)
	assert_array(_marken(karte)).is_empty()
	_reduziert = true
	sicht.je_besitzer = {SPIELER: [2]}
	karte.ende()
	_bilder(karte)
	sicht.je_besitzer = {SPIELER: []}
	karte._process(0.0)
	assert_array(Array(karte.marken())).is_empty()


# Engpass AC-36: nach `ende()` setzen die Marken mit Deckkraft 0 → 1 und Größe 70 → 100 % ohne Überschwingen ein.
func test_einsetzen_deckkraft_und_groesse_ohne_ueberschwingen() -> void:
	_reduziert = false
	var karte: Karte = _karte({SPIELER: [1]})
	karte.ende()
	karte._process(0.0)
	var e: Zeichenliste.Eintrag = _marken(karte)[0]
	assert_float(e.farbe.a).is_less(0.05)
	assert_float(e.punkte[1].distance_to(e.punkte[5])).is_equal_approx(_w.marke_mass * _w.marke_start, 0.2)
	var groessen: Array[float] = []
	for i: int in 15:
		karte._process(0.02)
		e = _marken(karte)[0]
		groessen.append(e.punkte[1].distance_to(e.punkte[5]))
	for g: float in groessen:
		assert_float(g).is_less_equal(_w.marke_mass + 0.001)
	assert_float(e.farbe.a).is_equal(1.0)
	assert_float(groessen.back()).is_equal_approx(_w.marke_mass, 0.001)


# Engpass AC-36 / KN AC-25: im Lauf keine Marke.
func test_im_lauf_keine_marke() -> void:
	var karte: Karte = _karte({SPIELER: [1]})
	karte.lauf(true)
	_bilder(karte)
	assert_array(_marken(karte)).is_empty()


func _karte(je: Dictionary) -> Karte:
	var sicht: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	sicht.je_besitzer = je
	return _karte_mit(sicht)


func _karte_mit(sicht: KarteFakes.FakeEngpass) -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	netz.linie_dazu(20, 2, [4, 5])
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new(),
			Karte.SICHT_ENGPASS: sicht}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), KarteHostPort.new(), _w)
	karte.zeit_quelle_setzen(func() -> int: return _ms)
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
	_bilder(karte)
	return karte


func _bilder(karte: Karte) -> void:
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1


func _marken(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_ENGPASS:
			aus.append(e)
	return aus


# Engpass AC-37: Marke mindestens 4 dp vom Ringstapel und von jeder Route, auch am Knoten mit 12 Linien (jeder Sektor hat
# eine Route), und 12 dp vom Bildrand.
func test_ac37_abstaende_zu_ring_route_und_bildrand_am_knoten() -> void:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.ort = Vector2(195, 400)
	e.rand = Rect2(0, 0, 390, 844)
	e.engpass = true
	e.eigene_routen = PackedVector2Array([Vector2.from_angle(deg_to_rad(8.0))])
	for i: int in 11:
		e.fremde_routen.append(Vector2.from_angle(deg_to_rad(30.0 * float(i + 1) + 8.0)))
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	var mitte: Vector2 = e.ort + erg.marke_richtung * erg.marke_abstand
	var halb: float = _w.marke_mass * 0.5 + _w.marke_rand * 0.5
	assert_float(erg.marke_abstand - halb - KarteFormeln.R_STAPEL).is_greater_equal(_w.marke_luft)
	var alle: PackedVector2Array = e.eigene_routen.duplicate()
	alle.append_array(e.fremde_routen)
	assert_float(PlatzwahlHafen.marke_routen_luft(e.ort, mitte, alle, _w)).is_greater_equal(_w.marke_luft)


func test_ac37_bildrand_12_dp() -> void:
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.ort = Vector2(20, 400)
	e.rand = Rect2(0, 0, 390, 844)
	e.engpass = true
	e.eigene_routen = PackedVector2Array([Vector2.RIGHT])
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, _w)
	var mitte: Vector2 = e.ort + erg.marke_richtung * erg.marke_abstand
	assert_float(mitte.x - _w.marke_mass * 0.5).is_greater_equal(_w.platz_rand)
