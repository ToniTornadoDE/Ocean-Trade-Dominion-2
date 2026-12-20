## Prognose Story 006: Formel `lohnt_ab` (GDD Regel 8; AC-24, AC-25) und Lesesicht je Kandidat (Regel 9; AC-26).
## Die Messpunkte sind die Standardwerte der GDD (P0): 3 600, 14 400, 43 200, 86 400, 172 800 s.
extends GdUnitTestSuite

const MESSPUNKTE: Array[int] = [3600, 14400, 43200, 86400, 172800]
const SCHLUESSEL: Array[StringName] = [&"lohnt_sofort", &"lohnt_bald", &"lohnt_ab_12h", &"lohnt_ab_24h", &"lohnt_ab_48h"]
const ERLAUBTE_FELDER: Array[String] = ["erreicht", "stufe_idx", "lohnt_ab_da", "lohnt_ab_idx", "lohnt_ab_schluessel",
		"vorlaeufig", "kandidat_idx", "keine_prognose"]


func _ab(stufen: Array[int]) -> PrognoseLohntAb.Ergebnis:
	return PrognoseLohntAb.rechnen(stufen, MESSPUNKTE)


func _sicht(stufen: Array[Array], nummer: int = 1) -> PrognoseLesesicht:
	return PrognoseLesesicht.aus_lauf(nummer, stufen, MESSPUNKTE, SCHLUESSEL)


# GDD AC-24: fünf Folgen bei r = 5.
func test_fuenf_folgen_bei_r5_ergeben_gdd_werte_ohne_vorlaeufig() -> void:
	var erwartet: Array[Array] = [
		[[-3, -2, 2, 3, 3], 43200], [[1, 1, 1, 1, 1], 3600], [[1, -1, 1, 1, 1], 43200],
		[[3, 3, 3, 3, 0], -1], [[-1, -1, -1, -1, -1], -1]]
	for fall: Array in erwartet:
		var stufen: Array[int] = []
		stufen.assign(fall[0])
		var e: PrognoseLohntAb.Ergebnis = _ab(stufen)
		assert_int(e.sekunden).is_equal(fall[1])
		assert_bool(e.da).is_equal(fall[1] != -1)
		assert_bool(e.vorlaeufig).is_false()


# GDD AC-25: r = 0 entfällt; r = 3 mit -3, -2, +2 gilt 43 200 und ist vorläufig.
func test_r0_entfaellt_und_r3_ist_vorlaeufig() -> void:
	var leer: Array[int] = []
	var e0: PrognoseLohntAb.Ergebnis = _ab(leer)
	assert_bool(e0.da).is_false()
	assert_int(e0.messpunkt_idx).is_equal(-1)
	var drei: Array[int] = [-3, -2, 2]
	var e3: PrognoseLohntAb.Ergebnis = _ab(drei)
	assert_int(e3.sekunden).is_equal(43200)
	assert_int(e3.messpunkt_idx).is_equal(2)
	assert_bool(e3.vorlaeufig).is_true()


# Formelbeispiel der GDD: -3, -2, +2, +3, +3 ergibt j* = 2, also 12 h (Messpunkt 3).
func test_gdd_beispiel_ergibt_messpunkt_12h() -> void:
	var s: Array[int] = [-3, -2, 2, 3, 3]
	assert_int(_ab(s).messpunkt_idx).is_equal(2)


func test_stufe_null_zaehlt_als_nicht_plus_und_verschiebt_auf_den_naechsten_messpunkt() -> void:
	var s: Array[int] = [0, 1, 1]
	assert_int(_ab(s).sekunden).is_equal(14400)


func test_mehr_stufen_als_messpunkte_entfaellt_die_angabe() -> void:
	var s: Array[int] = [1, 1, 1, 1, 1, 1]
	assert_bool(_ab(s).da).is_false()


# GDD AC-26: r = 2 mit -3, -2: Stufe -2, kein lohnt ab, Zustand Reift, Nummer des Laufs.
func test_lesesicht_bei_r2_liefert_stufe_ohne_lohnt_ab_und_reift() -> void:
	var sicht: PrognoseLesesicht = _sicht([[-3, -2]], 7)
	assert_int(sicht.anforderungsnummer).is_equal(7)
	assert_str(String(sicht.zustand)).is_equal("reift")
	assert_int(sicht.kandidaten.size()).is_equal(1)
	var k: PrognoseLesesicht.Kandidat = sicht.kandidaten[0]
	assert_bool(k.erreicht).is_true()
	assert_int(k.stufe_idx).is_equal(-2)
	assert_bool(k.lohnt_ab_da).is_false()
	assert_int(k.lohnt_ab_idx).is_equal(-1)
	assert_str(String(k.lohnt_ab_schluessel)).is_equal("")


# GDD AC-26: weder Betrag noch Zahl noch Prozent. Geprüft werden Kandidat und Sicht selbst.
func test_kandidat_und_sicht_tragen_keinen_betrag_keine_zahl_kein_prozent() -> void:
	var sicht: PrognoseLesesicht = _sicht([[-3, -2]])
	for p: Dictionary in sicht.kandidaten[0].get_property_list():
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not String(p["name"]).begins_with("_"):
			assert_bool(ERLAUBTE_FELDER.has(String(p["name"]))).is_true()
	var sicht_felder: Array[String] = ["zustand", "anforderungsnummer", "kandidaten", "striche", "snapshot_id", "gueltig_ab_s"]
	for p: Dictionary in sicht.get_property_list():
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not String(p["name"]).begins_with("_"):
			assert_bool(sicht_felder.has(String(p["name"]))).is_true()


func test_erreichte_messpunkte_bestimmen_den_zustand() -> void:
	assert_str(String(_sicht([[]]).zustand)).is_equal("rechnet")
	assert_str(String(_sicht([[1, 1]]).zustand)).is_equal("reift")
	var voll: PrognoseLesesicht = _sicht([[1, 1, 1, 1, 1]])
	assert_str(String(voll.zustand)).is_equal("fertig")
	assert_str(String(voll.kandidaten[0].lohnt_ab_schluessel)).is_equal("lohnt_sofort")
	assert_bool(voll.kandidaten[0].vorlaeufig).is_false()


# r = 0 über die Sicht: Zustand Rechnet, jeder Kandidat ohne Stufe und ohne Angabe.
func test_r0_ueber_die_sicht_hat_keine_stufe_und_keine_angabe() -> void:
	var sicht: PrognoseLesesicht = _sicht([[], []], 4)
	assert_str(String(sicht.zustand)).is_equal("rechnet")
	assert_int(sicht.kandidaten.size()).is_equal(2)
	for k: PrognoseLesesicht.Kandidat in sicht.kandidaten:
		assert_bool(k.erreicht).is_false()
		assert_bool(k.lohnt_ab_da).is_false()
		assert_int(k.stufe_idx).is_equal(0)


func test_lohnt_ab_vor_dem_horizont_ist_vorlaeufig() -> void:
	var k: PrognoseLesesicht.Kandidat = _sicht([[-3, -2, 2]]).kandidaten[0]
	assert_bool(k.lohnt_ab_da).is_true()
	assert_int(k.lohnt_ab_idx).is_equal(2)
	assert_str(String(k.lohnt_ab_schluessel)).is_equal("lohnt_ab_12h")
	assert_bool(k.vorlaeufig).is_true()
	assert_int(k.stufe_idx).is_equal(2)


func test_aus_lauf_liefert_eine_lesesicht() -> void:
	assert_object(_sicht([[1]])).is_instanceof(Lesesicht)


# leer(): Ruht ohne Kandidaten, Wartet mit Kandidatenanzahl und `erreicht` falsch.
func test_leer_ruht_hat_keine_kandidaten() -> void:
	var sicht: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 3)
	assert_str(String(sicht.zustand)).is_equal("ruht")
	assert_int(sicht.anforderungsnummer).is_equal(3)
	assert_array(sicht.kandidaten).is_empty()


func test_leer_wartet_hat_kandidaten_ohne_erreichten_messpunkt() -> void:
	var sicht: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_WARTET, 5, 3, 1234)
	assert_str(String(sicht.zustand)).is_equal("wartet")
	assert_int(sicht.kandidaten.size()).is_equal(3)
	assert_int(sicht.gueltig_ab_s).is_equal(1234)
	assert_int(sicht.snapshot_id).is_equal(-1)
	for i: int in 3:
		assert_bool(sicht.kandidaten[i].erreicht).is_false()
		assert_int(sicht.kandidaten[i].kandidat_idx).is_equal(i)


func test_aus_lauf_ohne_kandidaten_ruht() -> void:
	var leer: Array[Array] = []
	assert_str(String(_sicht(leer).zustand)).is_equal("ruht")


# Unveränderlich: Eine Änderung an der zurückgegebenen Liste ändert die Sicht nicht.
func test_aenderung_an_der_rueckgabe_aendert_die_sicht_nicht() -> void:
	var sicht: PrognoseLesesicht = _sicht([[1, 1]])
	var liste: Array[PrognoseLesesicht.Kandidat] = sicht.kandidaten
	liste.clear()
	assert_int(sicht.kandidaten.size()).is_equal(1)
	assert_int(sicht.kandidaten[0].stufe_idx).is_equal(1)


# Weniger Sprachschlüssel als Messpunkte werden erkannt.
func test_zu_wenige_sprachschluessel_passen_nicht_zu_den_messpunkten() -> void:
	var kurz: Array[StringName] = [&"lohnt_sofort", &"lohnt_bald"]
	assert_bool(PrognoseLesesicht.schluessel_passen(MESSPUNKTE, kurz)).is_false()
	assert_bool(PrognoseLesesicht.schluessel_passen(MESSPUNKTE, SCHLUESSEL)).is_true()


# Story 009: Ein im Fork abgelehnter Kandidat zeigt keine Prognose, hält die anderen nicht auf und trägt keine Stufe.
func test_abgelehnter_kandidat_zeigt_keine_prognose_und_haelt_die_anderen_nicht_auf() -> void:
	var stufen: Array[Array] = [[1, 1], [], [-1, -1]]
	var keine: Array[bool] = [false, true, false]
	var messpunkte: Array[int] = [3600, 14400, 43200]
	var schluessel: Array[StringName] = [&"a", &"b", &"c"]
	var sicht: PrognoseLesesicht = PrognoseLesesicht.aus_lauf(4, stufen, messpunkte, schluessel, 0, keine)
	assert_str(String(sicht.zustand)).is_equal("reift")
	assert_bool(sicht.kandidaten[1].keine_prognose).is_true()
	assert_bool(sicht.kandidaten[1].erreicht).is_false()
	assert_bool(sicht.kandidaten[0].keine_prognose).is_false()
	assert_int(sicht.kandidaten[2].stufe_idx).is_equal(-1)
	var alle: Array[bool] = [true, true, true]
	var leer: Array[Array] = [[], [], []]
	assert_str(String(PrognoseLesesicht.aus_lauf(5, leer, messpunkte, schluessel, 0, alle).zustand)).is_equal("fertig")
