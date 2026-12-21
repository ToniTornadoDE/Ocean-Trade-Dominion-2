## Zeitraffer-Story 007, L-3 (ADR-0002 §15): Die Quelle für `logbuch` steht nur im Web-Build beim Spielstand und
## beim Lader; headless (Golden-Run) gibt es weder Anmeldung noch Ladequelle, ein Platz ohne `logbuch` legt keinen an.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func _eingaben_mit_bruecke() -> Array:
	var spielstand: Spielstand = Spielstand.new()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.spielstand = spielstand
	var eingaben: Host.Eingaben = Host.Eingaben.new()
	eingaben.systeme_starten = true
	eingaben.speicher = SpeicherBruecke.new(spielstand, null, Callable(), 1)
	eingaben.logbuch_quelle = LogbuchQuelle.new()
	return [e, eingaben]


func test_produktions_eingaben_tragen_logbuch_quelle() -> void:
	var eingaben: Host.Eingaben = _host().produktions_eingaben()
	assert_bool(eingaben.logbuch_quelle is LogbuchQuelle).is_true()
	assert_str(String(eingaben.logbuch_quelle.schluessel())).is_equal("logbuch")


func test_web_lader_kennt_logbuch_quelle() -> void:
	var paar: Array = _eingaben_mit_bruecke()
	var e: Host.Ergebnis = paar[0]
	_host()._lader_bauen(e, paar[1], true)
	assert_object(e.lader).is_not_null()
	assert_bool(e.lader._quellen.has(&"logbuch")).is_true()


func test_headless_lader_ohne_logbuch_quelle() -> void:
	var paar: Array = _eingaben_mit_bruecke()
	var e: Host.Ergebnis = paar[0]
	_host()._lader_bauen(e, paar[1], false)
	assert_object(e.lader).is_not_null()
	assert_bool(e.lader._quellen.has(&"logbuch")).is_false()


func test_headless_ohne_anmeldung_legt_platz_ohne_logbuch_keinen_an() -> void:
	var paar: Array = _eingaben_mit_bruecke()
	var e: Host.Ergebnis = paar[0]
	_host()._anmelden(e, paar[1], false)
	assert_bool(e.spielstand.anmeldefehler().is_empty()).is_true()
	assert_bool(e.spielstand._quellen.has(&"logbuch")).is_false()


func test_web_anmeldung_meldet_logbuch_beim_spielstand_an() -> void:
	var paar: Array = _eingaben_mit_bruecke()
	var e: Host.Ergebnis = paar[0]
	_host()._anmelden(e, paar[1], true)
	assert_bool(e.spielstand._quellen.has(&"logbuch")).is_true()


# simulationskern/073: Der Host meldet die Sichten der Darstellung einmal zentral an; Snapshots tragen dann `wirtschaft`.
func test_sichten_der_darstellung_vereinigen_karte_und_zeitraffer_ohne_doppel() -> void:
	var liste: Array[StringName] = Host.sichten_der_darstellung()
	for schluessel: StringName in Karte.benoetigte_sichten():
		assert_bool(liste.has(schluessel)).is_true()
	assert_bool(liste.has(&"wirtschaft")).is_true()
	var ohne_doppel: Dictionary = {}
	for schluessel: StringName in liste:
		ohne_doppel[schluessel] = true
	assert_int(ohne_doppel.size()).is_equal(liste.size())
