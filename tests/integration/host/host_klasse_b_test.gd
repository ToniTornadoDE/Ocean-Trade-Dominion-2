## Prüft host/027 (Befund B18 und B8): Der Host liest `kern_klasse_b.json`, gibt den Block vor dem ersten
## `zeit_pruefen()` an den Kern, baut im Messbau die Kostensonde und schaltet die Messung des Einreihens ein.
## Im Spieler-Lauf gibt es weder Sonde noch Uhrlesung. AC-3 (Chromium-Lauf aus dem Messbau-Export) ist kein
## Headless-Test und steht im Nachweis `production/qa/evidence/host-messbau-klasse-b-evidence.md`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000

var _tags: Dictionary = {}


func before_test() -> void:
	_tags = {}


func _tag(name: StringName) -> bool:
	return _tags.get(name, false)


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SCHEIBEN))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben(klasse_b_roh: String, systeme: bool = false) -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = _tag
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.kern_klasse_b_roh = klasse_b_roh
	e.systeme_starten = systeme
	e.unicode_tabellen_roh = FileAccess.get_file_as_string(UnicodeNamen.PFAD_TABELLEN)
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


# Text der echten Datei mit geändertem Block.
func _roh_mit(aender: Callable) -> String:
	var wurzel: Dictionary = JSON.parse_string(HostKlasseB.laden())
	aender.call(wurzel["klasse_b"])
	return JSON.stringify(wurzel)


func test_ac1_echte_datei_wird_vom_kern_uebernommen() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben(HostKlasseB.laden()))
	assert_str(String(e.fehler)).is_empty()
	assert_str(e.fehler_grund).is_empty()
	assert_str(e.kern.startfehler()).is_empty()


func test_ac1_sonde_steht_direkt_nach_starten_ohne_bild_und_ohne_zeit_pruefen() -> void:
	_tags[&"messbau"] = true
	var e: Host.Ergebnis = _host().starten(_eingaben(HostKlasseB.laden()))
	# Der Test ruft weder bild() noch zeit_pruefen(); die Sonde ist schon da. Die Reihenfolge vor
	# laden_starten und Gründung belegt dies nur mittelbar (starten() ruft beides nicht).
	assert_object(e.kern.kosten_sonde()).is_not_null()
	assert_int(e.kern.kosten_sonde().einreihen_beginnen()).is_not_equal(EreignisKostenSonde.KEIN_START)


func test_ac1_fehlende_datei_auf_dem_startweg_scheitert_mit_grund() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben("", true))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("fehlt")
	assert_object(e.kern).is_null()


func test_ac1_ungueltiges_json_scheitert_mit_grund() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben("{kaputt"))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("JSON")


func test_ac1_unvollstaendiger_block_scheitert_mit_grund_des_kerns() -> void:
	var roh: String = _roh_mit(func(b: Dictionary) -> void: b.erase("journal_frist_ms"))
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("journal_frist_ms")


func test_ac1_ungueltiger_optionaler_wert_scheitert_mit_grund() -> void:
	var roh: String = _roh_mit(func(b: Dictionary) -> void: b["uhr_plausibel_s"] = "abc")
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("uhr_plausibel_s")


func test_ac1_ohne_text_und_ohne_systemstart_bleibt_der_alte_weg() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben(""))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.kern.kosten_sonde()).is_null()


# Lücke: Der Kern hat keinen Getter für `uhr_plausibel_s` und `nachhol_sicherung_s`; die Wirkung im Kern ist
# hier nicht belegt (src/kern ist tabu). Der Test belegt die gelesenen Werte der Datei und den fehlerfreien Start.
func test_ac1_dateiwerte_von_uhr_und_nachhol_sicherung_werden_gelesen_und_start_gelingt() -> void:
	var roh: String = HostKlasseB.laden()
	var l: HostKlasseB.Lesung = HostKlasseB.lesen(roh, false)
	assert_bool(l.ok()).is_true()
	assert_int(l.uhr_plausibel_s).is_equal(8640000)
	assert_int(l.nachhol_sicherung_s).is_equal(30)
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_empty()


func test_ac1_fehlt_uhr_plausibel_s_scheitert_der_start_mit_grund() -> void:
	var roh: String = _roh_mit(func(b: Dictionary) -> void: b.erase("uhr_plausibel_s"))
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("uhr_plausibel_s")


func test_ac1_fehlt_nachhol_sicherung_s_scheitert_der_start_mit_grund() -> void:
	var roh: String = _roh_mit(func(b: Dictionary) -> void: b.erase("nachhol_sicherung_s"))
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("nachhol_sicherung_s")


func test_ac1_nachweis_vorlauf_der_datei_folgt_der_gdd() -> void:
	var l: HostKlasseB.Lesung = HostKlasseB.lesen(HostKlasseB.laden(), false)
	assert_str(String(l.block["nachweis_vorlauf_us"])).is_equal("2000000")


func test_ac2_messbau_baut_sonde_und_schaltet_einreihen_messung_ein() -> void:
	_tags[&"messbau"] = true
	var e: Host.Ergebnis = _host().starten(_eingaben(HostKlasseB.laden()))
	assert_str(String(e.fehler)).is_empty()
	var sonde: EreignisKostenSonde = e.kern.kosten_sonde()
	assert_object(sonde).is_not_null()
	assert_bool(sonde.aktiv()).is_true()
	assert_int(sonde.einreihen_beginnen()).is_not_equal(EreignisKostenSonde.KEIN_START)


func test_ac2_messbau_ohne_sondenwerte_scheitert_mit_grund() -> void:
	_tags[&"messbau"] = true
	var roh: String = _roh_mit(func(b: Dictionary) -> void: b.erase("c_max_us"))
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_KERN_KLASSE_B))
	assert_str(e.fehler_grund).contains("c_max_us")


func test_ac2_spieler_hat_weder_sonde_noch_uhrlesung() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben(HostKlasseB.laden()))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.kern.kosten_sonde()).is_null()
	assert_bool(e.einstellungen.messbau).is_false()
	# Keine Sonde, also keine Uhrlesung: das Gegenstück im Messbau liefert einen Startwert.
	_tags[&"messbau"] = true
	var m: Host.Ergebnis = _host().starten(_eingaben(HostKlasseB.laden()))
	assert_int(m.kern.kosten_sonde().einreihen_beginnen()).is_not_equal(EreignisKostenSonde.KEIN_START)


func test_ac2_spieler_ohne_sondenwerte_in_der_datei_startet_trotzdem() -> void:
	var roh: String = _roh_mit(func(b: Dictionary) -> void:
		b.erase("messschwelle_us")
		b.erase("c_max_us"))
	var e: Host.Ergebnis = _host().starten(_eingaben(roh))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.kern.kosten_sonde()).is_null()


func test_ac2_systemstart_im_messbau_mit_echter_datei() -> void:
	_tags[&"messbau"] = true
	var ein: Host.Eingaben = _eingaben(HostKlasseB.laden(), true)
	ein.regeldaten_roh = FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json")
	ein.vorgaben_roh = FileAccess.get_file_as_string("res://assets/data/stellschrauben/vorgaben.json")
	ein.stellschrauben_roh = FileAccess.get_file_as_string("res://assets/data/stellschrauben/stellschrauben.json")
	ein.darstellung_roh = FileAccess.get_file_as_string("res://assets/data/darstellung/weltkarte.json")
	var e: Host.Ergebnis = _host().starten(ein)
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.kern.kosten_sonde()).is_not_null()
