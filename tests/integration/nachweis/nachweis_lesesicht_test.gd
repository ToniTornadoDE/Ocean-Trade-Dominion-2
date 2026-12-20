## Nachweis Story 020: Lesesicht des Nachweises im Snapshot (GDD AC-33, AC-44, AC-47, Regel 7 und 13; ADR-0015 Lücke 3).
## Inhalt und Atomarität gegen den echten Nachweis mit den Doubles des Testgerüsts; der Zugang über den [KernLesesichtPort]
## gegen den echten Kern ([EchterKernAufbau]).
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const Z := NachweisZustand.Wert
const T_Z: int = 0
const T_Z2: int = 200_000
const T_ENDE: int = 86_400
const E1: int = 1
const E2: int = 2
const E3: int = 3
const E4: int = 4
const OHNE_ALLE: int = 0
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES
const TAKT_12H: int = 43_200
const TAKT_24H: int = 86_400

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _eingaben: NachweisFertigstellen.FertigEingaben
var _pm: Array[int] = [20, 60, 200]
var _ablage: Dictionary = {}
var _rechnungen: int = 0
var _skala: int = 0
var _fehler: FehlerPort


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_ablage = {}
	_rechnungen = 0
	_skala = _skala_aus_regeldaten()
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]
	_nachweis = _neuer_nachweis()


## `skala_geld` aus der Regeldatendatei der Wirtschaft (nicht aus einem Literal des Tests).
func _skala_aus_regeldaten() -> int:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string("res://assets/data/stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string("res://assets/data/stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string("res://assets/data/darstellung/weltkarte.json"))
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.wirtschaft_regeldaten.skala_geld


func _neuer_nachweis() -> Nachweis:
	var n: Nachweis = Nachweis.new(KontrollPlaner.new(), [TAKT_12H, TAKT_24H], {&"fach": [&"a", &"b"]})
	_fehler = FehlerPort.new()
	n.fehler_setzen(_fehler)
	n.skala_geld_quelle_setzen(func() -> int: return _skala)
	n.schwellen_quelle_setzen(func() -> Array[int]: return _pm)
	n.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, 21))
	n.ablage_quelle_setzen(func(id: int) -> Variant: return _ablage.get(id, {}))
	n.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben:
		_rechnungen += 1
		return _eingaben)
	return n


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


func _annehmen(art: StringName, id: int, nutz: Dictionary, zeit: int, betrag: int = 0) -> void:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = nutz
	k.eingriff_id = id
	var w: Wirkung = Wirkung.new()
	w.betrag = betrag
	_nachweis.kommando_angenommen(k, id - 1, zeit, w, _register(zeit))


func _takt(id: int, linie: int, stufe: int, zeit: int) -> void:
	_annehmen(&"takt_setzen", id, {"linie": linie, "stufe": stufe}, zeit)


## Fenster bei [param t_z] mit den Eingriffen E1 (Takt Linie 1) und E2 (Kaikauf), bis zum Halt aller Verläufe außer dem Ende.
func _fenster(t_z: int, e_a: int, e_b: int) -> void:
	_nachweis.zwischenstand_angelegt(t_z, e_a - 1, _register(t_z))
	_takt(e_a, 1, 0, t_z + 1)
	_annehmen(&"kai_kaufen", e_b, {"hafen": 5, "zahl": 2}, t_z + 2, 777)
	for id: int in [e_a, e_b, OHNE_ALLE]:
		_wa.l_setzen(id if id != OHNE_ALLE else OHNE_ALLE, ERLOES, t_z + T_ENDE, 1_000_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, t_z + T_ENDE, 1_100_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, t_z, 0)
	_nachweis.fenster_zu(t_z).sichern(NachweisMessung.messwerte_lesen(_register(t_z + T_ENDE), t_z + T_ENDE))


func _halt(t_z: int, id: int) -> void:
	_nachweis.kontrolle_am_halt(t_z, id, t_z + T_ENDE, _register(t_z + T_ENDE, id))


func _fertig_machen() -> void:
	_fenster(T_Z, E1, E2)
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)


func _sicht() -> NachweisLesesicht:
	return _nachweis.lesesicht() as NachweisLesesicht


func _zeile(f: NachweisLesesicht.FensterSicht, id: int) -> NachweisLesesicht.Zeile:
	for z: NachweisLesesicht.Zeile in f.zeilen:
		if z.eingriff_id == id:
			return z
	return null


# AC-1: Fenster nach Beginn, Zeilen in Log-Reihenfolge, Rest zuletzt, rechnendes Fenster nur mit Beginn und Zustand.
func test_ac1_reihenfolge_inhalt_und_rechnendes_fenster() -> void:
	_fenster(T_Z2, E3, E4)
	_fenster(T_Z, E1, E2)
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)
	var s: NachweisLesesicht = _sicht()
	assert_int(s.fenster.size()).is_equal(2)
	assert_int(s.fenster[0].beginn_s).is_equal(T_Z)
	assert_int(s.fenster[1].beginn_s).is_equal(T_Z2)
	var f: NachweisLesesicht.FensterSicht = s.fenster[0]
	assert_bool(f.ergebnisse_da).is_true()
	assert_int(f.laenge_s).is_equal(T_ENDE)
	assert_int(f.zeilen.size()).is_equal(3)
	assert_int(f.zeilen[0].eingriff_id).is_equal(E1)
	assert_int(f.zeilen[1].eingriff_id).is_equal(E2)
	assert_str(String(f.zeilen[2].art)).is_equal(String(NachweisLesesicht.ART_REST))
	assert_bool(f.zusammen != null).is_true()
	assert_int(f.zeilen[0].neuer_wert).is_equal(TAKT_12H)
	assert_bool(f.zeilen[0].ermittelt).is_true()
	var rechnend: NachweisLesesicht.FensterSicht = s.fenster[1]
	assert_bool(rechnend.ergebnisse_da).is_false()
	assert_int(rechnend.zeilen.size()).is_equal(0)
	assert_int(rechnend.zustand).is_less(Z.BEREIT)
	assert_int(_skala).is_greater(0)
	assert_int(s.skala_geld).is_equal(_skala)


func test_ac1_einmalig_gezahlt_und_grund_bei_nicht_ermittelt() -> void:
	_fertig_machen()
	var z: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], E2)
	assert_bool(z.einmalig_gezahlt).is_true()
	assert_int(z.gezahlt).is_equal(777)
	assert_bool(_zeile(_sicht().fenster[0], E1).einmalig_gezahlt).is_false()
	# Grund: der Eintrag ohne Platz lautet „nicht ermittelt“.
	_nachweis.eintrag_finden(E1).grund = NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT
	var n: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], E1)
	assert_bool(n.ermittelt).is_false()
	assert_str(String(n.grund)).is_equal("versuche_erschoepft")
	assert_bool(n.kerbe).is_false()


# AC-2: Vor der Freigabe nichts, danach alles auf einmal.
func test_ac2_atomar_vor_und_nach_der_freigabe() -> void:
	_fenster(T_Z, E1, E2)
	_halt(T_Z, E1)
	_halt(T_Z, E2)
	var vorher: NachweisLesesicht = _sicht()
	assert_bool(vorher.fenster[0].ergebnisse_da).is_false()
	assert_int(vorher.fenster[0].zeilen.size()).is_equal(0)
	_halt(T_Z, OHNE_ALLE)
	var nachher: NachweisLesesicht = _sicht()
	assert_bool(nachher.fenster[0].ergebnisse_da).is_true()
	for z: NachweisLesesicht.Zeile in nachher.fenster[0].zeilen:
		assert_bool(z.ermittelt).is_true()


func test_ac2_nach_dem_laden_ohne_neue_rechnung() -> void:
	_fertig_machen()
	var vorher: NachweisLesesicht = _sicht()
	var rechnungen: int = _rechnungen
	var geladen: Nachweis = _neuer_nachweis()
	geladen.zuruecksetzen(_nachweis.fensterdaten_lesen())
	var nachher: NachweisLesesicht = geladen.lesesicht() as NachweisLesesicht
	assert_int(_rechnungen).is_equal(rechnungen)
	assert_bool(nachher.fenster[0].ergebnisse_da).is_true()
	assert_int(nachher.fenster[0].zeilen.size()).is_equal(vorher.fenster[0].zeilen.size())
	assert_int(nachher.fenster[0].zeilen[0].betrag).is_equal(vorher.fenster[0].zeilen[0].betrag)
	assert_int(nachher.fenster[0].zeilen[0].se).is_equal(vorher.fenster[0].zeilen[0].se)


# AC-3: sp, se, vergleich, abstand; ohne Prognose „nicht für die Trefferquote“ und ohne abstand.
func test_ac3_test_messung_ohne_und_mit_prognose() -> void:
	_ablage[E1] = {"delta": [1, 1, 1, 100_000, 1], "erl_basis": [1, 1, 1, 1_575_000, 1]}
	_fertig_machen()
	var f: NachweisLesesicht.FensterSicht = _sicht().fenster[0]
	var ohne: NachweisLesesicht.Zeile = _zeile(f, E2)
	assert_int(ohne.vergleich).is_equal(9)
	assert_bool(ohne.fuer_trefferquote).is_false()
	assert_bool(ohne.abstand_da).is_false()
	assert_int(ohne.abstand).is_equal(0)
	var mit: NachweisLesesicht.Zeile = _zeile(f, E1)
	var e: NachweisEintrag = _nachweis.eintrag_finden(E1)
	assert_bool(e.hat_prognose).is_true()
	assert_int(mit.vergleich).is_equal(e.vergleich)
	assert_int(mit.sp).is_equal(e.sp)
	assert_int(mit.se).is_equal(e.se)
	assert_int(mit.abstand).is_equal(e.abstand)
	assert_bool(mit.abstand_da).is_equal(e.hat_prognose)
	assert_bool(mit.fuer_trefferquote).is_equal(e.fuer_trefferquote)


# AC-5 und AC-4 (Eintrag ohne Bahn): Kerbe nur auf Gesehen und nur mit Bahn.
func test_ac5_kerbe_nur_auf_gesehen() -> void:
	_fertig_machen()
	assert_int(_sicht().fenster[0].zustand).is_equal(Z.BEREIT)
	assert_bool(_zeile(_sicht().fenster[0], E1).hat_bahn).is_true()
	assert_bool(_zeile(_sicht().fenster[0], E1).kerbe).is_false()
	assert_bool(_nachweis.folge_begonnen(T_Z)).is_true()
	assert_bool(_zeile(_sicht().fenster[0], E1).kerbe).is_true()
	# Kaikauf: keine Bahn, keine Kerbe, auch auf Gesehen.
	assert_bool(_zeile(_sicht().fenster[0], E2).hat_bahn).is_false()
	assert_bool(_zeile(_sicht().fenster[0], E2).kerbe).is_false()
	_nachweis.besuch_begonnen(0)
	var logbuch: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], E1)
	assert_int(logbuch.zustand).is_equal(Z.IM_LOGBUCH)
	assert_bool(logbuch.kerbe).is_false()


# GDD AC-47: aufgelöste Linie behält Ergebnis, hat keine Bahn und keine Kerbe.
func test_aufgeloeste_linie_hat_keine_bahn_und_keine_kerbe() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_takt(E1, 1, 0, 1)
	_annehmen(&"linie_aufloesen", E2, {"linie": 1}, 2)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_100_000)
	_wa.l_setzen(E1, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(E2, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, 1_000_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)
	_nachweis.folge_begonnen(T_Z)
	var z: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], E1)
	assert_bool(z.ermittelt).is_true()
	assert_bool(z.aufgeloest).is_true()
	assert_bool(z.hat_bahn).is_false()
	assert_bool(z.kerbe).is_false()


# AC-4: Zugang am LesesichtPort, Stempel, ohne Nachweis null, zweimal lesen gleich und ohne Wirkung.
func test_ac4_zugang_stempel_und_keine_wirkung() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	var ohne: LesesichtPort = a.kern.lesesicht_port()
	assert_object(ohne.nachweis_lesen(ohne.snapshot())).is_null()
	a.kern.nachweis_anmelden(_nachweis)
	assert_bool(a.gruenden()).is_true()
	_fertig_machen()
	var port: LesesichtPort = a.kern.lesesicht_port()
	var snap: Snapshot = port.snapshot()
	var summe: String = a.summe()
	var fehler: int = a.kern.fehler_wert()
	var erste: NachweisLesesicht = port.nachweis_lesen(snap) as NachweisLesesicht
	var zweite: NachweisLesesicht = port.nachweis_lesen(snap) as NachweisLesesicht
	assert_object(erste).is_not_null()
	assert_int(erste.snapshot_id).is_equal(snap.snapshot_id)
	assert_int(erste.gueltig_ab_s).is_equal(snap.spielzeit_s)
	assert_int(erste.fenster.size()).is_equal(zweite.fenster.size())
	assert_int(erste.fenster[0].zeilen[0].betrag).is_equal(zweite.fenster[0].zeilen[0].betrag)
	assert_str(a.summe()).is_equal(summe)
	assert_int(a.kern.fehler_wert()).is_equal(fehler)


# Fehlt die Quelle von skala_geld, trägt die Sicht 0 und der FehlerPort hört es genau einmal.
func test_skala_geld_fehlt_ist_null_und_wird_einmal_gemeldet() -> void:
	var n: Nachweis = Nachweis.new()
	var fehler: FehlerPort = FehlerPort.new()
	n.fehler_setzen(fehler)
	assert_int((n.lesesicht() as NachweisLesesicht).skala_geld).is_equal(0)
	var gezaehlt: int = fehler.wert()
	assert_int(gezaehlt).is_not_equal(0)
	n.lesesicht()
	assert_int(fehler.wert()).is_equal(gezaehlt)


# GDD AC-47: Die Auflösung zählt im selben Fenster, auch wenn sie vor dem Eingriff liegt; die Zeile der Auflösung hat keine Bahn.
func test_aufloesen_vor_dem_eingriff_zaehlt_im_selben_fenster() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_annehmen(&"linie_aufloesen", E1, {"linie": 1}, 1)
	_takt(E2, 1, 0, 2)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_100_000)
	for id: int in [E1, E2, OHNE_ALLE]:
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)
	_nachweis.folge_begonnen(T_Z)
	var f: NachweisLesesicht.FensterSicht = _sicht().fenster[0]
	for id: int in [E1, E2]:
		var z: NachweisLesesicht.Zeile = _zeile(f, id)
		assert_bool(z.aufgeloest).is_true()
		assert_bool(z.hat_bahn).is_false()
		assert_bool(z.kerbe).is_false()


# Eine andere Linie im selben Fenster bleibt unberührt.
func test_aufloesen_einer_anderen_linie_aendert_nichts() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_takt(E1, 1, 0, 1)
	_annehmen(&"linie_aufloesen", E2, {"linie": 2}, 2)
	var z: NachweisLesesicht.Zeile = null
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_100_000)
	for id: int in [E1, E2, OHNE_ALLE]:
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)
	z = _zeile(_sicht().fenster[0], E1)
	assert_bool(z.aufgeloest).is_false()
	assert_bool(z.hat_bahn).is_true()


## Die Zeile E1 trägt keine Werte, aber genau diesen Grund (GDD AC-36).
func _grund_pruefen(grund: StringName) -> void:
	var z: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], E1)
	assert_bool(z.ermittelt).is_false()
	assert_str(String(z.grund)).is_equal(String(grund))
	assert_int(z.se).is_equal(0)
	assert_int(z.sp).is_equal(0)
	assert_int(z.betrag).is_equal(0)
	assert_int(z.abstand).is_equal(0)
	assert_bool(z.abstand_da).is_false()
	assert_bool(z.kerbe).is_false()


# GDD AC-36: die drei Gründe des Kerns, davon „Zwischenstand fehlt“ auch für einen verdrängten Auftrag (für den Nachweis dieselbe Meldung).
func test_ac36_gruende_des_kerns() -> void:
	for grund: StringName in NachweisEintrag.GRUENDE_KERN:
		before_test()
		_fenster(T_Z, E1, E2)
		_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, grund)
		_halt(T_Z, E2)
		_halt(T_Z, OHNE_ALLE)
		_nachweis.folge_begonnen(T_Z)
		_grund_pruefen(grund)


func test_ac36_grund_wert_ungueltig() -> void:
	_fenster(T_Z, E1, E2)
	_nachweis.fenster_zu(T_Z).haupt.gueltig = false
	for id: int in [E1, E2, OHNE_ALLE]:
		_halt(T_Z, id)
	_nachweis.folge_begonnen(T_Z)
	_grund_pruefen(NachweisEintrag.GRUND_WERT_UNGUELTIG)


func test_ac36_grund_grenze_erreicht() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in [1, 2, 3, 4]:
		_takt(id, 1, id % 2, T_Z + id)
	assert_bool(_nachweis.eintrag_finden(4).platz).is_false()
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_100_000)
	for id: int in [1, 2, 3, OHNE_ALLE]:
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in [1, 2, 3, OHNE_ALLE]:
		_halt(T_Z, id)
	_nachweis.folge_begonnen(T_Z)
	var z: NachweisLesesicht.Zeile = _zeile(_sicht().fenster[0], 4)
	assert_bool(z.ermittelt).is_false()
	assert_str(String(z.grund)).is_equal(String(NachweisEintrag.GRUND_GRENZE_ERREICHT))
	assert_int(z.betrag).is_equal(0)
	assert_bool(z.kerbe).is_false()


# Der Zwischenstand allein öffnet kein Fenster im Nachweis (es entsteht mit dem ersten Eingriff): Es gibt nichts zu zeigen. Ein Fenster ohne
# Eintrag kann nur nach dem Laden entstehen, wenn die Einträge nicht lesbar waren; `fenster_beginne` zählt es dann trotzdem auf.
func test_zwischenstand_allein_zeigt_kein_fenster() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	assert_int(_sicht().fenster.size()).is_equal(0)
