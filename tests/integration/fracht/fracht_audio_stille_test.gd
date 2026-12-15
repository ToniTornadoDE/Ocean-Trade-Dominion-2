## Fracht Story 028, AC-54: Fracht und Nachfrage spielt keinen Ton (GDD Visual/Audio Requirements "Audio";
## TR-fracht-007). Verlauf über 2 Spieltage mit Entstehung, Laden, Umladen und Ablieferung, Netz `WP`, echte Systeme
## Schiffe, Engpass und Fracht; der Audio-Bus ist ein [AudioBusProtokoll] im Angebot des Verlaufs.
extends GdUnitTestSuite

const T: int = FrachtSchiffeAufbau.T
const TAGE: int = 86400

# Ereignisphasen einmal laden und für alle Tests behalten.
var _phasen: Dictionary = {}


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phasen = befund.regeln.ereignisphasen()


# Findet in allen Skripten unter [param pfad] das Wort [param wort] (ohne Beachtung der Schreibweise).
func _treffer(pfad: String, wort: String) -> Array[String]:
	var r: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			var text: String = FileAccess.get_file_as_string(pfad.path_join(datei))
			if text.to_lower().contains(wort):
				r.append(datei)
	for unter: String in DirAccess.get_directories_at(pfad):
		r.append_array(_treffer(pfad.path_join(unter), wort))
	return r


# AC-54: Der Bus liegt im Angebot, Fracht fragt ihn nie an; nach 2 Spieltagen ist das Protokoll leer, obwohl Entstehung,
# Laden, Umladen und Ablieferung stattgefunden haben. Die Erhaltungssumme wächst nur bei Entstehung.
func test_ac54_fracht_spielt_in_zwei_spieltagen_keinen_ton() -> void:
	var a: FrachtSchiffeAufbau = FrachtSchiffeAufbau.bauen_wp(_phasen)
	var bus: AudioBusProtokoll = AudioBusProtokoll.new()
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.basis.engpass.api(),
		ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): a.wirtschaft,
		ApiRegister.angebot_schluessel(&"audio", &"AudioBus"): bus,
	}
	var register: ApiRegister = ApiRegister.new(&"fracht", angebot)
	a.basis.fracht.apis_verdrahten(register)
	assert_str(register.fehler()).is_equal("")
	assert_bool(ApiRegister.ist_in_matrix(&"audio", &"AudioBus")).is_false()
	# Umladen: 40 TEU von Hafen 2 nach 5 über L und M; dazu entsteht neue Ladung.
	a.basis.fracht.zustand().ladung_anlegen(2, 5, 40, 0, 2, T - 100)
	a.schiff_zuteilen_wp(FrachtSchiffeAufbau.schiff_quelle(1), 1, 2, FrachtSchiffeAufbau.WP_L, 1)
	a.schiff_zuteilen_wp(FrachtSchiffeAufbau.schiff_quelle(2), 1, 3, FrachtSchiffeAufbau.WP_M, 1)
	var stand: Dictionary = {"summe": a.teu_summe(), "rueckgang": 0, "entsteht": 0, "sprung_ohne_entstehung": 0}
	var pruefen: Callable = func(e: Ereignis) -> void:
		var jetzt: int = a.teu_summe()
		var vorher: int = stand["summe"] as int
		if jetzt < vorher:
			stand["rueckgang"] = (stand["rueckgang"] as int) + 1
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			stand["entsteht"] = (stand["entsteht"] as int) + 1
		elif jetzt != vorher:
			stand["sprung_ohne_entstehung"] = (stand["sprung_ohne_entstehung"] as int) + 1
		stand["summe"] = jetzt
	var schritte: int = a.laufen_mit_fracht(T + 2 * TAGE, pruefen)
	assert_int(schritte).is_greater(20)
	assert_int(stand["entsteht"] as int).is_greater(0)
	assert_int(stand["rueckgang"] as int).is_equal(0)
	assert_int(stand["sprung_ohne_entstehung"] as int).is_equal(0)
	assert_int(a.huelle.anzahl(&"ladung_holen")).is_greater(0)
	assert_int(a.huelle.anzahl(&"ladung_abgeben")).is_greater(0)
	assert_int(a.wirtschaft.abgeliefert.size()).is_greater(0)
	assert_int(bus.toene.size()).is_equal(0)
	assert_str(register.fehler()).is_equal("")
	# Fracht trägt keine Audio-Abhängigkeit im Quelltext.
	assert_array(_treffer("res://src/systeme/fracht", "audio")).is_empty()
	assert_int(a.basis.fehler_e.wert + a.basis.fehler_s.wert).is_equal(0)
