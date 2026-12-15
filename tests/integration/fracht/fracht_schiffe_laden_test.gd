## Fracht Story 027: Laden, Teilen und Rückgabe mit echtem Schiffe, Engpass und Fracht (GDD Regeln 9 bis 11,
## AC-49, AC-51; TR-fracht-007, TR-fracht-008). Wirtschaft ist ein [WaDouble]. Netz `WP`, Linie 1 über 1, 2, 3.
extends GdUnitTestSuite

const T: int = FrachtSchiffeAufbau.T
const BESITZER: int = FrachtSchiffeAufbau.BESITZER
const TAGE: int = 86400

# Ereignisphasen einmal laden und für alle Tests behalten.
var _phasen: Dictionary = {}


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phasen = befund.regeln.ereignisphasen()


func _wartende_an(a: FrachtSchiffeAufbau, hafen: int) -> Array[Ladung]:
	var r: Array[Ladung] = []
	for l: Ladung in a.basis.fracht.zustand().wartende():
		if l.hafen == hafen:
			r.append(l)
	return r


func _fahrende(a: FrachtSchiffeAufbau) -> Array[Ladung]:
	var r: Array[Ladung] = []
	for l: Ladung in a.basis.fracht.zustand().ladungen():
		if l.hafen == 0:
			r.append(l)
	return r


# AC-49 Teil 1: K lädt an Hafen 1 hin 120 von 150 TEU; der Rest wartet mit alter Kennung und warten_seit.
func test_ac49_teilladung_faehrt_mit_neuer_kennung_und_rest_wartet_mit_alter() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen(_phasen)
	a.basis.fracht.zustand().ladung_anlegen(1, 3, 150, 0, 1, T)
	var alt: Ladung = a.basis.fracht.zustand().wartende()[0]
	var alte_kennung: int = alt.kennung_zaehler
	a.schiff_zuteilen(1, 1, 1)
	var schiff: Schiff = a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(1))
	a.laufen(T + 3000, Callable(self, "_nichts"))
	assert_int(schiff.ladung_teu()).is_equal(120)
	var fahrend: Array[Ladung] = _fahrende(a)
	assert_int(fahrend.size()).is_equal(1)
	assert_int(fahrend[0].menge).is_equal(120)
	assert_bool(fahrend[0].kennung_zaehler != alte_kennung).is_true()
	var wartend: Array[Ladung] = _wartende_an(a, 1)
	assert_int(wartend.size()).is_equal(1)
	assert_int(wartend[0].menge).is_equal(30)
	assert_int(wartend[0].kennung_zaehler).is_equal(alte_kennung)
	assert_int(wartend[0].warten_seit).is_equal(T)
	assert_int(a.wirtschaft.abgeliefert.size()).is_equal(0)


# AC-49 Teil 2: Bei der Ankunft an Hafen 3 meldet Fracht genau einmal fracht_abgeliefert(1, 1, 3, 120).
func test_ac49_ankunft_an_hafen_3_meldet_genau_eine_ablieferung() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen(_phasen)
	a.basis.fracht.zustand().ladung_anlegen(1, 3, 150, 0, 1, T)
	a.schiff_zuteilen(1, 1, 1)
	var schiff: Schiff = a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(1))
	# Stand der Meldungen vor der ersten Ankunft und direkt danach.
	var vorher: Array[int] = [-1]
	var danach: Array[int] = [-1]
	var beobachte: Callable = func(e: Ereignis) -> void:
		if e.art == SchiffeSystem.EREIGNIS_ANKUNFT and danach[0] < 0:
			if schiff.hafen == 3:
				danach[0] = a.wirtschaft.abgeliefert.size()
			else:
				vorher[0] = a.wirtschaft.abgeliefert.size()
	a.laufen(T + 2 * TAGE, beobachte)
	assert_int(vorher[0]).is_equal(0)
	assert_int(danach[0]).is_equal(1)
	var meldung: WaDouble.Ablieferung = a.wirtschaft.abgeliefert[0]
	assert_int(meldung.besitzer).is_equal(1)
	assert_int(meldung.herkunft).is_equal(1)
	assert_int(meldung.ziel).is_equal(3)
	assert_int(meldung.menge).is_equal(120)
	assert_int(a.huelle.anzahl(&"ladung_abgeben")).is_greater(0)
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)


# AC-51: Wird K an Hafen 2 unzugeteilt, kommt ladung_zurueck(2, posten) genau einmal; die Ladung wartet dort mit
# besitzer 1, und ein anderes K von Besitzer 1 auf L lädt sie. Schiff 1 hält die Linie bedient (Regel 15); Schiff 2
# trägt die Ladung und scheidet zuerst aus (größere Quelle). Ein Schiff Am Kai gibt die Posten erst am Ende des
# Ausscheidens zurück, also in derselben Liegezeit an Hafen 2.
func test_ac51_unzugeteiltes_schiff_gibt_posten_genau_einmal_zurueck_und_anderes_k_laedt() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen(_phasen)
	a.basis.fracht.zustand().ladung_anlegen(1, 3, 60, BESITZER, 1, T)
	a.schiff_zuteilen(1, 3, 1)
	a.schiff_zuteilen(2, 1, 2)
	var anderes: Schiff = a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(1))
	var traeger: Schiff = a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(2))
	var stand: Dictionary = {"gesenkt": false, "wartend_besitzer": -1, "wartend_menge": -1, "zurueck_dabei": -1}
	var senken: Callable = func(e: Ereignis) -> void:
		if not stand["gesenkt"] and e.quelle == traeger.quelle and e.art == SchiffeSystem.EREIGNIS_ANKUNFT \
				and traeger.hafen == 2:
			assert_int(traeger.ladung_teu()).is_equal(60)
			stand["gesenkt"] = true
			a.basis.schiffe.schiffszahl_teilwirkung(BESITZER, FrachtSchiffeAufbau.LINIE, 1)
		if stand["gesenkt"] and stand["wartend_besitzer"] == -1 and a.huelle.anzahl(&"ladung_zurueck") == 1:
			var w: Array[Ladung] = _wartende_an(a, 2)
			if w.size() == 1:
				stand["wartend_besitzer"] = w[0].besitzer
				stand["wartend_menge"] = w[0].menge
	a.laufen(T + 3 * TAGE, senken)
	assert_bool(stand["gesenkt"] as bool).is_true()
	assert_int(traeger.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.huelle.anzahl(&"ladung_zurueck")).is_equal(1)
	var rueck: Dictionary = a.huelle.aufrufe.filter(
			func(x: Dictionary) -> bool: return x["methode"] == &"ladung_zurueck")[0]
	assert_int(rueck["hafen"] as int).is_equal(2)
	var posten: Array = rueck["posten"] as Array
	assert_int(posten.size()).is_equal(1)
	assert_int((posten[0] as Posten).menge_teu).is_equal(60)
	assert_int(stand["wartend_besitzer"] as int).is_equal(BESITZER)
	assert_int(stand["wartend_menge"] as int).is_equal(60)
	# Das andere K hat die Ladung später dort geladen: sie wartet nicht mehr und fährt oder ist abgeliefert.
	assert_int(_wartende_an(a, 2).size()).is_equal(0)
	assert_int(a.wirtschaft.summe_teu(BESITZER)).is_equal(60)
	assert_int(anderes.quelle).is_not_equal(traeger.quelle)
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)


func _nichts(_e: Ereignis) -> void:
	pass
