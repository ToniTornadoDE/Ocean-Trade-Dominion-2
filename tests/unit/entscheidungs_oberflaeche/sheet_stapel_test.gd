## EO Story 004: Sheet-Stapel mit zwei Ebenen, Schließen und Sheet-Oberkante an die Karte (GDD Regeln 1, 5, 6, 8, 20;
## AC-8, AC-11, AC-12, AC-24; TR-oberflaeche-006). Hüllen aller Oberflächen aus Regel 8 mit Platzhalter-Aufbau aus
## `FAKE_LS`; die Inhalte bauen die Stories 008 bis 018.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MasseFixture = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
## Toleranz für dp-Werte (GDD Fixtures).
const TOL: float = 0.5
## Platzhalter-Höhe eines Listeneintrags der `FAKE_LS`-Hüllen.
const EINTRAG_H: float = 48.0
## `BM_R`: Lesezeilen unter der Titelzeile (Kopf 94, AC-5), `zeile_h` je Bild (AC-3), „Hafen ansehen“ 60 dp (UR17).
const BM_R_LESEZEILEN: float = 50.0
const BM_R_ZEILE_REF: float = 60.0
const BM_R_ZEILE_SCHMAL: float = 80.0
const HAFEN_ANSEHEN_H: float = 60.0
## Kontor mit offener Schuld: Kopf 80 (AC-5), 9 Einträge, der letzte „Spielstand“.
const KONTOR_LESEZEILEN: float = 36.0
const KONTOR_EINTRAEGE: int = 9
const BRENNPUNKT_ROTTERDAM: int = 7
const HAFEN_HAMBURG: int = 1
const HAFEN_ROTTERDAM: int = 2
const LINIE_NORD: int = 3

var _masse: OberflaecheMasse
var _karte: EoFakeKarte
var _kern: EoFakeKern
var _o: Oberflaeche


func before_test() -> void:
	_masse = MasseFixture.masse()


func _oberflaeche() -> Oberflaeche:
	_kern = EoFakeKern.new()
	var ls := EoFakeLs.new()
	ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(int(MasseFixture.REF["b"]), int(MasseFixture.REF["h"]))
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.einrichten(ls, _kern, EoFakePrognose.new(), _karte, func(k: StringName) -> String: return String(k),
			EoFakeLs.brennpunkte_lesen, _masse)
	_o.bild_setzen(MasseFixture.REF, MasseFixture.kf_oben(MasseFixture.REF))
	return _o


func _bm_r(bild: Dictionary) -> Sheet:
	var s := Sheet.new(Oberflaeche.BRENNPUNKT, PackedInt64Array([BRENNPUNKT_ROTTERDAM]))
	s.kopf_lesezeilen = PackedFloat64Array([BM_R_LESEZEILEN])
	s.n_felder = 3
	s.zeile_h = BM_R_ZEILE_REF if bild == MasseFixture.REF else BM_R_ZEILE_SCHMAL
	s.mit_knopfzeile = true
	s.knoepfe = 2
	s.liste_eintraege = PackedFloat64Array([HAFEN_ANSEHEN_H])
	return s


func _kontor() -> Sheet:
	var s := Sheet.new(Oberflaeche.KONTOR)
	s.kopf_lesezeilen = PackedFloat64Array([KONTOR_LESEZEILEN])
	for i: int in KONTOR_EINTRAEGE:
		s.liste_eintraege.append(EINTRAG_H)
	return s


func _huelle(art: StringName, eintraege: int, felder: int = 0, knoepfe: int = 0, reiter: int = 0) -> Sheet:
	var s := Sheet.new(art)
	for i: int in eintraege:
		s.liste_eintraege.append(EINTRAG_H)
	s.n_felder = felder
	s.zeile_h = BM_R_ZEILE_REF
	s.mit_knopfzeile = knoepfe > 0
	s.knoepfe = knoepfe
	s.reiter = reiter
	s.reiter_h = EINTRAG_H if reiter > 0 else 0.0
	return s


# Alle Oberflächen aus Regel 8 als Hüllen mit Platzhalter-Aufbau aus FAKE_LS.
func _alle_huellen() -> Array[Sheet]:
	return [
		_huelle(Oberflaeche.BRENNPUNKTLISTE, 5), _bm_r(MasseFixture.REF), _huelle(Oberflaeche.HAFEN, 4),
		_huelle(Oberflaeche.LINIE, 1, 2, 1), _huelle(Oberflaeche.SCHIFF, 3),
		_huelle(Oberflaeche.INFOKARTE_FREMDE_LINIE, 0), _kontor(), _huelle(Oberflaeche.ABRECHNUNGSBOGEN, 3, 0, 1),
		_huelle(Oberflaeche.KREDIT, 0, 0, 1, 4), _huelle(Oberflaeche.TILGEN, 0, 0, 1, 4),
		_huelle(Oberflaeche.DARSTELLUNG, 0, 0, 0, 3), _huelle(Oberflaeche.GRUNDSAETZE, 0, 3, 1, 3),
		_huelle(Oberflaeche.INVESTIEREN, 6), _huelle(Oberflaeche.NACH_SCHIFFSKAUF, 1, 1, 1),
		_huelle(Oberflaeche.SPIELSTAND, 5), _huelle(Oberflaeche.ERGEBNISKARTEN, 2),
	]


func _oberkanten() -> Array[float]:
	var liste: Array[float] = []
	for r: Array in _karte.rufe:
		if r[0] == EoFakeKarte.RUF_SHEET_OBERKANTE:
			liste.append(r[1])
	return liste


# AC-8: jede Oberfläche aus Regel 8, auf Ebene 1 und 2: jedes Bedienelement ≥ 44 × 44 dp und ganz unter daumen_oben,
# außer Griff und „‹ Zurück“.
func test_jede_oberflaeche_aus_regel_8_bedienelemente_mindestens_44_und_unter_daumen_oben() -> void:
	var bild: Dictionary = MasseFixture.REF
	var kf: float = MasseFixture.kf_oben(bild)
	for s: Sheet in _alle_huellen():
		for ebene_2: bool in [false, true]:
			s.ebene_2 = ebene_2
			var daumen: float = s.daumen_oben(_masse, bild)
			for e: Dictionary in s.bedienelemente(_masse, bild, kf):
				var rect: Rect2 = e["rect"]
				var sichtbar: Rect2 = e["sichtbar"]
				assert_float(rect.size.x).override_failure_message("%s %s Breite" % [s.art, e["name"]]) \
						.is_greater_equal(_masse.bedien_min)
				assert_float(rect.size.y).override_failure_message("%s %s Höhe" % [s.art, e["name"]]) \
						.is_greater_equal(_masse.bedien_min)
				if not e["ausnahme"]:
					assert_float(sichtbar.position.y).override_failure_message("%s %s über daumen_oben" % [s.art,
							e["name"]]).is_greater_equal(daumen - TOL)
					assert_float(sichtbar.end.y).is_less_equal(float(bild["h"]) - float(bild["safe_u"]) + TOL)


# AC-8 (R): die Reiter des Grundsätze-Blatts liegen ganz unter daumen_oben, als Zeile direkt darunter.
func test_grundsaetze_reiter_liegen_ganz_unter_daumen_oben() -> void:
	var bild: Dictionary = MasseFixture.REF
	var s: Sheet = _huelle(Oberflaeche.GRUNDSAETZE, 0, 3, 1, 3)
	var daumen: float = s.daumen_oben(_masse, bild)

	var reiter: Array = s.bedienelemente(_masse, bild, MasseFixture.kf_oben(bild)).filter(
			func(e: Dictionary) -> bool: return e["name"] == Sheet.ELEMENT_REITER)

	assert_int(reiter.size()).is_equal(3)
	for e: Dictionary in reiter:
		assert_float((e["rect"] as Rect2).position.y).is_equal_approx(daumen, TOL)


func _kontor_pruefen(bild: Dictionary, liste_oben: float) -> void:
	var kf: float = MasseFixture.kf_oben(bild)
	var s: Sheet = _kontor()
	var daumen: float = s.daumen_oben(_masse, bild)
	var bereich: Vector2 = s.liste_bereich(_masse, bild, kf)
	assert_float(bereich.x).is_equal_approx(liste_oben, TOL)
	assert_float(daumen).is_equal_approx(liste_oben, TOL)
	var erster: Dictionary = s.bedienelemente(_masse, bild, kf)[1]
	assert_object(erster["rect"]).is_equal(erster["sichtbar"])
	var max_scroll: float = s.scroll_max(_masse, bild, kf)
	assert_float(max_scroll).is_greater(0.0)
	var scroll: float = 0.0
	while scroll <= max_scroll + EINTRAG_H:
		for e: Dictionary in s.bedienelemente(_masse, bild, kf, scroll):
			if not e["ausnahme"]:
				assert_float((e["sichtbar"] as Rect2).position.y).is_greater_equal(daumen - TOL)
		scroll += EINTRAG_H / 4.0
	var am_ende: Array[Dictionary] = s.bedienelemente(_masse, bild, kf, max_scroll)
	var spielstand: Dictionary = am_ende.back()
	assert_object(spielstand["rect"]).is_equal(spielstand["sichtbar"])
	assert_float((spielstand["rect"] as Rect2).position.y).is_greater_equal(daumen - TOL)


# AC-8: Kontor mit 9 Einträgen in EO_REF: Liste ab 555,7 dp direkt unter dem Kopf, erster Eintrag ganz, scrollt;
# am Ende liegt „Spielstand“ ganz unter daumen_oben, und kein Eintrag erscheint je darüber.
func test_kontor_neun_eintraege_ref_liste_ab_555_7_scrollt_und_bleibt_unter_daumen_oben() -> void:
	var s: Sheet = _kontor()
	var bild: Dictionary = MasseFixture.REF
	var kf: float = MasseFixture.kf_oben(bild)
	var kopf_ende: float = s.oberkante(_masse, bild, kf) + _masse.griff_h + _masse.kopf_h(s.kopf_lesezeilen)

	_kontor_pruefen(bild, 555.7)

	assert_float(kopf_ende).is_equal_approx(555.7, TOL)


# AC-8: dasselbe in EO_SE mit Listenbereich ab 451,3 dp.
func test_kontor_neun_eintraege_se_liste_ab_451_3_scrollt_und_bleibt_unter_daumen_oben() -> void:
	_kontor_pruefen(MasseFixture.SE, 451.3)


# AC-11: „Hafen ansehen“ liegt im Sheet von BM_R direkt über dem ersten Feld, 60 dp hoch, ganz unter daumen_oben.
func test_bm_r_hafen_ansehen_liegt_direkt_ueber_dem_ersten_feld_in_drei_bildern() -> void:
	var faelle: Array[Array] = [[MasseFixture.REF, 506.0, 566.0], [MasseFixture.SE, 303.0, 363.0],
			[MasseFixture.KLEIN, 204.0, 264.0]]
	for fall: Array in faelle:
		var bild: Dictionary = fall[0]
		var s: Sheet = _bm_r(bild)

		var elemente: Array[Dictionary] = s.bedienelemente(_masse, bild, MasseFixture.kf_oben(bild))

		var eintrag: Array = elemente.filter(func(e: Dictionary) -> bool: return e["name"] == Sheet.ELEMENT_EINTRAG)
		var feld: Array = elemente.filter(func(e: Dictionary) -> bool: return e["name"] == Sheet.ELEMENT_FELD)
		assert_int(eintrag.size()).is_equal(1)
		var r: Rect2 = eintrag[0]["sichtbar"]
		assert_float(r.position.y).is_equal_approx(fall[1], TOL)
		assert_float(r.end.y).is_equal_approx(fall[2], TOL)
		assert_float(r.position.y).is_greater_equal(s.daumen_oben(_masse, bild) - TOL)
		assert_float((feld[0]["rect"] as Rect2).position.y).is_equal_approx(fall[2], TOL)


# AC-11: Brennpunkt-Sheet aus der Liste (Ebene 2), „Hafen ansehen“ rückt den Stapel nach; „‹ Zurück“ führt zum Sheet.
func test_hafen_ansehen_aus_ebene_2_rueckt_nach_und_zurueck_fuehrt_zum_brennpunkt_sheet() -> void:
	var o: Oberflaeche = _oberflaeche()
	o.leiste().brennpunkte_getippt.emit()
	o.ebene_aufsetzen(_bm_r(MasseFixture.REF))

	o.ebene_aufsetzen(Sheet.new(Oberflaeche.HAFEN, PackedInt64Array([HAFEN_ROTTERDAM])))

	var arten: Array[StringName] = []
	for s: Sheet in o.stapel().ebenen():
		arten.append(s.art)
	assert_array(arten).is_equal([Oberflaeche.BRENNPUNKT, Oberflaeche.HAFEN])
	assert_bool(o.stapel().ebenen()[0].ebene_2).is_false()
	assert_bool(o.stapel().ebenen()[1].ebene_2).is_true()

	o.zurueck()

	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_int(o.stapel().tiefe()).is_equal(1)


# AC-11: Kontor → Investieren → „Neue Linie“ mit 2 Häfen: „Abbrechen“ zeigt das Blatt, Ende der Hafenwahl, kein
# Kommando; „‹ Zurück“ stattdessen öffnet das Kontor.
func test_neue_linie_abbrechen_endet_hafenwahl_ohne_kommando_und_zurueck_oeffnet_kontor() -> void:
	var o: Oberflaeche = _oberflaeche()
	o.leiste().kontor_getippt.emit()
	o.ebene_aufsetzen(_huelle(Oberflaeche.INVESTIEREN, 6))
	o.unterablauf_beginnen(Sheet.UNTERABLAUF_HAFENWAHL)
	_karte.hafenwahl(PackedInt64Array([HAFEN_HAMBURG, HAFEN_ROTTERDAM]))  # Rufe der Wahl selbst: Story 011

	o.abbrechen()

	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.INVESTIEREN)
	assert_str(o.stapel().oben().unterablauf).is_equal(Sheet.UNTERABLAUF_KEINER)
	assert_array(_karte.rufe.back()).is_equal([EoFakeKarte.RUF_HAFENWAHL, PackedInt64Array()])
	assert_array(_kern.gesendet).is_empty()

	o.unterablauf_beginnen(Sheet.UNTERABLAUF_HAFENWAHL)
	o.zurueck()

	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
	assert_array(_kern.gesendet).is_empty()


# AC-11: aus „Direkte Linie planen“ (Investieren als Ebene 2 in der Hafenwahl) führt „‹ Zurück“ zum Brennpunkt-Sheet.
func test_direkte_linie_planen_zurueck_fuehrt_zum_brennpunkt_sheet() -> void:
	var o: Oberflaeche = _oberflaeche()
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	o.ebene_aufsetzen(_huelle(Oberflaeche.INVESTIEREN, 6))
	o.unterablauf_beginnen(Sheet.UNTERABLAUF_HAFENWAHL)

	o.zurueck()

	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_int(o.offene_kennung()).is_equal(BRENNPUNKT_ROTTERDAM)


# AC-11: bei offenem Stapel ist die Leiste verdeckt; ein Kartentreffer Hafen ersetzt den Stapel durch das Hafen-Panel.
func test_offener_stapel_verdeckt_leiste_und_hafentreffer_ersetzt_ihn_auf_ebene_1() -> void:
	var o: Oberflaeche = _oberflaeche()
	o.leiste().kontor_getippt.emit()
	o.ebene_aufsetzen(_huelle(Oberflaeche.INVESTIEREN, 6))

	assert_bool(o.leiste().visible).is_false()

	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)

	assert_int(o.stapel().tiefe()).is_equal(1)
	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	assert_bool(o.stapel().oben().ebene_2).is_false()


# AC-12: offenes Linien-Panel, „leer“: Stapel zu, Ende des Linienfilters, Oberkante 844 (H).
func test_leer_bei_linien_panel_schliesst_stapel_endet_linienfilter_und_meldet_844() -> void:
	var o: Oberflaeche = _oberflaeche()
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)

	_karte.melden(Oberflaeche.TREFFER_LEER, -1)

	assert_bool(o.stapel().leer()).is_true()
	assert_bool(o.leiste().visible).is_true()
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_LINIENFILTER, -1]])
	assert_array(_karte.rufe.back()).is_equal([EoFakeKarte.RUF_SHEET_OBERKANTE, 844.0])


# AC-24: Brennpunkt-Sheet öffnet, Hafen-Panel als Ebene 2, „‹ Zurück“, schließen: 4 Oberkanten, zuletzt 844.
func test_oberkanten_folge_oeffnen_aufsetzen_zurueck_schliessen_meldet_vier_zuletzt_844() -> void:
	var o: Oberflaeche = _oberflaeche()
	_karte.rufe.clear()

	o.brennpunkt_sheet_oeffnen(BRENNPUNKT_ROTTERDAM)
	o.ebene_aufsetzen(Sheet.new(Oberflaeche.HAFEN, PackedInt64Array([HAFEN_ROTTERDAM])))
	o.zurueck()
	o.schliessen()

	var oberkanten: Array[float] = _oberkanten()
	assert_int(oberkanten.size()).is_equal(4)
	assert_float(oberkanten[3]).is_equal(844.0)


# Regel 5: aufsetzen auf Ebene 2 rückt nach, der Stapel bleibt bei 2 Ebenen; zurück ohne Ebene 2 ändert nichts.
func test_stapel_aufsetzen_auf_ebene_2_rueckt_nach_und_zurueck_ohne_ebene_2_bleibt() -> void:
	var bild: Dictionary = MasseFixture.REF
	var stapel := SheetStapel.new(_masse, bild, MasseFixture.kf_oben(bild))
	var a := Sheet.new(Oberflaeche.BRENNPUNKTLISTE)
	var b: Sheet = _bm_r(bild)
	var c := Sheet.new(Oberflaeche.HAFEN)

	assert_float(stapel.oeffnen(a)).is_less(844.0)
	assert_float(stapel.zurueck()).is_equal(stapel.oberkante())
	assert_int(stapel.tiefe()).is_equal(1)
	assert_float(stapel.aufsetzen(b)).is_equal_approx(400.0, TOL)
	stapel.aufsetzen(c)

	assert_array(stapel.ebenen()).is_equal([b, c])
	assert_float(stapel.schliessen()).is_equal(844.0)
	assert_bool(stapel.leer()).is_true()
