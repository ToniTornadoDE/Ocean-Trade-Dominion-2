## [method HostZeitraffer.fenster_eintraege]: Die Nachweis-Fenster gehen als Ergebniskarten an Halbblatt und Logbuch
## (GDD zeitraffer-rueckkehr-logbuch.md, Block NACHWEIS; ADR-0013-Nachtrag §4). Je Karte ein Eintrag in Listenreihenfolge;
## ein Fenster, das noch rechnet, steht im Halbblatt als „wird gerechnet“ und fehlt im Logbuch.
extends GdUnitTestSuite

const SKALA: int = 100
const ACHT_H_S: int = 28_800
const MAX_S: int = 172_800

var _satz: NachweisSatz


func before_test() -> void:
	_satz = NachweisSatz.aus_text(NwTexteFixture.TABELLE_JSON)


static func _texte(schluessel: StringName) -> String:
	return "[%s]" % schluessel


static func _zeile(id: int, se: int, betrag: int) -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = id
	z.art = NachweisSatz.ART_TAKT
	z.ziel = id
	z.alter_wert = id * 3600
	z.neuer_wert = 43_200
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = se
	z.betrag = betrag
	z.vergleich = 0
	z.kerbe = true
	return z


static func _fenster(beginn_s: int, zeilen: Array[NachweisLesesicht.Zeile], da: bool) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = beginn_s
	f.zustand = NachweisZustand.Wert.GESEHEN if da else NachweisZustand.Wert.OFFEN
	f.ergebnisse_da = da
	f.laenge_s = ACHT_H_S if da else 0
	f.zeilen = zeilen
	return f


func _zwei_fenster() -> Array[NachweisLesesicht.FensterSicht]:
	var fertig: Array[NachweisLesesicht.Zeile] = [_zeile(1, 2, 630_000), _zeile(2, -1, -120_000)]
	var offen: Array[NachweisLesesicht.Zeile] = []
	var liste: Array[NachweisLesesicht.FensterSicht] = [_fenster(3600, fertig, true), _fenster(7200, offen, false)]
	return liste


func test_fenster_eintraege_halbblatt_je_karte_ein_eintrag_und_rechnendes_fenster_zuletzt() -> void:
	var e: Dictionary = HostZeitraffer.fenster_eintraege(_zwei_fenster(), _satz, SKALA, MAX_S, _texte)
	var hb: Array = e["halbblatt"]
	assert_int(hb.size()).is_equal(3)
	assert_bool(hb[0]["daten"] is Ergebniskarte.Daten).is_true()
	assert_str((hb[0]["daten"] as Ergebniskarte.Daten).satz).is_equal("Takt [bm_linie_vorlaeufig] von 1 h auf 12 h.")
	assert_bool(hb[0]["rechnet"]).is_false()
	assert_str((hb[1]["daten"] as Ergebniskarte.Daten).satz).is_equal("Takt [bm_linie_vorlaeufig] von 2 h auf 12 h.")
	assert_object(hb[2]["daten"]).is_null()
	assert_bool(hb[2]["rechnet"]).is_true()


func test_fenster_eintraege_logbuch_nur_fertige_karten_mit_beginn_und_bezug() -> void:
	var e: Dictionary = HostZeitraffer.fenster_eintraege(_zwei_fenster(), _satz, SKALA, MAX_S, _texte)
	var lb: Array = e["logbuch"]
	assert_int(lb.size()).is_equal(2)
	for f: Dictionary in lb:
		assert_bool(f["daten"] is Ergebniskarte.Daten).is_true()
		assert_int(int(f["beginn_s"])).is_equal(3600)
	# Der Bezug nennt den Eingriff der Karte, damit die Karte genau seine Bahn zeigt (ZR AC-26), in beiden Blättern.
	for liste: Array in [lb, e["halbblatt"]]:
		assert_int(int(liste[0]["bezug"])).is_equal(1)
		assert_int(int(liste[1]["bezug"])).is_equal(2)


func test_fenster_eintraege_ohne_fenster_oder_satz_leer() -> void:
	var leer: Array[NachweisLesesicht.FensterSicht] = []
	var e: Dictionary = HostZeitraffer.fenster_eintraege(leer, _satz, SKALA, MAX_S, _texte)
	assert_array(e["halbblatt"]).is_empty()
	assert_array(e["logbuch"]).is_empty()
	var ohne: Dictionary = HostZeitraffer.fenster_eintraege(_zwei_fenster(), null, SKALA, MAX_S, _texte)
	assert_array(ohne["logbuch"]).is_empty()


static func _zeit(t_s: int) -> String:
	return "T%d" % t_s


# Fensterkopf: nur die erste Karte eines Fensters trägt ihn, auch das rechnende Fenster (ohne Dauer).
func test_fenster_eintraege_erster_eintrag_je_fenster_traegt_den_kopf() -> void:
	var e: Dictionary = HostZeitraffer.fenster_eintraege(_zwei_fenster(), _satz, SKALA, MAX_S, _texte, _zeit)
	var hb: Array = e["halbblatt"]
	assert_str(String(hb[0]["kopf"])).is_equal(
			ErgebniskarteDatenAusFenster.kopf(_zwei_fenster()[0], _satz, _zeit, _texte))
	assert_bool((hb[1] as Dictionary).has("kopf")).is_false()
	assert_bool((hb[2] as Dictionary).has("kopf")).is_true()
	var lb: Array = e["logbuch"]
	assert_bool((lb[0] as Dictionary).has("kopf")).is_true()
	assert_bool((lb[1] as Dictionary).has("kopf")).is_false()


func _mit_fracht(teu: int) -> Snapshot:
	var sicht: FrachtLesesicht = FrachtLesesicht.new()
	sicht._abgeliefert = {KommandoDienst.BESITZER_SPIELER: teu} as Dictionary[int, int]
	var snapshot: Snapshot = Snapshot.new()
	snapshot.sicht_ablegen(HostZeitraffer.SICHT_FRACHT, sicht)
	return snapshot


# Fracht AC-63: abgelieferte TEU des Spielers seit dem geladenen Stand; −1 ohne Ausgangswert oder ohne Sicht.
func test_abgeliefert_seit_ist_differenz_zum_geladenen_stand() -> void:
	assert_int(HostZeitraffer.abgeliefert_teu(_mit_fracht(5000))).is_equal(5000)
	assert_int(HostZeitraffer.abgeliefert_seit(_mit_fracht(5000), 3760)).is_equal(1240)
	assert_int(HostZeitraffer.abgeliefert_seit(_mit_fracht(5000), -1)).is_equal(-1)
	assert_int(HostZeitraffer.abgeliefert_seit(Snapshot.new(), 3760)).is_equal(-1)
	assert_int(HostZeitraffer.abgeliefert_teu(null)).is_equal(-1)


# ADR-0015 Nachtrag 2026-12-22: Die Kontingente für den Grund „nicht ermittelt“ kommen aus Klasse B des Kerns.
func test_bausteine_aus_klasse_b_lesen_die_kontingente() -> void:
	var roh: String = JSON.stringify({"version": 1, "klasse_b": {"eingriffe_nachweis_max": "3",
			"investitionen_nachweis_max": "2", "kontroll_versuche_max": "4"}})
	var b: ErgebniskarteDatenAusFenster.Bausteine = HostZeitraffer.bausteine_aus(roh)
	assert_int(b.eingriffe_max).is_equal(3)
	assert_int(b.investitionen_max).is_equal(2)
	assert_int(b.versuche_max).is_equal(4)


func test_bausteine_aus_leerem_text_tragen_nullen() -> void:
	var b: ErgebniskarteDatenAusFenster.Bausteine = HostZeitraffer.bausteine_aus("")
	assert_object(b).is_not_null()
	assert_int(b.eingriffe_max).is_equal(0)


func test_fenster_eintraege_reichen_die_bausteine_an_den_adapter() -> void:
	var z: NachweisLesesicht.Zeile = _zeile(4, 0, 0)
	z.ermittelt = false
	z.grund = NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	var liste: Array[NachweisLesesicht.FensterSicht] = [_fenster(3600, zeilen, true)]
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.versuche_max = 3
	var e: Dictionary = HostZeitraffer.fenster_eintraege(liste, _satz, SKALA, MAX_S, _texte, Callable(), b)
	var d: Ergebniskarte.Daten = e["halbblatt"][0]["daten"]
	assert_str(d.satz).contains("3")
	assert_str(d.satz).is_equal(_satz.satz_nicht_ermittelt("Takt [bm_linie_vorlaeufig] von 4 h auf 12 h",
			_satz.grund(_grund_eintrag(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT), 0, 0, 3)))


static func _grund_eintrag(grund: StringName) -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.grund = grund
	return e


# Kartenzeile „Linie … · Takt …“: der Takt einer Linie kommt aus der Liniennetz-Lesesicht im Snapshot.
func test_linien_takt_leser_liest_takt_aus_dem_snapshot() -> void:
	var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	ls.quelle = 5
	ls.takt_s = 28_800
	var sicht: LiniennetzLesesicht = LiniennetzLesesicht.new()
	sicht._linien[5] = ls
	var snapshot: Snapshot = Snapshot.new()
	snapshot.sicht_ablegen(Karte.SICHT_LINIENNETZ, sicht)
	var leser: Callable = HostZeitraffer.linien_takt_leser(snapshot)
	assert_int(int(leser.call(5))).is_equal(28_800)
	assert_int(int(leser.call(6))).is_equal(-1)
	assert_int(int(HostZeitraffer.linien_takt_leser(null).call(5))).is_equal(-1)


# Regel 12 und 18a: Ein im letzten Besuch gezeigtes Fenster fehlt im Halbblatt und unter „Neu“, steht aber unter „Alle“.
# Das Fenster beginnt bei 3600 und endet nach ACHT_H_S.
func test_fenster_eintraege_neu_nach_ende_und_zustand(zustand: int, grenze_nach_ende_s: int, neu: bool, _test_parameters := [
		[NachweisZustand.Wert.IM_LOGBUCH, 0, false],
		[NachweisZustand.Wert.IM_LOGBUCH, -1, true],
		[NachweisZustand.Wert.GESEHEN, 0, true],
		[NachweisZustand.Wert.BEREIT, 600, true]]) -> void:
	var liste: Array[NachweisLesesicht.FensterSicht] = _zwei_fenster()
	liste[0].zustand = zustand
	var grenze: int = 3600 + ACHT_H_S + grenze_nach_ende_s
	var e: Dictionary = HostZeitraffer.fenster_eintraege(liste, _satz, SKALA, MAX_S, _texte, Callable(), null, grenze)
	# Das rechnende Fenster steht immer im Halbblatt.
	assert_int((e["halbblatt"] as Array).size()).is_equal(3 if neu else 1)
	assert_bool((e["halbblatt"] as Array).back()["rechnet"]).is_true()
	var verlauf: Array[LogbuchListe.Eintrag] = []
	assert_int(LogbuchBlatt.ordnen(verlauf, e["logbuch"], LogbuchBlatt.Filter.ALLE, grenze).size()).is_equal(2)
	assert_int(LogbuchBlatt.ordnen(verlauf, e["logbuch"], LogbuchBlatt.Filter.NEU, grenze).size()).is_equal(2 if neu else 0)
