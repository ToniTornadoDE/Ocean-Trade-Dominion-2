## Prüft das Wertobjekt `IdentitaetGruendungsdaten` und den Erbauer `bauen` (Reederei-Identität Story 008, AC-5;
## ADR-0014 V1 bis V3). Fixtures: `RI-Daten` (Hafen 1, sieben Hausfarben, `name_max` 24), `WeltMini`, ein
## `HausfarbenLeser` aus Text. Kein Host, keine Datei.
extends GdUnitTestSuite

const MINZE: String = "#40D0B0"
const NAME_MAX: int = 24
const SCHLUESSEL: Array[StringName] = [&"minze", &"blattgruen", &"himmel", &"kornblume", &"violett", &"orchidee", &"rose"]
const HAUSFARBEN_JSON: String = '{"hausfarben": {"minze": "#40D0B0", "blattgruen": "#5CC86C", "himmel": "#58B0F0", ' \
		+ '"kornblume": "#8894FC", "violett": "#B884F0", "orchidee": "#E87CD0", "rose": "#F09CC8"}}'


func _regeldaten(hafen: int = 1) -> IdentitaetRegeldaten:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(hafen, haefen, SCHLUESSEL.duplicate())
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _leser(roh: String = HAUSFARBEN_JSON) -> HausfarbenLeser:
	var protokoll: Array[Verstoss] = []
	return HausfarbenLeser.aus_text(roh, protokoll)


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten())


func _welt_ohne_hafen_1() -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	(daten["haefen"] as Array).remove_at(0)
	return WeltLeser.aus_abschnitt(daten)


func _bauen(leser: HausfarbenLeser, welt: WeltLeser = null, ki: PackedStringArray = PackedStringArray()) \
		-> IdentitaetGruendungsdaten:
	return IdentitaetGruendungsdaten.bauen(_regeldaten(), welt if welt != null else _welt(), leser, NAME_MAX, ki)


# AC-5 / V1: alle Getter mit RI-Daten.
func test_v1_getter_mit_ri_daten() -> void:
	var d: IdentitaetGruendungsdaten = _bauen(_leser())
	assert_array(d.hausfarben_schluessel()).is_equal(SCHLUESSEL)
	assert_str(String(d.vorwahl_schluessel())).is_equal("minze")
	assert_str(d.hausfarbe_hex(&"violett")).is_equal("#B884F0")
	assert_int(d.name_max()).is_equal(24)
	assert_int(d.heimathafen()).is_equal(1)
	assert_str(String(d.heimathafen_name_key())).is_equal("hafen.mini_1")
	assert_int(d.ki_vergleichsformen().size()).is_equal(0)


# AC-5 / V2: leerer Leser ergibt für jeden Schlüssel Minze.
func test_v2_leerer_leser_ergibt_minze() -> void:
	var d: IdentitaetGruendungsdaten = _bauen(_leser(""))
	for k: StringName in SCHLUESSEL:
		assert_str(d.hausfarbe_hex(k)).is_equal(MINZE)
	assert_str(_bauen(null).hausfarbe_hex(&"rose")).is_equal(MINZE)


# Schlüssel außerhalb der Liste: Minze.
func test_unbekannter_schluessel_ergibt_minze() -> void:
	assert_str(_bauen(_leser()).hausfarbe_hex(&"gold")).is_equal(MINZE)


# AC-5 / V2: Weltdaten ohne Hafen 1.
func test_v2_ohne_hafen_1_ist_der_name_key_leer() -> void:
	var d: IdentitaetGruendungsdaten = _bauen(_leser(), _welt_ohne_hafen_1())
	assert_str(String(d.heimathafen_name_key())).is_equal("")
	assert_int(d.heimathafen()).is_equal(1)


# AC-5 / V3: derselbe Wert wie die Lesesicht, auch im Rückfall.
func test_v3_gleicher_hex_wie_die_lesesicht() -> void:
	for roh: String in [HAUSFARBEN_JSON, "", '{"hausfarben": {"minze": "#40D0B0"}}']:
		var leser: HausfarbenLeser = _leser(roh)
		var d: IdentitaetGruendungsdaten = _bauen(leser)
		for k: StringName in SCHLUESSEL:
			var haus: Identitaet = Identitaet.new(_regeldaten(), _welt(), UnicodeFixture.tabellen(), leser)
			var g: Gruendung = Gruendung.new()
			g.name = "Nordlicht"
			g.hausfarbe = k
			haus.startzustand_anlegen(g, LesesichtRegister.new())
			assert_str(d.hausfarbe_hex(k)).is_equal(haus.api().identitaet_lesen().hausfarbe_hex)


# Unveränderlich: Rückgaben sind Kopien.
func test_rueckgaben_sind_kopien() -> void:
	var ki: PackedStringArray = PackedStringArray(["südkreuz"])
	var d: IdentitaetGruendungsdaten = _bauen(_leser(), null, ki)
	d.hausfarben_schluessel().append(&"x")
	d.ki_vergleichsformen().append("y")
	ki.append("z")
	assert_int(d.hausfarben_schluessel().size()).is_equal(7)
	assert_array(d.ki_vergleichsformen()).is_equal(["südkreuz"])
