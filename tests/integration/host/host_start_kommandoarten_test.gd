## Prüft die Ladeprüfung der Kommandoart-Nummern beim Start (ADR-0005 §4): Eine Kommandoart, die ein System anmeldet und die
## in der Tabelle `kommandoarten` der Regeldaten fehlt, ist ein Startfehler; der Kern startet dann nicht. Ohne Tabelle
## (leer, etwa in Tests ohne Regeldaten) prüft die Stelle nichts.
extends GdUnitTestSuite

const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10}


## Leerstub mit angemeldeten Kommandoarten.
class KommandoStub extends TestSystemBasis:
	var arten: Array[StringName] = []

	func kommandoarten() -> Array[StringName]:
		return arten


var _fehler: Array[StringName] = []


func _senke(art: StringName) -> void:
	_fehler.append(art)


func _welt() -> WeltLeser:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	return befund.regeln.welt


func _ergebnis(welt: WeltLeser, nummern: Dictionary) -> Host.Ergebnis:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	var regeln: Regeldaten = Regeldaten.new(1, welt, PHASEN, {}, nummern)
	e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln, null, KernEinstellungen.new())
	e.befund = LadeBefund.new()
	e.befund.regeln = regeln
	return e


func _systeme(arten: Array[StringName]) -> Array[Fachsystem]:
	var liste: Array[Fachsystem] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		var s: KommandoStub = KommandoStub.new(schluessel)
		if schluessel == &"liniennetz":
			s.arten = arten
		liste.append(s)
	return liste


func before_test() -> void:
	_fehler = []


func test_fehlende_kommandoart_ist_ein_startfehler_und_der_kern_startet_nicht() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt, {&"takt_setzen": 1})
	var arten: Array[StringName] = [&"takt_setzen", &"linie_aufloesen"]
	assert_bool(HostStart.starten(e, _systeme(arten), welt, _senke)).is_false()
	assert_str(String(e.fehler)).is_equal(String(HostStart.FEHLER_KOMMANDOART))
	assert_array(_fehler).is_equal([HostStart.FEHLER_KOMMANDOART])
	assert_str(e.fehler_grund).contains("linie_aufloesen")
	assert_bool(e.kern.module_in_ordnung().is_empty()).is_true()


func test_fehlende_kommandoarten_listet_jede_art_ohne_nummer_in_systemordnung() -> void:
	var arten: Array[StringName] = [&"takt_setzen", &"linie_aufloesen", &"schiff_kaufen"]
	var fehlend: Array[StringName] = HostStart.fehlende_kommandoarten(_systeme(arten), {&"takt_setzen": 1})
	assert_array(fehlend).is_equal([&"linie_aufloesen", &"schiff_kaufen"])
	assert_array(HostStart.fehlende_kommandoarten(_systeme(arten),
			{&"takt_setzen": 1, &"linie_aufloesen": 2, &"schiff_kaufen": 42})).is_empty()


func test_ohne_tabelle_prueft_die_stelle_nicht() -> void:
	var arten: Array[StringName] = [&"takt_setzen"]
	assert_array(HostStart.fehlende_kommandoarten(_systeme(arten), {})).is_empty()

