## Prüft die Takt-Teile der Brennpunkte aus der Lesesicht des Liniennetzes (Liniennetz Story 030, AC-2, Befund B29).
## Echter Kern und echte Systeme ([EchterKernAufbau]); der Adapter [BrennpunkteQuellenRegister] liegt direkt über dem
## Register des Kerns. Die Linie bekommt ein Taktproblem, indem ihr Fenster zu lange Abstände trägt.
extends GdUnitTestSuite

const SPIELER: int = 1
## Abstand, der bei Stufe 1 (86 400 s) weit über der Schwelle liegt.
const LANGER_ABSTAND_S: int = 400000
## Stufe mit 21 600 s Takt.
const TAKT_STUFE: int = 3

var _a: EchterKernAufbau


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()


func _linie() -> Linie:
	return (_a.system(&"liniennetz") as Liniennetz).zustand().linie(EchterKernAufbau.LINIE)


func _t_jetzt() -> int:
	return (_a.kern.lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht).gueltig_ab_s


## Stufe 3 (21 600 s), Fenster mit genau N Einträgen: ein Taktproblem in beiden Richtungen.
func _taktproblem_setzen() -> void:
	var l: Linie = _linie()
	l.takt_stufe = TAKT_STUFE
	var n: int = _a.befund.liniennetz_regeldaten.abstaende_fenster()
	l.hin.abstaende.clear()
	l.zurueck.abstaende.clear()
	for i: int in n:
		l.hin.abstaende.append(LANGER_ABSTAND_S)
		l.zurueck.abstaende.append(LANGER_ABSTAND_S)
	assert_int(l.hin.abstaende.size()).is_equal(n)
	assert_int(l.zurueck.abstaende.size()).is_equal(n)


# AC-2: Linie ohne Taktproblem: sechs Teile, alle 0
func test_ohne_taktproblem_sind_alle_teile_null() -> void:
	var teile: Array[int] = _a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)

	assert_int(teile.size()).is_equal(6)
	for teil: int in teile:
		assert_int(teil).is_equal(0)


# AC-2: mit Taktproblem ist `takt_teile` nicht leer, ein Teil ist größer 0, und der Takt-Brennpunkt hat Schwere > 0
func test_taktproblem_ergibt_teile_und_takt_brennpunkt_mit_schwere() -> void:
	_taktproblem_setzen()
	var q: BrennpunkteQuellenRegister = _a.ergebnis.brennpunkte_quellen

	var teile: Array[int] = q.takt_teile(EchterKernAufbau.LINIE)

	assert_array(teile).is_not_empty()
	assert_int(teile.max()).is_greater(0)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(SPIELER, q, _a.befund.brennpunkte_regeln, fehler)
	var takt: Brennpunkt = null
	for b: Brennpunkt in liste.eintraege:
		if b.art == Brennpunkt.Art.TAKT:
			takt = b
	assert_object(takt).is_not_null()
	assert_int(takt.schwere).is_greater(0)
	assert_int(fehler.wert).is_equal(0)


# Exakte Werte nach GDD-Tabelle AC-4 (Takt 21 600 s, N = 6, Schwelle 250 pm). Hin und Zurück tragen verschiedene
# Fenster, damit eine Vertauschung der Richtungen auffällt. Reihenfolge: Hin mittel, früh, still; Zurück mittel, früh, still.
func test_alle_sechs_teile_haben_die_werte_der_gdd_tabelle() -> void:
	var l: Linie = _linie()
	l.takt_stufe = TAKT_STUFE
	# Hin: Summe 172 800 (mittel 1067), kleinster Abstand 25 799 unter 27 000 (früh 0), 60 000 s Stillstand (1389).
	l.hin.abstaende.assign([27001, 30000, 30000, 30000, 30000, 25799] as Array[int])
	l.hin.letzte_abfahrt = _t_jetzt() - 60000
	# Zurück: Summe 162 006 (mittel 1000), kleinster Abstand 27 001 (früh 1000), 43 200 s Stillstand (0).
	l.zurueck.abstaende.assign([27001, 27001, 27001, 27001, 27001, 27001] as Array[int])
	l.zurueck.letzte_abfahrt = _t_jetzt() - 43200

	var teile: Array[int] = _a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)

	assert_array(teile).is_equal([1067, 0, 1389, 1000, 1000, 0] as Array[int])


# Grenzfall: N − 1 Einträge ergeben kein `teil_mittel`; das Frühurteil zählt trotzdem.
func test_mit_n_minus_eins_eintraegen_ist_teil_mittel_null() -> void:
	var l: Linie = _linie()
	l.takt_stufe = TAKT_STUFE
	l.hin.abstaende.assign([40000, 40000, 40000, 40000, 40000] as Array[int])

	var teile: Array[int] = _a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)

	assert_int(teile[0]).is_equal(0)
	assert_int(teile[1]).is_greater(0)


# Grenzfall: eine Abfahrt bei leerem Fenster: nur `teil_still` kann zählen.
func test_eine_abfahrt_bei_leerem_fenster_ergibt_nur_den_stillstand() -> void:
	var l: Linie = _linie()
	l.takt_stufe = TAKT_STUFE
	l.hin.letzte_abfahrt = _t_jetzt() - 60000

	var teile: Array[int] = _a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)

	assert_array(teile).is_equal([0, 0, 1389, 0, 0, 0] as Array[int])


# Grenzfall: unbekannte Stufe ergibt keine Teile.
func test_unbekannte_stufe_liefert_leere_teile() -> void:
	_linie().takt_stufe = 99

	assert_array(_a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)).is_empty()


func test_unbekannte_linie_liefert_leere_teile() -> void:
	assert_array(_a.ergebnis.brennpunkte_quellen.takt_teile(9999)).is_empty()


# Die Lesesicht trägt nichts zur Prüfsumme bei: Das Lesen ändert sie nicht.
func test_lesen_der_teile_aendert_die_pruefsumme_nicht() -> void:
	_taktproblem_setzen()
	var vorher: String = _a.summe()

	_a.ergebnis.brennpunkte_quellen.takt_teile(EchterKernAufbau.LINIE)

	assert_str(_a.summe()).is_equal(vorher)
