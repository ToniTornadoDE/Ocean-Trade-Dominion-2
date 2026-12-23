## Wortlaute und Zustand der Brennpunkte aus dem Host ([HostBrennpunktTexte]; EO Stories 023 und 025; GDD Brennpunkte und
## Maßnahmen, „Anzeige aus der Lesesicht“, Regeln 9 und 11). Lesesichten und Kern sind Doubles, die Wortlaute echt.
extends GdUnitTestSuite

const ROTTERDAM: int = 7
const NORD: int = 11

var _sichten: KatalogSichtenDouble
var _kern: BmKernDouble
var _ls: EoFakeLs
var _hafen: HafenPanel.Daten
var _linie: LinienPanel.Daten
var _q: HostBrennpunktTexte.Quellen


class Fahrt extends BmQuellenDouble:
	func fahrt_ladung(_linie: int) -> Array[int]:
		return [100, 0]

	func fahrt_kapazitaet(_linie: int) -> Array[int]:
		return [500, 500]


func before_test() -> void:
	_sichten = KatalogSichtenDouble.new()
	_sichten.linie_setzen(NORD, 1, 2, 3)
	_sichten.am_hafen(ROTTERDAM, [NORD])
	_kern = BmKernDouble.new()
	_ls = EoFakeLs.new()
	_hafen = HafenPanel.Daten.new()
	_hafen.hafen = "Rotterdam"
	_linie = LinienPanel.Daten.new()
	_linie.linie = "Nord"
	_linie.takt_soll_h = 6
	_linie.takt_ist_h = 12
	_q = HostBrennpunktTexte.Quellen.new()
	_q.sichten = _sichten
	_q.quellen = Fahrt.new()
	_q.regeln = BrennpunkteRegeln.new(3, 3, 1500, 250, 2)
	_q.hafen = func(_s: Snapshot, _h: int) -> HafenPanel.Daten: return _hafen
	_q.linie = func(_s: Snapshot, _l: int) -> LinienPanel.Daten: return _linie
	_q.hafen_texte = HafenPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_HAFEN_PANEL))
	var tabelle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HostOberflaeche.PFAD_TEXTE))["texte"]
	_q.texte = func(s: StringName) -> String: return tabelle[String(s)]


func _bp(art: Brennpunkt.Art, gruende: Array[StringName] = []) -> Brennpunkt:
	var am_hafen: bool = art == Brennpunkt.Art.ENGPASS or art == Brennpunkt.Art.FRACHTBERG
	return Brennpunkt.neu(art, ROTTERDAM if am_hafen else 0, 0 if art == Brennpunkt.Art.ENGPASS else NORD, 1000, gruende)


func _lesen(bp: Brennpunkt) -> EoBrennpunktText:
	return HostBrennpunktTexte.lesen(bp, null, _q)


func test_engpass_kai_nennt_grund_stau_und_wartende_schiffe() -> void:
	# Arrange
	_hafen.gruende = [HafenPanel.Grund.KAI]
	_hafen.stau = true
	_hafen.jetzt = 9 * 3600
	for i: int in 4:
		_hafen.warteschlange.append(HafenPanel.WarteSchiff.new())
	# Act
	var t: EoBrennpunktText = _lesen(_bp(Brennpunkt.Art.ENGPASS))
	# Assert
	assert_str(t.titel).is_equal("Rotterdam · Engpass · Kai")
	assert_str(t.eintrag).is_equal(t.titel)
	assert_str(t.beleg).is_equal("Stau seit 9 h · 4 Schiffe warten am Kai")


func test_engpass_mit_zwei_gruenden_nennt_den_ersten_zuerst() -> void:
	_hafen.gruende = [HafenPanel.Grund.KAI, HafenPanel.Grund.UMSTIEG]
	assert_str(_lesen(_bp(Brennpunkt.Art.ENGPASS)).titel).is_equal("Rotterdam · Engpass · Kai und Umstieg")


func test_frachtberg_titel_mit_linie_eintrag_ohne_und_teu_gerundet() -> void:
	_sichten.hl[ROTTERDAM * 1000 + NORD] = 208
	var t: EoBrennpunktText = _lesen(_bp(Brennpunkt.Art.FRACHTBERG))
	assert_str(t.titel).is_equal("Rotterdam · Frachtberg · Linie Nord")
	assert_str(t.eintrag).is_equal("Rotterdam · Frachtberg")
	assert_str(t.beleg).is_equal("Für Linie Nord warten 210 TEU")


func test_takt_hinkt_nennt_soll_und_ist_unterbesetzt_den_laengsten_takt() -> void:
	var hinkt: EoBrennpunktText = _lesen(_bp(Brennpunkt.Art.TAKT, [&"hinkt"]))
	var unterbesetzt: EoBrennpunktText = _lesen(_bp(Brennpunkt.Art.TAKT, [&"unterbesetzt"]))
	assert_str(hinkt.titel).is_equal("Linie Nord · Hinkt")
	assert_str(hinkt.beleg).is_equal("Soll 6 h, Ist 12 h")
	assert_str(unterbesetzt.titel).is_equal("Linie Nord · Unterbesetzt")
	assert_str(unterbesetzt.beleg).is_equal("Takt ist schon der längste")


func test_leere_linie_nennt_fuellung_in_prozent() -> void:
	var t: EoBrennpunktText = _lesen(_bp(Brennpunkt.Art.LEER))
	assert_str(t.titel).is_equal("Linie Nord · Fährt fast leer")
	assert_str(t.beleg).is_equal("Schiffe in Fahrt zu 10 % gefüllt")


func _massnahme(index: int) -> LogEintrag:
	var e := LogEintrag.new()
	e.log_index = index
	e.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
	e.besitzer = BrennpunkteBearbeitet.BESITZER_SPIELER
	e.eingriff_id = 5
	e.nutzdaten = {SchiffeApi.NUTZ_LINIE: NORD, SchiffeApi.NUTZ_SOLL: 3}
	return e


func test_zustand_wechselt_auf_bearbeitet_sobald_das_log_waechst() -> void:
	# Arrange
	var besuch := HostBrennpunktTexte.BesuchsLog.new(_ls)
	var zustand: Callable = HostBrennpunktTexte.zustand_quelle(_q, besuch, _kern.kommandos)
	var bp: Array[Brennpunkt] = [_bp(Brennpunkt.Art.FRACHTBERG)]
	var vorher: Array[StringName] = zustand.call(bp)
	# Act
	_ls.log.append(_massnahme(0))
	# Assert
	assert_array(vorher).is_equal([EoBrennpunktText.OFFEN])
	assert_array(zustand.call(bp)).is_equal([EoBrennpunktText.BEARBEITET])
	assert_array(HostBrennpunktTexte.bearbeitet_quelle(_q, besuch).call(bp)).is_equal([true])


func test_besuchslog_liest_ohne_neuen_eintrag_nicht_neu() -> void:
	var besuch := HostBrennpunktTexte.BesuchsLog.new(_ls)
	_ls.log.append(_massnahme(0))
	assert_object(besuch.stand()).is_same(besuch.stand())


func test_ohne_annehmbare_massnahme_zustand_und_keine_felder() -> void:
	_kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	_kern.pruefung_je_art_setzen(&"takt_setzen", &"takt_unveraendert")
	var bp: Brennpunkt = _bp(Brennpunkt.Art.FRACHTBERG)
	var besuch := HostBrennpunktTexte.BesuchsLog.new(_ls)
	assert_array(HostBrennpunktTexte.zustand_quelle(_q, besuch, _kern.kommandos).call([bp] as Array[Brennpunkt])) \
			.is_equal([EoBrennpunktText.OHNE_MASSNAHME])
	assert_array(HostBrennpunktTexte.felder(bp, _sichten, _q.regeln, _kern.kommandos)).is_empty()


func test_felder_behalten_die_mangels_schiff_gesperrte_massnahme() -> void:
	_kern.pruefung_je_art_setzen(&"schiffszahl_setzen", &"zu_wenig_schiffe")
	var felder: Array[Kommando] = HostBrennpunktTexte.felder(_bp(Brennpunkt.Art.FRACHTBERG), _sichten, _q.regeln,
			_kern.kommandos)
	assert_int(felder.size()).is_equal(2)
	assert_str(felder[0].art).is_equal("schiffszahl_setzen")
