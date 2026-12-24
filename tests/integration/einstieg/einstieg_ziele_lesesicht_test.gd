## Prüft [EinstiegZiele.Eingang] an den echten Systemen (einstieg/025, AC-1 und AC-2; ADR-0007 §2): Lesesichten von
## Liniennetz, Schiffen, Investitionen, Wirtschaft und Identität nach der Gründung, Preise und Häfen aus den Weltdaten.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const SPIELER: int = 1
const HAMBURG: int = 1
const NEW_YORK: int = 3
const STUNDE: int = 3600

var _befund: LadeBefund
var _register: LesesichtRegister
var _systeme: Array[Fachsystem]


func before_test() -> void:
	_befund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(_befund.ist_gueltig()).is_true()
	_systeme = []
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var angebot: Dictionary = {}
	for s: Fachsystem in HostSysteme.bauen(_befund, KernEinstellungen.new()):
		if [&"identitaet", &"ki", &"ereignisse"].has(s.schluessel()):
			continue
		_systeme.append(s)
		s.fehler_port_setzen(FehlerPort.new(fehler))
		if s is Wirtschaft:
			angebot[ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi")] = (s as Wirtschaft).api()
		elif s is SchiffeSystem:
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi")] = (s as SchiffeSystem).api()
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"UmlaufQuelle")] = (s as SchiffeSystem).umlauf_quelle()
		elif s is Liniennetz:
			angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = (s as Liniennetz).api()
		elif s is Engpass:
			angebot[ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi")] = (s as Engpass).api()
		elif s is Fracht:
			angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = (s as Fracht).api()
	for s: Fachsystem in _systeme:
		s.apis_verdrahten(ApiRegister.new(s.schluessel(), angebot))
	_register = LesesichtRegister.new(Spielzeit.new(Szenario.T_W), _systeme)
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(Besitz.new(), FehlerPort.new(fehler))
	for s: Fachsystem in _systeme:
		s.startzustand_anlegen(gruendung, _register)


func _eingang() -> EinstiegZiele.Eingang:
	var identitaet: IdentitaetLesesicht = IdentitaetLesesicht.new()
	identitaet.heimathafen = HAMBURG
	identitaet.heimatregion = 1
	var e: EinstiegZiele.Eingang = EinstiegZiele.Eingang.new()
	e.besitzer = SPIELER
	e.regeldaten_lesen(_befund.regeln.welt, _befund.liniennetz_regeldaten, _befund.investitionen_regeldaten)
	e.sichten_lesen(_register.sicht(&"liniennetz"), _register.sicht(&"schiffe"), _register.sicht(&"investitionen"),
			_register.sicht(&"wirtschaft"), identitaet)
	return e


func _werte() -> ZieleWerte:
	return ZieleWerte.aus_text(FileAccess.get_file_as_string(ZieleWerte.DATEI))


func test_nach_der_gruendung_steht_z1_auf_der_startlinie() -> void:
	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(_eingang(), _werte())

	assert_str(w.ziel).is_equal(EinstiegZiele.Z1)
	assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_A)
	var linie: LiniennetzLesesicht.LinienSicht = (_register.sicht(&"liniennetz") as LiniennetzLesesicht).linie(w.linie)
	assert_int(linie.besitzer).is_equal(SPIELER)
	assert_int(linie.haefen[0]).is_equal(HAMBURG)
	assert_int(w.takt_alt_h).is_equal(24)
	assert_int(w.takt_neu_h).is_equal(12)
	assert_int(w.linie).is_greater(0)


func test_dichterer_takt_der_echten_linie_erfuellt_z1_und_z3_rechnet_mit_echten_preisen() -> void:
	var vorher: EinstiegZiele.Wahl = EinstiegZiele.waehlen(_eingang(), _werte())
	for s: Fachsystem in _systeme:
		if s is Liniennetz:
			(s as Liniennetz).zustand().linie(vorher.linie).takt_stufe = 1
	var e: EinstiegZiele.Eingang = _eingang()
	assert_str(EinstiegZiele.waehlen(e, _werte()).ziel).is_equal(EinstiegZiele.Z2)
	assert_str(EinstiegZiele.erfuellt(vorher, e, _werte()).text).is_equal(EinstiegZiele.TEXT_TAKT_ERFUELLT_DOPPELT)
	e.teil2_fertig = true

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_A)
	assert_int(w.summe).is_equal(6_000_000 + 2_000_000 + 7_200_000)
	assert_int(w.fernhafen).is_equal(NEW_YORK)
	var kasse: int = (_register.sicht(&"wirtschaft") as WirtschaftLesesicht).kasse_von(SPIELER)
	assert_int(w.gespart).is_equal(mini(kasse, w.summe))
	assert_int(w.offen).is_equal(0)


func test_die_regionen_der_haefen_kommen_aus_den_weltdaten() -> void:
	var e: EinstiegZiele.Eingang = _eingang()

	assert_int(e.hafen_region.size()).is_equal(_befund.regeln.welt.haefen().size())
	assert_int(e.hafen_region[HAMBURG]).is_equal(1)
	assert_int(e.hafen_region[NEW_YORK]).is_equal(2)
	assert_int(e.schwelle_s).is_equal(24 * STUNDE)
	assert_int(e.preis_region_erste).is_equal(6_000_000)


func test_ohne_sichten_meldet_die_auswahl_keinen_wert() -> void:
	var e: EinstiegZiele.Eingang = EinstiegZiele.Eingang.new()
	e.besitzer = SPIELER
	e.sichten_lesen(null, null, null, null, null)

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_B)
	assert_int(w.preis_linie).is_equal(EinstiegZiele.KEIN_WERT)
	assert_bool(w.kauf_gedeckt).is_false()
