## Prüft das Laden der Unicode-Tabellen der Namen im Host (identitaet/007; ADR-0011, ADR-0004 Klasse A):
## Der Produktweg liest `assets/data/text/unicode_namen.json`, gibt die Tabellen an Identität und bricht bei
## fehlenden oder ungültigen Tabellen mit einem Startfehler ab (kein Kern, kein Ersatzvorrat).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


# Baut die Hauptszene über den Produktweg; [param tabellen_roh] "<standard>" lässt den echten Text stehen.
func _aufbauen(tabellen_roh: String = "<standard>") -> Host:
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.new()
		if tabellen_roh != "<standard>":
			e.unicode_tabellen_roh = tabellen_roh
	add_child(host)
	return auto_free(host)


func _identitaet(host: Host) -> Identitaet:
	for system: Fachsystem in host.start_ergebnis().kern.module_in_ordnung():
		if system is Identitaet:
			return system as Identitaet
	fail("Identität fehlt im Kern")
	return null


# Produktweg: Der Start gelingt, der Host hält die Tabellen, und Identität misst zerlegte Namen nach NFC.
func test_produktweg_haelt_die_tabellen_und_identitaet_misst_nach_nfc() -> void:
	var host: Host = _aufbauen()

	var e: Host.Ergebnis = host.start_ergebnis()

	assert_str(String(e.fehler)).is_equal("")
	assert_object(e.unicode_tabellen).is_not_null()
	var zerlegt: String = ("a" + "\u0308").repeat(Identitaet.NAME_LAENGE_LADEN_MAX)
	assert_int(UnicodeNamen.laenge(zerlegt, e.unicode_tabellen)).is_equal(Identitaet.NAME_LAENGE_LADEN_MAX)
	var haus: Identitaet = _identitaet(host)
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new([zerlegt, "violett", 1]), Identitaet.VERSION)).is_true()


# Produktweg: 33 zerlegte Zeichen sind nach NFC 33 Codepunkte und scheitern beim Laden (Zustand bleibt).
func test_produktweg_lehnt_zerlegten_namen_mit_33_zeichen_nach_nfc_ab() -> void:
	var host: Host = _aufbauen()
	var haus: Identitaet = _identitaet(host)
	var zerlegt: String = ("a" + "\u0308").repeat(Identitaet.NAME_LAENGE_LADEN_MAX + 1)

	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new([zerlegt, "violett", 1]), Identitaet.VERSION)).is_false()
	assert_bool(haus.ist_angelegt()).is_false()


# Fehlt die Datei (leerer Text), ist es ein fehlender Pflichtdatei-Fehler wie bei den anderen Dateien.
func test_fehlende_datei_ist_datei_fehlt_und_nennt_den_pfad() -> void:
	var host: Host = _aufbauen("")

	var e: Host.Ergebnis = host.start_ergebnis()

	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_DATEI_FEHLT))
	assert_str(e.fehler_grund).contains(UnicodeNamen.PFAD_TABELLEN)
	assert_object(e.kern).is_null()
	assert_bool(e.laden_gestartet).is_false()


# Ungültiger Text: Startfehler der Klasse A mit den verletzten Schlüsseln im Grund; es entsteht kein Kern.
func test_ungueltige_tabellen_beenden_den_start_mit_fehler_und_nennen_den_grund() -> void:
	var host: Host = _aufbauen('{"unicode_version": 1}')

	var e: Host.Ergebnis = host.start_ergebnis()

	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_UNICODE_TABELLEN))
	assert_str(e.fehler_grund).contains("Unicode-Tabellen")
	assert_object(e.kern).is_null()
	assert_object(e.unicode_tabellen).is_null()
