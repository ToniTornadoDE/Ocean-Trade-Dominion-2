## Prüft das Gründungsblatt im Produktweg des Hosts (Reederei-Identität Story 010; GDD Regeln 2 und 7, AC-13 Teile Doppeltipp
## und Schreibfehler; ADR-0014 Entscheidungen 4 und 5). Hauptszene mit Fake-Adapter (verzögerte Bestätigungen) und Fake-Uhr.
## Datei-I/O und echter Kern, deshalb unter `tests/integration/`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const VERZUG_MS: int = 1000
const NAME: String = "Nordsee Linie"
const MAX_SCHRITTE: int = 14

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _aufbauen(app: bool = true, adapter: FakeAdapter = null, anpassung: Callable = Callable()) -> Host:
	_adapter = adapter if adapter != null else FakeAdapter.new()
	_adapter.ist_app = app
	_uhr_us = 0
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += SCHEIBEN_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		if anpassung.is_valid():
			anpassung.call(e)
	add_child(host)
	await get_tree().process_frame
	return auto_free(host)


# Tippt Namen und Knopf auf dem Blatt (über Zustand-Eingabe des Blatts).
func _name_eingeben(blatt: Gruendungsblatt, text: String) -> void:
	blatt.namensfeld().text = text
	blatt.namensfeld().text_changed.emit(text)


func _beanspruchungen() -> int:
	var n: int = 0
	for p: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if p.art == FakeAdapter.ART_BEANSPRUCHEN:
			n += 1
	return n


func _schritte(ende: Callable) -> void:
	for _i: int in MAX_SCHRITTE:
		if ende.call():
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


func test_ac1_l2_in_der_app_zeigt_die_szene() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_object(e.gruendungsblatt).is_not_null()
	assert_bool(e.gruendungsblatt.is_inside_tree()).is_true()
	assert_object(e.gruendungsblatt.gruenden_knopf()).is_not_null()


func test_ac1_l3_im_tab_zeigt_die_szene_nach_im_browser_probieren() -> void:
	var host: Host = await _aufbauen(false)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_object(e.gruendungsblatt).is_null()
	assert_bool(e.einstieg.anleitung_verlassen()).is_true()
	assert_object(e.gruendungsblatt).is_not_null()
	assert_bool(e.gruendungsblatt.is_inside_tree()).is_true()


func test_ac1_l10_zeigt_die_szene_nach_dem_sheet() -> void:
	var host: Host = await _aufbauen(true, FakeAdapter.ohne_datenbank())
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.einstieg.wahl().code)).is_equal("L10")
	assert_object(e.gruendungsblatt).is_null()
	assert_bool(e.einstieg.sheet_schliessen()).is_true()
	assert_object(e.gruendungsblatt).is_not_null()


func test_abdeckung_ist_modal() -> void:
	var host: Host = await _aufbauen(true)
	var abdeckung: ColorRect = host.start_ergebnis().gruendungsblatt_abdeckung
	assert_object(abdeckung).is_not_null()
	assert_int(abdeckung.mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)


func test_abdeckung_liegt_vor_dem_blatt() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_int(e.gruendungsblatt_abdeckung.get_index()).is_less(e.gruendungsblatt.get_index())


func test_ac2_argumente_der_bestaetigung() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var blatt: Gruendungsblatt = e.gruendungsblatt
	var gewaehlt: StringName = e.gruendungsdaten.hausfarben_schluessel()[2]
	blatt.tupfen_tippen(gewaehlt)
	_name_eingeben(blatt, "Nordsee Linie")
	blatt.gruenden_tippen()
	# Vorgemerkt bis zum nächsten `_process`: Spy auf die Gründung, die `gruendung_bestaetigen` angelegt hat.
	var g: Gruendung = host.get("_gruendung_vorgemerkt") as Gruendung
	assert_object(g).is_not_null()
	assert_str(g.name).is_equal(Namensregeln.name_normalisiert("Nordsee Linie", e.unicode_tabellen))
	assert_str(String(g.hausfarbe)).is_equal(String(gewaehlt))
	assert_int(g.heimathafen).is_equal(e.gruendungsdaten.heimathafen())


func test_tupfen_tragen_hex_aus_den_gruendungsdaten() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var tupfen: Array[Gruendungsblatt.Tupfen] = e.gruendungsblatt.tupfen()
	assert_int(tupfen.size()).is_equal(e.gruendungsdaten.hausfarben_schluessel().size())
	for t: Gruendungsblatt.Tupfen in tupfen:
		assert_str(t.farbe.to_html(false).to_upper()).is_equal(e.gruendungsdaten.hausfarbe_hex(t.schluessel).trim_prefix("#").to_upper())


# Der Kern lehnt die Gründung ab (hier: läuft schon): Das Blatt bleibt nicht in „Wird gegründet …“ hängen.
func test_ablehnung_des_kerns_folgt_dem_weg_gescheitert() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	var fremd: Gruendung = Gruendung.new()
	fremd.name = "Fremd"
	fremd.hausfarbe = &"blau"
	fremd.heimathafen = e.gruendungsdaten.heimathafen()
	fremd.welt_seed = 5
	assert_int(e.kern.welt_gruenden(fremd)).is_greater_equal(0)
	_name_eingeben(e.gruendungsblatt, NAME)
	e.gruendungsblatt.gruenden_tippen()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_object(e.gruendungsblatt).is_null()
	assert_bool(e.einstieg.darf_gruendungsblatt_oeffnen()).is_false()


# L10 mit `nicht_verfuegbar`: Der Einstieg wechselt erst nach dem Abgleiten, das Blatt wird nicht vorher entfernt.
func test_l10_wechselt_erst_nach_dem_abgleiten() -> void:
	var host: Host = await _aufbauen(true, FakeAdapter.ohne_datenbank())
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.sheet_schliessen()
	var blatt: Gruendungsblatt = e.gruendungsblatt
	var panel: Control = blatt.get_node("Blatt") as Control
	var beim_wechsel: Array[float] = []
	var unten: Array[float] = []
	e.einstieg.bildschirm_gewechselt.connect(func(b: Verteilung.Bildschirm) -> void:
		if b == Verteilung.Bildschirm.KARTE:
			beim_wechsel.append(panel.position.y)
			unten.append(blatt.size.y))
	_name_eingeben(blatt, NAME)
	blatt.gruenden_tippen()
	for _i: int in 200:
		if not beim_wechsel.is_empty():
			break
		await get_tree().process_frame
	# Zum Zeitpunkt des Wechsels ist das Blatt ganz abgeglitten (Unterkante unten), nicht vorher entfernt.
	assert_int(beim_wechsel.size()).is_equal(1)
	assert_float(beim_wechsel[0]).is_greater_equal(unten[0] - 1.0)
	assert_object(e.gruendungsblatt).is_null()


func test_fehlende_texte_datei_ist_startfehler() -> void:
	var host: Host = await _aufbauen(true, null, func(e: Host.Eingaben) -> void: e.gruendungsblatt_texte_roh = "")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_DATEI_FEHLT))
	assert_object(host.start_ergebnis().gruendungsblatt).is_null()


func test_ungueltige_texte_sind_startfehler() -> void:
	var host: Host = await _aufbauen(true, null, func(e: Host.Eingaben) -> void: e.gruendungsblatt_texte_roh = "{}")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_GRUENDUNGSBLATT))
	assert_object(host.start_ergebnis().gruendungsblatt).is_null()


func test_verstoss_a_baut_weder_daten_noch_blatt() -> void:
	var host: Host = await _aufbauen(true, null, func(e: Host.Eingaben) -> void: e.regeldaten_roh = "{}")
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_object(e.gruendungsdaten).is_null()
	assert_object(e.gruendungsblatt).is_null()


# AC-5 (Scan): vier Prüfungen aus Story 008 hier am Produktweg wiederholt.
func test_ac5_scan_anzeige() -> void:
	var treffer: Array[String] = []
	for datei: String in _gd_dateien("res://src/anzeige"):
		var text: String = FileAccess.get_file_as_string(datei)
		for zeile: String in text.split("\n"):
			var code: String = zeile.get_slice(" #", 0) if not zeile.strip_edges().begins_with("#") else ""
			for b: String in ["HausfarbenLeser", "LadeBefund"]:
				if RegEx.create_from_string("\\b" + b + "\\b").search(code) != null:
					treffer.append(datei + ":" + b)
			if RegEx.create_from_string("(?<![\\w.])(?:preload|load)\\s*\\(\\s*\"res://src/systeme").search(code) != null:
				treffer.append(datei + ":ladepfad")
			if datei.begins_with("res://src/anzeige/identitaet") and (code.to_lower().contains("#40d0b0") or code.to_lower().contains("minze")):
				treffer.append(datei + ":literal")
	assert_array(treffer).is_empty()


func _gd_dateien(pfad: String) -> Array[String]:
	var r: Array[String] = []
	for d: String in DirAccess.get_files_at(pfad):
		if d.ends_with(".gd"):
			r.append(pfad.path_join(d))
	for o: String in DirAccess.get_directories_at(pfad):
		r.append_array(_gd_dateien(pfad.path_join(o)))
	return r


func test_ac2_doppeltipp_erhoeht_die_generation_genau_um_eins() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var blatt: Gruendungsblatt = e.gruendungsblatt
	var vorher: int = _beanspruchungen()
	_name_eingeben(blatt, NAME)
	blatt.gruenden_tippen()
	blatt.gruenden_tippen()
	await _schritte(func() -> bool: return e.kern.zustand() == KernZustand.LIVE)
	# Die Generation steigt mit der Beanspruchung beim Anlegen der Welt (Marke des Adapters), nicht in der Brücke.
	assert_int(_beanspruchungen()).is_equal(vorher + 1)
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LIVE))


func test_ac2_zweite_bestaetigung_des_hosts_wird_abgelehnt() -> void:
	var host: Host = await _aufbauen(true)
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	_name_eingeben(blatt, NAME)
	blatt.gruenden_tippen()
	assert_bool(host.gruendung_bestaetigen(NAME, &"blau", 1)).is_false()


func test_ac3_abgleiten_uebergabe_und_lesesicht() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var blatt: Gruendungsblatt = e.gruendungsblatt
	blatt.bewegung_reduziert = true
	var daten: IdentitaetGruendungsdaten = e.gruendungsdaten
	var gewaehlt: StringName = daten.hausfarben_schluessel()[1]
	blatt.tupfen_tippen(gewaehlt)
	_name_eingeben(blatt, NAME)
	blatt.gruenden_tippen()
	await _schritte(func() -> bool: return e.einstieg.zustand() != &"gruendung")
	assert_bool(e.einstieg.zustand() in [&"teil1", &"bereit"]).is_true()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_object(e.gruendungsblatt).is_null()
	var sicht: IdentitaetLesesicht = _identitaet(e.kern).api().identitaet_lesen()
	assert_str(sicht.name).is_equal(NAME)
	assert_str(String(sicht.hausfarbe_schluessel)).is_equal(String(gewaehlt))
	assert_str(sicht.hausfarbe_hex).is_equal(daten.hausfarbe_hex(gewaehlt))
	assert_int(sicht.heimathafen).is_equal(daten.heimathafen())


func test_ac4_schreibfehler() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var blatt: Gruendungsblatt = e.gruendungsblatt
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT)
	_name_eingeben(blatt, NAME)
	blatt.gruenden_tippen()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_object(e.gruendungsblatt).is_null()
	var journal_schreiben: int = 0
	for p: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if p.store == AdapterFormat.STORE_JOURNAL and p.art == FakeAdapter.ART_SCHREIBEN:
			journal_schreiben += 1
	assert_int(journal_schreiben).is_equal(0)
	assert_bool(e.einstieg.sheet_schliessen()).is_true()
	assert_str(String(e.kern.zustand())).is_not_equal(String(KernZustand.LIVE))
	assert_bool(e.einstieg.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(e.einstieg.gruendungsblatt_oeffnen()).is_false()
	assert_object(e.gruendungsblatt).is_null()


# Widerspruch zu ADR-0014 und Story AC-4: Der Kern verwirft bei `gescheitert` den Startzustand der Fachsysteme nicht
# (`GruendungAblauf._beenden`), die Lesesicht trägt weiter den Namen. Der Test bleibt rot, bis der Kern es tut.
func test_ac4_nach_verstanden_ist_die_lesesicht_leer() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT)
	_name_eingeben(e.gruendungsblatt, NAME)
	e.gruendungsblatt.gruenden_tippen()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
	e.einstieg.sheet_schliessen()
	assert_str(_identitaet(e.kern).api().identitaet_lesen().name).is_empty()


func test_ac5_datenweg_ein_objekt_heimathafen_unveraendert() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_object(e.gruendungsdaten).is_not_null()
	assert_int(e.gruendungsdaten.name_max()).is_equal(e.befund.identitaet_stellschrauben.name_max)
	assert_int(e.gruendungsdaten.heimathafen()).is_equal(e.befund.identitaet_regeldaten.spieler_heimathafen)
	assert_int(e.gruendungsdaten.ki_vergleichsformen().size()).is_equal(0)
	var vorher: IdentitaetGruendungsdaten = e.gruendungsdaten
	_name_eingeben(e.gruendungsblatt, NAME)
	e.gruendungsblatt.gruenden_tippen()
	assert_object(e.gruendungsdaten).is_same(vorher)
	var kern: Kern = e.kern
	await _schritte(func() -> bool: return kern.zustand() == KernZustand.LIVE)
	assert_int(_identitaet(kern).api().identitaet_lesen().heimathafen).is_equal(vorher.heimathafen())


func test_ac5_scan_gruendungsdaten_nur_in_erlaubten_ordnern() -> void:
	var erlaubt: Array[String] = ["res://src/systeme/identitaet", "res://src/host", "res://src/anzeige/identitaet"]
	var treffer: Array[String] = []
	_suchen("res://src", erlaubt, treffer)
	assert_array(treffer).is_empty()


func _suchen(pfad: String, erlaubt: Array[String], treffer: Array[String]) -> void:
	for datei: String in DirAccess.get_files_at(pfad):
		if not datei.ends_with(".gd"):
			continue
		var ok: bool = false
		for o: String in erlaubt:
			ok = ok or pfad.begins_with(o)
		if not ok and FileAccess.get_file_as_string(pfad.path_join(datei)).contains("IdentitaetGruendungsdaten"):
			treffer.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		_suchen(pfad.path_join(ordner), erlaubt, treffer)


func _identitaet(kern: Kern) -> Identitaet:
	for m: Fachsystem in kern.module_in_ordnung():
		if m is Identitaet:
			return m as Identitaet
	return null
