## Nachweis Story 022: Fensterdaten des Nachweises im Spielstand (GDD AC-52, ADR-0015 Lücken 2 und 3, ADR-0002 §7).
## Der Wertbaum aus `fensterdaten_lesen()` geht durch den echten Wertbaum-Kodierer und -Dekodierer (kein bool, kein null, kein
## float) und kommt über `zuruecksetzen()` in einen frischen Nachweis; die Prognose-Ablage ist die echte [PrognoseAblage].
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 1_000
const T_ENDE: int = T_Z + 86_400
const OHNE_ALLE: int = 0
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES
const FENSTER_MAX: int = 21
const BYTE_JE_FENSTER: int = 1_536
const MASSNAHMEN: int = 3
const INVESTITIONEN: int = 2

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _fehler: FehlerPort
var _ablage: PrognoseAblage
var _eingaben: NachweisFertigstellen.FertigEingaben
var _pm: Array[int] = [20, 60, 200]


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_ablage = PrognoseAblage.new(32)
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]
	_nachweis = _neu()


func _neu() -> Nachweis:
	_fehler = FehlerPort.new()
	var planer: KontrollPlaner = KontrollPlaner.aus_klasse_b({
		KontrollPlaner.NAME_EINGRIFFE: str(MASSNAHMEN), KontrollPlaner.NAME_INVESTITIONEN: str(INVESTITIONEN)})
	var n: Nachweis = Nachweis.new(planer)
	n.fehler_setzen(_fehler)
	n.schwellen_quelle_setzen(func() -> Array[int]: return _pm)
	n.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, FENSTER_MAX))
	n.fenster_max_quelle_setzen(func() -> int: return 172_800)
	n.ablage_quelle_setzen(_ablage_lesen)
	return n


func _ablage_lesen(eingriff_id: int) -> Dictionary:
	var e: PrognoseAblage.Eintrag = _ablage.eintrag(eingriff_id)
	if e == null:
		return {}
	return {"delta": e.delta, "erl_basis": e.erl_basis}


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


func _art(index: int) -> StringName:
	return &"takt_setzen" if index < MASSNAHMEN else &"linie_kaufen"


## Öffnet das Fenster `t_z` und nimmt drei Maßnahmen und zwei Investitionen an; die IDs laufen ab `basis + 1`.
func _annehmen(t_z: int, basis: int) -> void:
	_nachweis.zwischenstand_angelegt(t_z, basis * 10, _register(t_z))
	for i: int in MASSNAHMEN + INVESTITIONEN:
		var k: Kommando = Kommando.new()
		k.art = _art(i)
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"linie": Nw1.LINIE_A, "stufe": 1}
		k.eingriff_id = basis + i + 1
		var w: Wirkung = Wirkung.new()
		w.alter_wert = 2 + i
		w.betrag = 250_000 * (i - MASSNAHMEN + 1) if i >= MASSNAHMEN else 0
		var zeit: int = t_z + 1 + i * 1_800
		_nachweis.kommando_angenommen(k, basis * 10 + i, zeit, w, _register(zeit))
		if i < MASSNAHMEN:
			_ablage.anlegen(k.eingriff_id, 1, true)
			_ablage.messpunkt_anfuegen(k.eingriff_id, 100_000, 1_000_000, 1, -1)


func _erloese(t_ende: int, basis: int) -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, t_ende, 2_000_000)
	_wa.l_setzen(OHNE_ALLE, ERLOES, t_ende, 1_200_000)
	for i: int in MASSNAHMEN + INVESTITIONEN:
		_wa.l_setzen(basis + i + 1, ERLOES, t_ende, 1_500_000 + i * 90_000)


## Bringt das Fenster bis zum Hauptwert (Wartet), meldet den Start und hält alle Verläufe außer dem letzten.
func _bis_zum_letzten_halt(t_z: int, basis: int) -> void:
	var t_ende: int = t_z + 86_400
	_erloese(t_ende, basis)
	_nachweis.zielzeit_bestaetigt(t_ende)
	_nachweis.fensterende_erreicht(t_ende, -1, _register(t_ende))
	_nachweis.kontrolle_gestartet(t_z, basis + 1, 1)
	for i: int in MASSNAHMEN + INVESTITIONEN:
		_nachweis.kontrolle_am_halt(t_z, basis + i + 1, t_ende, _register(t_ende, basis + i + 1))


func _letzter_halt(t_z: int, n: Nachweis = null) -> void:
	var ziel: Nachweis = n if n != null else _nachweis
	var t_ende: int = t_z + 86_400
	ziel.kontrolle_am_halt(t_z, OHNE_ALLE, t_ende, _register(t_ende, OHNE_ALLE))


func _fertig_bauen(t_z: int, basis: int) -> void:
	_annehmen(t_z, basis)
	_bis_zum_letzten_halt(t_z, basis)
	_letzter_halt(t_z)
	assert_bool(_nachweis.fenster_fertigstellen(t_z, _eingaben)).is_true()


## Kodiert den Wertbaum und liest ihn zurück, wie es der Platz tut.
func _rundlauf(daten: Variant) -> Variant:
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(daten)
	assert_bool(kodiert.ok).override_failure_message(kodiert.fehler_text).is_true()
	var gelesen: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	assert_bool(gelesen.ok).is_true()
	return gelesen.wert


func _bytes(daten: Variant) -> PackedByteArray:
	return WertbaumKodierer.kodieren(daten).bytes


func test_ac1_ac2_fertiges_fenster_kommt_wortgleich_zurueck() -> void:
	_fertig_bauen(T_Z, 0)
	_nachweis.folge_begonnen(T_Z)
	var vorher: Variant = _nachweis.fensterdaten_lesen()
	assert_object(vorher).is_not_null()
	var neu: Nachweis = _neu()
	neu.zuruecksetzen(_rundlauf(vorher))
	assert_array(_bytes(neu.fensterdaten_lesen())).is_equal(_bytes(vorher))
	var a: NachweisFenster = _nachweis.fenster_zu(T_Z)
	var b: NachweisFenster = neu.fenster_zu(T_Z)
	assert_object(b).is_not_null()
	assert_array([b.t_z, b.log_index, b.max_s, b.ende_s, b.zustand]).is_equal([a.t_z, a.log_index, a.max_s, a.ende_s, a.zustand])
	assert_int(b.zustand).is_equal(NachweisZustand.Wert.GESEHEN)
	assert_bool(b.gestartet).is_true()
	assert_array(b.zustandsfolge).is_equal(a.zustandsfolge)
	assert_array(b.auftraege).is_equal(a.auftraege)
	assert_bool(b.freigegeben and b.fertig).is_true()
	assert_bool(b.haupt_entfallen).is_false()
	assert_int(b.haupt.erloes).is_equal(a.haupt.erloes)
	assert_int(b.zwischen.t_s).is_equal(T_Z)
	assert_int(b.kontrollwerte.size()).is_equal(a.kontrollwerte.size())
	for id: int in a.kontrollwerte:
		assert_int(b.kontrollwerte[id].erloes).is_equal(a.kontrollwerte[id].erloes)
		assert_int(b.kontrollwerte[id].t_s).is_equal(T_ENDE)
	assert_int(b.rest.ergebnis).is_equal(a.rest.ergebnis)
	assert_int(b.zusammen.ergebnis).is_equal(a.zusammen.ergebnis)
	assert_str(b.rest.kommando_art).is_equal(a.rest.kommando_art)
	assert_int(neu.eintraege().size()).is_equal(MASSNAHMEN + INVESTITIONEN)
	for e: NachweisEintrag in _nachweis.eintraege():
		var g: NachweisEintrag = neu.eintrag_finden(e.eingriff_id)
		assert_object(g).is_not_null()
		assert_array([g.kommando_art, g.ziel, g.alter_wert, g.neuer_wert, g.betrag, g.t_i, g.log_index, g.t_z, g.platz, g.grund]) \
				.is_equal([e.kommando_art, e.ziel, e.alter_wert, e.neuer_wert, e.betrag, e.t_i, e.log_index, e.t_z, e.platz, e.grund])
		assert_array([g.erl_ti, g.erl_ti_gueltig, g.fertig, g.hat_prognose, g.sp, g.se, g.ergebnis, g.basis, g.vergleich, g.abstand]) \
				.is_equal([e.erl_ti, e.erl_ti_gueltig, e.fertig, e.hat_prognose, e.sp, e.se, e.ergebnis, e.basis, e.vergleich, e.abstand])
		assert_array([g.fuer_trefferquote, g.ursache, g.k, g.beitraege]).is_equal([e.fuer_trefferquote, e.ursache, e.k, e.beitraege])
		assert_int(neu.eintrag_zustand(e.eingriff_id)).is_equal(NachweisZustand.Wert.GESEHEN)
	assert_int(_fehler.wert()).is_equal(0)


func test_ac1_ergebnisse_erscheinen_nach_dem_laden_erst_mit_dem_letzten_verlauf() -> void:
	_annehmen(T_Z, 0)
	_bis_zum_letzten_halt(T_Z, 0)
	var vorher: Variant = _nachweis.fensterdaten_lesen()
	assert_that((vorher as Dictionary)["auftraege"]).is_equal([[T_Z, OHNE_ALLE]])
	var neu: Nachweis = _neu()
	neu.zuruecksetzen(_rundlauf(vorher))
	assert_bool(neu.fenster_freigegeben(T_Z)).is_false()
	assert_bool(neu.fenster_zu(T_Z).gestartet).is_true()
	assert_int(neu.eintrag_zustand(1)).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	assert_object(neu.kontrollwert(T_Z, 1)).is_null()
	assert_that((neu.fensterdaten_lesen() as Dictionary)["auftraege"]).is_equal([[T_Z, OHNE_ALLE]])
	_letzter_halt(T_Z, neu)
	assert_bool(neu.fenster_freigegeben(T_Z)).is_true()
	assert_int(neu.eintrag_zustand(1)).is_equal(NachweisZustand.Wert.BEREIT)
	assert_object(neu.kontrollwert(T_Z, 1)).is_not_null()
	assert_bool(neu.fenster_fertigstellen(T_Z, _eingaben)).is_true()
	# Der Kontingentplan ist mit geladen: ein sechster Eingriff bekommt keinen Platz, der Auftrag ohne alle kommt nicht doppelt.
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = {"linie": 1, "stufe": 0}
	k.eingriff_id = 99
	neu.zwischenstand_angelegt(T_ENDE + 10, 500, _register(T_ENDE + 10))
	assert_int(neu.kommando_angenommen(k, 500, T_ENDE + 11, Wirkung.new(), _register(T_ENDE + 11)).size()).is_equal(1)


func test_gruende_haupt_entfaellt_und_ungueltige_werte_bleiben_erhalten() -> void:
	_annehmen(T_Z, 0)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, 2, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	_nachweis.haupt_entfaellt(T_Z)
	var neu: Nachweis = _neu()
	neu.zuruecksetzen(_rundlauf(_nachweis.fensterdaten_lesen()))
	var f: NachweisFenster = neu.fenster_zu(T_Z)
	assert_bool(f.haupt_entfallen).is_true()
	assert_object(f.haupt).is_null()
	assert_bool(f.gestartet).is_false()
	assert_that(f.kontrollgruende[2]).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_bool(f.kontrollgruende.keys()[0] is int).is_true()
	assert_int(neu.eintrag_zustand(1)).is_equal(NachweisZustand.Wert.WARTET)
	assert_array(f.auftraege).is_equal(_nachweis.fenster_zu(T_Z).auftraege)
	assert_that((neu.fensterdaten_lesen() as Dictionary)["auftraege"]).is_equal((_nachweis.fensterdaten_lesen() as Dictionary)["auftraege"])


func test_ungueltiger_erloes_und_grenze_erreicht_bleiben_erhalten() -> void:
	_annehmen(T_Z, 0)
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = {"linie": 1, "stufe": 0}
	k.eingriff_id = 77
	_nachweis.kommando_angenommen(k, 77, T_Z + 20_000, Wirkung.new(), null)
	var e: NachweisEintrag = _nachweis.eintrag_finden(77)
	assert_bool(e.platz).is_false()
	assert_bool(e.erl_ti_gueltig).is_false()
	var neu: Nachweis = _neu()
	neu.zuruecksetzen(_rundlauf(_nachweis.fensterdaten_lesen()))
	var g: NachweisEintrag = neu.eintrag_finden(77)
	assert_bool(g.platz).is_false()
	assert_bool(g.erl_ti_gueltig).is_false()
	assert_str(g.grund).is_equal(NachweisEintrag.GRUND_GRENZE_ERREICHT)


func test_ac3_ein_fenster_belegt_hoechstens_1536_byte() -> void:
	_fertig_bauen(T_Z, 0)
	var groesse: int = _bytes(_nachweis.fensterdaten_lesen()).size()
	assert_int(groesse).is_less_equal(BYTE_JE_FENSTER)
	assert_int(groesse).is_greater(200)


func test_ac3_einundzwanzig_fenster_belegen_hoechstens_21_mal_1536_byte() -> void:
	for i: int in FENSTER_MAX:
		_fertig_bauen(T_Z + i * 200_000, i * 10)
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX)
	var daten: Variant = _nachweis.fensterdaten_lesen()
	assert_int(_bytes(daten).size()).is_less_equal(FENSTER_MAX * BYTE_JE_FENSTER)
	var neu: Nachweis = _neu()
	neu.zuruecksetzen(_rundlauf(daten))
	assert_int(neu.fenster_anzahl()).is_equal(FENSTER_MAX)
	assert_array(_bytes(neu.fensterdaten_lesen())).is_equal(_bytes(daten))


func test_altes_format_nur_mit_auftraegen_und_kaputte_teile_leeren_ohne_absturz() -> void:
	var n: Nachweis = _neu()
	n.zuruecksetzen({"auftraege": [[5, 1]]})
	assert_int(n.fenster_anzahl()).is_equal(0)
	assert_that(n.fensterdaten_lesen()).is_equal({"auftraege": [[5, 1]]})
	n.zuruecksetzen({"auftraege": [], "version": 1, "t_z_aktuell": 5, "fenster": ["kaputt", 3], "eintraege": ["a,b"]})
	assert_int(n.fenster_anzahl()).is_equal(0)
	assert_int(n.eintraege().size()).is_equal(0)
	assert_int(_fehler.wert()).is_greater_equal(1)
	assert_str(_fehler.erste_art()).is_equal(Nachweis.ART_FENSTERDATEN_UNLESBAR)
	n.zuruecksetzen({"auftraege": [], "version": 99, "fenster": []})
	assert_int(n.fenster_anzahl()).is_equal(0)


func test_unbekannte_schluessel_des_alten_formats_bleiben_erhalten() -> void:
	var n: Nachweis = _neu()
	n.zuruecksetzen({"auftraege": [[5, 1]], "fremd": [1, 2]})
	assert_that(n.fensterdaten_lesen()).is_equal({"auftraege": [[5, 1]], "fremd": [1, 2]})


func test_unbekannte_art_oder_grund_gelten_als_unlesbar() -> void:
	_fertig_bauen(T_Z, 0)
	var daten: Dictionary = _nachweis.fensterdaten_lesen() as Dictionary
	var eintraege: Array = (daten["eintraege"] as Array).duplicate()
	eintraege[0] = (eintraege[0] as String).replace("takt_setzen", "unbekannt")
	var teile: PackedStringArray = (eintraege[1] as String).split(",")
	teile[10] = "erfunden"
	eintraege[1] = ",".join(teile)
	daten["eintraege"] = eintraege
	var n: Nachweis = _neu()
	n.zuruecksetzen(daten)
	assert_int(n.eintraege().size()).is_equal(MASSNAHMEN + INVESTITIONEN - 2)
	assert_str(_fehler.erste_art()).is_equal(Nachweis.ART_FENSTERDATEN_UNLESBAR)
