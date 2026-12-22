## Prüft die Wahl des Adapters im Host (web-plattform/003, AC-4, Teil ohne Gerät).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func test_ohne_web_tag_ist_es_die_desktop_plattform() -> void:
	var p: PlattformPort = _host().plattform_fuer(func(_n: StringName) -> bool: return false, FakePlattformBruecke.new())
	assert_bool(p is DesktopPlattform).is_true()


func test_mit_web_tag_und_skript_ist_es_die_web_plattform() -> void:
	var p: PlattformPort = _host().plattform_fuer(func(n: StringName) -> bool: return n == &"web", FakePlattformBruecke.new())
	assert_bool(p is WebPlattform).is_true()


func test_mit_web_tag_ohne_skript_bleibt_es_desktop() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	b.verfuegbar_wert = false
	var p: PlattformPort = _host().plattform_fuer(func(_n: StringName) -> bool: return true, b)
	assert_bool(p is DesktopPlattform).is_true()


func test_ohne_bruecke_im_editor_bleibt_es_desktop() -> void:
	var p: PlattformPort = _host().plattform_fuer(func(_n: StringName) -> bool: return true)
	assert_bool(p is DesktopPlattform).is_true()


func test_dienst_im_editor_ist_desktop_und_stabil() -> void:
	var h: Host = _host()
	assert_bool(h.plattform() is DesktopPlattform).is_true()
	assert_bool(h.plattform() == h.plattform()).is_true()


func _web_eingaben(b: FakePlattformBruecke) -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(n: StringName) -> bool: return n == &"web"
	e.web_bruecke = b
	return e


func test_starten_ohne_port_im_web_tag_nimmt_die_web_plattform() -> void:
	var h: Host = _host()
	h.starten(_web_eingaben(FakePlattformBruecke.new()))
	assert_bool(h.plattform() is WebPlattform).is_true()


func test_vorab_gerufener_dienst_verwirft_die_fake_bruecke_nicht() -> void:
	var h: Host = _host()
	var vorab: PlattformPort = h.plattform()
	assert_bool(vorab is DesktopPlattform).is_true()
	h.starten(_web_eingaben(FakePlattformBruecke.new()))
	assert_bool(h.plattform() is WebPlattform).is_true()
	assert_bool(h.plattform() == h.plattform()).is_true()


## web-plattform/010: Die Grenze für „Datei wählen“ kommt aus den Host-Werten.
func test_starten_gibt_die_dateigrenze_aus_den_daten_weiter() -> void:
	var h: Host = _host()
	var e: Host.Eingaben = _web_eingaben(FakePlattformBruecke.new())
	e.host_werte_roh = FileAccess.get_file_as_string(HostWerte.PFAD)
	h.starten(e)
	assert_int((h.plattform() as WebPlattform).datei_max_bytes).is_equal(HostWerte.laden().datei_max_bytes)
	assert_int(HostWerte.laden().datei_max_bytes).is_greater(0)


func test_dateigrenze_ausserhalb_der_spanne_ist_ungueltig() -> void:
	var roh: String = FileAccess.get_file_as_string(HostWerte.PFAD)
	var ab: int = roh.find("\"datei_max_bytes\": \"") + 20
	for wert: String in ["65535", "67108865", "x"]:
		assert_object(HostWerte.aus_text(roh.substr(0, ab) + wert + roh.substr(roh.find("\"", ab)))).is_null()
