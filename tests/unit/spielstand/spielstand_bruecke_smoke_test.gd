## Prüft die reine Logik des Smoke-Laufs der Brücke (Spielstand-Story 025) und das Brücken-Skript
## als Text: Antwortbytes, Zustandsvergleich, Durability-Bewertung, Weiche `?szene=bruecke` und die
## Regeln aus ADR-0002 (BigInt, strict, nur Übersetzung, ein Callback-Array). Der Lauf über
## IndexedDB gibt es nur im Browser (Nachweis: production/qa/evidence/spielstand-bruecke-oeffnen.md).
extends GdUnitTestSuite

const Smoke := preload("res://tests/web/bruecke_smoke.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const BRUECKE_PFAD: String = "res://src/spielstand/adapter/idb_bruecke.js"


func _skript() -> String:
	return FileAccess.get_file_as_string(BRUECKE_PFAD)


func test_erwartete_daten_ohne_marke_sind_8_byte() -> void:
	assert_array(Array(Smoke.erwartete_daten(1))).is_equal([0, 0, 0, 0, 0, 0, 0, 1])


func test_erwartete_daten_mit_marke_haengen_8_byte_an() -> void:
	var daten: PackedByteArray = Smoke.erwartete_daten(6, 3)
	assert_int(daten.size()).is_equal(16)
	assert_int(daten[7]).is_equal(6)
	assert_int(daten[15]).is_equal(3)


func test_marke_null_zaehlt_als_gelesene_marke() -> void:
	assert_int(Smoke.erwartete_daten(1, 0).size()).is_equal(16)


func test_befund_antwort_erkennt_gleiche_und_falsche_bytes() -> void:
	var soll: PackedByteArray = Smoke.erwartete_daten(2)
	assert_str(Smoke.befund_antwort(Marshalls.raw_to_base64(soll), soll)).is_empty()
	assert_str(Smoke.befund_antwort(Marshalls.raw_to_base64(Smoke.erwartete_daten(3)), soll)).contains("erwartet")
	assert_str(Smoke.befund_antwort("", soll)).contains("keine Daten")


func test_befund_zustand_vergleicht_null_und_zahlen() -> void:
	var soll: Dictionary = {"gen": 1, "wj": 1, "wp": 1, "marke": null}
	assert_str(Smoke.befund_zustand({"gen": "1", "wj": "1", "wp": "1", "marke": null}, soll)).is_empty()
	assert_str(Smoke.befund_zustand({"gen": "1", "wj": "1", "wp": "1", "marke": "5"}, soll)).starts_with("marke")
	assert_str(Smoke.befund_zustand({"gen": "2", "wj": "1", "wp": "1", "marke": null}, soll)).starts_with("gen")
	assert_str(Smoke.befund_zustand({}, soll)).starts_with("gen")


func test_befund_durability_verlangt_strict_in_jeder_transaktion() -> void:
	assert_str(Smoke.befund_durability(['{"durability":"strict"}', '{"durability":"strict"}'])).is_empty()
	assert_str(Smoke.befund_durability([])).contains("keine")
	assert_str(Smoke.befund_durability(['{"durability":"strict"}', "null"])).contains("ohne durability strict")
	assert_str(Smoke.befund_durability(['{"durability":"relaxed"}'])).contains("ohne durability strict")


func test_weiche_waehlt_die_bruecke() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=bruecke")).is_equal("res://tests/web/bruecke_smoke.tscn")
	assert_str(WebEinstieg.waehle_szene("?szene=brueckex")).is_equal("")


func test_szene_und_skript_sind_im_projekt() -> void:
	assert_bool(ResourceLoader.exists("res://tests/web/bruecke_smoke.tscn")).is_true()
	assert_str(_skript()).is_not_empty()


func test_skript_nennt_datenbank_und_drei_stores() -> void:
	var s: String = _skript()
	assert_str(s).contains('"linienwerk_spielstand"')
	for name: String in ["klein", "journal", "plaetze"]:
		assert_str(s).contains('"%s"' % name)
	assert_str(s).contains("keine_datenbank")


func test_skript_vergleicht_generationen_nur_als_bigint() -> void:
	var s: String = _skript()
	assert_str(s).contains("getBigInt64")
	assert_str(s).contains("setBigInt64")
	for verboten: String in ["Number(", "parseInt", "parseFloat", "getUint32", "getFloat"]:
		assert_str(s).not_contains(verboten)


func test_skript_oeffnet_transaktionen_mit_strict() -> void:
	var s: String = _skript()
	assert_str(s).contains('durability: "strict"')


func test_skript_enthaelt_nur_uebersetzung() -> void:
	var code: PackedStringArray = PackedStringArray()
	for zeile: String in _skript().split("\n"):
		if not zeile.strip_edges().begins_with("//"):
			code.append(zeile)
	var s: String = "\n".join(code).to_lower()
	for verboten: String in ["pruefsumme", "migrat", "platzwahl", "sha", "crc", "localstorage", "user://"]:
		assert_str(s).not_contains(verboten)


func test_skript_beansprucht_ueber_alle_stores_und_loescht_die_marke() -> void:
	var s: String = _skript()
	assert_str(s).contains('tx(STORES, "readwrite")')
	assert_str(s).contains('journal.delete("ersetzen_offen")')
	assert_str(s).contains('journal.put(int64Puffer(neu), "ersetzen_offen")')
	assert_str(s).contains('plaetze.put(int64Puffer(neu), "waechter")')


func test_skript_antwortet_mit_einem_array() -> void:
	assert_str(_skript()).contains("S.antwort([auftragId, ergebnis, datenBase64 || \"\"])")
