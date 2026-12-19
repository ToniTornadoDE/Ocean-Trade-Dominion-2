## Story spielstand/041: Kodieren eines Platzes in Scheiben (ADR-0002 §10, TR-spielstand-015).
## Beweis: derselbe Block wie beim Kodieren in einem Zug (byteweise gleich `platz_st.bin` und mit echten Systemen),
## keine Scheibe über `c_max_us` (gemessen in der virtuellen Zeit der [FakeScheibe], deterministisch), die Quellen sind
## am Ereignisrand tief kopiert. Die Wanduhr dient nie als Urteil.
extends GdUnitTestSuite

const KLASSE_B: String = "res://assets/data/regeldaten/kern_klasse_b.json"
## Virtuelle Mikrosekunden je Messung der [FakeScheibe]; eine Arbeitseinheit kostet eine Messung.
const JE_MESSUNG_US: int = 100
const FRIST_MS: int = 5000


# Der Wert `c_max_us` kommt aus den Daten (Klasse B), nicht aus dem Test.
func _c_max_us() -> int:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KLASSE_B)) as Dictionary
	return int((daten["klasse_b"] as Dictionary)["c_max_us"])


func _scheibe() -> FakeScheibe:
	return FakeScheibe.new(_c_max_us(), JE_MESSUNG_US)


## Kodiert in Scheiben bis zum Ende; liefert den Kodierer.
func _in_scheiben(kopf: PlatzFormat.Kopf, abschnitte: Dictionary, uhr: UhrPort, scheibe: ScheibenPort) -> PlatzKodierer:
	var k: PlatzKodierer = PlatzKodierer.new(kopf, abschnitte, uhr, _c_max_us())
	var grenze: int = 0
	while not k.fertig() and grenze < 1_000_000:
		k.schritt(scheibe, _c_max_us())
		grenze += 1
	return k


func _echter_platz() -> Dictionary:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	a.live(86400, 3600)
	var abschnitte: Dictionary = {}
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		abschnitte[String(s.schluessel)] = PlatzFormat.Abschnitt.new(s.version, s.werte())
	return abschnitte


func test_scheiben_liefern_den_block_von_st_byteweise_gleich_der_goldenen_datei() -> void:
	var k: PlatzKodierer = _in_scheiben(StFixture.kopf(), StFixture.abschnitte(false), StFixture.uhr(), _scheibe())

	assert_bool(k.ergebnis().ok).is_true()
	assert_array(k.ergebnis().bytes).is_equal(FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD))
	assert_array(k.ergebnis().bytes).is_equal(StFixture.bauen().bytes)


func test_scheiben_liefern_mit_echten_systemen_denselben_block_wie_in_einem_zug() -> void:
	var abschnitte: Dictionary = _echter_platz()
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var zug: PlatzFormat.Ergebnis = PlatzFormat.bauen(kopf, abschnitte, StFixture.uhr())

	var k: PlatzKodierer = _in_scheiben(kopf, abschnitte, StFixture.uhr(), _scheibe())

	assert_bool(zug.ok).is_true()
	assert_int(zug.bytes.size()).is_greater(10000)
	assert_bool(k.ergebnis().ok).is_true()
	assert_array(k.ergebnis().bytes).is_equal(zug.bytes)
	assert_int(DatenPruefsumme.fuer_platz(k.ergebnis().bytes)).is_equal(k.ergebnis().bytes.decode_s64(PlatzFormat.OFFSET_PRUEFSUMME))


func test_keine_scheibe_ueberschreitet_c_max_us_und_der_lauf_braucht_mehrere_scheiben() -> void:
	var k: PlatzKodierer = _in_scheiben(StFixture.kopf(), _echter_platz(), StFixture.uhr(), _scheibe())

	assert_int(k.scheiben_zahl()).is_greater(1)
	assert_int(k.groesste_scheibe_us()).is_less_equal(_c_max_us())
	assert_int(k.einheiten_zahl()).is_greater(k.scheiben_zahl())


func test_der_scheibenlauf_ist_deterministisch() -> void:
	var abschnitte: Dictionary = _echter_platz()
	var a: PlatzKodierer = _in_scheiben(StFixture.kopf(), abschnitte, StFixture.uhr(), _scheibe())
	var b: PlatzKodierer = _in_scheiben(StFixture.kopf(), abschnitte, StFixture.uhr(), _scheibe())

	assert_int(a.scheiben_zahl()).is_equal(b.scheiben_zahl())
	assert_int(a.einheiten_zahl()).is_equal(b.einheiten_zahl())
	assert_array(a.ergebnis().bytes).is_equal(b.ergebnis().bytes)


func test_die_quellen_sind_am_rand_tief_kopiert() -> void:
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	var soll: PackedByteArray = StFixture.bauen().bytes
	var k: PlatzKodierer = PlatzKodierer.new(StFixture.kopf(), abschnitte, StFixture.uhr(), _c_max_us())
	var scheibe: FakeScheibe = _scheibe()

	k.schritt(scheibe, 500)
	((abschnitte["log"] as PlatzFormat.Abschnitt).inhalt as Array).append({"art": "spaet"})
	(((abschnitte["alpha"] as PlatzFormat.Abschnitt).inhalt as Dictionary))["stand"] = 99
	(abschnitte["beta"] as PlatzFormat.Abschnitt).inhalt = {}
	while not k.fertig():
		k.schritt(scheibe, _c_max_us())

	assert_array(k.ergebnis().bytes).is_equal(soll)


func test_ein_fehler_nennt_denselben_abschnitt_und_pfad_wie_der_zug() -> void:
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	(abschnitte["beta"] as PlatzFormat.Abschnitt).inhalt = {"a": [1, 2.5]}
	var zug: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())

	var k: PlatzKodierer = _in_scheiben(StFixture.kopf(), abschnitte, StFixture.uhr(), _scheibe())

	assert_bool(zug.ok).is_false()
	assert_bool(k.ergebnis().ok).is_false()
	assert_str(k.ergebnis().fehler_abschnitt).is_equal(zug.fehler_abschnitt)
	assert_str(k.ergebnis().fehler_pfad).is_equal(zug.fehler_pfad)
	assert_str(k.ergebnis().fehler_text).is_equal(zug.fehler_text)


func test_verschachtelte_werte_ergeben_dieselben_bytes_wie_der_wertbaum_kodierer() -> void:
	var inhalt: Dictionary = {
		"liste": [1, "zwei", PackedByteArray([3, 4]), [5, [6, {}]], {7: [8], -9: "x", 0: []}],
		"leer": [],
		"text": "äöü",
		"ganz": 4611686018427387905,
		"tabelle": {&"b": 1, "a": {"z": [], "y": [[]]}},
	}
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var abschnitte: Dictionary = {"x": PlatzFormat.Abschnitt.new(3, inhalt)}

	var k: PlatzKodierer = _in_scheiben(kopf, abschnitte, StFixture.uhr(), _scheibe())

	assert_array(k.ergebnis().bytes).is_equal(PlatzFormat.bauen(kopf, abschnitte, StFixture.uhr()).bytes)


# --- PlatzSchreiber ---

func _schreiber(adapter: FakeAdapter) -> PlatzSchreiber:
	return Spielstand.new().platz_schreiber_bauen(adapter, StFixture.uhr(), FRIST_MS, 3,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)


func _kopf() -> PlatzKopf:
	var k: PlatzKopf = PlatzKopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.spielzeit_s = 1200
	return k


func test_der_schreiber_sendet_nach_den_scheiben_denselben_block_und_bestaetigt() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var schreiber: PlatzSchreiber = _schreiber(adapter)
	var ergebnisse: Array[StringName] = []
	schreiber.geschrieben.connect(func(_id: int, e: StringName) -> void: ergebnisse.append(e))
	var zug: PlatzSchreiber = _schreiber(FakeAdapter.new())
	var id_zug: int = zug.schreiben(StFixture.abschnitte(false), _kopf())

	var id: int = schreiber.schreiben_in_scheiben(StFixture.abschnitte(false), _kopf(), _c_max_us())

	assert_int(id).is_greater(0)
	assert_int(id_zug).is_greater(0)
	assert_bool(schreiber.schreibt()).is_true()
	assert_bool(schreiber.kodiert()).is_true()
	assert_array(adapter.protokoll()).is_empty()
	assert_int(schreiber.schreiben_in_scheiben(StFixture.abschnitte(false), _kopf(), _c_max_us())).is_equal(-1)
	assert_int(schreiber.schreiben(StFixture.abschnitte(false), _kopf())).is_equal(-1)
	var scheibe: FakeScheibe = _scheibe()
	var n: int = 0
	while schreiber.kodiert() and n < 100000:
		schreiber.scheibe(scheibe, _c_max_us())
		n += 1
	assert_int(n).is_greater(1)
	assert_array(ergebnisse).is_equal([&"ok"])
	assert_bool(schreiber.schreibt()).is_false()
	assert_bool(schreiber.nicht_gesichert()).is_false()
	assert_array(adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())).is_equal(
			(_platz_bytes_zug(StFixture.abschnitte(false))))


# Der Block des Einzugs mit derselben Kopfbelegung, wie der Schreiber ihn baut.
func _platz_bytes_zug(abschnitte: Dictionary) -> PackedByteArray:
	var adapter: FakeAdapter = FakeAdapter.new()
	_schreiber(adapter).schreiben(abschnitte, _kopf())
	return adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())


func test_ein_kodierfehler_endet_als_gescheitert_und_nicht_gesichert() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var schreiber: PlatzSchreiber = _schreiber(adapter)
	var ergebnisse: Array[StringName] = []
	schreiber.geschrieben.connect(func(_id: int, e: StringName) -> void: ergebnisse.append(e))
	var abschnitte: Dictionary = {"x": PlatzFormat.Abschnitt.new(1, {"a": 1.5})}

	schreiber.schreiben_in_scheiben(abschnitte, _kopf(), _c_max_us())
	var scheibe: FakeScheibe = _scheibe()
	var n: int = 0
	while schreiber.kodiert() and n < 1000:
		schreiber.scheibe(scheibe, _c_max_us())
		n += 1

	assert_array(ergebnisse).is_equal([&"gescheitert"])
	assert_bool(schreiber.schreibt()).is_false()
	assert_bool(schreiber.nicht_gesichert()).is_true()
	assert_array(adapter.protokoll()).is_empty()


func test_die_frist_gilt_auch_waehrend_des_kodierens() -> void:
	var schreiber: PlatzSchreiber = _schreiber(FakeAdapter.new())
	schreiber.sichtbare_zeit_setzen(0)
	schreiber.schreiben_in_scheiben(StFixture.abschnitte(false), _kopf(), _c_max_us())

	schreiber.sichtbare_zeit_setzen(FRIST_MS)

	assert_bool(schreiber.nicht_gesichert()).is_true()


# --- Review-Nachbesserung: Budget, Einheiten, Fehlerfälle, Kopie ---

func _kodieren_mit(abschnitte: Dictionary, budget_us: int) -> PlatzKodierer:
	var k: PlatzKodierer = PlatzKodierer.new(StFixture.kopf(), abschnitte, StFixture.uhr(), _c_max_us())
	var scheibe: FakeScheibe = _scheibe()
	var grenze: int = 0
	while not k.fertig() and grenze < 2_000_000:
		k.schritt(scheibe, budget_us)
		grenze += 1
	return k


func _gleich_wie_zug(abschnitte: Dictionary) -> PlatzKodierer:
	var zug: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	var k: PlatzKodierer = _kodieren_mit(abschnitte, _c_max_us())
	assert_bool(k.ergebnis().ok).is_equal(zug.ok)
	assert_array(k.ergebnis().bytes).is_equal(zug.bytes)
	assert_str(k.ergebnis().fehler_abschnitt).is_equal(zug.fehler_abschnitt)
	assert_str(k.ergebnis().fehler_pfad).is_equal(zug.fehler_pfad)
	assert_str(k.ergebnis().fehler_text).is_equal(zug.fehler_text)
	return k


func test_das_budget_wird_auf_c_max_us_gedeckelt() -> void:
	var k: PlatzKodierer = _kodieren_mit(_echter_platz(), 1_000_000)

	assert_bool(k.ergebnis().ok).is_true()
	assert_int(k.groesste_scheibe_us()).is_less_equal(_c_max_us())
	assert_int(k.scheiben_zahl()).is_greater(1)


func test_ein_budget_von_null_oder_weniger_laeuft_eine_einheit_je_scheibe() -> void:
	for budget: int in [0, -5]:
		var k: PlatzKodierer = _kodieren_mit(StFixture.abschnitte(false), budget)

		assert_bool(k.ergebnis().ok).is_true()
		assert_int(k.scheiben_zahl()).is_equal(k.einheiten_zahl())
		assert_array(k.ergebnis().bytes).is_equal(StFixture.bauen().bytes)


func _grosser_platz() -> Dictionary:
	var ganz: Dictionary = {}
	var text: Dictionary = {}
	for i: int in 3000:
		ganz[(i * 7919) % 10007 - 5000] = [i, "w%d" % i]
		text["schluessel_%d" % ((i * 104729) % 100003)] = i
	var lang: String = "ä".repeat(60000)
	var roh: PackedByteArray = PackedByteArray()
	roh.resize(70000)
	for i: int in roh.size():
		roh[i] = i % 251
	return {
		"ganz": PlatzFormat.Abschnitt.new(1, ganz),
		"text": PlatzFormat.Abschnitt.new(1, text),
		"gross": PlatzFormat.Abschnitt.new(2, {"lang": lang, "roh": roh, "liste": [lang, roh]}),
	}


func test_keine_einheit_ueberschreitet_die_kostengrenze_auch_bei_grossen_werten() -> void:
	var abschnitte: Dictionary = _grosser_platz()

	var k: PlatzKodierer = _gleich_wie_zug(abschnitte)

	assert_bool(k.ergebnis().ok).is_true()
	assert_int(k.groesste_einheit_kosten()).is_less_equal(PlatzKodierer.KOSTEN_JE_EINHEIT_MAX)
	assert_int(k.groesste_einheit_kosten()).is_greater(PlatzKodierer.SCHRITTE_JE_EINHEIT - 1)
	assert_int(k.einheiten_zahl()).is_greater(100)


func test_der_echte_platz_haelt_die_kostengrenze() -> void:
	var k: PlatzKodierer = _in_scheiben(StFixture.kopf(), _echter_platz(), StFixture.uhr(), _scheibe())

	assert_int(k.groesste_einheit_kosten()).is_less_equal(PlatzKodierer.KOSTEN_JE_EINHEIT_MAX)


func _verschachtelt(tiefe: int) -> Variant:
	var wert: Variant = 1
	for _i: int in tiefe:
		wert = [wert]
	return wert


func test_tiefe_64_geht_und_tiefe_65_scheitert_wie_im_zug() -> void:
	# Der Abschnittsinhalt ist die Wurzel (Tiefe 0): 64 Listen darin ergeben Tiefe 64 für den Wert 1, 65 Listen Tiefe 65.
	var ok: PlatzKodierer = _gleich_wie_zug({"x": PlatzFormat.Abschnitt.new(1, _verschachtelt(64))})
	var fehler: PlatzKodierer = _gleich_wie_zug({"x": PlatzFormat.Abschnitt.new(1, _verschachtelt(65))})

	assert_bool(ok.ergebnis().ok).is_true()
	assert_bool(fehler.ergebnis().ok).is_false()
	assert_str(fehler.ergebnis().fehler_abschnitt).is_equal("x")


func test_gemischte_schluessel_bool_und_nil_scheitern_wie_im_zug() -> void:
	for inhalt: Variant in [{1: "a", "b": 2}, {1.5: "a"}, {"a": true}, {"a": null}, [false], null, {"a": [1, {"b": 2.5}]}]:
		var k: PlatzKodierer = _gleich_wie_zug({"x": PlatzFormat.Abschnitt.new(1, inhalt)})

		assert_bool(k.ergebnis().ok).is_false()


func test_eine_verschachtelte_aenderung_und_eine_umgestellte_uhr_aendern_den_block_nicht() -> void:
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	var uhr: FakeUhr = StFixture.uhr()
	var soll: PackedByteArray = StFixture.bauen().bytes
	var k: PlatzKodierer = PlatzKodierer.new(StFixture.kopf(), abschnitte, uhr, _c_max_us())
	var scheibe: FakeScheibe = _scheibe()

	(((abschnitte["log"] as PlatzFormat.Abschnitt).inhalt as Array)[0] as Dictionary)["zeit"] = 12345
	uhr.vorwaerts(1000)
	while not k.fertig():
		k.schritt(scheibe, _c_max_us())

	assert_array(k.ergebnis().bytes).is_equal(soll)


func test_ein_gesperrter_schreiber_meldet_nach_dem_kodieren_gescheitert_und_sendet_nichts() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var schreiber: PlatzSchreiber = _schreiber(adapter)
	var ergebnisse: Array[StringName] = []
	schreiber.geschrieben.connect(func(_id: int, e: StringName) -> void: ergebnisse.append(e))
	schreiber.schreiben_in_scheiben(StFixture.abschnitte(false), _kopf(), _c_max_us())
	schreiber.gesperrt = true

	var scheibe: FakeScheibe = _scheibe()
	var n: int = 0
	while schreiber.kodiert() and n < 100000:
		schreiber.scheibe(scheibe, _c_max_us())
		n += 1

	assert_array(ergebnisse).is_equal([&"gescheitert"])
	assert_array(adapter.protokoll()).is_empty()
	assert_bool(schreiber.nicht_gesichert()).is_true()
