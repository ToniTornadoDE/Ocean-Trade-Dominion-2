## Nachweis Story 032, AC-3 bis AC-6 (ADR-0015 Nachtrag 2026-12-22): Festwerte `umlauf_s`, `ohne_schiff` und `ergebnis_v`
## und ihre Bausteine in der Lesesicht. Das Liniennetz ist ein Double der Liniennetz-Lesesicht im Register (Schlüssel
## `liniennetz`); Wirtschaft und Schiffe wie in den übrigen Nachweis-Tests. Kein Kern, keine Datei.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_ENDE: int = 86_400
const LINIE: int = 5
const UMLAUF_ANNAHME_S: int = 43_200
const UMLAUF_ENDE_S: int = 50_400
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES


## Double der Liniennetz-Lesesicht: eine feste Liste von Linien.
class NetzDouble extends LiniennetzLesesicht:
	var linien_fest: Dictionary = {}

	func hat(quelle: int) -> bool:
		return linien_fest.has(quelle)

	func linie(quelle: int) -> LiniennetzLesesicht.LinienSicht:
		return linien_fest.get(quelle, null)


var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _netz: NetzDouble
var _fehler: FehlerPort
var _eingaben: NachweisFertigstellen.FertigEingaben


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_netz = NetzDouble.new()
	_fehler = FehlerPort.new()
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]


func _linie(umlauf_s: int, lage: int = LageUrteil.Lage.IM_TAKT,
		status: Linie.Status = Linie.Status.AKTIV) -> LiniennetzLesesicht.LinienSicht:
	var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	ls.quelle = LINIE
	ls.status = status
	ls.lage = lage
	ls.umlauf_s = umlauf_s
	return ls


func _neu() -> Nachweis:
	var n: Nachweis = Nachweis.new(KontrollPlaner.new())
	n.fehler_setzen(_fehler)
	var pm: Array[int] = [20, 60, 200]
	n.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	n.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, 21))
	n.skala_geld_quelle_setzen(func() -> int: return 100)
	return n


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
		NwSichtSystem.new(NachweisMessung.SCHLUESSEL_LINIENNETZ, _netz),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


func _kommando(art: StringName) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = Nw1.BESITZER_SPIELER
	k.eingriff_id = 1
	match art:
		&"linie_kaufen":
			k.nutzdaten = {KommandoDienst.NUTZ_NEUE_QUELLEN: [LINIE]}
		&"kai_kaufen":
			k.nutzdaten = {"hafen": 2}
		_:
			k.nutzdaten = {"linie": LINIE, "stufe": 0}
	return k


# Nimmt einen Eingriff an und erreicht das Fensterende des Hauptverlaufs.
func _bis_fensterende(n: Nachweis, art: StringName, umlauf_annahme: int, umlauf_ende: Variant) -> NachweisEintrag:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(1, ERLOES, T_ENDE, 900_000)
	n.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_netz.linien_fest = {LINIE: _linie(umlauf_annahme)} if umlauf_annahme >= 0 else {}
	n.kommando_angenommen(_kommando(art), 0, T_Z + 1, Wirkung.new(), _register(T_Z + 1))
	if umlauf_ende is LiniennetzLesesicht.LinienSicht:
		_netz.linien_fest = {LINIE: umlauf_ende}
	else:
		_netz.linien_fest = {}
	n.zielzeit_bestaetigt(T_ENDE)
	n.fensterende_erreicht(T_ENDE, -1, _register(T_ENDE))
	return n.eintraege()[0]


# AC-4

func test_takt_traegt_den_umlauf_vom_fensterende() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"takt_setzen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S))

	assert_int(e.umlauf_s).is_equal(UMLAUF_ENDE_S)


func test_aufgeloeste_linie_behaelt_den_umlauf_der_annahme() -> void:
	var weg: LiniennetzLesesicht.LinienSicht = _linie(UMLAUF_ENDE_S, LageUrteil.Lage.IM_TAKT, Linie.Status.AUFGELOEST)

	var e: NachweisEintrag = _bis_fensterende(_neu(), &"schiffszahl_setzen", UMLAUF_ANNAHME_S, weg)

	assert_int(e.umlauf_s).is_equal(UMLAUF_ANNAHME_S)


func test_fehlende_linie_am_ende_behaelt_den_umlauf_der_annahme() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"takt_setzen", UMLAUF_ANNAHME_S, null)

	assert_int(e.umlauf_s).is_equal(UMLAUF_ANNAHME_S)


func test_kaikauf_hat_keinen_umlauf() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"kai_kaufen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S))

	assert_int(e.umlauf_s).is_equal(NachweisEintrag.KEIN_UMLAUF)


func test_unbekannter_umlauf_der_lesesicht_bleibt_kein_umlauf() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"takt_setzen", LiniennetzLesesicht.KEINE,
			_linie(LiniennetzLesesicht.KEINE))

	assert_int(e.umlauf_s).is_equal(NachweisEintrag.KEIN_UMLAUF)


# AC-5

func test_gekaufte_linie_ohne_schiffe_am_ende_setzt_den_merker() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"linie_kaufen", UMLAUF_ANNAHME_S,
			_linie(UMLAUF_ENDE_S, LageUrteil.Lage.OHNE_SCHIFFE))

	assert_bool(e.ohne_schiff).is_true()
	assert_int(e.umlauf_s).is_equal(UMLAUF_ENDE_S)


func test_gekaufte_linie_mit_schiffen_setzt_den_merker_nicht() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"linie_kaufen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S))

	assert_bool(e.ohne_schiff).is_false()


func test_fehlende_gekaufte_linie_setzt_den_merker_nicht() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"linie_kaufen", UMLAUF_ANNAHME_S, null)

	assert_bool(e.ohne_schiff).is_false()


func test_takt_auf_linie_ohne_schiffe_setzt_den_merker_nicht() -> void:
	var e: NachweisEintrag = _bis_fensterende(_neu(), &"takt_setzen", UMLAUF_ANNAHME_S,
			_linie(UMLAUF_ENDE_S, LageUrteil.Lage.OHNE_SCHIFFE))

	assert_bool(e.ohne_schiff).is_false()


func test_gespiegelte_werte_des_liniennetzes_stimmen() -> void:
	assert_int(Nachweis.LINIE_AKTIV).is_equal(Linie.Status.AKTIV)
	assert_int(Nachweis.LAGE_OHNE_SCHIFFE).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)


# AC-3

func test_ergebnis_v_folgt_dem_dominanten_erklaerwert() -> void:
	var je_art: Dictionary[StringName, int] = {
		NachweisErgebnis.ART_BETRIEBSERGEBNIS: -50_000, NachweisErgebnis.ART_TEU: -12,
		NachweisErgebnis.ART_WARTEZEIT_KAI_S: 5_400, NachweisErgebnis.ART_FRACHT_WARTEND_TEU: 30,
		NachweisErgebnis.ART_BETRIEBSKOSTEN: 0,
	}
	var erwartet: Array[int] = [-12, 5_400, 30]
	for ursache: int in [1, 2, 3]:
		var e: NachweisEintrag = NachweisEintrag.new()
		e.ursache = ursache

		NachweisFertigstellen.ergebnis_v_setzen(e, je_art)

		assert_bool(e.ergebnis_v_gueltig).is_true()
		assert_int(e.ergebnis_v).is_equal(erwartet[ursache - 1])


func test_ohne_ursache_ist_ergebnis_v_ungueltig() -> void:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.ursache = 0
	e.ergebnis_v = 99
	e.ergebnis_v_gueltig = true

	NachweisFertigstellen.ergebnis_v_setzen(e, {NachweisErgebnis.ART_TEU: 5})

	assert_bool(e.ergebnis_v_gueltig).is_false()
	assert_int(e.ergebnis_v).is_equal(0)


func test_nicht_ermittelt_loescht_ergebnis_v() -> void:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.ursache = 1
	e.ergebnis_v = 99
	e.ergebnis_v_gueltig = true

	NachweisFertigstellen.nicht_ermittelt(e, NachweisEintrag.GRUND_WERT_UNGUELTIG)

	assert_bool(e.ergebnis_v_gueltig).is_false()


func test_fertiges_fenster_setzt_das_bit_genau_bei_ursache() -> void:
	# Arrange
	var n: Nachweis = _neu()
	_bis_fensterende(n, &"takt_setzen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S))
	n.kontrolle_am_halt(T_Z, 1, T_ENDE, _register(T_ENDE, 1))

	# Act
	assert_bool(n.fenster_fertigstellen(T_Z, _eingaben)).is_true()

	# Assert
	var e: NachweisEintrag = n.eintraege()[0]
	assert_bool(e.ergebnis_v_gueltig).is_equal(e.ursache != 0)


# AC-6

func test_lesesicht_traegt_die_bausteine_der_ermittelten_zeile() -> void:
	# Arrange
	var n: Nachweis = _neu()
	_bis_fensterende(n, &"linie_kaufen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S, LageUrteil.Lage.OHNE_SCHIFFE))
	n.kontrolle_am_halt(T_Z, 1, T_ENDE, _register(T_ENDE, 1))
	assert_bool(n.fenster_fertigstellen(T_Z, _eingaben)).is_true()
	var e: NachweisEintrag = n.eintraege()[0]
	e.ergebnis_v = -7
	e.ergebnis_v_gueltig = true

	# Act
	var sicht: NachweisLesesicht = NachweisLesesicht.bauen(n)

	# Assert
	var z: NachweisLesesicht.Zeile = sicht.fenster[0].zeilen[0]
	assert_bool(z.ermittelt).is_true()
	assert_int(z.umlauf_s).is_equal(UMLAUF_ENDE_S)
	assert_bool(z.ohne_schiff).is_true()
	assert_int(z.ergebnis_v).is_equal(-7)
	assert_bool(z.ergebnis_v_da).is_true()
	assert_int(sicht.fenster[0].laenge_s).is_equal(T_ENDE - T_Z)


func test_lesesicht_ohne_ermittlung_traegt_grundwerte() -> void:
	# Arrange: fertiges Fenster, der Eintrag ist danach nicht ermittelt; Umlauf und Merker bleiben im Eintrag stehen
	var n: Nachweis = _neu()
	_bis_fensterende(n, &"linie_kaufen", UMLAUF_ANNAHME_S, _linie(UMLAUF_ENDE_S, LageUrteil.Lage.OHNE_SCHIFFE))
	n.kontrolle_am_halt(T_Z, 1, T_ENDE, _register(T_ENDE, 1))
	assert_bool(n.fenster_fertigstellen(T_Z, _eingaben)).is_true()
	NachweisFertigstellen.nicht_ermittelt(n.eintraege()[0], NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_bool(n.eintraege()[0].ohne_schiff).is_true()

	# Act
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.bauen(n).fenster[0].zeilen[0]

	# Assert
	assert_bool(z.ermittelt).is_false()
	assert_int(z.umlauf_s).is_equal(NachweisEintrag.KEIN_UMLAUF)
	assert_bool(z.ohne_schiff).is_false()
	assert_bool(z.ergebnis_v_da).is_false()
