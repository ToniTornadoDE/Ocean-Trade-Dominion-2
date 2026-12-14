## Prüft den Zustandsabschnitt `schiffe` (Schiffe Story 008, AC-45 Teil und Fork, TR-schiffe-005):
## Schlüssel, Reihenfolge, Rundlauf, Abweisung, Kopie, Golden-Datei, keine Zufallsziehung.
extends GdUnitTestSuite

const GOLDEN: String = "res://tests/fixtures/schiffe/abschnitt_v1.bin"
const QUELLEN_VERWUERFELT: Array[int] = [8388611, 8388609, 8388610, 16777217]


func _haus() -> SchiffeSystem:
	return SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())


# Fester Zustand: vier Schiffe in verwürfelter Anlegefolge, Posten, Reisezähler, zwei Besitzer-Zähler.
func _befuellen(haus: SchiffeSystem) -> void:
	var z: SchiffeAbschnitt = haus.zustand()
	for q: int in QUELLEN_VERWUERFELT:
		var s: Schiff = Schiff.new(q, q >> 23, &"kuestenfrachter" if q % 2 == 1 else &"hochseefrachter", 3,
				Linie.Richtung.ZURUECK if q == 8388610 else Linie.Richtung.HIN)
		s.linie = 8388609 if q != 8388611 else 0
		s.abschnitt = 2
		s.zustand = SchiffZustand.Wert.AM_KAI if q == 8388609 else SchiffZustand.Wert.UNZUGETEILT
		s.t_start = 1000 + q % 7
		s.t_ankunft = 5_000_000_000 if q == 8388609 else -1
		s.planungsnummer = q % 5
		s.ausscheidend = q == 8388610
		s.reisezaehler = 4294967295 if q == 16777217 else q % 3
		if q == 8388609:
			s.posten.append(Posten.neu(7, 40, 2))
			s.posten.append(Posten.neu(9, 15, 5))
		z.schiff_setzen(s)
	z.zaehler_setzen(2, SchiffeAbschnitt.WartezeitZaehler.neu(900, 1, 1500))
	z.zaehler_setzen(1, SchiffeAbschnitt.WartezeitZaehler.neu(1300, 0, 1400))


func _bytes(haus: SchiffeSystem) -> PackedByteArray:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(w)
	var e: WertbaumKodierer.Ergebnis = w.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _leser(bytes: PackedByteArray) -> AbschnittLeser:
	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(bytes)
	assert_bool(d.ok).is_true()
	return AbschnittLeser.new(d.wert as Array)


func test_schluessel_version_und_schiffe_aufsteigend() -> void:
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	assert_str(String(haus.schluessel())).is_equal("schiffe")
	assert_int(haus.version()).is_equal(1)
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(w)
	var werte: Array = w.werte()
	assert_int(werte[0] as int).is_equal(4)
	var quellen: Array[int] = []
	var pos: int = 1
	for i: int in 4:
		quellen.append(werte[pos] as int)
		pos += 14 + 3 * (werte[pos + 13] as int) + 1
	assert_array(quellen).is_equal([8388609, 8388610, 8388611, 16777217])


func test_rundlauf_ist_bitgleich() -> void:
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	var erste: PackedByteArray = _bytes(haus)
	var kopie: SchiffeSystem = _haus()
	assert_bool(kopie.abschnitt_lesen(_leser(erste), 1)).is_true()
	assert_array(_bytes(kopie)).is_equal(erste)
	var z: SchiffeAbschnitt.WartezeitZaehler = kopie.zustand().zaehler(2)
	assert_int(z.summe).is_equal(900)
	assert_int(z.n).is_equal(1)
	assert_int(z.t).is_equal(1500)
	assert_int(kopie.zustand().schiff(8388609).posten.size()).is_equal(2)


func test_golden_datei() -> void:
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	assert_array(_bytes(haus)).is_equal(FileAccess.get_file_as_bytes(GOLDEN))


func test_unbekannte_version_lehnt_ab_und_laesst_zustand() -> void:
	var quelle: SchiffeSystem = _haus()
	_befuellen(quelle)
	var bytes: PackedByteArray = _bytes(quelle)
	var ziel: SchiffeSystem = _haus()
	_befuellen(ziel)
	assert_bool(ziel.abschnitt_lesen(_leser(bytes), 2)).is_false()
	assert_bool(ziel.abschnitt_lesen(_leser(bytes), 0)).is_false()
	assert_array(_bytes(ziel)).is_equal(bytes)


func test_abgeschnitten_lehnt_ab_und_laesst_zustand() -> void:
	var quelle: SchiffeSystem = _haus()
	_befuellen(quelle)
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	quelle.abschnitt_schreiben(w)
	var vorher: PackedByteArray = _bytes(quelle)
	for schnitt: int in [0, 1, 5, 20, w.werte().size() - 1]:
		var teil: Array = w.werte().slice(0, schnitt)
		var ziel: SchiffeSystem = _haus()
		_befuellen(ziel)
		assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(teil), 1)).is_false()
		assert_array(_bytes(ziel)).is_equal(vorher)


func test_ueberlanger_und_ungeordneter_abschnitt_lehnt_ab() -> void:
	var quelle: SchiffeSystem = _haus()
	_befuellen(quelle)
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	quelle.abschnitt_schreiben(w)
	var lang: Array = w.werte().duplicate()
	lang.append(0)
	assert_bool(_haus().abschnitt_lesen(AbschnittLeser.new(lang), 1)).is_false()
	var falsch: Array = w.werte().duplicate()
	falsch[1] = 16777217 # erste quelle größer als die zweite
	assert_bool(_haus().abschnitt_lesen(AbschnittLeser.new(falsch), 1)).is_false()
	var zustand: Array = w.werte().duplicate()
	zustand[8] = 9 # Zustand des ersten Schiffs außerhalb der sechs Werte
	assert_bool(_haus().abschnitt_lesen(AbschnittLeser.new(zustand), 1)).is_false()


# Abschnittswerte mit einem geänderten Feld des ersten Schiffs (quelle 8388609, zwei Posten).
func _mit_feld(index: int, wert: Variant) -> Array:
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(w)
	var werte: Array = w.werte().duplicate()
	werte[index] = wert
	return werte


func test_felder_wertebereich_lehnt_je_feld_ab() -> void:
	# Index im Abschnitt: 0 ist die Schiffszahl, das erste Schiff beginnt bei 1 (quelle 1, besitzer 2, ...).
	var faelle: Dictionary = {
		"besitzer_fremd": [2, 2],
		"linie_negativ": [4, -1],
		"hafen_negativ": [5, -1],
		"abschnitt_negativ": [7, -1],
		"t_start_unter_keine": [9, -2],
		"t_ankunft_unter_keine": [10, -2],
		"t_abfahrt_unter_keine": [11, -2],
		"planungsnummer_negativ": [12, -1],
		"posten_kennung_negativ": [15, -1],
		"posten_menge_negativ": [16, -1],
		"ausstieg_hafen_negativ": [17, -1],
		"richtung_ausserhalb": [6, 2],
		"zustand_ausserhalb": [8, 6],
		"ausscheidend_zwei": [13, 2],
		"reisezaehler_zu_gross": [21, 4294967296],
	}
	for name: String in faelle:
		var f: Array = faelle[name] as Array
		var werte: Array = _mit_feld(f[0] as int, f[1])
		assert_bool(_haus().abschnitt_lesen(AbschnittLeser.new(werte), 1)).override_failure_message(name).is_false()


func test_keine_werte_bleiben_erlaubt() -> void:
	# t_* = -1 (Linie.KEINE) und linie 0 sind gültig; der Rundlauf bleibt bitgleich.
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	assert_bool(haus.zustand().schiff(8388611).linie == 0).is_true()
	assert_bool(haus.zustand().schiff(8388610).t_ankunft == Linie.KEINE).is_true()
	var bytes: PackedByteArray = _bytes(haus)
	var kopie: SchiffeSystem = _haus()
	assert_bool(kopie.abschnitt_lesen(_leser(bytes), 1)).is_true()


func test_leerer_zustand_rundlauf() -> void:
	var leer: PackedByteArray = _bytes(_haus())
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	assert_bool(haus.abschnitt_lesen(_leser(leer), 1)).is_true()
	assert_int(haus.zustand().schiffe_anzahl()).is_equal(0)
	assert_array(_bytes(haus)).is_equal(leer)


func test_kopie_aendern_laesst_original_bitgleich() -> void:
	var haus: SchiffeSystem = _haus()
	_befuellen(haus)
	var vorher: PackedByteArray = _bytes(haus)
	var kopie: SchiffeSystem = haus.kopieren() as SchiffeSystem
	assert_array(_bytes(kopie)).is_equal(vorher)
	var s: Schiff = kopie.zustand().schiff(8388609)
	s.posten[0].menge_teu = 1
	s.posten.append(Posten.neu(1, 1, 1))
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.reise_vergeben()
	kopie.zustand().schiff_setzen(Schiff.new(8388700, 1))
	kopie.zustand().zaehler(2).summe = 1
	assert_array(_bytes(haus)).is_equal(vorher)
	assert_array(_bytes(kopie)).is_not_equal(vorher)


func test_keine_zufallsziehung_im_system() -> void:
	for datei: String in ["schiffe_abschnitt.gd", "schiffe_system.gd"]:
		for zeile: String in FileAccess.get_file_as_string("res://src/systeme/schiffe/" + datei).split("\n"):
			var code: String = zeile.split("#")[0].to_lower()
			assert_bool(code.contains("zufall") or code.contains("randi") or code.contains("randf")).is_false()
