## Nachweis Story 005: `messwerte_lesen` liest die fünf Werte des Besitzers 1 über das LesesichtRegister (GDD AC-1 bis
## AC-5, ADR-0006 §3). Nur Werte im Speicher, kein Kern, keine Datei. Testgerüst aus nachweis/002 per `preload`.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T: int = Nw1.BEISPIEL_FENSTER_S

var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _fn: NwEchtform.FrachtEcht
var _lt: NwEchtform.LiniennetzEcht


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_fn = NwEchtform.FrachtEcht.new()
	_lt = NwEchtform.LiniennetzEcht.new()
	_lt.linie_setzen(Nw1.LINIE_A, Nw1.BESITZER_SPIELER)
	_lt.linie_setzen(Nw1.LINIE_B, Nw1.BESITZER_SPIELER)
	_lt.linie_setzen(Nw1.LINIE_KI, Nw1.BESITZER_KI)


func _register(laufzeit_s: int = T, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
		NwSichtSystem.new(Fracht.SCHLUESSEL, _fn),
		NwSichtSystem.new(LiniennetzAbschnitt.SCHLUESSEL, _lt),
	]
	return LesesichtRegister.new(Spielzeit.new(laufzeit_s), systeme)


func _lesen(laufzeit_s: int = T, t: int = T) -> Messwerte:
	return NachweisMessung.messwerte_lesen(_register(laufzeit_s), t)


func test_ac1_betriebsergebnis_aus_erloes_und_betrieb() -> void:
	# Echte Sicht: ein K in der ersten Periode, keine gehaltenen Zeilen, S = 0; der Betrieb folgt aus der Formel.
	var echt: WirtschaftLesesicht = WirtschaftLesesicht.new()
	echt.periode_nummer = 1
	echt.erloese = Nw1.BEISPIEL_ERLOES_LAUFEND
	echt.flotte = {Nw1.KLASSE_K: 1}
	echt.betriebskosten_tag = Nw1.betriebskosten_tag()
	var m: Messwerte = _echt_lesen(echt)
	assert_int(m.betriebskosten).is_equal(Nw1.BEISPIEL_BETRIEB)
	assert_int(m.betriebsergebnis()).is_equal(Nw1.BEISPIEL_ERLOES_LAUFEND - Nw1.BEISPIEL_BETRIEB)
	assert_bool(m.gueltig).is_true()
	assert_int(m.t_s).is_equal(T)


func test_ac1_erloes_summiert_s_und_gehaltene_zeilen() -> void:
	_wa.s_setzen(Nw1.VERLAUF_HAUPT, &"erloes", Nw1.BEISPIEL_S_ERLOES)
	_wa.zeilen_setzen(Nw1.VERLAUF_HAUPT, &"erloes", Nw1.BEISPIEL_Z_ERLOES)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T, Nw1.BEISPIEL_ERLOES_LAUFEND)
	assert_int(_lesen().erloes).is_equal(Nw1.BEISPIEL_ERLOES_KUMULIERT)


func test_ac1_vierzehn_gehaltene_zeilen_gehen_alle_ein() -> void:
	var zeilen: Array[int] = []
	for i: int in Nw1.PERIODEN_MAX:
		zeilen.append(10)
	assert_bool(_wa.zeilen_setzen(Nw1.VERLAUF_HAUPT, &"erloes", zeilen)).is_true()
	assert_int(_lesen().erloes).is_equal(Nw1.PERIODEN_MAX * 10)


func test_ac1_teu_wird_gelesen() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"teu", T, Nw1.BEISPIEL_TEU_HAUPT)
	var m: Messwerte = _lesen()
	assert_int(m.teu_abgeliefert).is_equal(Nw1.BEISPIEL_TEU_HAUPT)
	assert_bool(m.teu_gueltig).is_true()


func test_ac1_kauf_kredit_zins_tilgung_aendern_das_betriebsergebnis_nicht() -> void:
	var echt: WirtschaftLesesicht = WirtschaftLesesicht.new()
	echt.periode_nummer = 1
	var arten: Array[int] = [HauptbuchZeile.Art.ERLOES, HauptbuchZeile.Art.BETRIEB]
	for art: int in arten:
		var z: HauptbuchZeile = HauptbuchZeile.new()
		z.periodennummer = 0
		z.art = art
		z.betrag = Nw1.TESTWERT_GROSS if art == HauptbuchZeile.Art.ERLOES else Nw1.TESTWERT_KLEIN
		echt.hauptbuch.append(z)
	var ohne: int = _echt_lesen(echt).betriebsergebnis()
	var fremde: Array[int] = [HauptbuchZeile.Art.KAUF, HauptbuchZeile.Art.KREDIT, HauptbuchZeile.Art.ZINS,
			HauptbuchZeile.Art.TILGUNG]
	for art: int in fremde:
		var z: HauptbuchZeile = HauptbuchZeile.new()
		z.periodennummer = 0
		z.art = art
		z.betrag = Nw1.BEISPIEL_ERLOES_KI
		echt.hauptbuch.append(z)
	assert_int(ohne).is_equal(Nw1.TESTWERT_GROSS - Nw1.TESTWERT_KLEIN)
	assert_int(_echt_lesen(echt).betriebsergebnis()).is_equal(ohne)


func _echt_lesen(echt: WirtschaftLesesicht) -> Messwerte:
	var systeme: Array[Fachsystem] = [NwSichtSystem.new(Wirtschaft.SCHLUESSEL, echt)]
	systeme.append(NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr))
	return NachweisMessung.messwerte_lesen(LesesichtRegister.new(Spielzeit.new(T), systeme), T)


func test_ac2_besitzer_2_aendert_keinen_wert() -> void:
	_sr.wartezeit[Nw1.BESITZER_SPIELER] = Nw1.BEISPIEL_WARTEZEIT_S
	_fn.setzen(Nw1.LINIE_A, 0, 1, Nw1.BEISPIEL_WARTEND_HAUPT)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T, Nw1.BEISPIEL_ERLOES_LAUFEND)
	var vorher: Messwerte = _lesen()
	_sr.wartezeit[Nw1.BESITZER_KI] = Nw1.BEISPIEL_WARTEZEIT_KI_S
	_fn.setzen(Nw1.LINIE_KI, 0, 1, Nw1.BEISPIEL_WARTEND_KI)
	var nachher: Messwerte = _lesen()
	assert_int(nachher.wartezeit_kai_s).is_equal(Nw1.BEISPIEL_WARTEZEIT_S)
	assert_int(nachher.fracht_wartend_teu).is_equal(Nw1.BEISPIEL_WARTEND_HAUPT)
	assert_int(nachher.wartezeit_kai_s).is_equal(vorher.wartezeit_kai_s)
	assert_int(nachher.fracht_wartend_teu).is_equal(vorher.fracht_wartend_teu)
	assert_int(nachher.erloes).is_equal(vorher.erloes)


func test_ac2_erloes_von_besitzer_2_geht_nicht_ein() -> void:
	# Die Wirtschaftssicht gehört dem Konto des Besitzers 1; ein Hauptbuch-Eintrag von Besitzer 2 im selben Verlauf
	# (anderes Konto) erscheint nicht in der Sicht, und `besitzer` der Sicht bleibt 1.
	var echt: WirtschaftLesesicht = WirtschaftLesesicht.new()
	echt.besitzer = Nw1.BESITZER_SPIELER
	echt.periode_nummer = 1
	echt.erloese = Nw1.BEISPIEL_ERLOES_LAUFEND
	var ki_konto: WirtschaftLesesicht = WirtschaftLesesicht.new()
	ki_konto.besitzer = Nw1.BESITZER_KI
	ki_konto.erloese = Nw1.BEISPIEL_ERLOES_KI
	assert_int(_echt_lesen(echt).erloes).is_equal(Nw1.BEISPIEL_ERLOES_LAUFEND)
	assert_int(_echt_lesen(ki_konto).erloes).is_equal(Nw1.BEISPIEL_ERLOES_KI)
	assert_int(_echt_lesen(echt).erloes).is_equal(Nw1.BEISPIEL_ERLOES_LAUFEND)


func test_ac2_fracht_summiert_ueber_eigene_linien_beide_richtungen_und_haefen() -> void:
	_fn.setzen(Nw1.LINIE_A, 0, 1, 4)
	_fn.setzen(Nw1.LINIE_A, 1, 2, 3)
	_fn.setzen(Nw1.LINIE_B, 0, 2, 3)
	assert_int(_lesen().fracht_wartend_teu).is_equal(Nw1.BEISPIEL_WARTEND_HAUPT)


func test_fracht_an_hafen_ohne_eigene_linie_zaehlt_nicht() -> void:
	_fn.setzen(Nw1.LINIE_A, 0, 1, Nw1.BEISPIEL_WARTEND_HAUPT)
	_fn.hafen_ohne_linie(Nw1.HAFEN_OHNE_LINIE)
	assert_int(_lesen().fracht_wartend_teu).is_equal(Nw1.BEISPIEL_WARTEND_HAUPT)


func test_welt_ladung_auf_eigener_linie_zaehlt() -> void:
	# `linie_wartend` zählt Welt-Ladung und Ladung des Linienbesitzers, deren Wegplan die Linie nennt.
	_fn.setzen(Nw1.LINIE_B, 1, 3, Nw1.BEISPIEL_WARTEND_KONTROLLE)
	assert_int(_lesen().fracht_wartend_teu).is_equal(Nw1.BEISPIEL_WARTEND_KONTROLLE)


func test_ladung_auf_linie_von_besitzer_2_zaehlt_nicht() -> void:
	_fn.setzen(Nw1.LINIE_KI, 0, 1, Nw1.BEISPIEL_WARTEND_KI)
	assert_int(_lesen().fracht_wartend_teu).is_equal(0)


func test_ac3_zweimal_dieselben_werte_mitten_in_einer_periode() -> void:
	var mitte: int = Nw1.SEKUNDE_MITTE_PERIODE_S
	_wa.s_setzen(Nw1.VERLAUF_HAUPT, &"erloes", Nw1.TESTWERT_KLEIN)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", mitte, Nw1.TESTWERT_KLEIN + 2)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"betrieb", mitte, Nw1.TESTWERT_KLEIN - 2)
	_sr.wartezeit[Nw1.BESITZER_SPIELER] = Nw1.TESTWERT_KLEIN
	_fn.setzen(Nw1.LINIE_A, 0, 1, 2)
	var a: Messwerte = _lesen(mitte, mitte)
	var b: Messwerte = _lesen(mitte, mitte)
	assert_int(a.erloes).is_equal(Nw1.TESTWERT_KLEIN * 2 + 2)
	for feld: String in ["erloes", "teu_abgeliefert", "betriebskosten", "wartezeit_kai_s", "fracht_wartend_teu", "gueltig", "t_s"]:
		assert_that(a.get(feld)).is_equal(b.get(feld))


func test_ac3_sekunde_t_gilt_nicht_die_laufzeit() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T, Nw1.TESTWERT_GROSS)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T - 100, Nw1.TESTWERT_KLEIN)
	var m: Messwerte = _lesen(T - 1, T)
	assert_int(m.erloes).is_equal(Nw1.TESTWERT_GROSS)
	# Die Schiffe-Sicht liest zur Laufzeit, nicht zu t: der Messwert gilt dann nicht.
	assert_bool(m.gueltig).is_false()
	assert_bool(m.wartezeit_zur_sekunde).is_false()


func test_ac3_wartezeit_zur_laufzeit_wird_gekennzeichnet() -> void:
	_sr.wartezeit[Nw1.BESITZER_SPIELER] = Nw1.TESTWERT_KLEIN
	assert_bool(_lesen(T, T).wartezeit_zur_sekunde).is_true()
	assert_bool(_lesen(T - 1, T).wartezeit_zur_sekunde).is_false()
	assert_bool(_lesen(T, T).gueltig).is_true()
	assert_bool(_lesen(T - 1, T).gueltig).is_false()


func test_ac4_gesaettigter_erloes_summand_macht_ungueltig() -> void:
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, &"erloes")
	assert_bool(_lesen().gueltig).is_false()


func test_ac4_gesaettigter_betrieb_summand_macht_ungueltig() -> void:
	_wa.l_saettigen(Nw1.VERLAUF_HAUPT, &"betrieb", T)
	assert_bool(_lesen().gueltig).is_false()


func test_ac4_gesaettigter_teu_summand_laesst_gueltig_stehen() -> void:
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, &"teu")
	var m: Messwerte = _lesen()
	assert_bool(m.gueltig).is_true()
	assert_bool(m.teu_gueltig).is_false()


func test_fehlende_sichten_sind_ungueltig_und_null() -> void:
	var leer: Array[Fachsystem] = []
	var m: Messwerte = NachweisMessung.messwerte_lesen(LesesichtRegister.new(Spielzeit.new(T), leer), T)
	assert_bool(m.gueltig).is_false()
	assert_int(m.erloes).is_equal(0)
	assert_int(m.fracht_wartend_teu).is_equal(0)
