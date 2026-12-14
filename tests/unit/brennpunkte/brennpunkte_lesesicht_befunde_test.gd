## Prüft die Lesesicht je Besitzer mit den vier Befundarten (Brennpunkte Story 006; GDD AC-10, AC-30,
## AC-8 Teil Registrierung; TR-brennpunkte-003, TR-brennpunkte-008). Quellen sind Doubles auf Netz BM-1.
extends GdUnitTestSuite

const A: int = BmNetz.LINIE_A
const B: int = BmNetz.LINIE_B
const C: int = BmNetz.LINIE_C
const D: int = BmNetz.LINIE_D
const N: int = BmNetz.LINIE_N


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


func _lesen(q: BmQuellenDouble, besitzer: int) -> BrennpunktListe:
	return BrennpunkteLesesicht.lesen(besitzer, q, _regeln(), Fehlerzaehler.new())


func _fahrt(q: BmQuellenDouble, linie: int, ladungen: Array[int]) -> void:
	var kennung: int = 100 * linie
	for l: int in ladungen:
		kennung += 1
		q.sr.schiff_setzen(kennung, SchiffZustand.Wert.FAEHRT,
				linie, l, false)


func _gefuellt(q: BmQuellenDouble) -> void:
	for l: int in [A, B, C, D, N]:
		_fahrt(q, l, [100, 100])


func _finde(liste: BrennpunktListe, art: Brennpunkt.Art, hafen: int, linie: int) -> Brennpunkt:
	for b: Brennpunkt in liste.eintraege:
		if b.art == art and b.hafen == hafen and b.linie == linie:
			return b
	return null


func test_ac10_engpass_am_hafen_3() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	var b: Brennpunkt = _finde(_lesen(q, 1), Brennpunkt.Art.ENGPASS, 3, 0)
	assert_object(b).is_not_null()
	assert_int(b.schwere).is_equal(1400)
	assert_array(b.gruende).is_equal([&"kai"])


func test_ac10_frachtberg_hafen_2_linie_d() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.fn.wartend_setzen(2, 6, 180)
	q.fn.erste_linie_setzen(1, 2, 6, D)
	var liste: BrennpunktListe = _lesen(q, 1)
	var b: Brennpunkt = _finde(liste, Brennpunkt.Art.FRACHTBERG, 2, D)
	assert_object(b).is_not_null()
	assert_int(b.schwere).is_equal(1000)
	assert_int(liste.eintraege.size()).is_equal(1)


func test_ac10_frachtberg_unter_schwelle_oder_kein_weg_zaehlt_nicht() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.fn.wartend_setzen(2, 6, 179)
	q.fn.erste_linie_setzen(1, 2, 6, D)
	q.fn.wartend_setzen(2, 5, 900)
	q.fn.erste_linie_setzen(1, 2, 5, 0)
	assert_int(_lesen(q, 1).eintraege.size()).is_equal(0)


func test_ac10_takt_hinkt_und_unterbesetzt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"hinkt")
	q.lt.feld_setzen(A, &"lage", &"unterbesetzt")
	var liste: BrennpunktListe = _lesen(q, 1)
	assert_object(_finde(liste, Brennpunkt.Art.TAKT, 0, B)).is_not_null()
	assert_object(_finde(liste, Brennpunkt.Art.TAKT, 0, A)).is_not_null()
	assert_int(liste.eintraege.size()).is_equal(2)


func test_ac10_leer_208_auf_c() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.sr = BmNetz.sr_double()
	for l: int in [A, B, D, N]:
		_fahrt(q, l, [100, 100])
	_fahrt(q, C, [25, 25])
	var b: Brennpunkt = _finde(_lesen(q, 1), Brennpunkt.Art.LEER, 0, C)
	assert_object(b).is_not_null()
	assert_int(b.schwere).is_equal(1168)


func test_ac10_gemessen_und_im_takt_ergeben_nichts() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(A, &"lage", &"wird_gemessen")
	assert_int(_lesen(q, 1).eintraege.size()).is_equal(0)


func test_ac30_liste_je_besitzer_getrennt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"hinkt")
	q.lt.feld_setzen(N, &"lage", &"hinkt")
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	q.eg.engpass_setzen(5, &"umstieg", 1200, 2)
	var vorher: BrennpunktListe = _lesen(q, 1)
	var zwei: BrennpunktListe = _lesen(q, 2)
	assert_int(zwei.eintraege.size()).is_equal(2)
	for b: Brennpunkt in zwei.eintraege:
		assert_bool(b.hafen == 5 or b.linie == N).is_true()
	var nachher: BrennpunktListe = _lesen(q, 1)
	assert_int(nachher.eintraege.size()).is_equal(vorher.eintraege.size())
	assert_int(vorher.eintraege.size()).is_equal(2)


func test_ohne_eigene_linie_leer() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	assert_int(_lesen(q, 3).eintraege.size()).is_equal(0)


func test_aufgeloeste_linie_traegt_keinen_brennpunkt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	q.lt = BmLtDouble.new()
	q.lt.linie_anlegen(A, 1, [1, 2] as Array[int], 3, 21600, 3, &"KEINE", BmNetz.KLASSE_K)
	assert_int(_lesen(q, 1).eintraege.size()).is_equal(0)


func test_lesen_aendert_nichts_und_ist_wiederholbar() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"hinkt")
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var a: BrennpunktListe = BrennpunkteLesesicht.lesen(1, q, _regeln(), fehler)
	var b: BrennpunktListe = BrennpunkteLesesicht.lesen(1, q, _regeln(), fehler)
	assert_int(a.eintraege.size()).is_equal(b.eintraege.size())
	assert_int(fehler.wert).is_equal(0)


func test_ac8_keine_kommandos_keine_systemstelle_kein_abschnitt() -> void:
	assert_bool(Kern.SYSTEMORDNUNG.has(&"brennpunkte")).is_false()
	var sicht: Object = BrennpunkteLesesicht.new()
	assert_bool(sicht is Fachsystem).is_false()
	assert_bool(sicht is Lesesicht).is_true()
