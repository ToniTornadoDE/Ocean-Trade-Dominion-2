## Prüft die Auswahl beim Senken der Schiffszahl (Schiffe Story 013, GDD Regel 6, AC-17, TR-schiffe-004).
## Die Auswahl ist eine reine Funktion: Abschnitt und Eingaben bleiben unverändert.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000


# Legt ein Schiff der Linie L im [param zustand] an; [param t_abfahrt] nur für Wartet auf Abfahrt.
func _schiff(a: SchiffeAbschnitt, quelle: int, zustand: SchiffZustand.Wert, t_abfahrt: int = Linie.KEINE,
		ausscheidend: bool = false, linie: int = L) -> void:
	var s: Schiff = Schiff.new(quelle, SPIELER, &"1", 1)
	s.linie = linie
	s.zustand = zustand
	s.t_abfahrt = t_abfahrt
	s.ausscheidend = ausscheidend
	a.schiff_setzen(s)


# S1 Fährt, S2 Überführung, S3 Am Kai, S4 Wartet auf Kai, S5 und S6 Wartet auf Abfahrt, S7 Fährt.
func _lage() -> SchiffeAbschnitt:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	_schiff(a, 2, SchiffZustand.Wert.UEBERFUEHRUNG)
	_schiff(a, 3, SchiffZustand.Wert.AM_KAI)
	_schiff(a, 4, SchiffZustand.Wert.WARTET_AUF_KAI)
	_schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 43200)
	_schiff(a, 6, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 21600)
	_schiff(a, 7, SchiffZustand.Wert.FAEHRT)
	return a


func _quellen(auswahl: Array[Schiff]) -> Array[int]:
	var q: Array[int] = []
	for s: Schiff in auswahl:
		q.append(s.quelle)
	return q


# AC-17: je Lauf kommt das nächste Schiff der Folge S5, S6, S4, S3, S2, S7, S1 hinzu.
func test_ac17_folge_je_lauf() -> void:
	var a: SchiffeAbschnitt = _lage()
	var erwartet: Array[int] = [5, 6, 4, 3, 2, 7, 1]
	for soll: int in range(6, -1, -1):
		assert_array(_quellen(ZuteilungAuswahl.senken(a, L, soll))).is_equal(erwartet.slice(0, 7 - soll))


# AC-17 Teil 2: gleiche reservierte Zeit, die größere quelle scheidet zuerst aus.
func test_gleiche_zeit_groessere_quelle_zuerst() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T)
	_schiff(a, 9, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T)
	_schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T)
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, 0))).is_equal([9, 5, 2] as Array[int])
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, 2))).is_equal([9] as Array[int])


# Innerhalb einer Gruppe ohne Zeit zählt die größte quelle zuerst.
func test_gruppe_groesste_quelle_zuerst() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 3, SchiffZustand.Wert.AM_KAI)
	_schiff(a, 8, SchiffZustand.Wert.AM_KAI)
	_schiff(a, 5, SchiffZustand.Wert.AM_KAI)
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, 1))).is_equal([8, 5] as Array[int])


# Ausscheidende, fremde und unzugeteilte Schiffe kommen nicht vor und zählen nicht zu den zugeteilten.
func test_ausscheidende_und_fremde_ausgenommen() -> void:
	var a: SchiffeAbschnitt = SchiffeAbschnitt.new()
	_schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	_schiff(a, 2, SchiffZustand.Wert.FAEHRT, Linie.KEINE, true)
	_schiff(a, 3, SchiffZustand.Wert.FAEHRT, Linie.KEINE, false, 101)
	_schiff(a, 4, SchiffZustand.Wert.UNZUGETEILT, Linie.KEINE, false, Schiff.KEINE_LINIE)
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, 0))).is_equal([1] as Array[int])


# Soll auf oder über der Zahl der zugeteilten, oder unter 0: leer.
func test_soll_nicht_unter_zugeteilten_ist_leer() -> void:
	var a: SchiffeAbschnitt = _lage()
	assert_array(ZuteilungAuswahl.senken(a, L, 7)).is_empty()
	assert_array(ZuteilungAuswahl.senken(a, L, 9)).is_empty()
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, -1))).is_equal([5, 6, 4, 3, 2, 7, 1] as Array[int])


# Reine Funktion: kein Schreiben in den Abschnitt, gleiche Antwort beim zweiten Aufruf.
func test_rein_und_wiederholbar() -> void:
	var a: SchiffeAbschnitt = _lage()
	var vorher: Array[int] = _quellen(a.schiffe())
	var erste: Array[int] = _quellen(ZuteilungAuswahl.senken(a, L, 3))
	assert_array(_quellen(ZuteilungAuswahl.senken(a, L, 3))).is_equal(erste)
	assert_array(_quellen(a.schiffe())).is_equal(vorher)
	assert_int(a.schiff(5).linie).is_equal(L)
	assert_bool(a.schiff(5).ausscheidend).is_false()
