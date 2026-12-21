## EO Story 007: Prognose-Zeile ([PrognoseZeile]; GDD Entscheidungs-Oberfläche Regel 16, AC-20, K10, K11, L1; Prognose
## Regel 9, AC-43). Der `Stufen-Double` liefert hier die Kandidaten der Lesesicht direkt (Fixture [method _kandidat]).
extends GdUnitTestSuite

## Inhalt wie `assets/data/darstellung/prognose_zeile.json` ohne `_doku` (kein Datei-I/O im Unit-Test).
const WERTE_JSON: String = """{"zeile_h": 60, "zeile_zuwachs": 20, "rechnet_ab_ms": 150, "texte": {"prognose.stufe.plus": "Plus", "prognose.stufe.minus": "Minus", "prognose.stufe.klein": "klein", "prognose.stufe.mittel": "mittel", "prognose.stufe.gross": "groß", "prognose.stufe.kaum": "kaum Wirkung", "prognose.trenner": " · ", "prognose.vorlaeufig": "vorläufig", "prognose.wird_gerechnet": "wird gerechnet", "prognose.keine": "keine Prognose", "prognose.lohnt.sofort": "lohnt sofort", "prognose.lohnt.bald": "lohnt bald", "prognose.lohnt.halber_tag": "lohnt ab einem halben Tag", "prognose.lohnt.morgen": "lohnt ab morgen", "prognose.lohnt.uebermorgen": "lohnt ab übermorgen"}}"""
## Sprachschlüssel der Messpunkte wie Stellschraube `messpunkte_lohnt`.
const LOHNT: Array[StringName] = [&"prognose.lohnt.sofort", &"prognose.lohnt.bald", &"prognose.lohnt.halber_tag",
		&"prognose.lohnt.morgen", &"prognose.lohnt.uebermorgen"]
## Messpunkte in s (Stellschraube `messpunkte_s`), Index wie [constant LOHNT].
const MESSPUNKTE_S: Array[int] = [3600, 14400, 43200, 86400, 172800]
## Zeichenbreite des Test-Messers in dp (Ersatz für die Schrift; Breiten unten sind darauf abgestimmt).
const ZEICHEN_B: float = 6.0
## Verfügbare Breiten von Zeile 1 und 2 (ohne Muster) je Bild; REF breit genug, SE und KLEIN zu schmal für die längste Zeile.
const BREITEN: Dictionary = {"EO_REF": [330.0, 330.0], "EO_SE": [315.0, 300.0], "EO_KLEIN": [260.0, 245.0]}
const NAMEN: Array[String] = ["Takt Linie R", "Schiffe Linie R", "Kurz laden"]
const LANGER_NAME: String = "Schiffszahl auf der Linie Rotterdam nach Hamburg und Bremen setzen"
const ZEIT_LEER_MS: int = 200
const ZEIT_FRUEH_MS: int = 100

var _zeile: PrognoseZeile


func before_test() -> void:
	_zeile = PrognoseZeile.new(PrognoseZeile.Werte.aus_text(WERTE_JSON))


## Kandidat einer Lesesicht wie vom `Stufen-Double` vorgegeben (setzt die nur lesbaren Felder direkt).
func _kandidat(stufe: int, lohnt_idx: int = -1, vorlaeufig: bool = false) -> PrognoseLesesicht.Kandidat:
	var k: PrognoseLesesicht.Kandidat = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_FERTIG, 1, 1).kandidaten[0]
	k._erreicht = true
	k._stufe_idx = stufe
	k._vorlaeufig = vorlaeufig
	if lohnt_idx >= 0:
		k._lohnt_ab_da = true
		k._lohnt_ab_idx = lohnt_idx
		k._lohnt_ab_schluessel = LOHNT[lohnt_idx]
	return k


func _messen(text: String) -> float:
	return text.length() * ZEICHEN_B


func _feld_h(bild: String, namen: Array[String]) -> float:
	return _zeile.feld_h(namen, BREITEN[bild][0], BREITEN[bild][1], _messen)


func test_ac20_drei_vorgaben_ergeben_genau_diese_zeilen_mit_muster() -> void:
	var a: PrognoseZeile.Inhalt = _zeile.inhalt(_kandidat(3, 3), 0)
	var b: PrognoseZeile.Inhalt = _zeile.inhalt(_kandidat(-2), 0)
	var c: PrognoseZeile.Inhalt = _zeile.inhalt(_kandidat(0), 0)
	assert_str(a.text).is_equal("Plus · groß · lohnt ab morgen")
	assert_str(b.text).is_equal("Minus · mittel")
	assert_str(c.text).is_equal("kaum Wirkung")
	for i: PrognoseZeile.Inhalt in [a, b, c]:
		assert_bool(i.muster).is_true()
		assert_bool(i.muster_dekoration).is_true()


func test_ac20_keine_moegliche_zeile_enthaelt_eine_ziffer() -> void:
	var ziffer: RegEx = RegEx.create_from_string("[0-9]")
	for z: String in _zeile.moegliche_zeilen():
		assert_object(ziffer.search(z)).is_null()


func test_ac20_nach_200_ms_ohne_lieferung_steht_wird_gerechnet() -> void:
	assert_str(_zeile.inhalt(null, ZEIT_LEER_MS).text).is_equal("wird gerechnet")
	assert_bool(_zeile.inhalt(null, ZEIT_LEER_MS).muster).is_false()
	assert_str(_zeile.inhalt(null, ZEIT_FRUEH_MS).text).is_empty()


func test_ac20_vorlaeufige_stufe_endet_auf_vorlaeufig() -> void:
	assert_str(_zeile.inhalt(_kandidat(3, 3, true), 0).text).is_equal("Plus · groß · lohnt ab morgen · vorläufig")
	assert_str(_zeile.inhalt(_kandidat(-2, -1, true), 0).text).ends_with(" · vorläufig")


func test_ac20_feldhoehe_60_auf_ref_80_auf_se_und_klein() -> void:
	assert_float(_feld_h("EO_REF", NAMEN)).is_equal(60.0)
	assert_float(_feld_h("EO_SE", NAMEN)).is_equal(80.0)
	assert_float(_feld_h("EO_KLEIN", NAMEN)).is_equal(80.0)


func test_ac20_k10_hoehe_haengt_nicht_von_aktuellen_stufen_ab() -> void:
	# Die Höhe hängt nur von Namen, Breiten und den möglichen Zeilen ab; Nachreifen ändert keine Eingabe.
	var vorher: float = _feld_h("EO_REF", NAMEN)
	_zeile.inhalt(_kandidat(3, 4, true), 0)
	_zeile.inhalt(_kandidat(3, 3), 0)
	assert_float(_feld_h("EO_REF", NAMEN)).is_equal(vorher)
	var laengste: float = 0.0
	for z: String in _zeile.moegliche_zeilen():
		laengste = maxf(laengste, _messen(z))
	assert_float(laengste).is_less_equal(BREITEN["EO_REF"][1])


func test_ac20_k11_langer_name_macht_alle_felder_80_hoch_und_bleibt_ungekuerzt() -> void:
	var namen: Array[String] = NAMEN.duplicate()
	namen[1] = LANGER_NAME
	assert_float(_feld_h("EO_REF", namen)).is_equal(80.0)
	assert_str(namen[1]).is_equal(LANGER_NAME)


func test_ac43_messpunkte_ergeben_die_fuenf_wortformen() -> void:
	var erwartet: Array[String] = ["lohnt sofort", "lohnt bald", "lohnt ab einem halben Tag", "lohnt ab morgen",
			"lohnt ab übermorgen"]
	assert_int(MESSPUNKTE_S.size()).is_equal(LOHNT.size())
	for i: int in MESSPUNKTE_S.size():
		assert_str(_zeile.inhalt(_kandidat(1, i), 0).text).is_equal("Plus · klein · " + erwartet[i])


func test_ac43_reift_rechnet_und_fork_ablehnung() -> void:
	var reift: PrognoseZeile.Inhalt = _zeile.inhalt(_kandidat(1, -1, true), 0)
	assert_str(reift.text).ends_with("vorläufig")
	var rechnet: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RECHNET, 1, 1)
	var r: PrognoseZeile.Inhalt = _zeile.inhalt(rechnet.kandidaten[0], ZEIT_LEER_MS)
	assert_str(r.text).is_equal("wird gerechnet")
	assert_bool(r.muster).is_false()
	var stufen: Array[Array] = [[1], [2]]
	var keine: Array[bool] = [true, false]
	var ab: PrognoseLesesicht = PrognoseLesesicht.aus_lauf(2, stufen, MESSPUNKTE_S, LOHNT, 0, keine)
	var k: PrognoseZeile.Inhalt = _zeile.inhalt(ab.kandidaten[0], 0)
	assert_str(k.text).is_equal("keine Prognose")
	assert_bool(k.muster).is_false()


func test_ac43_woerter_kommen_aus_den_daten() -> void:
	var d: Dictionary = JSON.parse_string(WERTE_JSON)
	d["texte"]["prognose.lohnt.morgen"] = "X-morgen"
	var andere: PrognoseZeile = PrognoseZeile.new(PrognoseZeile.Werte.aus_text(JSON.stringify(d)))
	assert_str(andere.inhalt(_kandidat(3, 3), 0).text).is_equal("Plus · groß · X-morgen")
	d["texte"].erase("prognose.keine")
	assert_object(PrognoseZeile.Werte.aus_text(JSON.stringify(d))).is_null()
