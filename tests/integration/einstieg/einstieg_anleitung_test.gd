## Prüft die Installationsanleitung über den Produktweg des Hosts (einstieg/008; GDD Einstieg Regel 3, AC-3):
## leerer Speicher im Tab (L3) zeigt die Anleitung mit drei Schritten und genau einem Knopf; iOS oder allgemeiner Text
## je nach Erkennung des Hosts; der Tipp öffnet das Gründungsblatt und nimmt die Anleitung weg. In der App gibt es sie nicht.
## Die Tab- und die App-Eigenschaft kommen nur vom Fake-Adapter (`ist_app`), iOS von der Quelle `Eingaben.ist_ios_quelle`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Baut die Hauptszene mit leerem Fake-Speicher; [param ios] `null` lässt die Quelle des Hosts unverändert.
func _aufbauen(app: bool, ios: Variant, texte_roh: String = "<standard>") -> Host:
	_adapter = FakeAdapter.new()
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
		if texte_roh != "<standard>":
			e.einstieg_texte_roh = texte_roh
		if ios != null:
			e.ist_ios_quelle = func() -> bool: return ios as bool
	add_child(host)
	return auto_free(host)


func test_tab_mit_ios_zeigt_die_anleitung_mit_ios_text_und_einem_knopf() -> void:
	var host: Host = _aufbauen(false, true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.ANLEITUNG)
	assert_object(e.anleitung).is_not_null()
	assert_str(e.anleitung.variante()).is_equal("ios")
	assert_array(e.anleitung.schritte()).is_equal(EinstiegTexte.laden().anleitung_schritte_ios)
	assert_int(e.anleitung.knoepfe().size()).is_equal(1)
	assert_bool(e.anleitung.is_inside_tree()).is_true()


func test_tab_ohne_ios_zeigt_den_allgemeinen_text() -> void:
	var host: Host = _aufbauen(false, false)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(e.anleitung.variante()).is_equal("allgemein")
	assert_array(e.anleitung.schritte()).is_equal(EinstiegTexte.laden().anleitung_schritte_allgemein)


func test_ohne_testquelle_gilt_ausserhalb_des_web_der_allgemeine_text() -> void:
	var host: Host = _aufbauen(false, null)
	assert_str(host.start_ergebnis().anleitung.variante()).is_equal("allgemein")


func test_tipp_oeffnet_das_gruendungsblatt_und_entfernt_die_anleitung() -> void:
	var host: Host = _aufbauen(false, true)
	var e: Host.Ergebnis = host.start_ergebnis()
	var anleitung: Anleitung = e.anleitung
	anleitung.knoepfe()[0].pressed.emit()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_str(String(e.einstieg.zustand())).is_equal("gruendung")
	await get_tree().process_frame
	assert_bool(is_instance_valid(anleitung)).is_false()


func test_in_der_app_gibt_es_keine_anleitung_sondern_das_gruendungsblatt() -> void:
	var host: Host = _aufbauen(true, true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_object(e.anleitung).is_null()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


# Die Dateien tragen die erwarteten Texte (Unit-Tests nutzen Fixtures, nur hier wird die Datei gelesen).
func test_textdatei_traegt_titel_satz_knopf_und_je_drei_schritte() -> void:
	var t: EinstiegTexte = EinstiegTexte.laden()
	assert_object(t).is_not_null()
	assert_str(t.anleitung_titel).is_equal("Als App installieren")
	assert_str(t.anleitung_sicherheit).is_equal("Dein Spielstand ist nur in der App dauerhaft sicher.")
	assert_str(t.anleitung_knopf).is_equal("Im Browser probieren")
	assert_array(t.anleitung_schritte_ios).has_size(3)
	assert_array(t.anleitung_schritte_allgemein).has_size(3)
	assert_bool(t.anleitung_schritte_ios == t.anleitung_schritte_allgemein).is_false()
	assert_object(AnleitungWerte.laden()).is_not_null()


# Fehlt ein Pflichtfeld der Texte, bricht der Start mit einem Fehler ab, und der Tab bleibt nicht still leer.
func test_texte_ohne_pflichtfeld_beenden_den_start_mit_fehler() -> void:
	var host: Host = _aufbauen(false, false, '{"hinweisband_ohne_speicher": "x"}')
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_ANLEITUNG))
	assert_str(e.fehler_grund).contains("einstieg_texte.json")
	assert_object(e.anleitung).is_null()
	assert_bool(e.laden_gestartet).is_false()


# Ein zweites `bildschirm_gewaehlt` hängt keine zweite Anleitung an.
func test_zweites_bildschirm_gewaehlt_haengt_keine_zweite_anleitung_an() -> void:
	var host: Host = _aufbauen(false, true)
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.bildschirm_gewaehlt.emit(Verteilung.waehlen(&"L3", false))
	var zahl: int = 0
	for kind: Node in host.get_children():
		if kind is Anleitung:
			zahl += 1
	assert_int(zahl).is_equal(1)
