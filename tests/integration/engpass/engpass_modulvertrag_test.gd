## Prüft die Modulhülle von Engpass am echten Kern (Engpass Story 003, ADR-0005 §1, §4, §8;
## GDD AC-28 Teil Registrierung).
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/engpass"
## Konkrete Fachsystem-Klassen anderer Systeme; im Quelltext von Engpass verboten (ADR-0005 §8).
const FREMDE_KLASSEN: Array[String] = ["Liniennetz", "SchiffeSystem", "Fracht", "Wirtschaft",
		"Investitionen", "Identitaet", "Ki", "Ereignisse"]


## Double der [SchiffeApi]: nimmt nur Rückrufe auf.
class SchiffeDouble extends SchiffeApi:
	func kai_zugewiesen(_schiff: int) -> void:
		return

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Engpass


func _haus() -> Engpass:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(14400, 600, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_true()
	return Engpass.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


func _bauen(haus: Engpass, starten: bool = true, doppelt: bool = false) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = haus
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	var vorgaben: Dictionary = {&"engpass": haus, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	if doppelt:
		a.kern.modul_registrieren(_haus())
	if starten:
		assert_bool(a.kern.starten()).is_true()
	return a


func _dateien(ordner: String) -> Array[String]:
	var r: Array[String] = []
	for f: String in DirAccess.get_files_at(ordner):
		if f.ends_with(".gd"):
			r.append(ordner + "/" + f)
	for d: String in DirAccess.get_directories_at(ordner):
		r.append_array(_dateien(ordner + "/" + d))
	return r


# AC-28 (Teil Registrierung)
func test_ac28_kommandoarten_genau_grundsatz_setzen() -> void:
	var haus: Engpass = _haus()
	assert_array(haus.kommandoarten()).is_equal([&"grundsatz_setzen"])
	assert_bool(haus.kommandoarten().has(&"kais_setzen")).is_false()


func test_ac28_kein_kommando_nimmt_ein_schiff() -> void:
	var felder: Array[String] = []
	for p: Dictionary in Kommando.new().get_property_list():
		felder.append(str(p["name"]))
	assert_bool(felder.has("schiff")).is_false()
	assert_array(_haus().kommandoarten()).has_size(1)


func test_fremde_art_abgelehnt_ohne_fehler() -> void:
	var a: Aufbau = _bauen(_haus())
	var k: Kommando = Kommando.new()
	k.art = &"irgendwas"
	assert_bool(a.haus.kommando_pruefen(k).angenommen).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(0)


func test_anwenden_ohne_pruefkette_ist_fehlaufruf_in_e() -> void:
	var a: Aufbau = _bauen(_haus())
	a.haus.kommando_anwenden(Kommando.new())
	assert_int(a.kern.fehler_wert()).is_equal(1)


# Ereignisarten
func test_ereignisarten_leer() -> void:
	assert_array(_bauen(_haus()).haus.ereignisarten()).is_empty()


# Anmeldung
func test_start_gelingt_an_stelle_engpass() -> void:
	var a: Aufbau = _bauen(_haus())
	assert_str(a.kern.startfehler()).is_empty()
	assert_str(String(a.haus.schluessel())).is_equal("engpass")
	assert_int(a.haus.version()).is_equal(1)
	assert_int(Kern.SYSTEMORDNUNG.find(&"engpass")).is_equal(3)
	assert_bool(a.kern.module_in_ordnung()[3] == a.haus).is_true()


func test_start_scheitert_bei_zweitem_modul_engpass() -> void:
	var a: Aufbau = _bauen(_haus(), false, true)
	assert_bool(a.kern.starten()).is_false()


func test_start_scheitert_bei_fehlendem_modul() -> void:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({a.sz.termine.schluessel(): a.sz.termine}):
		if system.schluessel() != &"engpass":
			a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_false()


func test_schiffe_api_kommt_im_hook_nicht_im_konstruktor() -> void:
	var haus: Engpass = _haus()
	assert_bool(haus.schiffe_verdrahtet()).is_false()
	assert_bool(_bauen(haus).haus.schiffe_verdrahtet()).is_true()


func test_kopie_ist_unverdrahtet() -> void:
	var kopie: Engpass = _haus().kopieren() as Engpass
	assert_bool(kopie.schiffe_verdrahtet()).is_false()


# EngpassApi
func test_api_ist_abstrakt_mit_festen_signaturen() -> void:
	var skript: GDScript = load("res://src/systeme/engpass/api/engpass_api.gd") as GDScript
	assert_bool(skript.is_abstract()).is_true()
	var erwartet: Dictionary = {"kai_anfragen": 2, "kai_freigeben": 2, "kai_verlassen": 2,
			"kais_setzen_pruefen": 3, "kais_setzen": 3, "lade_regeln": 2}
	var gefunden: Dictionary = {}
	for m: Dictionary in skript.get_script_method_list():
		var name: String = str(m["name"])
		if erwartet.has(name):
			gefunden[name] = (m["args"] as Array).size()
	assert_dict(gefunden).is_equal(erwartet)
	assert_bool(_haus().api() is EngpassApi).is_true()


func test_lade_regeln_hat_drei_felder_und_ruempfe_melden_keinen_fehler() -> void:
	var a: Aufbau = _bauen(_haus())
	var r: LadeRegeln = a.haus.api().lade_regeln(1, 2)
	assert_int(r.wahl).is_equal(LadeRegeln.Wahl.AELTESTE)
	assert_int(r.hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	assert_int(r.umstieg_grenze_teu).is_equal(600)
	# `lade_regeln` meldet keinen Fehler. Auf leerem Zustand sind `kai_freigeben` und `kai_verlassen`
	# seit Engpass Story 010 Fehlaufrufe: je einer in E, und die Rümpfe laufen bis zur Meldung durch.
	assert_int(a.kern.fehler_wert()).is_equal(0)
	a.haus.api().kai_freigeben(1, 2)
	a.haus.api().kai_verlassen(1, 2)
	assert_int(a.kern.fehler_wert()).is_equal(2)


func test_scan_keine_konkrete_klasse_eines_anderen_fachsystems() -> void:
	var muster: Array[RegEx] = []
	for klasse: String in FREMDE_KLASSEN:
		muster.append(RegEx.create_from_string("\\b" + klasse + "\\b"))
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.size() >= 5).is_true()
	var treffer: Array[String] = []
	for datei: String in dateien:
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			var code: String = zeile.split("#")[0]
			for re: RegEx in muster:
				if re.search(code) != null:
					treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()
