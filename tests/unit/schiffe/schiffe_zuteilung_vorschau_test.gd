## Prüft die Lesesicht `zuteilung_vorschau` (Schiffe Story 014, GDD AC-47, AC-48, ADR-0005 §3).
## Aufbau: `S1`, `W1`, Linie L über die Häfen 1, 2, 3 (Wendehäfen 1 und 3). Der Vergleich mit dem
## anschließenden Kommando (zweiter Teil von AC-47) liegt im Integrationstest der Story 015.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const KLASSE_H: StringName = &"2"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var sicht: LiniennetzLesesicht
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var naechste_quelle: int = 1000


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	a.sicht = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	return a


func _schiff(a: Aufbau, klasse: StringName, hafen: int, zustand: SchiffZustand.Wert = SchiffZustand.Wert.UNZUGETEILT) -> Schiff:
	var s: Schiff = Schiff.new(a.naechste_quelle, SPIELER, klasse, hafen)
	a.naechste_quelle += 1
	s.zustand = zustand
	if zustand != SchiffZustand.Wert.UNZUGETEILT:
		s.linie = L
	a.haus.zustand().schiff_setzen(s)
	return s


func _bytes(a: Aufbau) -> PackedByteArray:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	a.haus.abschnitt_schreiben(w)
	var k: WertbaumKodierer.Ergebnis = w.kodieren()
	assert_bool(k.ok).is_true()
	return k.bytes


func _lesen(a: Aufbau, soll: int) -> ZuteilungVorschau:
	return ZuteilungVorschau.lesen(a.haus.zustand(), SchiffeFixture.welt_leser(), SchiffeFixture.regeldaten(),
			a.sicht, L, soll, T)


# AC-47: 2 Schiffe, früheste Ankunft T + 9000 (K von Hafen 6: 60 sm · 150), tausendmal gleich, ohne Wirkung.
func test_ac47_zwei_schiffe_fruehste_ankunft_t_plus_9000_ohne_wirkung() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 6)
	_schiff(a, KLASSE_K, 4)
	var vorher: PackedByteArray = _bytes(a)
	for i: int in 1000:
		var v: ZuteilungVorschau = _lesen(a, 2)
		assert_int(v.betroffene).is_equal(2)
		assert_int(v.fruehste_ankunft).is_equal(T + 9000)
	assert_array(_bytes(a)).is_equal(vorher)


# AC-48: Senken von 3 auf 1 trifft 2 Schiffe; es gibt keine Ankunft.
func test_ac48_senken_zwei_betroffene_ohne_ankunft() -> void:
	var a: Aufbau = _bauen()
	for i: int in 3:
		_schiff(a, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	var vorher: PackedByteArray = _bytes(a)
	var v: ZuteilungVorschau = _lesen(a, 1)
	assert_int(v.betroffene).is_equal(2)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)
	assert_array(_bytes(a)).is_equal(vorher)


func test_gleiche_zahl_trifft_nichts() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 6, SchiffZustand.Wert.FAEHRT)
	var v: ZuteilungVorschau = _lesen(a, 1)
	assert_int(v.betroffene).is_equal(0)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)


# Ein Schiff am Wendehafen hat keine Reise: es zählt, liefert aber keine Ankunft.
func test_schiff_am_wendehafen_zaehlt_ohne_ankunft() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 1)
	var v: ZuteilungVorschau = _lesen(a, 1)
	assert_int(v.betroffene).is_equal(1)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)


# Ein ausscheidendes Schiff der Linie wird zurückgeholt: betroffen, ohne Reise.
func test_ausscheidendes_schiff_zaehlt_ohne_ankunft() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	s.ausscheidend = true
	var v: ZuteilungVorschau = _lesen(a, 1)
	assert_int(v.betroffene).is_equal(1)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)


func test_unbekannte_linie_ist_leer() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 6)
	var v: ZuteilungVorschau = ZuteilungVorschau.lesen(a.haus.zustand(), SchiffeFixture.welt_leser(),
			SchiffeFixture.regeldaten(), a.sicht, 999, 1, T)
	assert_int(v.betroffene).is_equal(0)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)


# Ohne Distanz ist die Überführung unmöglich: das Kommando würde das Schiff nicht zuteilen.
func test_schiff_ohne_distanz_ist_nicht_betroffen() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 77)
	var v: ZuteilungVorschau = _lesen(a, 1)
	assert_int(v.betroffene).is_equal(0)
	assert_int(v.fruehste_ankunft).is_equal(ZuteilungVorschau.KEINE)
