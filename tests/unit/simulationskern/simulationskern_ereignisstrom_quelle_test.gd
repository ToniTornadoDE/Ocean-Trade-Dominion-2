## Wert 2 (`quelle`) eines KI-Kommandos im Ereignisstrom (KI Story 016, ADR-0007 §3): die neue Linie von `linie_kaufen` steht
## unter KommandoDienst.NUTZ_NEUE_QUELLEN, eine `quelle` in den Nutzdaten gilt als Rückfall, sonst 0. Reiner Unit-Test ohne Kern.
extends GdUnitTestSuite

const KI: int = 2
const ZEIT_S: int = 5000


func _strom() -> Ereignisstrom:
	var strom: Ereignisstrom = Ereignisstrom.new({}, {&"linie_kaufen": 12, &"region_erschliessen": 11}, 64)
	strom.abonnieren(1000)
	return strom


func _eintrag(art: StringName, nutzdaten: Dictionary) -> PackedInt64Array:
	var strom: Ereignisstrom = _strom()
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	kommando.besitzer = KI
	kommando.zeitstempel = ZEIT_S
	kommando.nutzdaten = nutzdaten
	assert_bool(strom.kommando_aufnehmen(kommando)).is_true()
	var e: PackedInt64Array = strom.entnehmen(1)
	assert_int(e.size()).is_equal(Ereignisstrom.WERTE_JE_EINTRAG)
	return e


func test_neue_quelle_der_linie_steht_in_wert_2() -> void:
	var e: PackedInt64Array = _eintrag(&"linie_kaufen", {&"haefen": [5, 7], KommandoDienst.NUTZ_NEUE_QUELLEN: [20_971_522]})
	assert_array(e).is_equal(PackedInt64Array([ZEIT_S, 65_536 + 12, 20_971_522, KI, 5, 7]))


# Gegenlauf: nur eine `quelle` in den Nutzdaten, keine neue Quelle.
func test_nur_quelle_in_nutzdaten_bleibt_rueckfall() -> void:
	var e: PackedInt64Array = _eintrag(&"linie_kaufen", {&"haefen": [5, 7], &"quelle": 777})
	assert_int(e[2]).is_equal(777)


# Gegenlauf: leere Liste und nichts: 0 (region_erschliessen vergibt keine quelle).
func test_leere_liste_und_region_geben_0() -> void:
	assert_int(_eintrag(&"linie_kaufen", {&"haefen": [5, 7], KommandoDienst.NUTZ_NEUE_QUELLEN: []})[2]).is_equal(0)
	var e: PackedInt64Array = _eintrag(&"region_erschliessen", {&"region": 4})
	assert_array(e).is_equal(PackedInt64Array([ZEIT_S, 65_536 + 11, 0, KI, 4, 0]))


# Die neue Quelle hat Vorrang vor einer `quelle` in den Nutzdaten.
func test_neue_quelle_hat_vorrang() -> void:
	var e: PackedInt64Array = _eintrag(&"linie_kaufen",
			{&"haefen": [5, 7], &"quelle": 777, KommandoDienst.NUTZ_NEUE_QUELLEN: [20_971_522]})
	assert_int(e[2]).is_equal(20_971_522)
