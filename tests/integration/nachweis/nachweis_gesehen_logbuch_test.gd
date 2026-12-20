## Nachweis Story 019: Zustände Gesehen und Im Logbuch (GDD AC-38 Rest, AC-56; ADR-0015 Lücke 3). `folge_begonnen(t_z)` setzt das
## Fenster von Bereit auf Gesehen und meldet `gesehen(t_z)` genau einmal; `besuch_begonnen` setzt Gesehen auf Im Logbuch und
## begrenzt die Fenster erneut. Die Aufrufe der Karte und des Kerns macht der Test selbst.
extends GdUnitTestSuite

const Z := NachweisZustand.Wert
const FENSTER_MAX: int = 21
const T_ENDE_ABSTAND: int = 1_000

var _nachweis: Nachweis
var _meldungen: GesehenMelder
var _naechste_id: int = 0


## Sammelt die Meldungen des Signals `gesehen`.
class GesehenMelder:
	extends RefCounted
	var t_z_liste: Array[int] = []

	func melden(t_z: int) -> void:
		t_z_liste.append(t_z)


func before_test() -> void:
	_naechste_id = 0
	_nachweis = Nachweis.new(KontrollPlaner.new())
	_nachweis.fehler_setzen(FehlerPort.new())
	_nachweis.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, FENSTER_MAX))
	_meldungen = GesehenMelder.new()
	_nachweis.gesehen.connect(_meldungen.melden)


func _eingriff(t_z: int, versatz: int) -> int:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten = {"linie": 1, "stufe": 0}
	_naechste_id += 1
	k.eingriff_id = _naechste_id
	_nachweis.kommando_angenommen(k, t_z + versatz - 1, t_z + versatz, Wirkung.new(), null)
	return k.eingriff_id


func _oeffnen(t_z: int) -> int:
	_nachweis.zwischenstand_angelegt(t_z, t_z, null)
	return _eingriff(t_z, 1)


## Bringt das Fenster bis Bereit.
func _bereit(t_z: int, id: int) -> void:
	_nachweis.zielzeit_bestaetigt(t_z + T_ENDE_ABSTAND)
	_nachweis.fensterende_erreicht(t_z + T_ENDE_ABSTAND, -1, null)
	_nachweis.kontrolle_gestartet(t_z, id, 1)
	_nachweis.kontrolle_am_halt(t_z, id, t_z + T_ENDE_ABSTAND, null)


func test_ac4_folge_begonnen_setzt_gesehen_und_meldet_einmal() -> void:
	var id: int = _oeffnen(100)
	_bereit(100, id)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)
	assert_bool(_nachweis.folge_begonnen(100)).is_true()
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.GESEHEN)
	assert_array(_meldungen.t_z_liste).is_equal([100])
	assert_bool(_nachweis.folge_begonnen(100)).is_false()
	assert_array(_meldungen.t_z_liste).is_equal([100])
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.GESEHEN)


func test_ac1_alle_eintraege_des_fensters_werden_gesehen() -> void:
	var a: int = _oeffnen(100)
	var b: int = _eingriff(100, 2)
	_bereit(100, a)
	_nachweis.kontrolle_am_halt(100, b, 100 + T_ENDE_ABSTAND, null)
	_nachweis.kontrolle_am_halt(100, Kennungen.KEIN_EINGRIFF, 100 + T_ENDE_ABSTAND, null)
	_nachweis.folge_begonnen(100)
	assert_int(_nachweis.eintrag_zustand(a)).is_equal(Z.GESEHEN)
	assert_int(_nachweis.eintrag_zustand(b)).is_equal(Z.GESEHEN)
	assert_array(_meldungen.t_z_liste).is_equal([100])


func test_ac4_unbekannte_zeit_und_falscher_zustand_aendern_nichts() -> void:
	var id: int = _oeffnen(100)
	assert_bool(_nachweis.folge_begonnen(555)).is_false()
	assert_bool(_nachweis.folge_begonnen(100)).is_false()
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.OFFEN)
	_nachweis.zielzeit_bestaetigt(100 + T_ENDE_ABSTAND)
	_nachweis.fensterende_erreicht(100 + T_ENDE_ABSTAND, -1, null)
	_nachweis.kontrolle_gestartet(100, id, 1)
	assert_bool(_nachweis.folge_begonnen(100)).is_false()
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WIRD_GERECHNET)
	assert_array(_meldungen.t_z_liste).is_empty()


func test_ac2_besuch_begonnen_setzt_gesehen_auf_im_logbuch() -> void:
	var id: int = _oeffnen(100)
	_bereit(100, id)
	_nachweis.folge_begonnen(100)
	_nachweis.besuch_begonnen(5_000)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.IM_LOGBUCH)
	assert_array(_meldungen.t_z_liste).is_equal([100])
	assert_bool(_nachweis.folge_begonnen(100)).is_false()


func test_ac4_bereit_bleibt_bei_besuch_begonnen_bereit() -> void:
	var id: int = _oeffnen(100)
	_bereit(100, id)
	_nachweis.besuch_begonnen(5_000)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)
	assert_bool(_nachweis.folge_begonnen(100)).is_true()
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.GESEHEN)


func test_ac2_ohne_besuch_begonnen_bleibt_gesehen_gesehen() -> void:
	var id: int = _oeffnen(100)
	_bereit(100, id)
	_nachweis.folge_begonnen(100)
	# Ein Neuladen im selben Besuch ruft besuch_begonnen nicht (Kern, ADR-0015 Lücke 3a); der Zustand bleibt.
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.GESEHEN)
	assert_int(_nachweis.fenster_zu(100).zustand).is_equal(Z.GESEHEN)


func test_ac2_besuch_ohne_fenster_aendert_nichts() -> void:
	_nachweis.besuch_begonnen(10)
	assert_int(_nachweis.fenster_anzahl()).is_equal(0)


func test_ac2_zustandsfolge_alle_sieben_in_reihenfolge() -> void:
	var id: int = _oeffnen(100)
	_bereit(100, id)
	_nachweis.folge_begonnen(100)
	_nachweis.besuch_begonnen(5_000)
	var fenster: NachweisFenster = _nachweis.fenster_zu(100)
	assert_array(fenster.zustandsfolge).is_equal([Z.OFFEN, Z.WARTET, Z.WIRD_GERECHNET, Z.BEREIT, Z.GESEHEN, Z.IM_LOGBUCH])
	_nachweis.fenster_zu(100).zustand_anheben(Z.VERWORFEN)
	assert_int(fenster.zustandsfolge.size()).is_equal(7)


func test_ac2_besuch_begonnen_begrenzt_die_fenster_erneut() -> void:
	for i: int in FENSTER_MAX + 1:
		var t_z: int = 100 + i * 10_000
		var id: int = _oeffnen(t_z)
		_bereit(t_z, id)
		_nachweis.folge_begonnen(t_z)
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX + 1)
	_nachweis.besuch_begonnen(900_000)
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX)
	assert_object(_nachweis.fenster_zu(100)).is_null()
