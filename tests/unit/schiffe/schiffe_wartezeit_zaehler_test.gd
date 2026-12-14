## Prüft den Zähler `wartezeit_kai_s` (Schiffe Story 009, AC-63, Regel 20, TR-schiffe-005).
extends GdUnitTestSuite

const T: int = 5000


func _abschnitt() -> SchiffeAbschnitt:
	return SchiffeAbschnitt.new()


func _pruefsumme(a: SchiffeAbschnitt) -> PackedByteArray:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	a.schreiben(w)
	var e: WertbaumKodierer.Ergebnis = w.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func test_ac63_beispiel_1300_und_fremder_besitzer() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	assert_bool(WartezeitZaehler.eintritt(a, 1, T)).is_true()
	assert_bool(WartezeitZaehler.eintritt(a, 1, T + 100)).is_true()
	assert_bool(WartezeitZaehler.austritt(a, 1, T + 400)).is_true()
	var vorher: int = WartezeitZaehler.wartezeit_kai_s(a, 1, T + 1000)
	assert_int(vorher).is_equal(1300)
	assert_bool(WartezeitZaehler.eintritt(a, 2, T + 500)).is_true()
	assert_int(WartezeitZaehler.wartezeit_kai_s(a, 1, T + 1000)).is_equal(1300)
	assert_int(WartezeitZaehler.wartezeit_kai_s(a, 2, T + 1000)).is_equal(500)
	assert_int(WartezeitZaehler.wartezeit_kai_s(a, 3, T + 1000)).is_equal(0)


func test_lesen_aendert_nichts() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	WartezeitZaehler.eintritt(a, 1, T)
	var bytes: PackedByteArray = _pruefsumme(a)
	WartezeitZaehler.wartezeit_kai_s(a, 1, T + 77)
	assert_array(_pruefsumme(a)).is_equal(bytes)
	var z: WartezeitZaehler = a.zaehler(1)
	assert_int(z.summe).is_equal(0)
	assert_int(z.n).is_equal(1)
	assert_int(z.t).is_equal(T)


func test_abschnitt_enthaelt_drei_werte_und_summe_aendert_sich() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	var sichten: Array[PackedByteArray] = []
	WartezeitZaehler.eintritt(a, 1, T)
	sichten.append(_pruefsumme(a))
	WartezeitZaehler.eintritt(a, 1, T + 100)
	sichten.append(_pruefsumme(a))
	WartezeitZaehler.austritt(a, 1, T + 400)
	sichten.append(_pruefsumme(a))
	assert_bool(sichten[0] != sichten[1]).is_true()
	assert_bool(sichten[1] != sichten[2]).is_true()
	assert_bool(sichten[0] != sichten[2]).is_true()
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	a.schreiben(w)
	var werte: Array = w.werte()
	# 0 Schiffe, 1 Besitzer, dann besitzer, wz_summe, wz_n, wz_t.
	assert_array(werte).is_equal([0, 1, 1, 700, 1, T + 400])
	# Rundlauf über den Leser
	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(sichten[2])
	var b: SchiffeAbschnitt = _abschnitt()
	assert_bool(b.lesen(AbschnittLeser.new(d.wert as Array), SchiffeAbschnitt.VERSION)).is_true()
	assert_int(WartezeitZaehler.wartezeit_kai_s(b, 1, T + 1000)).is_equal(1300)


func test_folge_ist_nicht_fallend() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	var zeit: int = T
	var letzter: int = 0
	# feste Folge von Ein- und Austritten mit wechselnden Abständen
	var schritte: Array[Array] = [[1, 10], [1, 0], [1, 30], [-1, 5], [-1, 100], [1, 7], [-1, 50], [1, 0]]
	for s: Array in schritte:
		zeit += s[1] as int
		if (s[0] as int) == 1:
			WartezeitZaehler.eintritt(a, 1, zeit)
		else:
			WartezeitZaehler.austritt(a, 1, zeit)
		var jetzt: int = WartezeitZaehler.wartezeit_kai_s(a, 1, zeit)
		assert_bool(jetzt >= letzter).is_true()
		letzter = jetzt
		# wachsendes t ohne weitere Änderung
		var spaeter: int = jetzt
		for lese: int in [1, 20, 300]:
			var w: int = WartezeitZaehler.wartezeit_kai_s(a, 1, zeit + lese)
			assert_bool(w >= spaeter).is_true()
			spaeter = w


func test_fehlaufrufe_aendern_nichts() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	assert_bool(WartezeitZaehler.austritt(a, 1, T)).is_false()
	WartezeitZaehler.eintritt(a, 1, T)
	var bytes: PackedByteArray = _pruefsumme(a)
	assert_bool(WartezeitZaehler.eintritt(a, 1, T - 1)).is_false()
	assert_bool(WartezeitZaehler.austritt(a, 1, T - 1)).is_false()
	assert_bool(a.zaehler(1).wechsel(T, 2)).is_false()
	WartezeitZaehler.austritt(a, 1, T + 5)
	var nach: PackedByteArray = _pruefsumme(a)
	assert_bool(WartezeitZaehler.austritt(a, 1, T + 6)).is_false()
	assert_array(_pruefsumme(a)).is_equal(nach)
	assert_bool(nach != bytes).is_true()


func test_kopie_ist_unabhaengig() -> void:
	var a: SchiffeAbschnitt = _abschnitt()
	WartezeitZaehler.eintritt(a, 1, T)
	var k: SchiffeAbschnitt = a.kopieren()
	WartezeitZaehler.eintritt(k, 1, T + 10)
	assert_int(a.zaehler(1).n).is_equal(1)
	assert_int(k.zaehler(1).n).is_equal(2)
