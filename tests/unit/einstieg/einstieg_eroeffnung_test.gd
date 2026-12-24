## Ablauf der Eröffnung (einstieg/023; GDD Einstieg Regeln 5, 7 und 8, AC-7, AC-8, AC-17, AC-31; EI-UX-AC-6, -7, -8, -33).
extends GdUnitTestSuite

const T_START: int = 1_000_000
const REISE_S: int = 9750
const T_ANKUNFT: int = T_START + REISE_S

var _einstieg: Einstieg
var _anschluss: FakeKarte
var _ablauf: Eroeffnung
var _gezeigt: Array[EinstiegTeil1.Schritt]
var _enden: int


func before_test() -> void:
	_anschluss = FakeKarte.new()
	_ablauf_bauen()


func _roh() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(EinstiegTexte.DATEI))


# Einstieg nach der Gründung: Zustand Teil 1, `teil1_fertig` false.
func _ablauf_bauen() -> void:
	_einstieg = Einstieg.new(null)
	_einstieg.ist_app = true
	_einstieg.fortschritt = EinstiegFortschritt.new()
	_einstieg.auf_ladeergebnis(&"L2")
	_einstieg.welt_angelegt(&"ok")
	_einstieg.kern_ist_live()
	_einstieg.gruendung_blatt_abgeglitten()
	_ablauf = Eroeffnung.new(_einstieg, _anschluss, EroeffnungWerte.aus_text(JSON.stringify(_roh())),
			TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI)))
	_gezeigt = []
	_enden = 0
	_ablauf.schritt_gezeigt.connect(func(s: EinstiegTeil1.Schritt) -> void: _gezeigt.append(s))
	_ablauf.beendet.connect(func() -> void: _enden += 1)


func _spalte(feld: String) -> Array:
	return _gezeigt.map(func(s: EinstiegTeil1.Schritt) -> String: return s.get(feld))


# Ganze Eröffnung ohne „Überspringen“ in Bildern zu [param bild_ms].
func _durchlaufen(bild_ms: float = 100.0) -> void:
	_ablauf.beginnen()
	_ablauf.weiter()
	for _i: int in ceili(17000.0 / bild_ms):
		_ablauf.fortschreiben(bild_ms)
	_ablauf.weiter()


func test_datei_ist_gueltig_und_fehlende_felder_ergeben_null() -> void:
	assert_object(EroeffnungWerte.aus_text(JSON.stringify(_roh()))).is_not_null()
	for feld: String in ["szenen", "leinen_los", "zeitraffer", "kasse", "plus", "rueckblick", "beladen_ms", "fahrt_ms", "loeschen_ms"]:
		var d: Dictionary = _roh()
		(d["eroeffnung"] as Dictionary).erase(feld)
		assert_object(EroeffnungWerte.aus_text(JSON.stringify(d))).override_failure_message(feld).is_null()
	for szene: StringName in EroeffnungWerte.SZENEN:
		for platz: String in EroeffnungWerte.SZENEN[szene]:
			var d: Dictionary = _roh()
			var eintrag: Dictionary = d["eroeffnung"]["szenen"][String(szene)]
			eintrag["titel"] = String(eintrag["titel"]).replace(platz, "x")
			eintrag["text"] = String(eintrag["text"]).replace(platz, "x")
			assert_object(EroeffnungWerte.aus_text(JSON.stringify(d))).override_failure_message(platz).is_null()


func test_dauern_entsprechen_den_startwerten_des_gdd() -> void:
	var w: EroeffnungWerte = EroeffnungWerte.aus_text(JSON.stringify(_roh()))

	assert_array([w.beladen_ms, w.fahrt_ms, w.loeschen_ms]).is_equal([3400, 9000, 4400])


func test_ac1_app_zeigt_vier_szenen_woertlich() -> void:
	_durchlaufen()

	assert_array(_spalte("art")).is_equal([&"bereit", &"beladen", &"fahrt", &"ankunft"])
	assert_array(_spalte("titel")).is_equal(["Hamburg wartet auf dich", "Deine erste Fahrt", "Leinen los nach Rotterdam",
			"Angekommen in Rotterdam"])
	assert_array(_spalte("text")).is_equal([
		"Deine Reederei Nordlicht ist gegründet: ein Schiff, eine Linie, 100 000 in der Kasse.",
		"Hamburg belädt deinen Küstenfrachter.",
		"In echt dauert das fast drei Stunden. Heute siehst du es im Zeitraffer.",
		"Die Ladung geht an Land und bringt Einnahmen. In die Kasse kommen sie mit der nächsten Abrechnung.",
	])
	assert_array(_spalte("links")).is_equal(["", "Überspringen", "Überspringen", ""])
	assert_array(_spalte("rechts")).is_equal(["Leinen los", "", "", "Weiter ›"])
	assert_array(_spalte("zaehler")).is_equal(["", "", "", ""])


func test_ac1_beladen_endet_nach_3400_und_fahrt_nach_weiteren_9000_ms() -> void:
	_ablauf.beginnen()
	_ablauf.fortschreiben(600_000.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("bereit")

	_ablauf.weiter()
	_ablauf.fortschreiben(3399.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("beladen")
	_ablauf.fortschreiben(1.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("fahrt")
	_ablauf.fortschreiben(8999.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("fahrt")
	_ablauf.fortschreiben(1.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("ankunft")
	_ablauf.fortschreiben(600_000.0)
	assert_str(String(_ablauf.schritt().art)).is_equal("ankunft")
	assert_int(_enden).is_equal(0)


func test_ac1_ein_langes_bild_verlaengert_die_folge_nicht() -> void:
	_ablauf.beginnen()
	_ablauf.weiter()
	_ablauf.fortschreiben(3400.0 + 4500.0)

	assert_str(String(_ablauf.schritt().art)).is_equal("fahrt")
	assert_int(_anschluss.zeiten.back()).is_equal(T_START + 4875)


func test_ac1_im_tab_folgt_das_band_mit_dem_schlusswort() -> void:
	_anschluss.band = true
	_durchlaufen()

	assert_str(String(_ablauf.schritt().art)).is_equal("hinweisband")
	assert_str(_ablauf.schritt().titel).is_equal("Probe im Browser")
	assert_str(_ablauf.schritt().text).is_equal(
			"Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.")
	assert_str(_ablauf.schritt().links).is_equal("")
	assert_str(_ablauf.schritt().rechts).is_equal("Los geht’s")
	assert_str(_ablauf.schritt().zaehler).is_equal("")
	assert_object(_ablauf.kopf()).is_null()


func test_ac1_werte_bleiben_wenn_sich_die_kasse_waehrend_der_eroeffnung_aendert() -> void:
	_ablauf.beginnen()
	_anschluss.kasse_roh = 77
	_anschluss.erloes_roh = 88
	_ablauf.weiter()
	_ablauf.ueberspringen()

	assert_str(_ablauf.kopf().kasse).is_equal("100 000")
	assert_str(_ablauf.kopf().erloes).is_equal("6 300")
	assert_int(_anschluss.gelesen).is_equal(1)


func test_ac1_der_erloes_steht_erst_nach_dem_loeschen_und_nie_in_der_kasse() -> void:
	_ablauf.beginnen()
	_ablauf.weiter()
	assert_str(_ablauf.kopf().erloes).is_equal("")
	_ablauf.fortschreiben(3400.0 + 9000.0 + 4399.0)
	assert_str(_ablauf.kopf().erloes).is_equal("6 300")
	assert_bool(_ablauf.kopf().erloes_steht).is_false()
	assert_array(_anschluss.erloese).is_empty()

	_ablauf.fortschreiben(1.0)
	assert_bool(_ablauf.kopf().erloes_steht).is_true()
	assert_str(_ablauf.kopf().kasse).is_equal("100 000")
	assert_array(_anschluss.erloese).is_equal(["6 300"])


func test_kopf_nennt_je_szene_zeit_und_zeitraffer() -> void:
	_ablauf.beginnen()
	assert_int(_ablauf.kopf().t_s).is_equal(T_START)
	assert_bool(_ablauf.kopf().zeitraffer).is_false()
	_ablauf.weiter()
	assert_int(_ablauf.kopf().t_s).is_equal(T_START)
	assert_bool(_ablauf.kopf().zeitraffer).is_false()
	_ablauf.fortschreiben(3400.0 + 4500.0)
	assert_int(_ablauf.kopf().t_s).is_equal(T_START + 4875)
	assert_int(_ablauf.kopf().t_von_s).is_equal(T_START)
	assert_int(_ablauf.kopf().t_bis_s).is_equal(T_ANKUNFT)
	assert_bool(_ablauf.kopf().zeitraffer).is_true()
	_ablauf.ueberspringen()
	assert_int(_ablauf.kopf().t_s).is_equal(T_ANKUNFT)
	assert_bool(_ablauf.kopf().zeitraffer).is_false()


func test_ac2_ueberspringen_fuehrt_ins_schlussbild_und_nie_darueber_hinaus() -> void:
	for vorher_ms: float in [0.0, 1700.0, 3400.0, 9000.0]:
		_anschluss = FakeKarte.new()
		_ablauf_bauen()
		_ablauf.beginnen()
		_ablauf.weiter()
		_ablauf.fortschreiben(vorher_ms)
		_ablauf.ueberspringen()
		_ablauf.ueberspringen()

		assert_str(String(_ablauf.schritt().art)).is_equal("ankunft")
		assert_bool(_ablauf.kopf().erloes_steht).is_true()
		assert_int(_anschluss.zeiten.back()).is_equal(T_ANKUNFT)
		assert_array(_anschluss.umschlaege.back()).is_equal([2, &"loeschen", 1000, 120])
		assert_array(_anschluss.erloese).is_equal(["6 300"])
		assert_bool(_einstieg.fortschritt.teil1_fertig()).is_false()
		assert_int(_enden).is_equal(0)


func test_ac2_ueberspringen_wirkt_nicht_in_bereit_ankunft_und_band() -> void:
	_anschluss.band = true
	_ablauf.beginnen()
	_ablauf.ueberspringen()
	assert_str(String(_ablauf.schritt().art)).is_equal("bereit")
	_ablauf.weiter()
	_ablauf.weiter()
	assert_str(String(_ablauf.schritt().art)).is_equal("beladen")
	_ablauf.ueberspringen()
	_ablauf.weiter()
	_ablauf.ueberspringen()
	assert_str(String(_ablauf.schritt().art)).is_equal("hinweisband")
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_false()


func test_ac2_erst_weiter_in_der_ankunft_beendet_den_teil_in_der_app() -> void:
	_durchlaufen()
	_pruefe_ende()


func test_ac2_erst_das_schlusswort_beendet_den_teil_im_tab() -> void:
	_anschluss.band = true
	_durchlaufen()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_false()
	assert_int(_anschluss.rufe.count("fahrt_beenden")).is_equal(1)

	_ablauf.weiter()
	_pruefe_ende()


func test_ac3_kasse_nach_einem_stichtag_im_vorlauf() -> void:
	_anschluss.kasse_roh = 9_950_000
	_ablauf.beginnen()

	assert_str(_ablauf.schritt().text).contains("99 500 in der Kasse")
	assert_str(_ablauf.kopf().kasse).is_equal("99 500")


func test_ac3_ist_der_erloes_gebucht_fehlt_er_in_der_kopfzeile_und_der_ersatztext_steht() -> void:
	_anschluss.erloes_periode_roh = 0
	_ablauf.beginnen()
	_ablauf.weiter()
	_ablauf.fortschreiben(17000.0)

	assert_str(_ablauf.kopf().erloes).is_equal("")
	assert_str(_ablauf.schritt().titel).is_equal("Angekommen in Rotterdam")
	assert_str(_ablauf.schritt().text).is_equal("Die Ladung geht an Land. Die Einnahmen sind schon in deiner Kasse.")
	assert_array(_anschluss.erloese).is_equal(["6 300"])


func test_ac4_rufe_kommen_in_der_reihenfolge_der_karte() -> void:
	_durchlaufen()

	var folge: Array[String] = []
	for ruf: String in _anschluss.rufe:
		if folge.is_empty() or folge.back() != ruf:
			folge.append(ruf)
	assert_array(folge).is_equal(["bereit", "beginnen", "zeit", "umschlag laden", "zeit", "umschlag loeschen", "erloes",
			"fahrt_beenden", "beenden"])
	assert_array(_anschluss.beginn).is_equal([7, 1, 2])


func test_ac4_umschlag_nennt_die_abgelieferten_teu_und_waechst_bis_zum_ganzen() -> void:
	_durchlaufen()

	for richtung: StringName in [&"laden", &"loeschen"]:
		var teile: Array = _anschluss.umschlaege.filter(func(u: Array) -> bool: return u[1] == richtung)
		var letzter: int = 0
		for u: Array in teile:
			assert_int(u[0]).is_equal(1 if richtung == &"laden" else 2)
			assert_int(u[3]).is_equal(120)
			assert_int(u[2]).is_greater_equal(letzter)
			letzter = u[2]
		assert_int(letzter).is_equal(1000)


func test_ac4_die_gezeigte_zeit_laeuft_nie_rueckwaerts_und_folgt_der_formel() -> void:
	_durchlaufen(16.7)
	assert_int(_anschluss.zeiten.front()).is_equal(T_START)
	assert_int(_anschluss.zeiten.back()).is_equal(T_ANKUNFT)
	for i: int in range(1, _anschluss.zeiten.size()):
		assert_int(_anschluss.zeiten[i]).is_greater_equal(_anschluss.zeiten[i - 1])


func test_ein_reedereiname_mit_klammern_bleibt_unveraendert() -> void:
	_anschluss.reederei = "A {kasse} {hafen_a} B"
	_ablauf.beginnen()

	assert_str(_ablauf.schritt().text).starts_with("Deine Reederei A {kasse} {hafen_a} B ist gegründet")


func test_weiter_vor_dem_ende_des_loeschens_zeigt_den_erloes_vor_dem_ende() -> void:
	_ablauf.beginnen()
	_ablauf.weiter()
	_ablauf.fortschreiben(3400.0 + 9000.0 + 100.0)
	_ablauf.weiter()

	assert_array(_anschluss.rufe.slice(-3)).is_equal(["erloes", "fahrt_beenden", "beenden"])
	_pruefe_ende()


func test_ohne_abgeschlossene_erste_fahrt_entfaellt_die_eroeffnung() -> void:
	_anschluss.t_ankunft = T_START
	await assert_error(func() -> void: _ablauf.beginnen()) \
			.is_push_error("Eröffnung entfällt: keine abgeschlossene erste Fahrt")

	assert_bool(_ablauf.laeuft()).is_false()
	assert_array(_gezeigt).is_empty()
	assert_array(_anschluss.rufe).is_empty()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_true()
	assert_str(String(_einstieg.zustand())).is_equal("bereit")


func _pruefe_ende() -> void:
	_ablauf.weiter()
	_ablauf.ueberspringen()
	_ablauf.fortschreiben(1000.0)
	assert_int(_enden).is_equal(1)
	assert_int(_anschluss.rufe.count("fahrt_beenden")).is_equal(1)
	assert_int(_anschluss.rufe.count("beenden")).is_equal(1)
	assert_bool(_ablauf.laeuft()).is_false()
	assert_object(_ablauf.kopf()).is_null()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_true()
	assert_str(String(_einstieg.zustand())).is_equal("bereit")


# `FAKE_KARTE`: merkt sich jeden Ruf. Ein Hafen-Rechteck fragt der Ablauf nie ab; ohne eines läuft er also gleich.
class FakeKarte extends EroeffnungAnschluss:
	var rufe: Array[String] = []
	var zeiten: Array[int] = []
	var umschlaege: Array[Array] = []
	var erloese: Array[String] = []
	var beginn: Array[int] = []
	var gelesen: int = 0
	var band: bool = false
	var reederei: String = "Nordlicht"
	var kasse_roh: int = 10_000_000
	var erloes_roh: int = 630_000
	var erloes_periode_roh: int = 630_000
	var t_ankunft: int = T_ANKUNFT

	func werte() -> EroeffnungAnschluss.Werte:
		gelesen += 1
		var w: EroeffnungAnschluss.Werte = EroeffnungAnschluss.Werte.new()
		w.reederei = reederei
		w.schiff = 7
		w.hafen_a = 1
		w.hafen_b = 2
		w.hafen_a_name = "Hamburg"
		w.hafen_b_name = "Rotterdam"
		w.t_start = T_START
		w.t_ankunft = t_ankunft
		w.menge_teu = 120
		w.kasse_roh = kasse_roh
		w.erloes_roh = erloes_roh
		w.erloes_periode_roh = erloes_periode_roh
		return w

	func bereit_zeigen(_schiff: int, _t_s: int) -> void:
		rufe.append("bereit")

	func beginnen(schiff: int, hafen_a: int, hafen_b: int) -> void:
		rufe.append("beginnen")
		beginn = [schiff, hafen_a, hafen_b]

	func zeit_zeigen(t_s: int) -> void:
		rufe.append("zeit")
		zeiten.append(t_s)

	func umschlag_zeigen(hafen: int, richtung: StringName, anteil_pm: int, menge_teu: int) -> void:
		rufe.append("umschlag " + richtung)
		umschlaege.append([hafen, richtung, anteil_pm, menge_teu])

	func erloes_zeigen(_hafen: int, betrag: String) -> void:
		rufe.append("erloes")
		erloese.append(betrag)

	func fahrt_beenden() -> void:
		rufe.append("fahrt_beenden")

	func band_vorhanden() -> bool:
		return band

	func band_zeigen() -> void:
		rufe.append("band")

	func beenden() -> void:
		rufe.append("beenden")
