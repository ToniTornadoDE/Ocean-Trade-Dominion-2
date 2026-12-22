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
	assert_str(s).contains('"otd_spielstand"')
	for name: String in ["klein", "journal", "plaetze"]:
		assert_str(s).contains('"%s"' % name)
	assert_str(s).contains("keine_datenbank")


# ADR-0009 §6; das Verhalten prüft tests/web/idb_bruecke_anzeigeart_test.cjs mit Node.
func test_skript_erkennt_die_app_ueber_beide_merkmale() -> void:
	var s: String = _skript()
	assert_str(s).contains("navigator.standalone === true")
	assert_str(s).contains("(display-mode: standalone)")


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


# --- Story 026: schreiben, loeschen_bis, lesen_alle ---------------------------

func test_b64_gibt_leeren_puffer_nie_an_raw_to_base64() -> void:
	assert_str(Smoke.b64(PackedByteArray())).is_empty()
	assert_str(Smoke.b64(PackedByteArray([1]))).is_equal("AQ==")


func test_aufruf_schreiben_traegt_alle_bytes_als_base64_und_laesst_die_auftrags_id_frei() -> void:
	var aufruf: String = Smoke.aufruf_schreiben("plaetze", "A".to_utf8_buffer(), PackedByteArray(), 5)
	assert_str(aufruf).is_equal("LWBruecke.schreiben(%d,'plaetze','QQ==','','AAAAAAAAAAU=')")
	assert_str(aufruf % 7).starts_with("LWBruecke.schreiben(7,")


func test_aufruf_loeschen_bis_traegt_grenze_und_generation_als_base64() -> void:
	var aufruf: String = Smoke.aufruf_loeschen_bis("journal", AdapterFormat.journal_schluessel(2, 5), 5)
	assert_str(aufruf).is_equal("LWBruecke.loeschen_bis(%d,'journal','AAAAAAAAAAIAAAAAAAAABQ==','AAAAAAAAAAU=')")


func test_zeilen_und_inhaltsvergleich() -> void:
	assert_str(Smoke.zeile_text("B", PackedByteArray())).is_equal("t:B=")
	assert_str(Smoke.zeile_eintrag(PackedByteArray([1, 255]), PackedByteArray([2]))).is_equal("b:01ff=02")
	assert_str(Smoke.befund_inhalt(["t:A=01"], ["t:A=01"])).is_empty()
	assert_str(Smoke.befund_inhalt(["t:A=01"], ["t:A=02"])).contains("erwartet")
	assert_str(Smoke.befund_inhalt([], ["t:A=01"])).contains("erwartet")


func test_befund_lesen_leer_heisst_leerer_text_ohne_dekodieren() -> void:
	assert_str(Smoke.befund_lesen("", PackedByteArray())).is_empty()
	assert_str(Smoke.befund_lesen("AQ==", PackedByteArray())).contains("statt leerem Text")


func test_befund_lesen_verlangt_bytegleiches_adapterformat() -> void:
	var soll: PackedByteArray = AdapterFormat.antwort_bauen({"waechter": AdapterFormat.int_zu_bytes(5)},
			[[AdapterFormat.journal_schluessel(1, 5), PackedByteArray([1])]])
	assert_str(Smoke.befund_lesen(Marshalls.raw_to_base64(soll), soll)).is_empty()
	assert_str(Smoke.befund_lesen("", soll)).contains("keine Daten")
	var kaputt: PackedByteArray = PackedByteArray([9, 9])
	assert_str(Smoke.befund_lesen(Marshalls.raw_to_base64(kaputt), kaputt)).contains("AdapterFormat")


func test_befund_callback_verlangt_ein_argument_mit_drei_feldern() -> void:
	assert_str(Smoke.befund_callback(1, 3)).is_empty()
	assert_str(Smoke.befund_callback(3, 3)).contains("3 Argumente")
	assert_str(Smoke.befund_callback(1, -1)).contains("statt 3")


func test_smoke_fuehrt_die_neuen_pruefungen() -> void:
	for name: String in ["schreiben", "bestaetigung", "loeschen_bis", "lesen_alle", "callback"]:
		assert_bool(Smoke.PRUEFUNGEN.has(name)).is_true()


func test_skript_bietet_schreiben_loeschen_bis_und_lesen_alle() -> void:
	var s: String = _skript()
	for name: String in ["schreiben: function (auftragId, store, schluesselBase64, datenBase64, generationBase64)",
			"loeschen_bis: function (auftragId, store, schluesselBisBase64, generationBase64)",
			"lesen_alle: function (auftragId, store)"]:
		assert_str(s).contains(name)


func test_skript_liest_den_waechter_desselben_stores_und_bricht_ab() -> void:
	var s: String = _skript()
	assert_str(s).contains('const WAECHTER = { klein: "generation", journal: "waechter", plaetze: "waechter" }')
	assert_str(s).contains("t = tx([store], \"readwrite\")")
	assert_str(s).contains("const w = os.get(WAECHTER[store])")
	assert_str(s).contains("if (waechter > eigene) { abbrechen(\"woanders_geoeffnet\"); return; }")
	assert_str(s).contains("try { schreibe(os); }")


func test_skript_meldet_ok_bei_schreibauftraegen_nur_aus_oncomplete() -> void:
	for zeile: String in _skript().split("\n"):
		if zeile.contains("\"ok\"") and not zeile.strip_edges().begins_with("//") \
				and not zeile.contains("anfrage.onsuccess") and not zeile.contains("const OK_OHNE_TX"):
			assert_str(zeile).contains("oncomplete")


func test_skript_bildet_quota_auf_speicher_voll_ab() -> void:
	var s: String = _skript()
	assert_str(s).contains('fehler.name === "QuotaExceededError" ? "speicher_voll" : "gescheitert"')
	assert_str(s).contains("einmal(lauf.grund || ergebnisZuFehler(fehler))")


func test_skript_kuerzt_nur_binaere_journal_schluessel() -> void:
	var s: String = _skript()
	assert_str(s).contains("IDBKeyRange.bound(new ArrayBuffer(0), alsPuffer(bis))")
	assert_str(s).contains('if (store !== "journal" || bis.length !== JOURNAL_SCHLUESSEL_LAENGE)')


func test_skript_liest_in_nur_lese_transaktion_auf_einem_store() -> void:
	var s: String = _skript()
	assert_str(s).contains('t = S.db.transaction([store], "readonly")')
	assert_str(s).contains("verbinde(texte.concat(eintraege))")


func test_antwortzaehler_verlangt_genau_eine_antwort_je_auftrag() -> void:
	assert_str(Smoke.befund_antworten({"1": 1, "2": 1, "4": 1}, 4, 3)).is_empty()
	assert_str(Smoke.befund_antworten({"1": 1, "2": 2}, 2, -1)).contains("2:2")
	assert_str(Smoke.befund_antworten({"1": 1}, 2, -1)).contains("2:0")
	assert_bool(Smoke.PRUEFUNGEN.has("antworten")).is_true()
