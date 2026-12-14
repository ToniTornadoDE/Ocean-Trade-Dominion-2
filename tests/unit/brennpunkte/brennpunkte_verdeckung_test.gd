## Prüft die Verdeckung: der stärkere Befund verdeckt den schwächeren (Brennpunkte Story 007;
## GDD Regel 6, AC-11; TR-brennpunkte-003). Quellen sind Doubles auf Netz BM-1.
## Linien: A 1-2, B 2-3, C 3-4, D 2-5 (Besitzer 1); N 5-6 (Besitzer 2).
extends GdUnitTestSuite

const A: int = BmNetz.LINIE_A
const B: int = BmNetz.LINIE_B
const C: int = BmNetz.LINIE_C
const D: int = BmNetz.LINIE_D


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


func _lesen(q: BmQuellenDouble) -> BrennpunktListe:
	return BrennpunkteLesesicht.lesen(1, q, _regeln(), Fehlerzaehler.new())


func _fahrt(q: BmQuellenDouble, linie: int, ladungen: Array[int]) -> void:
	var kennung: int = 100 * linie
	for l: int in ladungen:
		kennung += 1
		q.sr.schiff_setzen(kennung, SchiffZustand.Wert.FAEHRT, linie, l, false)


func _gefuellt(q: BmQuellenDouble) -> void:
	for l: int in [A, B, C, D, BmNetz.LINIE_N]:
		_fahrt(q, l, [100, 100])


func _hat(liste: BrennpunktListe, art: Brennpunkt.Art, hafen: int, linie: int) -> bool:
	for b: Brennpunkt in liste.eintraege:
		if b.art == art and b.hafen == hafen and b.linie == linie:
			return true
	return false


func test_ac11_engpass_verdeckt_frachtberg_am_selben_hafen() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.eg.engpass_setzen(2, &"kai", 1400, 1)
	q.fn.wartend_setzen(2, 6, 200)
	q.fn.erste_linie_setzen(1, 2, 6, D)
	var liste: BrennpunktListe = _lesen(q)
	assert_bool(_hat(liste, Brennpunkt.Art.ENGPASS, 2, 0)).is_true()
	assert_bool(_hat(liste, Brennpunkt.Art.FRACHTBERG, 2, D)).is_false()
	assert_int(liste.eintraege.size()).is_equal(1)


func test_ac11_frachtberg_an_anderem_hafen_bleibt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	q.fn.wartend_setzen(2, 6, 200)
	q.fn.erste_linie_setzen(1, 2, 6, D)
	assert_bool(_hat(_lesen(q), Brennpunkt.Art.FRACHTBERG, 2, D)).is_true()


func test_ac11_takt_verdeckt_leere_linie_derselben_linie() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.sr = BmNetz.sr_double()
	for l: int in [A, C, D, BmNetz.LINIE_N]:
		_fahrt(q, l, [100, 100])
	_fahrt(q, B, [25, 25])
	q.lt.feld_setzen(B, &"lage", &"hinkt")
	var liste: BrennpunktListe = _lesen(q)
	assert_bool(_hat(liste, Brennpunkt.Art.TAKT, 0, B)).is_true()
	assert_bool(_hat(liste, Brennpunkt.Art.LEER, 0, B)).is_false()
	assert_int(liste.eintraege.size()).is_equal(1)


func test_ac11_leere_linie_ohne_takt_bleibt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.sr = BmNetz.sr_double()
	for l: int in [A, B, D, BmNetz.LINIE_N]:
		_fahrt(q, l, [100, 100])
	_fahrt(q, C, [25, 25])
	assert_bool(_hat(_lesen(q), Brennpunkt.Art.LEER, 0, C)).is_true()


func test_ac11_kai_engpass_mit_wartendem_schiff_verdeckt_takt() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"unterbesetzt")
	q.eg.kai_wartende_setzen(B, 3, 1)
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	var liste: BrennpunktListe = _lesen(q)
	assert_bool(_hat(liste, Brennpunkt.Art.ENGPASS, 3, 0)).is_true()
	assert_bool(_hat(liste, Brennpunkt.Art.TAKT, 0, B)).is_false()


func test_ac11_stau_unter_dauer_ist_kein_engpass_und_verdeckt_nichts() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"unterbesetzt")
	q.eg.kai_wartende_setzen(B, 3, 1)
	var liste: BrennpunktListe = _lesen(q)
	assert_bool(_hat(liste, Brennpunkt.Art.TAKT, 0, B)).is_true()
	assert_bool(_hat(liste, Brennpunkt.Art.ENGPASS, 3, 0)).is_false()


func test_kai_engpass_ohne_wartendes_schiff_der_linie_verdeckt_takt_nicht() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"unterbesetzt")
	q.eg.kai_wartende_setzen(B, 2, 1)
	q.eg.kai_wartende_setzen(A, 3, 4)
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	assert_bool(_hat(_lesen(q), Brennpunkt.Art.TAKT, 0, B)).is_true()


func test_umstieg_engpass_verdeckt_takt_nicht() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.lt.feld_setzen(B, &"lage", &"unterbesetzt")
	q.eg.kai_wartende_setzen(B, 3, 1)
	q.eg.engpass_setzen(3, &"umstieg", 1200, 1)
	assert_bool(_hat(_lesen(q), Brennpunkt.Art.TAKT, 0, B)).is_true()


func test_ac11_verdeckter_frachtberg_sperrt_leere_linie_trotzdem() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	_gefuellt(q)
	q.sr = BmNetz.sr_double()
	for l: int in [A, B, D, BmNetz.LINIE_N]:
		_fahrt(q, l, [100, 100])
	_fahrt(q, C, [25, 25])
	q.eg.engpass_setzen(3, &"kai", 1400, 1)
	q.fn.wartend_setzen(3, 6, 180)
	q.fn.erste_linie_setzen(1, 3, 6, C)
	var liste: BrennpunktListe = _lesen(q)
	assert_bool(_hat(liste, Brennpunkt.Art.ENGPASS, 3, 0)).is_true()
	assert_bool(_hat(liste, Brennpunkt.Art.FRACHTBERG, 3, C)).is_false()
	assert_bool(_hat(liste, Brennpunkt.Art.LEER, 0, C)).is_false()
	assert_int(liste.eintraege.size()).is_equal(1)
