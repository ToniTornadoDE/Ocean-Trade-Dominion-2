## Prüft `EngpassApi.kais_setzen_zuwachs` (Teil der Teilprüfung von `kai_kaufen`; GDD Regel 6, Matrixzeile
## `investitionen>engpass`): wirkungsfrei der Zuwachs `zahl − aktuell` mit Vorzeichen. Ohne Dateizugriff.
extends GdUnitTestSuite

const BESITZER: int = 1
const ANDERER: int = 2


# Hafen 5 mit 2 Kais, Hafen 1 bis 4 mit 1 Kai; `start_kais` als Text (ADR-0004 §2).
func _welt() -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": "2" if id == 5 else "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	return WeltLeser.aus_abschnitt(daten)


func _haus() -> Engpass:
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, _welt())
	haus.kais_max_setzen(4)
	return haus


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# Normalfall: Zuwachs ist Ziel minus aktuelle Zahl; Start 2 Kais an Hafen 5.
func test_zuwachs_ist_ziel_minus_aktuell() -> void:
	var api: EngpassApi = _haus().api()
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 3)).is_equal(1)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 4)).is_equal(2)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 1, 3)).is_equal(2)


# Grenze: Ziel gleich aktuell gibt 0, auch beim Start (kein Eintrag).
func test_gleiche_zahl_gibt_null() -> void:
	var api: EngpassApi = _haus().api()
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 2)).is_equal(0)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 1, 1)).is_equal(0)


# Ziel unter aktuell: negativer Zuwachs mit Vorzeichen (Investitionen lehnt ihn als `kein_rueckbau` ab).
func test_kleineres_ziel_gibt_negativen_zuwachs() -> void:
	var api: EngpassApi = _haus().api()
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 1)).is_equal(-1)
	api.kais_setzen(BESITZER, 5, 4)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 1)).is_equal(-3)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 4)).is_equal(0)


# Der Zuwachs folgt der gesetzten Zahl des Besitzers, nicht der eines anderen.
func test_zuwachs_gilt_je_besitzer() -> void:
	var haus: Engpass = _haus()
	var api: EngpassApi = haus.api()
	api.kais_setzen(BESITZER, 5, 4)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 4)).is_equal(0)
	assert_int(api.kais_setzen_zuwachs(ANDERER, 5, 4)).is_equal(2)


# Zurück auf `start_kais` gesetzt (Abweichung gelöscht): der Zuwachs rechnet wieder gegen den Start.
func test_nach_zuruecksetzen_auf_start_gilt_start() -> void:
	var api: EngpassApi = _haus().api()
	api.kais_setzen(BESITZER, 5, 4)
	api.kais_setzen(BESITZER, 5, 2)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 3)).is_equal(1)


# Unbekannter Hafen und ungültiger Besitzer haben 0 Kais: der Zuwachs ist die Zahl selbst. Keine Ablehnung, kein Fehler.
func test_unbekannter_hafen_und_ungueltiger_besitzer_haben_null_kais() -> void:
	var haus: Engpass = _haus()
	var api: EngpassApi = haus.api()
	assert_int(api.kais_setzen_zuwachs(BESITZER, 99, 3)).is_equal(3)
	assert_int(api.kais_setzen_zuwachs(0, 5, 3)).is_equal(3)
	assert_int(api.kais_setzen_zuwachs(256, 5, 3)).is_equal(3)
	assert_int(api.kais_setzen_zuwachs(-1, 5, 3)).is_equal(3)


# Die Zahl wird nicht geprüft (das tut `kais_setzen_pruefen`): 0, negative und Zahlen über kais_max rechnen nur.
func test_zahl_wird_nicht_geprueft() -> void:
	var api: EngpassApi = _haus().api()
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 0)).is_equal(-2)
	assert_int(api.kais_setzen_zuwachs(BESITZER, 5, 9)).is_equal(7)
	assert_bool(api.kais_setzen_pruefen(BESITZER, 5, 9).angenommen).is_false()


# Wirkungsfrei: weder Zustand noch Fehlerzähler ändern sich, auch bei unbekanntem Hafen oder Besitzer.
func test_wirkungsfrei() -> void:
	var haus: Engpass = _haus()
	var api: EngpassApi = haus.api()
	var vorher: Array = _stand(haus)
	api.kais_setzen_zuwachs(BESITZER, 5, 4)
	api.kais_setzen_zuwachs(BESITZER, 99, 4)
	api.kais_setzen_zuwachs(0, 5, 4)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(haus.kais_von(BESITZER, 5)).is_equal(2)
