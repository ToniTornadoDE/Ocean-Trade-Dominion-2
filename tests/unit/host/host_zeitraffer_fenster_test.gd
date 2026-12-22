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
	z.satz = "Satz %d" % id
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
	assert_str((hb[0]["daten"] as Ergebniskarte.Daten).satz).is_equal("Satz 1")
	assert_bool(hb[0]["rechnet"]).is_false()
	assert_str((hb[1]["daten"] as Ergebniskarte.Daten).satz).is_equal("Satz 2")
	assert_object(hb[2]["daten"]).is_null()
	assert_bool(hb[2]["rechnet"]).is_true()


func test_fenster_eintraege_logbuch_nur_fertige_karten_mit_beginn_und_bezug() -> void:
	var e: Dictionary = HostZeitraffer.fenster_eintraege(_zwei_fenster(), _satz, SKALA, MAX_S, _texte)
	var lb: Array = e["logbuch"]
	assert_int(lb.size()).is_equal(2)
	for f: Dictionary in lb:
		assert_bool(f["daten"] is Ergebniskarte.Daten).is_true()
		assert_int(int(f["beginn_s"])).is_equal(3600)
		assert_int(int(f["bezug"])).is_equal(3600)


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
