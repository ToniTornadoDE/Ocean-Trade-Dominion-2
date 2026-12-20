## Nachweis Story 012: Prognose-Ablage beim Fertigstellen lesen, „ohne Prognose“ und Festschreiben
## (GDD AC-32, AC-44, AC-45, Regel 6). Nur Werte im Speicher, kein Kern, keine Datei. Die Ablage bildet das `PG-Double`
## über eine Quelle (Callable) nach; der Nachweis kennt keine Klasse der Prognose.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_I: int = 3_600
const LAENGE_S: int = 86_400
const MESSPUNKTE_S: Array[int] = Nw1.MESSPUNKTE_S
const BK_MIN: int = Nw1.BETRIEBSKOSTEN_TAG_K
const ERL_TI: int = 300_000
const ERL_BASIS: int = 1_575_000
const DELTA: int = 100_000
const ERGEBNIS: int = 100_000
const ERL_KONTROLLE_ENDE: int = ERL_TI + ERL_BASIS

var _nachweis: Nachweis
## Eingriffs-ID auf {"delta": Array[int], "erl_basis": Array[int]} je erreichtem Messpunkt (wie PrognoseAblage.Eintrag).
var _ablage: Dictionary = {}
## Wenn gesetzt, liefert die Quelle diesen Wert statt der Ablage (Fehlformen).
var _roh: Variant = null
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _schwellen: Array[int] = [20, 60, 200]
var _ablage_lesezugriffe: int = 0
var _fehler: FehlerPort


func before_test() -> void:
	_ablage_lesezugriffe = 0
	_schwellen = [20, 60, 200]
	_ablage = {}
	_roh = null
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_fehler = FehlerPort.new()
	_nachweis = Nachweis.new()
	_nachweis.fehler_setzen(_fehler)
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return _schwellen)
	_nachweis.ablage_quelle_setzen(_ablage_lesen)
	_nachweis.zwischenstand_angelegt(T_Z, 0, null)


## Bildet die Ablage der Prognose nach: delta und erl(Basis) je erreichtem Messpunkt, leer ohne Eintrag.
func _ablage_lesen(eingriff_id: int) -> Variant:
	_ablage_lesezugriffe += 1
	if _roh != null:
		return _roh
	return _ablage.get(eingriff_id, {})


func _register() -> LesesichtRegister:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES, T_I, ERL_TI)
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(T_I), systeme)


## Nimmt einen Eingriff der Art an; die Eingriffs-ID zählt aufwärts ab 1.
func _annehmen(art: StringName, eingriff_id: int) -> void:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = Nw1.BESITZER_SPIELER
	k.eingriff_id = eingriff_id
	k.nutzdaten = {"linie": Nw1.LINIE_A, "stufe": 0}
	_nachweis.kommando_angenommen(k, eingriff_id * 10, T_I, Wirkung.new(), _register())


## Ablage mit den ersten [param erreicht] Messpunkten. Nur der Messpunkt der Länge [constant LAENGE_S] trägt `delta` und
## `erl(Basis)` des Beispiels, die übrigen tragen andere Werte; so beweist ein Treffer die richtige Wahl.
func _ablage_setzen(eingriff_id: int, erreicht: int) -> void:
	var delta: Array[int] = []
	var erl_basis: Array[int] = []
	for i: int in erreicht:
		var gewaehlt: bool = MESSPUNKTE_S[i] == LAENGE_S
		delta.append(DELTA if gewaehlt else 7)
		erl_basis.append(ERL_BASIS if gewaehlt else 1)
	_ablage[eingriff_id] = {"delta": delta, "erl_basis": erl_basis}


func _fertig(eingriff_id: int) -> void:
	_nachweis.eintrag_fertigstellen(eingriff_id, LAENGE_S, ERGEBNIS, ERL_KONTROLLE_ENDE, MESSPUNKTE_S, BK_MIN)


# AC-1 (GDD AC-32)
func test_ablage_bei_der_annahme_entfernt_vor_dem_fertigstellen_gibt_ohne_prognose() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_ablage.erase(1)
	_fertig(1)
	assert_int(_nachweis.eintrag_finden(1).vergleich).is_equal(NachweisVergleich.OHNE_PROGNOSE)


func test_ablage_nach_dem_anlegen_wird_genutzt() -> void:
	_annehmen(&"takt_setzen", 1)
	_ablage_setzen(1, 4)
	_fertig(1)
	assert_int(_nachweis.eintrag_finden(1).vergleich).is_equal(0)
	assert_bool(_nachweis.eintrag_finden(1).hat_prognose).is_true()


func test_die_ablage_wird_vor_dem_fertigstellen_nie_gelesen() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	assert_int(_ablage_lesezugriffe).is_equal(0)
	_fertig(1)
	assert_int(_ablage_lesezugriffe).is_equal(1)


# AC-2 (GDD AC-44)
func test_ohne_ablage_ist_vergleich_9_und_nicht_fuer_die_trefferquote() -> void:
	_annehmen(&"takt_setzen", 1)
	_fertig(1)
	var f: NachweisEintrag = _nachweis.eintrag_finden(1)
	assert_int(f.vergleich).is_equal(9)
	assert_int(f.sp).is_equal(0)
	assert_int(f.se).is_equal(2)
	assert_bool(f.hat_prognose).is_false()
	assert_bool(f.fuer_trefferquote).is_false()
	assert_int(f.abstand).is_equal(0)


func test_bestaetigt_vor_dem_fertigwerden_mit_benoetigtem_messpunkt_zaehlt() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_fertig(1)
	var f: NachweisEintrag = _nachweis.eintrag_finden(1)
	assert_int(f.vergleich).is_equal(0)
	assert_int(f.sp).is_equal(2)
	assert_int(f.se).is_equal(2)
	assert_bool(f.fuer_trefferquote).is_true()
	assert_int(f.abstand).is_equal(0)


func test_abschluss_endete_vor_dem_benoetigten_messpunkt_gibt_9() -> void:
	_ablage_setzen(1, 3)
	_annehmen(&"takt_setzen", 1)
	_fertig(1)
	assert_int(_nachweis.eintrag_finden(1).vergleich).is_equal(9)
	assert_int(_nachweis.eintrag_finden(1).sp).is_equal(0)
	assert_bool(_nachweis.eintrag_finden(1).fuer_trefferquote).is_false()


func test_investitionen_sind_immer_ohne_prognose_und_lesen_die_ablage_nicht() -> void:
	var arten: Array[StringName] = [&"linie_kaufen", &"kai_kaufen", &"linie_aufloesen"]
	for i: int in arten.size():
		var id: int = i + 1
		_ablage_setzen(id, 5)
		_annehmen(arten[i], id)
		_fertig(id)
		assert_int(_nachweis.eintrag_finden(id).vergleich).is_equal(9)
		assert_bool(_nachweis.eintrag_finden(id).fuer_trefferquote).is_false()
	assert_int(_ablage_lesezugriffe).is_equal(0)


# AC-3 (GDD AC-45)
func test_geaenderte_schwelle_rechnet_sp_und_se_mit_dem_wert_beim_fertigstellen() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_schwellen = [20, 60, 200]
	_fertig(1)
	var f: NachweisEintrag = _nachweis.eintrag_finden(1)
	assert_int(f.sp).is_equal(2)
	assert_int(f.se).is_equal(2)
	assert_int(f.vergleich).is_equal(0)
	assert_int(f.ergebnis).is_equal(ERGEBNIS)
	assert_int(f.basis).is_equal(ERL_BASIS)


func test_mit_der_schwelle_beim_bestaetigen_waere_sp_nur_1() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_schwellen = [20, 80, 200]
	_fertig(1)
	assert_int(_nachweis.eintrag_finden(1).sp).is_equal(1)


func test_festgeschriebene_werte_bleiben_nach_schwellenaenderung_und_zweitem_aufruf() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_fertig(1)
	_schwellen = [20, 80, 200]
	_nachweis.eintrag_fertigstellen(1, LAENGE_S, 5, ERL_KONTROLLE_ENDE + 9, MESSPUNKTE_S, BK_MIN)
	var f: NachweisEintrag = _nachweis.eintrag_finden(1)
	assert_int(f.sp).is_equal(2)
	assert_int(f.se).is_equal(2)
	assert_int(f.ergebnis).is_equal(ERGEBNIS)
	assert_int(f.basis).is_equal(ERL_BASIS)


func test_ohne_schwellen_wird_ein_fehler_gemeldet_und_nichts_festgeschrieben() -> void:
	_annehmen(&"takt_setzen", 1)
	_schwellen = []
	_fertig(1)
	assert_bool(_nachweis.eintrag_finden(1).fertig).is_false()
	assert_int(_fehler.wert()).is_equal(1)
	assert_str(String(_fehler.erste_art())).is_equal(String(Nachweis.ART_SCHWELLEN_FEHLEN))


func test_unbekannter_eingriff_wird_nicht_festgeschrieben() -> void:
	_fertig(99)
	assert_object(_nachweis.eintrag_finden(99)).is_null()
	assert_int(_fehler.wert()).is_equal(0)


func test_ergebnis_staerker_als_prognose_gibt_vergleich_plus_1_und_abstand_1() -> void:
	_ablage_setzen(1, 4)
	_annehmen(&"takt_setzen", 1)
	_nachweis.eintrag_fertigstellen(1, LAENGE_S, 400_000, ERL_KONTROLLE_ENDE, MESSPUNKTE_S, BK_MIN)
	var f: NachweisEintrag = _nachweis.eintrag_finden(1)
	assert_int(f.sp).is_equal(2)
	assert_int(f.se).is_equal(3)
	assert_int(f.vergleich).is_equal(1)
	assert_int(f.abstand).is_equal(1)


func test_nicht_aufsteigende_schwellen_melden_fehler_und_schreiben_nichts_fest() -> void:
	_annehmen(&"takt_setzen", 1)
	_schwellen = [60, 60, 200]
	_fertig(1)
	assert_bool(_nachweis.eintrag_finden(1).fertig).is_false()
	assert_int(_fehler.wert()).is_equal(1)


func test_fehlformen_der_ablage_gelten_als_ohne_prognose() -> void:
	var formen: Array = ["kein dictionary", {"delta": 5, "erl_basis": [1]}, {"delta": ["x", 2, 3, 4], "erl_basis": [1, 2, 3, 4]}]
	for i: int in formen.size():
		var id: int = i + 1
		_roh = formen[i]
		_annehmen(&"takt_setzen", id)
		_fertig(id)
		assert_int(_nachweis.eintrag_finden(id).vergleich).is_equal(9)
		assert_bool(_nachweis.eintrag_finden(id).fertig).is_true()


func test_eintrag_ist_vor_dem_fertigstellen_nicht_fertig() -> void:
	_annehmen(&"takt_setzen", 1)
	assert_bool(_nachweis.eintrag_finden(1).fertig).is_false()
