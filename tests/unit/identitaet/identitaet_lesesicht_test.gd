## Prüft die Lesesicht der Reederei-Identität mit `hausfarbe_hex` und den Heimathafen-Text (Story 004;
## GDD Regel 10, Edge Cases „Schlüssel unbekannt“, „Hafen entfernt“, „Lesesicht vor der Anlage“, AC-9, AC-10, AC-12;
## ADR-0004 §4 Ausnahme Hausfarben, ADR-0005 §3 und §7).
extends GdUnitTestSuite

const MINZE: String = "#40D0B0"
const HAUSFARBEN_JSON: String = '{"hausfarben": {"violett": "#B884F0", "minze": "#40D0B0"}}'


func _regeldaten(hafen: int = 1) -> IdentitaetRegeldaten:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(hafen, haefen,
			[&"minze", &"violett"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _tabellen() -> UnicodeTabellen:
	return UnicodeFixture.tabellen()


func _leser(roh: String = HAUSFARBEN_JSON) -> HausfarbenLeser:
	var protokoll: Array[Verstoss] = []
	return HausfarbenLeser.aus_text(roh, protokoll)


func _haus(welt: WeltLeser = null, leser: HausfarbenLeser = null) -> Identitaet:
	var w: WeltLeser = welt if welt != null else WeltLeser.aus_abschnitt(WeltMini.daten())
	return Identitaet.new(_regeldaten(), w, _tabellen(), leser)


func _angelegt(welt: WeltLeser = null, leser: HausfarbenLeser = null, farbe: StringName = &"violett") -> Identitaet:
	var haus: Identitaet = _haus(welt, leser)
	var g: Gruendung = Gruendung.new()
	g.name = "Nordlicht"
	g.hausfarbe = farbe
	haus.startzustand_anlegen(g, LesesichtRegister.new())
	return haus


func _werte(haus: Identitaet) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(schreiber)
	return schreiber.werte()


func _welt_ohne_hafen_1() -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = daten["haefen"] as Array
	haefen.remove_at(0)
	return WeltLeser.aus_abschnitt(daten)


# AC-1: alle Felder der Regel 10; ein Schreibversuch ändert den Zustand nicht.
func test_ac1_felder_mit_violett() -> void:
	var haus: Identitaet = _angelegt(null, _leser())
	var vorher: Array = _werte(haus)
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_str(sicht.name).is_equal("Nordlicht")
	assert_str(String(sicht.hausfarbe_schluessel)).is_equal("violett")
	assert_str(sicht.hausfarbe_hex).is_equal("#B884F0")
	assert_int(sicht.heimathafen).is_equal(1)
	assert_int(sicht.heimatregion).is_equal(1)
	sicht.name = "Anders"
	sicht.hausfarbe_hex = "#000000"
	sicht.hausfarbe_schluessel = &"gold"
	sicht.heimathafen = 9
	assert_array(_werte(haus)).is_equal(vorher)
	assert_str(haus.api().identitaet_lesen().hausfarbe_hex).is_equal("#B884F0")


# AC-1: der Hex-Wert gehört nicht in den Abschnitt (ADR-0004 §4).
func test_ac1_hex_steht_nicht_im_abschnitt() -> void:
	var haus: Identitaet = _angelegt(null, _leser())
	assert_array(_werte(haus)).is_equal(["Nordlicht", "violett", 1])


# AC-2: unbekannter Schlüssel ergibt Minze; der Zustand behält „gold“, die Werte bleiben gleich.
func test_ac2_unbekannter_schluessel_ergibt_minze() -> void:
	var quelle: Identitaet = _angelegt(null, _leser())
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	quelle.abschnitt_schreiben(schreiber)
	var werte: Array = schreiber.werte()
	werte[1] = "gold"
	var ziel: Identitaet = _haus(null, _leser())
	var vorher: Array = ["Nordlicht", "gold", 1]
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()
	var sicht: IdentitaetLesesicht = ziel.api().identitaet_lesen()
	assert_str(sicht.hausfarbe_hex).is_equal(MINZE)
	assert_str(String(sicht.hausfarbe_schluessel)).is_equal("gold")
	assert_array(_werte(ziel)).is_equal(vorher)


# AC-2: ohne hausfarben.json (leerer Leser) und ohne Leser gilt Minze; der Zustand bleibt.
func test_ac2_ohne_datei_und_ohne_leser_ergibt_minze() -> void:
	var leere: Array[HausfarbenLeser] = [_leser(""), null]
	for leser: HausfarbenLeser in leere:
		var haus: Identitaet = _angelegt(null, leser)
		var vorher: Array = _werte(haus)
		assert_str(haus.api().identitaet_lesen().hausfarbe_hex).is_equal(MINZE)
		assert_array(_werte(haus)).is_equal(vorher)


# AC-2: ein ungültiger Eintrag der Datei wird verworfen, es gilt Minze.
func test_ac2_ungueltiger_eintrag_ergibt_minze() -> void:
	var leser: HausfarbenLeser = _leser('{"hausfarben": {"violett": "lila"}}')
	assert_str(_angelegt(null, leser).api().identitaet_lesen().hausfarbe_hex).is_equal(MINZE)


# Edge Case „Lesesicht vor der Anlage“: Name leer, Hex Minze, Hafen und Region 0.
func test_vor_der_anlage_ist_die_sicht_leer_mit_minze() -> void:
	var sicht: IdentitaetLesesicht = _haus(null, _leser()).api().identitaet_lesen()
	assert_str(sicht.name).is_equal("")
	assert_str(sicht.hausfarbe_hex).is_equal(MINZE)
	assert_int(sicht.heimathafen).is_equal(0)
	assert_int(sicht.heimatregion).is_equal(0)


# AC-3: ohne Hafen 1 in den Weltdaten ist die Region 0, der Hafen im Zustand bleibt 1.
func test_ac3_hafen_entfernt() -> void:
	var haus: Identitaet = _angelegt(_welt_ohne_hafen_1(), _leser())
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_int(sicht.heimatregion).is_equal(0)
	assert_int(sicht.heimathafen).is_equal(1)
	assert_int(haus.heimathafen).is_equal(1)
	assert_str(IdentitaetHeimathafen.text(sicht.heimathafen, _welt_ohne_hafen_1(), {})).is_equal("—")


# AC-3: mit Hafen 1 liefert der Name über den name_key den Text.
func test_ac3_text_ueber_name_key() -> void:
	var welt: WeltLeser = WeltLeser.aus_abschnitt(WeltMini.daten())
	var texte: Dictionary = {"hafen.mini_1": "Hamburg"}
	assert_str(IdentitaetHeimathafen.text(1, welt, texte)).is_equal("Hamburg")
	assert_str(String(welt.text_schluessel(WeltLeser.ART_HAFEN, 1))).is_equal("hafen.mini_1")


# AC-3: Randfälle des Textes: Hafen 0, unbekannter Hafen, fehlender Text.
func test_ac3_text_randfaelle() -> void:
	var welt: WeltLeser = WeltLeser.aus_abschnitt(WeltMini.daten())
	assert_str(IdentitaetHeimathafen.text(0, welt, {"hafen.mini_1": "Hamburg"})).is_equal("—")
	assert_str(IdentitaetHeimathafen.text(99, welt, {})).is_equal("—")
	assert_str(IdentitaetHeimathafen.text(1, welt, {})).is_equal("—")
	assert_str(String(welt.text_schluessel(WeltLeser.ART_HAFEN, 99))).is_equal("")


# AC-4: die Kopie teilt die Referenz des Lesers und liest dieselbe Farbe.
func test_ac4_kopie_teilt_den_leser() -> void:
	var leser: HausfarbenLeser = _leser()
	var haus: Identitaet = _angelegt(null, leser)
	var kopie: Identitaet = haus.kopieren() as Identitaet
	assert_object(kopie.hausfarben_leser()).is_same(leser)
	assert_str(kopie.api().identitaet_lesen().hausfarbe_hex).is_equal("#B884F0")


# AC-4: der Leser kommt über den Konstruktor; ohne ihn hält die Hülle keinen.
func test_ac4_konstruktor_nimmt_den_leser() -> void:
	var leser: HausfarbenLeser = _leser()
	assert_object(_haus(null, leser).hausfarben_leser()).is_same(leser)
	assert_object(_haus().hausfarben_leser()).is_null()


# Hafen fehlt in den Weltdaten, die Tabelle kennt den Schlüssel trotzdem: „—“.
func test_text_hafen_fehlt_tabelle_hat_den_schluessel() -> void:
	var texte: Dictionary = {"hafen.mini_1": "Hamburg"}
	assert_str(IdentitaetHeimathafen.text(1, _welt_ohne_hafen_1(), texte)).is_equal("—")


func test_register_hook_liefert_die_lesesicht_als_kopie() -> void:
	var haus: Identitaet = _angelegt()
	var a: IdentitaetLesesicht = haus.lesesicht(LesesichtRegister.new()) as IdentitaetLesesicht
	assert_object(a).is_not_null()
	assert_str(a.name).is_equal("Nordlicht")
	assert_int(a.heimathafen).is_equal(haus.api().identitaet_lesen().heimathafen)
	a.name = "geändert"
	assert_str((haus.lesesicht(LesesichtRegister.new()) as IdentitaetLesesicht).name).is_equal("Nordlicht")
