## Prüft die reine Logik des Prüftests Brücke B (Spielstand-Story 024, ADR-0002 §3 und
## Verification Required 3 bis 5): Big-Endian-Schlüssel, erwartete Reihenfolge, Bewertung von
## Reihenfolge, BigInt-Vergleich und Base64-Länge (Spielstand AC-11), Protokollzeile, Urteil, Weiche.
## Der Lauf über IndexedDB und JavaScript gibt es nur im Browser
## (Nachweis: production/qa/evidence/spielstand-pruefbruecke-schluessel.md).
extends GdUnitTestSuite

const Pruef := preload("res://tests/web/pruefbruecke_schluessel.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")


func _zeile(pruefung: String, bestanden: bool = true, lauf: String = "L1") -> Dictionary:
	return {"art": "bruecke_schluessel", "lauf": lauf, "pruefung": pruefung, "bestanden": bestanden}


func test_be8_schreibt_das_hoechste_byte_zuerst() -> void:
	assert_array(Array(Pruef.be8(1))).is_equal([0, 0, 0, 0, 0, 0, 0, 1])
	assert_array(Array(Pruef.be8(256))).is_equal([0, 0, 0, 0, 0, 0, 1, 0])
	assert_array(Array(Pruef.be8(9223372036854775807))).is_equal([0x7F, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF])
	assert_array(Array(Pruef.be8(-1))).is_equal([0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF])


func test_schluessel_hat_16_byte_index_vor_generation() -> void:
	# Act
	var schluessel: PackedByteArray = Pruef.schluessel_bytes(2, 3)

	# Assert
	assert_int(schluessel.size()).is_equal(16)
	assert_int(schluessel[7]).is_equal(2)
	assert_int(schluessel[15]).is_equal(3)


func test_bytevergleich_der_schluessel_folgt_der_numerischen_reihenfolge() -> void:
	# Arrange — die byteweise Ordnung muss der numerischen gleichen (nicht negative Werte).
	var paare: Array = Pruef.einlege_reihenfolge()
	var nach_bytes: Array = paare.duplicate()
	nach_bytes.sort_custom(func(a: Array, b: Array) -> bool:
		return Pruef.schluessel_bytes(a[0], a[1]).hex_encode() < Pruef.schluessel_bytes(b[0], b[1]).hex_encode())
	var nach_zahl: Array = paare.duplicate()
	nach_zahl.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))

	# Act / Assert
	assert_array(nach_bytes).is_equal(nach_zahl)


func test_einlegereihenfolge_enthaelt_jedes_paar_einmal_und_ist_nicht_sortiert() -> void:
	# Arrange
	var paare: Array = Pruef.einlege_reihenfolge()
	var sortiert: PackedStringArray = Pruef.erwartete_reihenfolge(paare)

	# Act
	var eindeutig: Dictionary = {}
	for p: Array in paare:
		eindeutig["%d:%d" % [p[0], p[1]]] = true

	# Assert
	assert_int(paare.size()).is_equal(169)
	assert_int(eindeutig.size()).is_equal(169)
	assert_int(sortiert.size()).is_equal(171)
	assert_str(sortiert[0]).is_equal("T:ersetzen_offen")
	assert_str(sortiert[1]).is_equal("T:waechter")
	assert_str(sortiert[2]).is_equal("B:0:0")
	assert_str(sortiert[170]).is_equal("B:9223372036854775807:9223372036854775807")
	assert_bool("B:%d:%d" % [paare[0][0], paare[0][1]] == sortiert[2]).is_false()


func test_reihenfolge_besteht_bei_gleicher_liste_und_nennt_die_erste_abweichung() -> void:
	# Arrange
	var erwartet: PackedStringArray = Pruef.erwartete_reihenfolge(Pruef.einlege_reihenfolge())
	var gelesen: Array = Array(erwartet)

	# Act / Assert
	assert_bool(Pruef.bewerte_reihenfolge(erwartet, gelesen)["bestanden"]).is_true()
	var vertauscht: Array = gelesen.duplicate()
	vertauscht[0] = gelesen[1]
	vertauscht[1] = gelesen[0]
	assert_str(Pruef.bewerte_reihenfolge(erwartet, vertauscht)["befund"]).contains("Stelle 0")
	assert_str(Pruef.bewerte_reihenfolge(erwartet, gelesen.slice(0, 10))["befund"]).contains("10 Schlüssel gelesen statt 171")


func test_reihenfolge_mit_zahl_statt_bigint_waere_ein_befund() -> void:
	# Arrange — 2^53+1 als JS-Number wäre 2^53; JS lieferte dann einen anderen Text.
	var paare: Array = [[9007199254740993, 0]]
	var erwartet: PackedStringArray = Pruef.erwartete_reihenfolge(paare)
	var gelesen: Array = ["T:ersetzen_offen", "T:waechter", "B:9007199254740992:0"]

	# Act / Assert
	assert_bool(Pruef.bewerte_reihenfolge(erwartet, gelesen)["bestanden"]).is_false()


func test_bigint_besteht_bei_richtiger_antwort() -> void:
	# Arrange
	var folge: Array[int] = [1, 9007199254740993, 9223372036854775807, 9223372036854775807, 5]
	var antwort: Dictionary = {
		"werte": ["1", "9007199254740993", "9223372036854775807", "9223372036854775807", "5"],
		"vergleich": ["<", "<", "=", ">"],
	}

	# Act / Assert
	assert_bool(Pruef.bewerte_bigint(folge, antwort)["bestanden"]).is_true()


func test_bigint_mit_gerundetem_wert_oder_falschem_vergleich_ist_ein_befund() -> void:
	# Arrange
	var folge: Array[int] = [9007199254740992, 9007199254740993]
	var gerundet: Dictionary = {"werte": ["9007199254740992", "9007199254740992"], "vergleich": ["="]}
	var falsch: Dictionary = {"werte": ["9007199254740992", "9007199254740993"], "vergleich": ["="]}

	# Act / Assert
	assert_str(Pruef.bewerte_bigint(folge, gerundet)["befund"]).contains("Wert 1")
	assert_str(Pruef.bewerte_bigint(folge, falsch)["befund"]).contains("erwartet <")
	assert_bool(Pruef.bewerte_bigint(folge, {})["bestanden"]).is_false()


func test_bigint_folge_ist_in_der_szene_so_bewertbar() -> void:
	# Arrange — Antwort, wie JS sie bei richtigem BigInt-Vergleich lieferte.
	var werte: Array = []
	var vergleich: Array = []
	for i: int in range(Pruef.BIGINT_FOLGE.size()):
		werte.append(str(Pruef.BIGINT_FOLGE[i]))
		if i > 0:
			var a: int = Pruef.BIGINT_FOLGE[i - 1]
			var b: int = Pruef.BIGINT_FOLGE[i]
			vergleich.append("<" if a < b else ("=" if a == b else ">"))

	# Act / Assert
	assert_bool(Pruef.bewerte_bigint(Pruef.BIGINT_FOLGE, {"werte": werte, "vergleich": vergleich})["bestanden"]).is_true()
	assert_bool("=" in vergleich and ">" in vergleich and "<" in vergleich).is_true()


func test_base64_laengen_aus_ac_11_gelten_in_godot() -> void:
	# Arrange / Act / Assert — AC-11: n = 0, 1, 2, 3, 4, 1000 -> 0, 4, 4, 4, 8, 1336, kein Zeilenumbruch.
	for i: int in range(Pruef.AC11_N.size()):
		var block: PackedByteArray = PackedByteArray()
		block.resize(Pruef.AC11_N[i])
		var text: String = Marshalls.raw_to_base64(block)
		assert_int(text.length()).is_equal(Pruef.AC11_SOLL[i])
		assert_int(Pruef.base64_laenge_soll(Pruef.AC11_N[i])).is_equal(Pruef.AC11_SOLL[i])
		assert_bool(text.contains("\n")).is_false()
		assert_str(Pruef.befund_laenge(Pruef.AC11_N[i], Pruef.AC11_SOLL[i], text, Pruef.AC11_N[i])).is_empty()
	assert_bool(Marshalls.raw_to_base64(PackedByteArray([1])).ends_with("==")).is_true()


func test_laengenbefund_nennt_falsche_laenge_umbruch_ende_und_js_bytes() -> void:
	assert_str(Pruef.befund_laenge(1, 4, "AA=", 1)).contains("Länge 3 statt 4")
	assert_str(Pruef.befund_laenge(3, 4, "AA\nA", 3)).contains("Zeilenumbruch")
	assert_str(Pruef.befund_laenge(1000, 4, "AAAA", 1000)).contains("endet nicht auf =")
	assert_str(Pruef.befund_laenge(1, 4, "AQ==", 2)).contains("JS dekodierte 2 Byte")
	assert_str(Pruef.befund_laenge(1, 4, "AQ==", 1)).is_empty()


func test_protokollzeile_traegt_pruefung_und_eine_gueltige_versuchskennung() -> void:
	# Act
	var zeile: Dictionary = Pruef.protokollzeile("1765", "bigint", 4, {"bestanden": false, "befund": "x"}, "d", "UA")

	# Assert
	assert_str(zeile["versuch"]).is_equal("schluessel-1765-bigint")
	assert_str(zeile["art"]).is_equal("bruecke_schluessel")
	assert_bool(zeile["bestanden"]).is_false()
	assert_str(zeile["befund"]).is_equal("x")
	var muster: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$")
	assert_object(muster.search(zeile["versuch"])).is_not_null()


func test_urteil_je_pruefung_und_je_lauf() -> void:
	# Arrange
	var alle: Array = []
	for p: String in Pruef.PRUEFUNGEN:
		alle.append(_zeile(p))

	# Act / Assert
	assert_str(Pruef.werte_pruefung_aus(alle, "L1", "bigint")).is_equal("BESTANDEN")
	assert_str(Pruef.werte_pruefung_aus(alle, "L2", "bigint")).is_equal("UNVOLLSTAENDIG")
	assert_str(Pruef.werte_lauf_aus(alle, "L1")).is_equal("BESTANDEN")
	assert_str(Pruef.werte_lauf_aus(alle.slice(0, 3), "L1")).is_equal("UNVOLLSTAENDIG")
	alle.append(_zeile("laenge", false))
	assert_str(Pruef.werte_pruefung_aus(alle, "L1", "laenge")).is_equal("BEFUND")
	assert_str(Pruef.werte_lauf_aus(alle, "L1")).is_equal("BEFUND")


func test_weiche_waehlt_die_schluessel_szene_und_laesst_die_anderen_unberuehrt() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=schluessel")).is_equal("res://tests/web/pruefbruecke_schluessel.tscn")
	assert_str(WebEinstieg.waehle_szene("?szene=schluesselx")).is_equal("")
	assert_str(WebEinstieg.waehle_szene("?szene=puffer")).is_equal("res://tests/web/pruefbruecke_puffer.tscn")
	assert_str(WebEinstieg.waehle_szene("?szene=rollback")).is_equal("res://tests/web/testgeruest_rollback.tscn")
	assert_bool(ResourceLoader.exists("res://tests/web/pruefbruecke_schluessel.tscn")).is_true()
