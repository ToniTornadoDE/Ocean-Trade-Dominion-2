## Prüft Ordnung, Begrenzung und Gesamtzahl der Brennpunkteliste (Brennpunkte Story 008; GDD Regeln 7 und 8,
## AC-12, AC-13; TR-brennpunkte-003). Die Ordnung ist eine reine Funktion der Befunde.
extends GdUnitTestSuite

const A: int = BmNetz.LINIE_A
const B: int = BmNetz.LINIE_B
const C: int = BmNetz.LINIE_C
const D: int = BmNetz.LINIE_D


func _regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, 3, 1500, 250, 2)


func _eg(hafen: int, schwere: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, hafen, 0, schwere, [&"kai"])


func _fb(hafen: int, linie: int, schwere: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, hafen, linie, schwere, [])


func _takt(linie: int, schwere: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, linie, schwere, [&"hinkt"])


func _leer(linie: int, schwere: int) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.LEER, 0, linie, schwere, [])


func _roh_ac12() -> Array[Brennpunkt]:
	# Erkennungsreihenfolge absichtlich nicht nach Schwere.
	return [_eg(3, 1400), _takt(B, 1067), _fb(5, D, 1067), _leer(C, 1168), _fb(1, A, 2000)]


func _kurz(liste: BrennpunktListe) -> Array[String]:
	var s: Array[String] = []
	for b: Brennpunkt in liste.eintraege:
		s.append("%d/%d/%d" % [b.art, b.hafen, b.linie])
	return s


func test_ac12_meldet_drei_und_zaehlt_fuenf() -> void:
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(_roh_ac12(), _regeln())
	assert_array(_kurz(liste)).is_equal(["0/3/0", "1/1/%d" % A, "3/0/%d" % C])
	assert_int(liste.gesamt).is_equal(5)


func test_ac12_rang_4_frachtberg_vor_takt_bei_gleicher_schwere() -> void:
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(5, 3, 1500, 250, 2)
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(_roh_ac12(), regeln)
	assert_int(liste.eintraege[3].art).is_equal(Brennpunkt.Art.FRACHTBERG)
	assert_int(liste.eintraege[4].art).is_equal(Brennpunkt.Art.TAKT)


func test_ac12_engpaesse_behalten_ihre_reihenfolge_trotz_schwererem_frachtberg() -> void:
	var roh: Array[Brennpunkt] = [_eg(4, 1100), _fb(1, A, 2000), _eg(3, 1900)]
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(roh, _regeln())
	assert_int(liste.eintraege[0].hafen).is_equal(4)
	assert_int(liste.eintraege[1].hafen).is_equal(3)
	assert_int(liste.eintraege[2].art).is_equal(Brennpunkt.Art.FRACHTBERG)


func test_ac12_gleichstand_art_dann_hafen_dann_quelle() -> void:
	var roh: Array[Brennpunkt] = [_leer(A, 1500), _takt(B, 1500), _fb(5, D, 1500), _fb(2, D, 1500),
			_fb(2, B, 1500), _takt(A, 1500)]
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(6, 3, 1500, 250, 2)
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(roh, regeln)
	assert_array(_kurz(liste)).is_equal(["1/2/%d" % B, "1/2/%d" % D, "1/5/%d" % D,
			"2/0/%d" % A, "2/0/%d" % B, "3/0/%d" % A])


func test_ordnung_unabhaengig_von_der_eingangsreihenfolge() -> void:
	var roh: Array[Brennpunkt] = _roh_ac12()
	var umgekehrt: Array[Brennpunkt] = roh.duplicate()
	umgekehrt.reverse()
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(5, 3, 1500, 250, 2)
	assert_array(_kurz(BrennpunkteLesesicht.ordnen(umgekehrt, regeln))).is_equal(
			_kurz(BrennpunkteLesesicht.ordnen(roh, regeln)))


func test_ac13_ohne_engpass_rueckt_frachtberg_d_auf_rang_3_gesamt_4() -> void:
	var roh: Array[Brennpunkt] = _roh_ac12()
	roh.remove_at(0)
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen(roh, _regeln())
	assert_int(liste.eintraege[2].art).is_equal(Brennpunkt.Art.FRACHTBERG)
	assert_int(liste.eintraege[2].hafen).is_equal(5)
	assert_int(liste.gesamt).is_equal(4)


func test_unter_der_grenze_gesamt_gleich_gemeldet() -> void:
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen([_leer(C, 1200)], _regeln())
	assert_int(liste.eintraege.size()).is_equal(1)
	assert_int(liste.gesamt).is_equal(1)


func test_leere_eingabe() -> void:
	var liste: BrennpunktListe = BrennpunkteLesesicht.ordnen([], _regeln())
	assert_int(liste.eintraege.size()).is_equal(0)
	assert_int(liste.gesamt).is_equal(0)


func test_ac12_zwei_frachtberge_an_hafen_2_aus_den_quellen() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	for l: int in [A, B, C, D, BmNetz.LINIE_N]:
		for i: int in 2:
			q.sr.schiff_setzen(100 * l + i + 1, SchiffZustand.Wert.FAEHRT, l, 100, false)
	q.fn.wartend_setzen(2, 6, 180)
	q.fn.erste_linie_setzen(1, 2, 6, D)
	q.fn.wartend_setzen(2, 5, 180)
	q.fn.erste_linie_setzen(1, 2, 5, B)
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(1, q, _regeln(), Fehlerzaehler.new())
	assert_array(_kurz(liste)).is_equal(["1/2/%d" % B, "1/2/%d" % D])
	assert_int(liste.gesamt).is_equal(2)
