## Fracht Story 028, AC-50: Umladen über zwei Linien mit echtem Schiffe, Engpass und Fracht (GDD Regeln 7 bis 11;
## TR-fracht-007, TR-fracht-008). Netz `WP`, Wirtschaft ist ein [WaDouble].
extends GdUnitTestSuite

const T: int = FrachtSchiffeAufbau.T
const TAGE: int = 86400
const L: int = FrachtSchiffeAufbau.WP_L
const M: int = FrachtSchiffeAufbau.WP_M

# Ereignisphasen einmal laden und für alle Tests behalten.
var _phasen: Dictionary = {}


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phasen = befund.regeln.ereignisphasen()


func _nichts(_e: Ereignis) -> void:
	pass


# AC-50: 40 TEU Welt-Ladung von Hafen 2 nach 5 fahren auf L bis 3, warten dort mit besitzer 1, fahren auf M bis 5;
# die Wirtschaft hört genau einmal fracht_abgeliefert(1, 2, 5, 40). Die Erhaltungssumme gilt nach jedem Ereignis.
func test_ac50_ladung_wird_ueber_umstieg_in_hafen_3_abgeliefert() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen_wp(_phasen)
	a.basis.fracht.zustand().ladung_anlegen(2, 5, 40, 0, 2, T - 100)
	var schiff_l: Schiff = a.schiff_zuteilen_wp(FrachtSchiffeAufbau.schiff_quelle(1), 1, 2, L, 1)
	var schiff_m: Schiff = a.schiff_zuteilen_wp(FrachtSchiffeAufbau.schiff_quelle(2), 1, 3, M, 1)
	var stand: Dictionary = {"summe_falsch": 0, "ereignisse": 0, "umstieg_besitzer": -1, "umstieg_menge": -1,
			"fahrt_l": false, "fahrt_m": false, "summe": a.teu_summe(), "m_abgeholt_nach_umstieg": false}
	var pruefen: Callable = func(_e: Ereignis) -> void:
		stand["ereignisse"] = (stand["ereignisse"] as int) + 1
		if a.teu_summe() != 40:
			stand["summe_falsch"] = (stand["summe_falsch"] as int) + 1
		if schiff_l.ladung_teu() == 40:
			stand["fahrt_l"] = true
		if schiff_m.ladung_teu() == 40:
			stand["fahrt_m"] = true
		if stand["umstieg_besitzer"] == -1:
			for l: Ladung in a.basis.fracht.zustand().wartende():
				if l.hafen == 3:
					stand["umstieg_besitzer"] = l.besitzer
					stand["umstieg_menge"] = l.menge
	a.laufen(T + 6 * TAGE, pruefen)
	assert_int(stand["ereignisse"] as int).is_greater(5)
	assert_int(stand["summe_falsch"] as int).is_equal(0)
	assert_bool(stand["fahrt_l"] as bool).is_true()
	assert_int(stand["umstieg_besitzer"] as int).is_equal(1)
	assert_int(stand["umstieg_menge"] as int).is_equal(40)
	assert_bool(stand["fahrt_m"] as bool).is_true()
	assert_int(a.wirtschaft.abgeliefert.size()).is_equal(1)
	var meldung: WaDouble.Ablieferung = a.wirtschaft.abgeliefert[0]
	assert_int(meldung.besitzer).is_equal(1)
	assert_int(meldung.herkunft).is_equal(2)
	assert_int(meldung.ziel).is_equal(5)
	assert_int(meldung.menge).is_equal(40)
	assert_int(a.teu_summe()).is_equal(40)
	assert_int(a.basis.fracht.zustand().ladungen().size()).is_equal(0)
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)
