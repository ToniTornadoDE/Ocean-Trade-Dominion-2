## Prüft den Wertbaum-Kodierer und -Dekodierer (Story simulationskern-001,
## ADR-0002 §7, Spielstand Regel 5; Spielstand AC-01, AC-02, AC-04 Kodierer-Teil).
extends GdUnitTestSuite

const GANZ_MINUS_EINS: String = "00FFFFFFFFFFFFFFFF"
const GANZ_2_HOCH_62_PLUS_1: String = "000100000000000040"
const TEXT_A: String = "01" + "0100000000000000" + "61"
const TEXT_B: String = "01" + "0100000000000000" + "62"
const ANZAHL_2: String = "0200000000000000"
const ANZAHL_3: String = "0300000000000000"


func _hex(text: String) -> PackedByteArray:
	return text.hex_decode()


func _kodiert(wert: Variant) -> PackedByteArray:
	var e: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(wert)
	assert_bool(e.ok).is_true()
	return e.bytes


# --- Spielstand AC-01 ---

func test_tabelle_b_und_a_steht_a_vor_b_mit_exakten_ganzzahl_bytes() -> void:
	var tabelle: Dictionary = {"b": (1 << 62) + 1, "a": -1}

	var bytes: PackedByteArray = _kodiert(tabelle)

	var erwartet: String = "04" + ANZAHL_2 + TEXT_A + GANZ_MINUS_EINS + TEXT_B + GANZ_2_HOCH_62_PLUS_1
	assert_array(bytes).is_equal(_hex(erwartet))


func test_tabelle_b_und_a_kommt_bitgleich_zurueck() -> void:
	var tabelle: Dictionary = {"b": (1 << 62) + 1, "a": -1}

	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_kodiert(tabelle))

	assert_bool(d.ok).is_true()
	var wert: Dictionary = d.wert
	assert_int(wert["b"]).is_equal((1 << 62) + 1)
	assert_int(wert["a"]).is_equal(-1)
	assert_array(wert.keys()).is_equal(["a", "b"])


func test_ganzzahlen_ueber_2_hoch_53_und_grenzen_bleiben_bitgleich() -> void:
	var werte: Array = [(1 << 53) + 1, -(1 << 53) - 1, 9223372036854775807, -9223372036854775808, 0]

	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_kodiert(werte))

	assert_bool(d.ok).is_true()
	assert_array(d.wert).is_equal(werte)


# --- Spielstand AC-02 ---

func test_umgekehrte_einfuegefolge_ergibt_gleiche_bytes_auch_verschachtelt() -> void:
	var vorwaerts: Dictionary = {}
	var rueckwaerts: Dictionary = {}
	var namen: Array[String] = ["a", "b", "c", "ä", "Z"]
	for n: String in namen:
		vorwaerts[n] = {1: 10, 2: 20, 3: 30}
	var umgekehrt: Array[String] = namen.duplicate()
	umgekehrt.reverse()
	for n: String in umgekehrt:
		var innen: Dictionary = {}
		innen[3] = 30
		innen[2] = 20
		innen[1] = 10
		rueckwaerts[n] = innen

	assert_array(_kodiert(vorwaerts)).is_equal(_kodiert(rueckwaerts))


func test_text_schluessel_sortieren_nach_utf8_bytes() -> void:
	var tabelle: Dictionary = {"ä": 1, "a": 2, "Z": 3}

	var bytes: PackedByteArray = _kodiert(tabelle)

	var reihenfolge: String = "01" + "0100000000000000" + "5A"
	reihenfolge += "00" + "0300000000000000"
	var a: String = "01" + "0100000000000000" + "61" + "00" + "0200000000000000"
	var ae: String = "01" + "0200000000000000" + "C3A4" + "00" + "0100000000000000"
	assert_array(bytes).is_equal(_hex("04" + ANZAHL_3 + reihenfolge + a + ae))


func test_ganzzahl_schluessel_sortieren_aufsteigend_mit_vorzeichen() -> void:
	var tabelle: Dictionary = {3: 0, -2: 0, 0: 0}

	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_kodiert(tabelle))

	assert_bool(d.ok).is_true()
	assert_array(d.wert.keys()).is_equal([-2, 0, 3])
	var bytes: PackedByteArray = _kodiert(tabelle)
	var minus_zwei: String = "00FEFFFFFFFFFFFFFF" + "00" + "0000000000000000"
	assert_array(bytes.slice(0, 9 + 18)).is_equal(_hex("04" + ANZAHL_3 + minus_zwei))


# --- Spielstand AC-04 (Kodierer-Teil) ---

func test_gemischte_schluessel_scheitern_und_nennen_den_schluessel() -> void:
	var tabelle: Dictionary = {"x": 1, 5: 2}

	var e: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(tabelle)

	assert_bool(e.ok).is_false()
	assert_str(e.fehler_text).contains("x")
	assert_str(e.fehler_pfad).contains("x")
	assert_int(e.bytes.size()).is_equal(0)


func test_gemischte_schluessel_nennen_denselben_schluessel_unabhaengig_von_der_einfuegefolge() -> void:
	var a: Dictionary = {}
	a["x"] = 1
	a["y"] = 1
	a[5] = 2
	var b: Dictionary = {}
	b[5] = 2
	b["y"] = 1
	b["x"] = 1

	var ea: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(a)
	var eb: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(b)

	assert_str(ea.fehler_pfad).is_equal(eb.fehler_pfad)
	assert_str(ea.fehler_text).is_equal(eb.fehler_text)


func test_fliesskommawert_in_tabelle_scheitert_und_nennt_den_schluessel() -> void:
	var tabelle: Dictionary = {"menge": 1, "preis": 1.5}

	var e: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(tabelle)

	assert_bool(e.ok).is_false()
	assert_str(e.fehler_pfad).contains("preis")
	assert_str(e.fehler_text).contains("preis")


func test_fliesskommawert_tief_in_liste_nennt_den_pfad() -> void:
	var wert: Dictionary = {"a": [1, 2, {"b": 0.5}]}

	var e: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(wert)

	assert_bool(e.ok).is_false()
	assert_str(e.fehler_pfad).is_equal("$[\"a\"][2][\"b\"]")


func test_fliesskommawert_als_schluessel_und_unbekannte_art_scheitern() -> void:
	var float_schluessel: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren({1.5: 1})
	var bool_wert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren([true])
	var float_wurzel: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(2.0)

	assert_bool(float_schluessel.ok).is_false()
	assert_str(float_schluessel.fehler_text).contains("1.5")
	assert_bool(bool_wert.ok).is_false()
	assert_bool(float_wurzel.ok).is_false()


# --- Arten, Rundreise, Dekodierer ---

func test_alle_fuenf_arten_machen_die_rundreise() -> void:
	var wert: Dictionary = {
		"ganz": -7,
		"text": "Hafen Ünïcode",
		"bytes": PackedByteArray([0, 255, 7]),
		"liste": [1, "zwei", PackedByteArray(), [], {}],
		"tabelle": {10: "a", -10: "b"},
		"leer": "",
	}

	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_kodiert(wert))

	assert_bool(d.ok).is_true()
	assert_array(_kodiert(d.wert)).is_equal(_kodiert(wert))
	assert_str(d.wert["text"]).is_equal("Hafen Ünïcode")
	assert_array(d.wert["bytes"]).is_equal(PackedByteArray([0, 255, 7]))


func test_typmarken_und_laengen_von_text_bytes_und_liste() -> void:
	assert_array(_kodiert("ab")).is_equal(_hex("01" + "0200000000000000" + "6162"))
	assert_array(_kodiert(PackedByteArray([9]))).is_equal(_hex("02" + "0100000000000000" + "09"))
	assert_array(_kodiert([5])).is_equal(_hex("03" + "0100000000000000" + "00" + "0500000000000000"))


func test_dekodierer_lehnt_kaputte_bloecke_ab() -> void:
	var gut: PackedByteArray = _kodiert({"a": 1})
	var abgeschnitten: PackedByteArray = gut.slice(0, gut.size() - 1)
	var ueberhang: PackedByteArray = gut.duplicate()
	ueberhang.append(0)
	var unbekannt: PackedByteArray = PackedByteArray([9])
	var negativ: PackedByteArray = _hex("01" + "FFFFFFFFFFFFFFFF")
	var riesig: PackedByteArray = _hex("03" + "FFFFFF7F00000000")
	var unsortiert: PackedByteArray = _hex("04" + ANZAHL_2 + TEXT_B + GANZ_MINUS_EINS + TEXT_A + GANZ_MINUS_EINS)
	var gemischt: PackedByteArray = _hex("04" + ANZAHL_2 + TEXT_A + GANZ_MINUS_EINS + GANZ_MINUS_EINS + GANZ_MINUS_EINS)
	var kaputt_utf8: PackedByteArray = _hex("01" + "0100000000000000" + "FF")

	for block: PackedByteArray in [PackedByteArray(), abgeschnitten, ueberhang, unbekannt, negativ, riesig, unsortiert, gemischt, kaputt_utf8]:
		var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(block)
		assert_bool(d.ok).is_false()
		assert_str(d.fehler_text).is_not_empty()


func test_zu_tiefe_verschachtelung_scheitert_statt_abzustuerzen() -> void:
	var wert: Array = []
	for i: int in 200:
		wert = [wert]

	var e: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(wert)

	assert_bool(e.ok).is_false()
