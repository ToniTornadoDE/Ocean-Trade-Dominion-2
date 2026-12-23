## EO Story 023 Teil F: Die Host-Leser der Oberfläche ([method HostOberflaeche.linien_leser],
## [method HostOberflaeche.schiff_leser], [method HostOberflaeche.hafen_leser],
## [method HostOberflaeche.fremde_linie_leser], [method HostOberflaeche.investieren_quellen]) lesen echte Werte aus
## einem Register mit nicht-leeren Sichten. Das Register ist ein Fake; die Regeldaten (Welt, Flotte, Engpass, Kaipreis)
## kommen aus den echten Regeldaten-Dateien, weil der Leser sie aus dem [LadeBefund] nimmt.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/regeldaten/brennpunkte_vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/regeldaten/brennpunkte_stellschrauben.json"

const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const FREMD: int = 2
const LINIE: int = 1
const FREMDE_LINIE: int = 7
const HAFEN_A: int = 1
const HAFEN_B: int = 2
const TAKT_SOLL_H: int = 24
const TAKT_IST_H: int = 26
const BEDARF: int = 3
const JETZT_S: int = 10_000
const WARTEND_GESAMT: int = 50
const WARTEND_WELT: int = 10
const WARTEND_EIGEN: int = 15
const LINIE_WARTEND_HIN_A: int = 12
const KAIS: int = 2
const STAU_SEIT_S: int = 9_000


## Register, das je Schlüssel eine vorbereitete Sicht liefert.
class FakeRegister:
	extends LesesichtRegister
	var sichten: Dictionary = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		return sichten.get(schluessel) as Lesesicht


## Schiffe-Sicht mit einer festen Liste.
class FakeSchiffe:
	extends SchiffeLesesicht
	var liste: Array[SchiffeLesesicht.SchiffSicht] = []
	## Früheste Ankunft in Sekunden nach [member gueltig_ab_s] beim Erhöhen.
	var ankunft_in_s: int = 0

	func zuteilung_vorschau(linie: int, soll: int) -> ZuteilungVorschau:
		var v: ZuteilungVorschau = ZuteilungVorschau.new()
		var zugeteilt: int = schiffe_zugeteilt(linie)
		v.betroffene = absi(soll - zugeteilt)
		if soll > zugeteilt and ankunft_in_s > 0:
			v.fruehste_ankunft = gueltig_ab_s + ankunft_in_s
		return v

	func schiffe() -> Array[SchiffeLesesicht.SchiffSicht]:
		return liste.duplicate()

	func schiff(quelle: int) -> SchiffeLesesicht.SchiffSicht:
		for s: SchiffeLesesicht.SchiffSicht in liste:
			if s.quelle == quelle:
				return s
		return null

	func schiffe_zugeteilt(linie: int) -> int:
		var n: int = 0
		for s: SchiffeLesesicht.SchiffSicht in liste:
			if s.linie == linie and s.zustand != SchiffeLesesicht.ZUSTAND_UNZUGETEILT:
				n += 1
		return n


## Engpass-Sicht mit fester Paar- und Besitzersicht.
class FakeEngpass:
	extends EngpassRegisterLesesicht
	var paar: EngpassPaarSicht = null
	var besitzer: EngpassBesitzerSicht = null

	func _init() -> void:
		super(null)

	func paar_sicht(_besitzer: int, hafen: int) -> EngpassPaarSicht:
		return paar if hafen == HAFEN_A else null

	func kais(_besitzer: int, hafen: int) -> int:
		return paar.kais if paar != null and hafen == HAFEN_A else 0

	func besitzer_sicht(_besitzer: int) -> EngpassBesitzerSicht:
		return besitzer


var _befund: LadeBefund
var _register: FakeRegister
var _texte: Callable = func(schluessel: StringName) -> String: return "T:" + String(schluessel)


func before_test() -> void:
	_befund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD),
			FileAccess.get_file_as_string(VORGABEN_PFAD), FileAccess.get_file_as_string(AKTIV_PFAD), "")
	_register = FakeRegister.new()
	_register.sichten[&"liniennetz"] = _netz()
	_register.sichten[&"schiffe"] = _schiffe()
	_register.sichten[&"fracht"] = _fracht()
	_register.sichten[&"engpass"] = _engpass()
	_register.sichten[&"investitionen"] = _investitionen()


func _linie_sicht(quelle: int, besitzer: int) -> LiniennetzLesesicht.LinienSicht:
	var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	ls.quelle = quelle
	ls.besitzer = besitzer
	ls.haefen = [HAFEN_A, HAFEN_B]
	ls.takt_h = TAKT_SOLL_H
	ls.ist_abstand_h_hin = TAKT_IST_H
	ls.schiffe_bedarf = BEDARF
	return ls


func _netz() -> LiniennetzLesesicht:
	var n: LiniennetzLesesicht = LiniennetzLesesicht.new()
	n._linien[LINIE] = _linie_sicht(LINIE, SPIELER)
	n._linien[FREMDE_LINIE] = _linie_sicht(FREMDE_LINIE, FREMD)
	n._je_hafen[HAFEN_A] = [LINIE, FREMDE_LINIE]
	n._je_hafen[HAFEN_B] = [LINIE, FREMDE_LINIE]
	return n


func _schiff(quelle: int, besitzer: int, linie: int, zustand: int) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = besitzer
	s.klasse = &"1"
	s.linie = linie
	s.zustand = zustand
	s.hafen = HAFEN_A
	s.ziel_hafen = HAFEN_B
	return s


func _schiffe() -> FakeSchiffe:
	var f: FakeSchiffe = FakeSchiffe.new()
	f.gueltig_ab_s = JETZT_S
	f.liste.append(_schiff(101, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_FAEHRT))
	f.liste.append(_schiff(102, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_FAEHRT))
	f.liste.append(_schiff(103, SPIELER, 0, SchiffeLesesicht.ZUSTAND_UNZUGETEILT))
	f.liste.append(_schiff(201, FREMD, FREMDE_LINIE, SchiffeLesesicht.ZUSTAND_FAEHRT))
	f.liste[0].t_ankunft = JETZT_S + 600
	return f


func _fracht() -> FrachtLesesicht:
	var f: FrachtLesesicht = FrachtLesesicht.new()
	f.gueltig_ab_s = JETZT_S
	f._gesamt[HAFEN_A] = WARTEND_GESAMT
	f._welt[HAFEN_A] = WARTEND_WELT
	var je: Dictionary[int, int] = {SPIELER: WARTEND_EIGEN}
	f._je_besitzer[HAFEN_A] = je
	f._linie_teu[Vector3i(LINIE, Linie.Richtung.HIN, HAFEN_A)] = LINIE_WARTEND_HIN_A
	return f


func _engpass() -> FakeEngpass:
	var e: FakeEngpass = FakeEngpass.new()
	var p: EngpassPaarSicht = EngpassPaarSicht.new()
	p.kais = KAIS
	p.belegt = KAIS
	p.stau_seit = STAU_SEIT_S
	p.warteschlange = [101, 201]
	p.vorgehend = [201]
	p.lage = EngpassPaarSicht.Lage.KAI_ENGPASS
	p.bremse = EngpassPaarSicht.Bremse.GEBREMST
	e.paar = p
	var b: EngpassBesitzerSicht = EngpassBesitzerSicht.new()
	var eintrag: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.Eintrag.new()
	eintrag.hafen = HAFEN_A
	eintrag.gruende = [EngpassBesitzerSicht.Grund.UMSTIEG, EngpassBesitzerSicht.Grund.KAI]
	b.engpaesse.append(eintrag)
	e.besitzer = b
	return e


func _investitionen() -> InvestitionenLesesicht:
	var ls: InvestitionenLesesicht = InvestitionenLesesicht.new()
	ls.haefen_eintragen(PackedInt64Array([HAFEN_A, HAFEN_B]))
	var b: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	b.besitzer = SPIELER
	b._erschlossene_haefen[HAFEN_A] = true
	ls.besitzer_eintragen(b)
	return ls


func test_host_oberflaeche_leser_befund_ist_gueltig() -> void:
	assert_bool(_befund.ist_gueltig()).is_true()


func test_host_oberflaeche_leser_linie_takt_schiffe_und_freie() -> void:
	var leser: Callable = HostOberflaeche.linien_leser(_register, _befund, _texte)
	var d: LinienPanel.Daten = leser.call(null, LINIE)
	assert_int(d.linie_id).is_equal(LINIE)
	assert_int(d.takt_soll_h).is_equal(TAKT_SOLL_H)
	assert_int(d.takt_ist_h).is_equal(TAKT_IST_H)
	assert_int(d.aktuell).is_equal(2)
	assert_int(d.bedarf).is_equal(BEDARF)
	assert_int(d.schiffe.size()).is_equal(2)
	assert_int(d.schiffe[0].id).is_equal(101)
	assert_int(d.schiffe[1].id).is_equal(102)
	assert_int(d.frei).is_equal(1)
	assert_int(d.flotte_max).is_greater(0)


# Linien tragen keinen Namen in den Lesesichten; sie heißen nach ihren Häfen wie auf den Ergebniskarten.
func test_host_oberflaeche_leser_linie_heisst_nach_ihren_haefen_und_nennt_ihre_lage() -> void:
	var texte: LinienPanel.Texte = LinienPanel.Texte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_LINIEN_PANEL))
	var leser: Callable = HostOberflaeche.linien_leser(_register, _befund, _texte, null, SPIELER, texte)
	var sicht: LiniennetzLesesicht.LinienSicht = (_register.sichten[&"liniennetz"] as LiniennetzLesesicht)._linien[LINIE]
	var worte: Dictionary[int, String] = {LageUrteil.Lage.IM_TAKT: "im Takt", LageUrteil.Lage.HINKT: "hinkt",
			LageUrteil.Lage.UNTERBESETZT: "unterbesetzt", LageUrteil.Lage.WIRD_GEMESSEN: "wird gemessen",
			LageUrteil.Lage.OHNE_SCHIFFE: "ohne Schiffe", LiniennetzLesesicht.KEINE: ""}
	for lage: int in worte:
		sicht.lage = lage
		var d: LinienPanel.Daten = leser.call(null, LINIE)
		assert_str(d.linie).is_equal("T:hafen.hamburg – T:hafen.rotterdam")
		assert_str(d.lage).is_equal(worte[lage])


# Liniennetz Lage: Der größere Ist-Wert der beiden Richtungen zählt; ohne Messwert bleibt `KEINE` (AC-70).
func test_host_oberflaeche_leser_linie_ist_abstand_groesserer_wert_oder_keine() -> void:
	var leser: Callable = HostOberflaeche.linien_leser(_register, _befund, _texte)
	var sicht: LiniennetzLesesicht.LinienSicht = (_register.sichten[&"liniennetz"] as LiniennetzLesesicht)._linien[LINIE]
	for fall: Array in [[9, 12, 12], [12, 9, 12], [LiniennetzLesesicht.KEINE, 7, 7],
			[LiniennetzLesesicht.KEINE, LiniennetzLesesicht.KEINE, LinienPanel.OHNE_MESSWERT]]:
		sicht.ist_abstand_h_hin = fall[0]
		sicht.ist_abstand_h_zurueck = fall[1]
		assert_int(leser.call(null, LINIE).takt_ist_h).is_equal(fall[2])


# Feld Takt (Liniennetz AC-69): vier Stufen mit dem Bedarf der Hafenfolge; die geltende trägt den Soll-Takt.
func test_host_oberflaeche_leser_linie_nennt_taktstufen_mit_bedarf_und_geltende() -> void:
	var d: LinienPanel.Daten = HostOberflaeche.linien_leser(_register, _befund, _texte).call(null, LINIE)
	assert_array(d.takt_stufen.map(func(s: Dictionary) -> int: return s["h"])).contains_exactly([24, 12, 8, 6])
	assert_int(d.takt_stufen[d.takt_stufe]["h"]).is_equal(TAKT_SOLL_H)
	for i: int in range(1, d.takt_stufen.size()):
		assert_int(d.takt_stufen[i]["bedarf"]).is_greater_equal(d.takt_stufen[i - 1]["bedarf"])
	assert_int(d.takt_stufen[0]["bedarf"]).is_greater(0)


func test_host_oberflaeche_leser_schiff_nennt_seine_linie() -> void:
	var leser: Callable = HostOberflaeche.schiff_leser(_register, _befund, _texte)
	assert_str(leser.call(null, 101).linie).is_equal("T:hafen.hamburg – T:hafen.rotterdam")
	assert_str(leser.call(null, 103).linie).is_empty()


func test_host_oberflaeche_leser_linie_wartende_teu_je_richtung() -> void:
	var d: LinienPanel.Daten = HostOberflaeche.linien_leser(_register, _befund, _texte).call(null, LINIE)
	assert_int(d.wartend.size()).is_equal(1)
	assert_int(d.wartend[0].teu).is_equal(LINIE_WARTEND_HIN_A)
	assert_str(d.wartend[0].hafen).is_equal("T:hafen.hamburg")


func test_host_oberflaeche_leser_schiff_restzeit_und_ziel() -> void:
	var d: SchiffsPanel.Daten = HostOberflaeche.schiff_leser(_register, _befund, _texte).call(null, 101)
	assert_int(d.schiff_id).is_equal(101)
	assert_int(d.linie_id).is_equal(LINIE)
	assert_int(d.zustand).is_equal(SchiffsPanel.Zustand.FAEHRT)
	assert_int(d.t_ankunft_s).is_equal(600)
	assert_str(d.ziel_hafen).is_equal("T:hafen.rotterdam")


# Schiffs-Panel und Schiffsliste der Linie: Klasse und Kapazität kommen aus den Weltdaten.
func test_host_oberflaeche_leser_schiff_nennt_klasse_und_kapazitaet() -> void:
	var kap: int = _befund.regeln.welt.feld(WeltLeser.ART_KLASSE, 1, &"kapazitaet")
	assert_int(kap).is_greater(0)
	var d: SchiffsPanel.Daten = HostOberflaeche.schiff_leser(_register, _befund, _texte).call(null, 101)
	assert_int(d.kapazitaet_teu).is_equal(kap)
	assert_str(d.klasse).is_equal("T:klasse.kuestenfrachter")

	var schiffs_texte: SchiffsPanel.Texte = SchiffsPanel.Texte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL))
	var linie: LinienPanel.Daten = HostOberflaeche.linien_leser(_register, _befund, _texte, schiffs_texte).call(null, LINIE)
	assert_str(linie.schiffe[0].text).is_equal("T:klasse.kuestenfrachter · hin, 0 TEU ›")


# UX `panels.md`, Schiffs-Eintrag: „Name · Zustand, Ladung“; fahrende Schiffe nennen die Richtung, Überführung fährt leer.
func test_host_oberflaeche_leser_linie_schiffseintrag_nennt_name_zustand_und_ladung(zustand: int, ausscheidend: bool,
		erwartet: String, _test_parameters := [
		[SchiffeLesesicht.ZUSTAND_FAEHRT, false, "zurück, 40 TEU"],
		[SchiffeLesesicht.ZUSTAND_AM_KAI, false, "Am Kai, 40 TEU"],
		[SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI, false, "Wartet auf Kai, 40 TEU"],
		[SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, false, "Wartet auf Abfahrt, 40 TEU"],
		[SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG, false, "Überführung, leer"],
		[SchiffeLesesicht.ZUSTAND_FAEHRT, true, "scheidet aus, 40 TEU"]]) -> void:
	# Arrange
	var s: SchiffeLesesicht.SchiffSicht = (_register.sichten[&"schiffe"] as FakeSchiffe).liste[0]
	s.zustand = zustand as SchiffZustand.Wert
	s.ausscheidend = ausscheidend
	s.richtung = Linie.Richtung.ZURUECK
	s.ladung_teu = 40
	var texte: SchiffsPanel.Texte = SchiffsPanel.Texte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL))

	# Act
	var d: LinienPanel.Daten = HostOberflaeche.linien_leser(_register, _befund, _texte, texte).call(null, LINIE)

	# Assert
	assert_str(d.schiffe[0].text).is_equal("T:klasse.kuestenfrachter · %s ›" % erwartet)


# Schiffe und Reisen, UI „zuteilung_vorschau(linie, soll)“: Der Satz folgt der gewählten Zahl.
func test_host_oberflaeche_leser_linie_vorschau_nennt_schiffe_und_ankunft_zur_wahl() -> void:
	var schiffs_texte: SchiffsPanel.Texte = SchiffsPanel.Texte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL))
	var schiffe: FakeSchiffe = _register.sichten[&"schiffe"] as FakeSchiffe
	schiffe.ankunft_in_s = 6 * 3600
	var d: LinienPanel.Daten = HostOberflaeche.linien_leser(_register, _befund, _texte, schiffs_texte).call(null, LINIE)

	assert_str(d.vorschau_zu.call(4)).is_equal(SchiffsPanel.vorschau_text(schiffs_texte, 2, 6 * 3600))
	assert_str(d.vorschau_zu.call(0)).is_equal(SchiffsPanel.vorschau_text(schiffs_texte, -2, SchiffsPanel.ANKUNFT_KEINE))
	assert_str(d.vorschau_zu.call(2)).is_empty()
	schiffe.ankunft_in_s = 0
	assert_str(d.vorschau_zu.call(3)).is_equal(SchiffsPanel.vorschau_text(schiffs_texte, 1, SchiffsPanel.ANKUNFT_KEINE))


func test_host_oberflaeche_leser_schiff_unzugeteilt_liegt_auf_reede() -> void:
	var d: SchiffsPanel.Daten = HostOberflaeche.schiff_leser(_register, _befund, _texte).call(null, 103)
	assert_int(d.zustand).is_equal(SchiffsPanel.Zustand.UNZUGETEILT)
	assert_int(d.linie_id).is_equal(SchiffsPanel.LINIE_KEINE)
	assert_str(d.reede_hafen).is_equal("T:hafen.hamburg")


func test_host_oberflaeche_leser_schiff_unbekannt_ist_leer() -> void:
	var d: SchiffsPanel.Daten = HostOberflaeche.schiff_leser(_register, _befund, _texte).call(null, 999)
	assert_int(d.schiff_id).is_equal(999)
	assert_int(d.ladung_teu).is_equal(0)


func test_host_oberflaeche_leser_hafen_fracht_und_wartend_fremd() -> void:
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_str(d.hafen).is_equal("T:hafen.hamburg")
	assert_int(d.jetzt).is_equal(JETZT_S)
	assert_int(d.wartend_gesamt).is_equal(WARTEND_GESAMT)
	assert_int(d.wartend_welt).is_equal(WARTEND_WELT)
	assert_int(d.wartend_eigen).is_equal(WARTEND_EIGEN)
	assert_int(d.wartend_fremd).is_equal(WARTEND_GESAMT - WARTEND_WELT - WARTEND_EIGEN)
	assert_bool(d.eigene_linie).is_true()


# Fracht AC-65: Ziele aller Besitzer mit Menge und erster Linie des Spielers; ohne Weg bleibt die Linie leer. Gleiche
# Mengen stehen nach Hafenkennung, damit die Zeilen zwischen zwei Snapshots nicht tauschen.
func test_host_oberflaeche_leser_hafen_ziele_mit_menge_und_erster_linie() -> void:
	var f: FrachtLesesicht = _register.sichten[&"fracht"]
	f._gruppen = {Vector3i(HAFEN_A, 4, 0): 30, Vector3i(HAFEN_A, 3, 0): 30, Vector3i(HAFEN_A, HAFEN_B, 0): 40,
			Vector3i(HAFEN_A, HAFEN_B, FREMD): 50, Vector3i(HAFEN_B, HAFEN_A, 0): 70}
	var netz: LiniennetzLesesicht = _register.sichten[&"liniennetz"]
	var eigene: Array[LiniennetzLesesicht.LinienSicht] = [netz.linie(LINIE)]
	f._plaene = {SPIELER: Wegplan.rechnen(eigene, _befund.regeln.welt)}

	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)

	assert_array(d.ziele.map(func(z: HafenPanel.Ziel) -> Array: return [z.teu, z.linie])).is_equal([
			[90, "T:hafen.hamburg – T:hafen.rotterdam"], [30, ""], [30, ""]])
	assert_str(d.ziele[0].name).is_equal("T:hafen.rotterdam")
	var welt: WeltLeser = _befund.regeln.welt
	assert_str(d.ziele[1].name).is_equal(HostOberflaeche._name(welt, _texte, WeltLeser.ART_HAFEN, 3))


func test_host_oberflaeche_leser_hafen_engpass_stau_und_warteschlange() -> void:
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_int(d.kais).is_equal(KAIS)
	assert_int(d.belegt).is_equal(KAIS)
	assert_bool(d.stau).is_true()
	assert_int(d.stau_seit).is_equal(STAU_SEIT_S)
	assert_int(d.warteschlange.size()).is_equal(2)
	assert_bool(d.warteschlange[0].vorgehend).is_false()
	assert_bool(d.warteschlange[1].vorgehend).is_true()
	assert_int(d.stau_dauer_s).is_greater(0)


# Schiffe und Reisen AC-54: eigene Schiffe, die am Hafen liegen; fahrende, fremde und Schiffe anderer Häfen fehlen.
func test_host_oberflaeche_leser_hafen_nennt_eigene_schiffe_am_hafen() -> void:
	var f: FakeSchiffe = _register.sichten[&"schiffe"]
	f.liste.append(_schiff(104, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_AM_KAI))
	f.liste.append(_schiff(105, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI))
	f.liste.append(_schiff(106, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT))
	f.liste.append(_schiff(107, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG))
	f.liste.append(_schiff(202, FREMD, FREMDE_LINIE, SchiffeLesesicht.ZUSTAND_AM_KAI))
	var anderswo: SchiffeLesesicht.SchiffSicht = _schiff(108, SPIELER, LINIE, SchiffeLesesicht.ZUSTAND_AM_KAI)
	anderswo.hafen = HAFEN_B
	f.liste.append(anderswo)
	f.liste[4].ladung_teu = 40
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_array(d.schiffe.map(func(s: HafenPanel.SchiffEintrag) -> Array: return [s.id, s.lage])).is_equal([
			[103, HafenPanel.SchiffLage.FREI], [104, HafenPanel.SchiffLage.AM_KAI],
			[105, HafenPanel.SchiffLage.WARTET_AUF_KAI], [106, HafenPanel.SchiffLage.WARTET_AUF_ABFAHRT]])
	assert_str(d.schiffe[1].klasse).is_equal("T:klasse.kuestenfrachter")
	assert_int(d.schiffe[1].ladung_teu).is_equal(40)
	assert_int(d.schiffe[1].kapazitaet_teu).is_equal(_befund.regeln.welt.feld(WeltLeser.ART_KLASSE, 1, &"kapazitaet"))


# EO Regel 8 „Linien je Hafen“: nur eigene Linien, mit Name und Lagewort wie im Linien-Panel.
func test_host_oberflaeche_leser_hafen_nennt_eigene_linien_mit_lage() -> void:
	(_register.sichten[&"liniennetz"] as LiniennetzLesesicht)._linien[LINIE].lage = LageUrteil.Lage.HINKT
	var worte: LinienPanel.Texte = LinienPanel.Texte.aus_text(FileAccess.get_file_as_string(LinienPanel.Texte.DATEI))
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte, SPIELER, worte).call(null, HAFEN_A)
	assert_int(d.linien.size()).is_equal(1)
	assert_int(d.linien[0].id).is_equal(LINIE)
	assert_str(d.linien[0].linie).is_equal("T:hafen.hamburg – T:hafen.rotterdam")
	assert_str(d.linien[0].lage).is_equal("hinkt")


func test_host_oberflaeche_leser_hafen_wartendes_schiff_nennt_klasse_und_linie() -> void:
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_str(d.warteschlange[0].klasse).is_equal("T:klasse.kuestenfrachter")
	assert_str(d.warteschlange[0].linie).is_equal("T:hafen.hamburg – T:hafen.rotterdam")


func test_host_oberflaeche_leser_hafen_wartendes_schiff_ohne_sicht_bleibt_leer() -> void:
	_register.sichten.erase(&"schiffe")
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_int(d.warteschlange.size()).is_equal(2)
	assert_str(d.warteschlange[0].klasse).is_empty()


func test_host_oberflaeche_leser_hafen_gruende_in_reihenfolge_der_engpassliste() -> void:
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_array(d.gruende).is_equal([HafenPanel.Grund.UMSTIEG, HafenPanel.Grund.KAI])


func test_host_oberflaeche_leser_hafen_gruende_ohne_liste_aus_lage_kai_zuerst() -> void:
	(_register.sichten[&"engpass"] as FakeEngpass).besitzer = EngpassBesitzerSicht.new()
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_array(d.gruende).is_equal([HafenPanel.Grund.KAI, HafenPanel.Grund.UMSTIEG])


func test_host_oberflaeche_leser_hafen_wartend_fremd_nie_negativ() -> void:
	(_register.sichten[&"fracht"] as FrachtLesesicht)._gesamt[HAFEN_A] = WARTEND_WELT
	var d: HafenPanel.Daten = HostOberflaeche.hafen_leser(_register, _befund, _texte).call(null, HAFEN_A)
	assert_int(d.wartend_fremd).is_equal(0)


func test_host_oberflaeche_leser_fremde_linie_haefen_takt_schiffe() -> void:
	var d: InfokarteFremdeLinie.Daten = HostOberflaeche.fremde_linie_leser(_register, _befund, _texte).call(null,
			FREMDE_LINIE)
	assert_int(d.linie_id).is_equal(FREMDE_LINIE)
	assert_int(d.takt_h).is_equal(TAKT_SOLL_H)
	assert_int(d.schiffe).is_equal(1)
	assert_array(d.haefen).is_equal(["T:hafen.hamburg", "T:hafen.rotterdam"])


# KI-Reederei AC-47: Die Infokarte nennt die Reederei beim Namen aus den Stellschrauben.
func test_host_oberflaeche_leser_fremde_linie_nennt_die_reederei() -> void:
	_befund.ki_name = "Südkreuz"
	var d: InfokarteFremdeLinie.Daten = HostOberflaeche.fremde_linie_leser(_register, _befund, _texte).call(null,
			FREMDE_LINIE)
	assert_str(d.ki_name).is_equal("Südkreuz")


func test_host_oberflaeche_leser_investieren_vorpruefung() -> void:
	var q: InvestierenBlatt.Quellen = HostOberflaeche.investieren_quellen(_register, _befund, _texte)
	assert_str(String(q.vorpruefen.call(q.kai_kommando.call(HAFEN_A)))).is_equal(String(InvestitionenLesesicht.GRUND_OK))
	assert_str(String(q.vorpruefen.call(q.kai_kommando.call(HAFEN_B)))) \
			.is_equal(String(InvestitionenLesesicht.GRUND_HAFEN_NICHT_ERSCHLOSSEN))


func test_host_oberflaeche_leser_investieren_kai_kommando_kaizahl_plus_eins() -> void:
	var q: InvestierenBlatt.Quellen = HostOberflaeche.investieren_quellen(_register, _befund, _texte)
	var k: Kommando = q.kai_kommando.call(HAFEN_A)
	assert_str(String(k.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_int(k.besitzer).is_equal(SPIELER)
	assert_int(k.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(HAFEN_A)
	assert_int(k.nutzdaten[Investitionen.NUTZ_ZAHL]).is_equal(KAIS + 1)
	assert_int(k.nutzdaten[Investitionen.NUTZ_KAUFPREIS]).is_equal(_befund.investitionen_regeldaten.kai_preis())


func test_host_oberflaeche_leser_investieren_region_und_gruende() -> void:
	var q: InvestierenBlatt.Quellen = HostOberflaeche.investieren_quellen(_register, _befund, _texte)
	var k: Kommando = q.region_kommando.call(1)
	assert_str(String(k.art)).is_equal(String(Investitionen.ART_REGION_ERSCHLIESSEN))
	assert_array(Array(q.region_haefen.call(1))).is_equal([HAFEN_A, HAFEN_B])
	assert_str(q.grund_text.call(&"kasse_reicht_nicht")).is_equal("T:kasse_reicht_nicht")


# _investieren_eintraege (über Quellen.eintraege) -------------------------------------------------------------------

func test_host_oberflaeche_leser_investieren_eintraege_waehlbar_nicht_erschlossen_und_region() -> void:
	var q: InvestierenBlatt.Quellen = HostOberflaeche.investieren_quellen(_register, _befund, _texte)
	var e: Dictionary = q.eintraege.call()
	assert_array(Array(e["waehlbar"])).is_equal([HAFEN_A])
	var nicht: Array = Array(_befund.regeln.welt.haefen())
	nicht.erase(HAFEN_A)
	assert_array(Array(e["nicht_erschlossen"])).is_equal(nicht)
	assert_bool(nicht.has(HAFEN_B)).is_true()
	assert_int(e["region"]).is_equal(_befund.regeln.welt.regionen()[0])
	assert_int(e["haefen_min"]).is_equal(LiniennetzRegeldaten.HAEFEN_MIN)
	assert_int(e["haefen_max"]).is_equal(_befund.liniennetz_regeldaten.haefen_je_linie_max())


func test_host_oberflaeche_leser_investieren_eintraege_voller_hafen_ist_hohl() -> void:
	var kais_max: int = _befund.investitionen_regeldaten.kais_max()
	(_register.sichten[&"engpass"] as FakeEngpass).paar.kais = kais_max
	var e: Dictionary = HostOberflaeche.investieren_quellen(_register, _befund, _texte).eintraege.call()
	assert_array(Array(e["hohl"])).is_equal([HAFEN_A])
	(_register.sichten[&"engpass"] as FakeEngpass).paar.kais = kais_max - 1
	e = HostOberflaeche.investieren_quellen(_register, _befund, _texte).eintraege.call()
	assert_array(Array(e["hohl"])).is_empty()


func test_host_oberflaeche_leser_investieren_eintraege_alle_regionen_erschlossen_region_null() -> void:
	var ls: InvestitionenLesesicht = InvestitionenLesesicht.new()
	ls.haefen_eintragen(PackedInt64Array([HAFEN_A, HAFEN_B]))
	var b: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	b.besitzer = SPIELER
	for r: int in _befund.regeln.welt.regionen():
		b.regionen.append(r)
	ls.besitzer_eintragen(b)
	_register.sichten[&"investitionen"] = ls
	var e: Dictionary = HostOberflaeche.investieren_quellen(_register, _befund, _texte).eintraege.call()
	assert_int(e["region"]).is_equal(0)
	assert_array(Array(e["waehlbar"])).is_empty()


func test_host_oberflaeche_leser_investieren_eintraege_ohne_sicht_leer() -> void:
	_register.sichten.erase(&"investitionen")
	var e: Dictionary = HostOberflaeche.investieren_quellen(_register, _befund, _texte).eintraege.call()
	assert_dict(e).is_empty()


# _kauf_streifen ----------------------------------------------------------------------------------------------------

const STREIFEN_TEXTE: Dictionary = {
	&"eo_inv_kai_titel": "Kai in {hafen}", &"eo_inv_preis": "Preis {preis}", &"eo_inv_kai_zahl": "Danach {n} Kais",
	&"eo_inv_nicht_rueckbaubar": "Nicht rückbaubar.", &"eo_inv_region_titel": "Region {region}",
	&"eo_inv_schiff_titel": "{klasse} kaufen?",
	&"eo_inv_schiff_reede": "Reede {hafen}", &"eo_inv_hafen_aendern": "Hafen: {hafen}", &"eo_inv_kaufen": "Kaufen", &"eo_inv_abbrechen": "Abbrechen",
	&"eo_inv_preis_kasse": "Preis {preis} · Kasse {kasse} · danach {danach}",
}
const PREIS: int = 1234
const KLASSE: int = 1


func _streifen_texte(s: StringName) -> String:
	return STREIFEN_TEXTE.get(s, "T:" + String(s))


func _kauf(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func test_host_oberflaeche_leser_kauf_streifen_kai_titel_preis_kaizahl_nicht_rueckbaubar() -> void:
	var welt: WeltLeser = _befund.regeln.welt
	var k: Kommando = _kauf(Investitionen.ART_KAI_KAUFEN,
			{Investitionen.NUTZ_HAFEN: HAFEN_A, Investitionen.NUTZ_KAUFPREIS: PREIS, Investitionen.NUTZ_ZAHL: KAIS + 1})
	var st: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(k, welt, _streifen_texte, null)
	var hafen: String = _streifen_texte(welt.text_schluessel(WeltLeser.ART_HAFEN, HAFEN_A))
	assert_array(Array(st.text_zeilen())).is_equal(["Kai in " + hafen, "Preis %d" % PREIS, "Danach %d Kais" % (KAIS + 1),
			"Nicht rückbaubar."])
	assert_str(st.ausfuehren_text).is_equal("Kaufen")
	assert_str(st.abbrechen_text).is_equal("Abbrechen")
	assert_str(String(st.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))


func test_host_oberflaeche_leser_kauf_streifen_region_preis_nur_mit_bekanntem_preis() -> void:
	var welt: WeltLeser = _befund.regeln.welt
	var region: int = welt.regionen()[0]
	var k: Kommando = _kauf(Investitionen.ART_REGION_ERSCHLIESSEN, {Investitionen.NUTZ_REGION: region})
	var name: String = _streifen_texte(welt.text_schluessel(WeltLeser.ART_REGION, region))
	var ohne: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(k, welt, _streifen_texte, null)
	assert_array(Array(ohne.text_zeilen())).is_equal(["Region " + name, "Nicht rückbaubar."])
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_naechste_region = PREIS
	var mit: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(k, welt, _streifen_texte, sicht)
	assert_array(Array(mit.text_zeilen())).is_equal(["Region " + name, "Preis %d" % PREIS, "Nicht rückbaubar."])


# Titel mit Klasse, Preis und Reede wie im Wireframe „Bestätigungsstreifen (Kauf)“; keine Nachweis-Zeile (Eingriffs-ID 0).
func _schiff_zeilen() -> Array:
	var welt: WeltLeser = _befund.regeln.welt
	return ["T:%s kaufen?" % welt.text_schluessel(WeltLeser.ART_KLASSE, KLASSE), "Preis %d" % PREIS,
			"Reede T:%s" % welt.text_schluessel(WeltLeser.ART_HAFEN, HAFEN_A)]


func test_host_oberflaeche_leser_kauf_streifen_schiff_preis_der_klasse() -> void:
	var k: Kommando = _kauf(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAFEN_A, KLASSE))
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_schiff[KLASSE] = PREIS
	var st: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(k, _befund.regeln.welt, _streifen_texte, sicht)
	assert_array(Array(st.text_zeilen())).is_equal(_schiff_zeilen())


func test_host_oberflaeche_leser_kauf_streifen_fremde_art_liefert_null() -> void:
	var k: Kommando = _kauf(&"takt_setzen", {})
	assert_object(HostOberflaeche._kauf_streifen(k, _befund.regeln.welt, _streifen_texte, null)).is_null()


## Kasse des Spielers in den Streifen-Tests (Boundary: Kasse danach = KASSE − PREIS steht im Satz).
const KASSE: int = 5000


func _wirtschaft_mit_kasse(kasse: int) -> WirtschaftLesesicht:
	var w: WirtschaftLesesicht = WirtschaftLesesicht.new()
	w.kassen[SPIELER] = kasse
	return w


func test_host_oberflaeche_leser_kauf_streifen_kai_mit_kasse_und_kasse_danach() -> void:
	var welt: WeltLeser = _befund.regeln.welt
	var k: Kommando = _kauf(Investitionen.ART_KAI_KAUFEN,
			{Investitionen.NUTZ_HAFEN: HAFEN_A, Investitionen.NUTZ_KAUFPREIS: PREIS, Investitionen.NUTZ_ZAHL: KAIS + 1})
	var st: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(k, welt, _streifen_texte, null,
			_wirtschaft_mit_kasse(KASSE), SPIELER)
	assert_str(st.zeilen[1]).is_equal("Preis %d · Kasse %d · danach %d" % [PREIS, KASSE, KASSE - PREIS])
	assert_int(st.text_zeilen().size()).is_equal(4)
	assert_str(st.schluss_zeile).is_equal("Nicht rückbaubar.")


func test_host_oberflaeche_leser_kauf_streifen_schiff_und_region_mit_kasse_danach() -> void:
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_schiff[KLASSE] = PREIS
	sicht.preis_naechste_region = PREIS
	var w: WirtschaftLesesicht = _wirtschaft_mit_kasse(KASSE)
	var welt: WeltLeser = _befund.regeln.welt
	var schiff: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(
			_kauf(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAFEN_A, KLASSE)), welt, _streifen_texte,
			sicht, w, SPIELER)
	var region: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(
			_kauf(Investitionen.ART_REGION_ERSCHLIESSEN, {Investitionen.NUTZ_REGION: welt.regionen()[0]}), welt,
			_streifen_texte, sicht, w, SPIELER)
	var erwartet: String = "Preis %d · Kasse %d · danach %d" % [PREIS, KASSE, KASSE - PREIS]
	assert_str(schiff.text_zeilen()[1]).is_equal(erwartet)
	assert_str(region.text_zeilen()[1]).is_equal(erwartet)


func test_host_oberflaeche_leser_kauf_streifen_kasse_danach_darf_negativ_sein() -> void:
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_schiff[KLASSE] = PREIS
	var st: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(
			_kauf(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAFEN_A, KLASSE)), _befund.regeln.welt,
			_streifen_texte, sicht, _wirtschaft_mit_kasse(0), SPIELER)
	assert_str(st.zeilen[1]).is_equal("Preis %d · Kasse 0 · danach %d" % [PREIS, -PREIS])


func test_host_oberflaeche_leser_kauf_streifen_ohne_konto_nur_preis() -> void:
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_schiff[KLASSE] = PREIS
	var st: Bestaetigungsstreifen = HostOberflaeche._kauf_streifen(
			_kauf(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(HAFEN_A, KLASSE)), _befund.regeln.welt,
			_streifen_texte, sicht, _wirtschaft_mit_kasse(KASSE), SPIELER + 1)
	assert_array(Array(st.text_zeilen())).is_equal(_schiff_zeilen())


func test_host_oberflaeche_leser_kauf_streifen_texte_datei_hat_kasse_danach() -> void:
	var t: Variant = HostOberflaeche.texte_aus(FileAccess.get_file_as_string(HostOberflaeche.PFAD_TEXTE))
	assert_bool(t is Dictionary and (t as Dictionary).has("eo_inv_preis_kasse")).is_true()


# Schiffskauf (UX `investieren.md`, NS A und IV-2) -------------------------------------------------------------------

func test_host_oberflaeche_leser_schiffsklassen_mit_preis_und_fehlbetrag() -> void:
	var sicht: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	sicht.preis_schiff = {2: KASSE + 7, KLASSE: PREIS}
	sicht.gedeckt_schiff = {2: false, KLASSE: true}
	sicht.kasse = KASSE
	sicht.kasse_bekannt = true
	var liste: Array[Dictionary] = HostOberflaeche._schiffsklassen(sicht, _befund.regeln.welt, _texte, null)
	assert_int(liste.size()).is_equal(2)
	assert_int(liste[0]["klasse"]).is_equal(KLASSE)
	assert_str(liste[0]["name"]).is_equal("T:klasse.kuestenfrachter")
	assert_str(liste[0]["preis"]).is_equal(str(PREIS))
	assert_str(liste[0]["fehlt"]).is_empty()
	assert_str(liste[1]["fehlt"]).is_equal("7")


func test_host_oberflaeche_leser_linien_fuer_schiff_fehlbedarf_zuerst_dann_naehe() -> void:
	# Arrange: 1 hat 2 von 3 Schiffen; 2 und 3 fehlt keins, nur 3 hat den Hafen; 4 fehlen 2.
	var netz: LiniennetzLesesicht = _register.sichten[&"liniennetz"]
	for quelle: int in [2, 3, 4]:
		netz._linien[quelle] = _linie_sicht(quelle, SPIELER)
	netz._linien[2].haefen = [3, 4] as Array[int]
	netz._linien[2].schiffe_bedarf = 0
	netz._linien[3].schiffe_bedarf = 0
	netz._linien[4].schiffe_bedarf = 2
	# Act
	var liste: Array[Dictionary] = HostOberflaeche.investieren_quellen(_register, _befund, _texte).linien.call(HAFEN_A)
	# Assert: ohne die fremde Linie
	assert_array(liste.map(func(e: Dictionary) -> int: return e["linie"])).is_equal([4, 1, 3, 2])
	assert_int(liste[1]["schiffe"]).is_equal(2)
	assert_int(liste[1]["bedarf"]).is_equal(BEDARF)


# EO Story 033: Die Quellen der Zeitzeile lesen Schiffe aus dem Register und Namen aus den echten Weltdaten.
func test_zeitzeile_quellen_nennen_naechste_ankunft_der_eigenen_flotte() -> void:
	var zeiten: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_ZEITTEXTE))
	var texte: Dictionary = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen()).texte()
	var texte_quelle: Callable = func(k: StringName) -> String: return String(texte.get(String(k), "?"))
	for s: SchiffeLesesicht.SchiffSicht in (_register.sichten[&"schiffe"] as FakeSchiffe).liste:
		if s.t_ankunft == Linie.KEINE:
			s.t_ankunft = JETZT_S + 7200

	var q: ZeitzeileText.Quellen = HostOberflaeche.zeitzeile_quellen(_register, _befund, texte_quelle, SPIELER, zeiten)
	var t: ZeitzeileText = ZeitzeileText.bilden(q, null, JETZT_S)

	assert_str(t.uhr).is_equal("Do 02:46")
	assert_str(t.lang).is_equal("Küstenfrachter in 10 min in Rotterdam")
	assert_object(HostOberflaeche.zeitzeile_quellen(null, _befund, texte_quelle, SPIELER, zeiten)).is_null()


# Die Zeile liegt im gesperrten Rand oben der Karte: gleiche Höhe, sonst ragt sie in die Kartenfläche.
func test_zeitzeile_hoehe_gleicht_rand_oben_der_karte() -> void:
	var werte: EoZeitzeile.Werte = EoZeitzeile.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_ZEITZEILE))
	var karte: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))

	assert_int(werte.hoehe).is_equal(int(karte["rand_oben"]))


# Der echte Kern liefert den Zielhafen des fahrenden Startschiffs (SchiffeSystem.lesesicht); Zeitzeile und Schiffs-Panel
# nennen ihn ohne eigene Ergänzung im Host.
func test_zeitzeile_und_panel_nennen_den_zielhafen_aus_dem_echten_kern() -> void:
	# Arrange
	var e: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(e.gruenden()).is_true()
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var texte: Dictionary = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen()).texte()
	var texte_quelle: Callable = func(k: StringName) -> String: return String(texte.get(String(k), "?"))
	var zeiten: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_ZEITTEXTE))
	var eigene: Array = (register.sicht(&"schiffe") as SchiffeLesesicht).schiffe().filter(
			func(s: SchiffeLesesicht.SchiffSicht) -> bool: return s.besitzer == SPIELER)
	# Act
	var q: ZeitzeileText.Quellen = HostOberflaeche.zeitzeile_quellen(register, e.befund, texte_quelle, SPIELER, zeiten)
	var t: ZeitzeileText = ZeitzeileText.bilden(q, null, e.kern.spielzeit_s())
	var d: SchiffsPanel.Daten = HostOberflaeche.schiff_leser(register, e.befund, texte_quelle).call(null, eigene[0].quelle)
	# Assert
	assert_str(t.hafen).is_equal("Rotterdam")
	assert_str(t.lang).starts_with("Küstenfrachter in Rotterdam")
	assert_str(d.ziel_hafen).is_equal("Rotterdam")


# Nachweis vor dem Kauf und „Gekauft“ (EO Story 031) --------------------------------------------------------------------


class _NachweisPort extends EoFakeLs:
	var verdraengt: int = -1
	var besuch_ab: int = 0

	func verdraengt_bei_naechstem_eingriff() -> int:
		return verdraengt

	func besuch_log_beginn() -> int:
		return besuch_ab


func _log_eintrag(index: int, art: StringName, eingriff: int, besitzer: int = SPIELER) -> LogEintrag:
	var e: LogEintrag = LogEintrag.new()
	e.log_index = index
	e.art = art
	e.eingriff_id = eingriff
	e.besitzer = besitzer
	return e


func _nachweis_vor_kauf(port: _NachweisPort) -> Dictionary:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.investitionen_nachweis_max = 1
	var satz: NachweisSatz = NachweisSatz.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_NACHWEIS_TEXTE))
	return HostOberflaeche.nachweis_vor_kauf_quelle(port, func() -> KontrollPlaner: return planer, satz,
			func(t_s: int) -> String: return "Zeit %d" % t_s, func(s: StringName) -> String: return String(s)).call()


func test_nachweis_vor_kauf_ohne_verdraengung_und_mit_platz_sagt_ja() -> void:
	var n: Dictionary = _nachweis_vor_kauf(_NachweisPort.new())
	assert_str(n["warnung"]).is_empty()
	assert_str(n["stand"]).is_equal("eo_inv_nachweis_ja")


func test_nachweis_vor_kauf_nennt_die_zeit_des_verdraengten_fensters() -> void:
	var port: _NachweisPort = _NachweisPort.new()
	port.verdraengt = 3600
	assert_str(_nachweis_vor_kauf(port)["warnung"]).contains("Zeit 3600")


func test_nachweis_vor_kauf_zaehlt_nur_eigene_investitionen_mit_id_im_besuch() -> void:
	var port: _NachweisPort = _NachweisPort.new()
	port.besuch_ab = 1
	port.log = [_log_eintrag(0, Investitionen.ART_KAI_KAUFEN, 5), _log_eintrag(1, Investitionen.ART_KAI_KAUFEN, 0),
			_log_eintrag(2, Investitionen.ART_KAI_KAUFEN, 6, SPIELER + 1), _log_eintrag(3, LiniennetzApi.ART_TAKT_SETZEN, 7)]
	assert_str(_nachweis_vor_kauf(port)["stand"]).is_equal("eo_inv_nachweis_ja")
	port.log.append(_log_eintrag(4, Investitionen.ART_LINIE_KAUFEN, 8))
	assert_str(_nachweis_vor_kauf(port)["stand"]).is_equal("eo_inv_nachweis_ohne")


func test_gekauft_texte_kai_linie_und_region() -> void:
	var welt: WeltLeser = _befund.regeln.welt
	var tabelle: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(HostOberflaeche.PFAD_TEXTE)) as Dictionary)["texte"]
	var text: Callable = func(s: StringName) -> String: return String(tabelle.get(String(s), String(s)))
	var a: String = text.call(welt.text_schluessel(WeltLeser.ART_HAFEN, HAFEN_A))
	var kai: Dictionary = HostOberflaeche._gekauft_texte(_kauf(Investitionen.ART_KAI_KAUFEN,
			Investitionen.kai_nutzdaten(HAFEN_A, 3, PREIS)), welt, text, 4)
	assert_str(kai["zeile"]).is_equal("Gekauft: Kai in %s (3 von 4)." % a)
	assert_str(kai["unterzeile"]).is_equal("gekauft · %s 3 von 4" % a)
	var linie: Dictionary = HostOberflaeche._gekauft_texte(_kauf(Investitionen.ART_LINIE_KAUFEN,
			Investitionen.linie_nutzdaten([HAFEN_A, HAFEN_A], 1, PREIS)), welt, text, 4)
	assert_str(linie["eintrag"]).is_equal("Linie %s – %s" % [a, a])
	assert_str(linie["unterzeile"]).is_equal("gekauft")
	var region: Dictionary = HostOberflaeche._gekauft_texte(_kauf(Investitionen.ART_REGION_ERSCHLIESSEN,
			{Investitionen.NUTZ_REGION: welt.regionen()[0]}), welt, text, 4)
	assert_str(region["zeile"]).starts_with("Gekauft: ")
	assert_str(region["unterzeile"]).is_empty()
