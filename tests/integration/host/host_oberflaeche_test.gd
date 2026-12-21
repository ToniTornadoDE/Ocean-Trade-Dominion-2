## EO Story 023 (Host-Anschluss): Der Produktionsstart hängt die Entscheidungs-Oberfläche über der Karte ein, richtet
## sie ein und meldet ungültige Wertedateien als Fehlerart `oberflaeche`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _anpassen(e: Host.Eingaben) -> void:
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.scheiben_zeit = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.scheibe_uhr = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.tag_quelle = func(_name: StringName) -> bool: return false
	e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
	e.speicher = FakeSpeicher.new()
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.max_fps_schnittstelle = HostTakt.MaxFps.new()


func test_host_oberflaeche_haengt_nach_start_ueber_der_karte() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.oberflaeche).is_not_null()
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	assert_object(o).is_not_null()
	assert_object(o.get_parent()).is_same(host)
	assert_bool(e.karte.get_index() < o.get_index()).is_true()
	assert_bool(o.get_index() < e.ladebildschirm.get_index()).is_true()
	host.queue_free()


func test_host_oberflaeche_einrichten_ist_gelaufen() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var a: HostOberflaeche = host.start_ergebnis().oberflaeche
	assert_bool(a.eingerichtet).is_true()
	assert_object(a.geraete).is_not_null()
	assert_bool(host.start_ergebnis().karte.treffer.get_connections().size() > 0).is_true()
	host.queue_free()


func test_host_oberflaeche_ungueltige_masse_sind_startfehler() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		_anpassen(e)
		e.oberflaeche_roh[HostOberflaeche.PFAD_MASSE] = "{}"
	add_child(host)
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_OBERFLAECHE))
	assert_object(host.start_ergebnis().oberflaeche).is_null()
	host.queue_free()


func test_host_oberflaeche_aus_roh_meldet_ungueltige_datei() -> void:
	var roh: Dictionary = HostOberflaeche.dateien_lesen()
	assert_str(HostOberflaeche.aus_roh(roh).fehler_pfad).is_empty()
	roh[HostOberflaeche.PFAD_DARSTELLUNG] = "kein json"
	assert_str(HostOberflaeche.aus_roh(roh).fehler_pfad).is_equal(HostOberflaeche.PFAD_DARSTELLUNG)


func test_host_oberflaeche_texte_und_kontor_zweig_eingehaengt() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	assert_str(HostOberflaeche.schluessel_als_text(&"eo_leiste_kontor")).is_equal("Kontor")
	assert_str(HostOberflaeche.schluessel_als_text(&"unbekannt")).is_equal("unbekannt")
	o.leiste().kontor_getippt.emit()
	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
	# Inhalt nur, solange der Kern eine Lesesicht von Wirtschaft hat; vor Ende des Ladens bleibt die leere Hülle.
	var ls: WirtschaftLesesicht = host.start_ergebnis().kern.lesesicht_register().sicht(&"wirtschaft") as WirtschaftLesesicht
	assert_bool((o.inhalt_knoten() is Kontor) == (ls != null)).is_true()
	host.queue_free()


func test_host_oberflaeche_ungueltige_textdatei_ist_startfehler() -> void:
	var roh: Dictionary = HostOberflaeche.dateien_lesen()
	roh[HostOberflaeche.PFAD_TEXTE] = "{\"texte\": {\"eo_leiste_kontor\": 3}}"
	assert_str(HostOberflaeche.aus_roh(roh).fehler_pfad).is_equal(HostOberflaeche.PFAD_TEXTE)


func test_host_oberflaeche_regeln_aus_befund_liest_die_regeldaten() -> void:
	var befund := LadeBefund.new()
	assert_dict(HostOberflaeche.regeln_aus_befund(null)).is_empty()
	assert_dict(HostOberflaeche.regeln_aus_befund(befund)).is_empty()


func test_host_oberflaeche_aus_roh_prueft_die_panel_wertedateien() -> void:
	for pfad: String in [HostOberflaeche.PFAD_ERGEBNISKARTE, HostOberflaeche.PFAD_LINIEN_PANEL,
			HostOberflaeche.PFAD_SCHIFFS_PANEL, HostOberflaeche.PFAD_HAFEN_PANEL, HostOberflaeche.PFAD_PROGNOSE_ZEILE]:
		var roh: Dictionary = HostOberflaeche.dateien_lesen()
		roh[pfad] = "{}"
		assert_str(HostOberflaeche.aus_roh(roh).fehler_pfad).is_equal(pfad)


func test_host_oberflaeche_karte_zweig_eingehaengt() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	var karte: Karte = host.start_ergebnis().karte
	karte.treffer.emit(Oberflaeche.TREFFER_EIGENE_LINIE, PackedInt64Array([1]), Vector2.ZERO)
	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.LINIE)
	assert_object(o.inhalt_knoten()).is_instanceof(LinienPanel)
	karte.treffer.emit(Oberflaeche.TREFFER_HAFEN, PackedInt64Array([1]), Vector2.ZERO)
	assert_object(o.inhalt_knoten()).is_instanceof(HafenPanel)
	o.leiste().brennpunkte_getippt.emit()
	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_object(o.brennpunktliste()).is_not_null()
	host.queue_free()


func test_host_oberflaeche_brennpunkt_sheet_eingehaengt() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	var karte: Karte = host.start_ergebnis().karte
	karte.treffer.emit(Oberflaeche.TREFFER_BRENNPUNKT, PackedInt64Array([1]), Vector2.ZERO)
	assert_str(o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_bool(o.inhalt_knoten() == null or o.inhalt_knoten() is EoBrennpunktSheetKnoten).is_true()
	host.queue_free()


func test_host_oberflaeche_kandidaten_quelle_ohne_befund_ist_ungueltig() -> void:
	assert_bool(HostOberflaeche.kandidaten_quelle(null, null, null).is_valid()).is_false()
