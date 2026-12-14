## Prüft die Auswahl beim Erhöhen der Schiffszahl (Schiffe Story 012, GDD Regel 4, AC-13, TR-schiffe-004).
## Die Auswahl ist eine reine Funktion: Abschnitt und Eingaben bleiben unverändert.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const L: int = 100
const T_JETZT: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]


## Umlaufquelle ohne Wert: die Auswahl braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


# Sicht mit L (Spieler) über die Häfen 1 und 3 (Wendehäfen) und einer fremden Linie 101.
func _sicht() -> LiniennetzLesesicht:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	netz.zustand().setzen(Linie.new(101, KI, haefen, 1))
	return LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T_JETZT)


# Legt ein Schiff mit [param quelle] an; [param linie] 0 heißt unzugeteilt.
func _schiff(a: SchiffeAbschnitt, quelle: int, hafen: int, besitzer: int = SPIELER, linie: int = 0,
		ausscheidend: bool = false) -> void:
	var s: Schiff = Schiff.new(quelle, besitzer, &"1", hafen)
	s.linie = linie
	s.ausscheidend = ausscheidend
	if linie != 0:
		s.zustand = SchiffZustand.Wert.FAEHRT
	a.schiff_setzen(s)


# S1 bis S5 unzugeteilt an den Häfen 4, 5, 6, 1, 2 (AC-13, Teil 1).
func _lage_teil1() -> SchiffeAbschnitt:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	var haefen: Array[int] = [4, 5, 6, 1, 2]
	for i: int in haefen.size():
		_schiff(a, i + 1, haefen[i])
	return a


func _quellen(auswahl: Array[Schiff]) -> Array[int]:
	var q: Array[int] = []
	for s: Schiff in auswahl:
		q.append(s.quelle)
	return q


func _auswahl(a: SchiffeAbschnitt, soll: int, besitzer: int = SPIELER, linie: int = L) -> Array[Schiff]:
	return ZuteilungAuswahl.erhoehen(a, SchiffeFixture.welt_leser(), _sicht(), besitzer, linie, soll)


# AC-13 Teil 1
func test_ac13_teil1_reihenfolge_nach_distanz() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	var erwartet: Array[int] = [4, 3, 5, 1, 2]
	for soll: int in range(1, 6):
		assert_array(_quellen(_auswahl(a, soll))).is_equal(erwartet.slice(0, soll))


# AC-13 Teil 2
func test_ac13_teil2_ausscheidende_zuerst() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 4, 1)
	_schiff(a, 6, 2, SPIELER, L, true)
	_schiff(a, 7, 5, SPIELER, L, true)
	var erwartet: Array[int] = [6, 7, 4]
	for soll: int in range(1, 4):
		assert_array(_quellen(_auswahl(a, soll))).is_equal(erwartet.slice(0, soll))


func test_ausscheidende_nach_aufsteigender_quelle() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 9, 1, SPIELER, L, true)
	_schiff(a, 3, 1, SPIELER, L, true)
	assert_array(_quellen(_auswahl(a, 2))).is_equal([3, 9] as Array[int])


func test_gleiche_distanz_nach_aufsteigender_quelle() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 8, 5)
	_schiff(a, 2, 4)
	assert_array(_quellen(_auswahl(a, 2))).is_equal([2, 8] as Array[int])


func test_bereits_zugeteilte_zaehlen_vom_soll_ab() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	_schiff(a, 50, 1, SPIELER, L)
	assert_array(_quellen(_auswahl(a, 1))).is_empty()
	assert_array(_quellen(_auswahl(a, 3))).is_equal([4, 3] as Array[int])


func test_fremde_und_anderweitig_zugeteilte_schiffe_zaehlen_nicht() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 1, 1, KI)
	_schiff(a, 2, 1, SPIELER, 101)
	_schiff(a, 3, 1, SPIELER, 101, true)
	_schiff(a, 4, 2)
	assert_array(_quellen(_auswahl(a, 3))).is_equal([4] as Array[int])


func test_zu_wenig_schiffe_liefert_alle_verfuegbaren() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	assert_array(_quellen(_auswahl(a, 9))).is_equal([4, 3, 5, 1, 2] as Array[int])


func test_soll_nicht_ueber_zugeteilt_liefert_leer() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	assert_array(_quellen(_auswahl(a, 0))).is_empty()


func test_unbekannte_linie_oder_ohne_sicht_liefert_leer() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	assert_array(_quellen(_auswahl(a, 2, SPIELER, 777))).is_empty()
	assert_array(_quellen(ZuteilungAuswahl.erhoehen(a, SchiffeFixture.welt_leser(), null, SPIELER, L, 2))).is_empty()


func test_ohne_wirkung_auf_den_abschnitt() -> void:
	var a: SchiffeAbschnitt = _lage_teil1()
	var vorher: Array[int] = []
	for s: Schiff in a.schiffe():
		vorher.append(s.linie)
		vorher.append(s.hafen)
	_auswahl(a, 3)
	var nachher: Array[int] = []
	for s: Schiff in a.schiffe():
		nachher.append(s.linie)
		nachher.append(s.hafen)
	assert_array(nachher).is_equal(vorher)
	assert_array(_quellen(_auswahl(a, 3))).is_equal(_quellen(_auswahl(a, 3)))


# Die Auswahl hängt nicht von der Anlegereihenfolge der Schiffe ab (Review Sprint 17, Teil C).
func test_anlegereihenfolge_aendert_die_auswahl_nicht() -> void:
	var vorwaerts: SchiffeAbschnitt = _lage_teil1()
	var rueckwaerts: SchiffeAbschnitt = SchiffeAbschnitt.new()
	var haefen: Array[int] = [4, 5, 6, 1, 2]
	for i: int in range(haefen.size() - 1, -1, -1):
		_schiff(rueckwaerts, i + 1, haefen[i])
	for soll: int in range(1, 6):
		assert_array(_quellen(_auswahl(rueckwaerts, soll))).is_equal(_quellen(_auswahl(vorwaerts, soll)))
