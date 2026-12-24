## Ablauf von Teil 2 und „Einstieg wiederholen“ ohne Host (einstieg/018 bis 020; GDD Einstieg Regeln 9 bis 11 und 13, AC-10,
## AC-11, AC-13, AC-17, AC-18; EI-UX-AC-22).
extends GdUnitTestSuite


class FakeAnschluss extends Teil2Anschluss:
	var rufe: Array[String] = []
	var steht: bool = true
	var ort: Teil2Anschluss.Ort = Teil2Anschluss.Ort.new()


	func waehlen(index: int) -> Teil2Anschluss.Ort:
		rufe.append("waehlen %d" % index)
		return ort


	func steht_noch() -> bool:
		return steht


	func welt_zeigen() -> void:
		rufe.append("welt")


	func marke_zeigen() -> void:
		rufe.append("marke")


	func sheet_oeffnen() -> void:
		rufe.append("sheet")


	func beenden() -> void:
		rufe.append("beenden")


class FakeQuellen extends Teil2Quellen:
	var annehmbar: Array[bool] = []
	var ruhe: bool = true


	func entscheidung_in_ruhe() -> bool:
		return ruhe


	func kern_ist_live() -> bool:
		return true


	func brennpunkte_anzahl() -> int:
		return annehmbar.size()


	func ist_bearbeitet(_index: int) -> bool:
		return false


	func hat_annehmbare_massnahme(index: int) -> bool:
		return annehmbar[index]


var _einstieg: Einstieg
var _anschluss: FakeAnschluss
var _quellen: FakeQuellen
var _bedingung: Teil2Bedingung
var _teil: EinstiegTeil2


func before_test() -> void:
	_einstieg = Einstieg.new()
	_einstieg.ist_app = true
	_einstieg.fortschritt = EinstiegFortschritt.new()
	_einstieg.fortschritt.teil1_setzen(true)
	_einstieg.nachweis_schliesszeiten = NachweisSchliesszeiten.new(400, 900, 1600)
	_einstieg.auf_ladeergebnis(&"L1")
	_quellen = FakeQuellen.new()
	_quellen.annehmbar = [false, true]
	_bedingung = _einstieg.teil2_bedingung_bauen(_quellen)
	_anschluss = FakeAnschluss.new()
	_anschluss.ort.art = &"engpass"
	_anschluss.ort.hafen = "Rotterdam"
	_anschluss.ort.linie = "Linie Nord"
	_teil = EinstiegTeil2.new(_einstieg, _anschluss,
			TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI)))
	_bedingung.teil2_beginnt.connect(_teil.beginnen)


func test_der_erste_annehmbare_brennpunkt_kommt_nach_dem_ruf_welt() -> void:
	_bedingung.ruhe_betreten()
	assert_array(_anschluss.rufe).is_equal(["waehlen 1", "welt", "marke"])
	assert_str(_teil.schritt().zaehler).is_equal("1 / 2")
	assert_str(_teil.schritt().links).is_equal("Überspringen")
	assert_str(_teil.schritt().rechts).is_equal("Ansehen")
	assert_str(String(_einstieg.zustand())).is_equal("teil2")


func test_texte_je_art_woertlich() -> void:
	var texte: Dictionary = {
		&"engpass": "Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In Rotterdam ist ein Engpass.",
		&"frachtberg": "Dein erster Brennpunkt. Hier stockt etwas. In Rotterdam türmt sich Fracht für Linie Nord.",
		&"hinkt": "Dein erster Brennpunkt. Hier stockt etwas. Linie Nord fährt nicht im Takt.",
		&"unterbesetzt": "Dein erster Brennpunkt. Hier stockt etwas. Linie Nord hat zu wenige Schiffe für ihren Takt.",
		&"leer": "Dein erster Brennpunkt. Hier stockt etwas. Linie Nord fährt fast leer.",
	}
	for art: StringName in texte:
		_anschluss.ort.art = art
		_teil.beginnen(1)
		assert_str(_teil.schritt().titel).is_equal("Brennpunkt")
		assert_str(_teil.schritt().text).is_equal(texte[art])
		_quellen.ruhe = false
		_teil.abbrechen()
	_teil.beginnen(1)
	_teil.weiter()
	assert_str(_teil.schritt().titel).is_equal("Prognose")
	assert_str(_teil.schritt().text).is_equal(
			"Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.")


func test_ansehen_oeffnet_das_sheet_und_verstanden_setzt_den_wert() -> void:
	_teil.beginnen(1)
	_teil.weiter()
	assert_str(_teil.schritt().zaehler).is_equal("2 / 2")
	assert_str(_teil.schritt().links).is_equal("")
	assert_str(_teil.schritt().rechts).is_equal("Verstanden")
	_teil.ueberspringen()
	assert_bool(_teil.laeuft()).is_true()
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_false()

	_teil.weiter()

	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_true()
	assert_array(_anschluss.rufe).is_equal(["waehlen 1", "welt", "marke", "sheet", "beenden"])
	assert_str(String(_einstieg.zustand())).is_equal("bereit")


func test_ueberspringen_in_t2_1_setzt_den_wert_ohne_sheet() -> void:
	_teil.beginnen(1)
	_teil.ueberspringen()
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_true()
	assert_array(_anschluss.rufe).not_contains(["sheet"])


func test_verschwindet_der_brennpunkt_folgt_der_naechste_oder_keiner() -> void:
	_bedingung.ruhe_betreten()
	_quellen.annehmbar = [true]
	_anschluss.steht = false
	_teil.liste_pruefen()
	assert_bool(_teil.laeuft()).is_true()
	assert_array(_anschluss.rufe).contains(["waehlen 0"])
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_false()

	_quellen.annehmbar = []
	_teil.liste_pruefen()
	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_false()


func test_in_t2_2_bleibt_der_schritt_ohne_brennpunkt_stehen() -> void:
	_teil.beginnen(1)
	_teil.weiter()
	_anschluss.steht = false
	_teil.liste_pruefen()
	assert_bool(_teil.laeuft()).is_true()


func test_wiederholen_zeigt_beide_teile_und_laesst_die_werte() -> void:
	for fertig: bool in [true, false]:
		_einstieg.fortschritt.teil2_setzen(fertig)
		assert_bool(_einstieg.wiederholen()).is_true()
		assert_bool(_einstieg.teil1_steht_an()).is_true()
		_bedingung.ruhe_betreten()
		assert_bool(_teil.laeuft()).override_failure_message("Teil 2 vor Teil 1").is_false()
		_einstieg.teil1_beginnen()
		_einstieg.teil1_beenden()
		assert_bool(_einstieg.teil1_steht_an()).is_false()
		assert_bool(_teil.laeuft()).is_true()
		_teil.ueberspringen()
		assert_bool(_einstieg.fortschritt.teil1_fertig()).is_true()
		assert_bool(_einstieg.fortschritt.teil2_fertig()).is_equal(fertig)
		_bedingung.ruhe_betreten()
		assert_bool(_teil.laeuft()).is_false()


func test_wiederholen_ohne_brennpunkt_endet_mit_teil_1() -> void:
	_einstieg.fortschritt.teil2_setzen(true)
	_quellen.annehmbar = []
	_einstieg.wiederholen()
	_einstieg.teil1_beginnen()
	_einstieg.teil1_beenden()
	_quellen.annehmbar = [true]
	_bedingung.brennpunktliste_geaendert()
	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil2_fertig()).is_true()
