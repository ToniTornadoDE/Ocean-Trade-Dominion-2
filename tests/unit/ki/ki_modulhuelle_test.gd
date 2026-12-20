## Prüft die Modulhülle `KiReederei` (KI Story 001; GDD Regel 11; ADR-0005 §1, §2, §6):
## Schlüssel und Arten, Startzustand `grundsatz_seit`, Rundlauf des Abschnitts v1 und Scan.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/ki"


func _huelle(besitzer: Array[int] = [2]) -> KiReederei:
	return KiReederei.new(besitzer)


func _abschnitt(huelle: KiReederei) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# AC-1
func test_ac1_schluessel_version_und_leere_arten() -> void:
	var huelle: KiReederei = _huelle()
	assert_bool(huelle is Fachsystem).is_true()
	assert_str(String(huelle.schluessel())).is_equal("ki")
	assert_int(huelle.version()).is_equal(1)
	assert_array(huelle.kommandoarten()).is_empty()
	assert_array(huelle.ereignisarten()).is_equal([&"ki_zug"])
	assert_bool(Kern.SYSTEMORDNUNG.has(huelle.schluessel())).is_true()


# AC-2: Startwert 0 für Beim Laden und Bei Stau (GDD Regel 11, AC-4).
func test_ac2_startzustand_legt_grundsatz_seit_fuer_besitzer_2_an() -> void:
	var huelle: KiReederei = _huelle()
	huelle.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	assert_array(huelle.besitzer()).is_equal([2])
	assert_int(huelle.grundsatz_seit(2, KiReederei.FACH_BEIM_LADEN)).is_equal(0)
	assert_int(huelle.grundsatz_seit(2, KiReederei.FACH_BEI_STAU)).is_equal(0)
	assert_array(_abschnitt(huelle)).is_equal([1, 2, 0, 0])


# AC-2: ohne KI-Besitzer bleibt der Abschnitt leer; es wird nie nachträglich einer angelegt.
func test_ac2_besitzer_null_und_doppelte_zaehlen_nicht_und_leer_ist_leer() -> void:
	var huelle: KiReederei = _huelle([0, 1, 1])
	huelle.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	assert_array(_abschnitt(huelle)).is_equal([1, 1, 0, 0])
	var leer: KiReederei = _huelle([])
	leer.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	assert_array(_abschnitt(leer)).is_equal([0])


# AC-3
func test_ac3_rundlauf_ist_bitgleich() -> void:
	var huelle: KiReederei = _huelle()
	assert_bool(huelle.abschnitt_lesen(AbschnittLeser.new([2, 2, 100, 200, 3, 0, 5]), 1)).is_true()
	assert_int(huelle.grundsatz_seit(3, KiReederei.FACH_BEI_STAU)).is_equal(5)
	var werte: Array = _abschnitt(huelle)
	assert_array(werte).is_equal([2, 2, 100, 200, 3, 0, 5])
	var geladen: KiReederei = _huelle([9])
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()
	assert_array(_abschnitt(geladen)).is_equal(werte)


# AC-3
func test_ac3_unbekannte_version_und_beschaedigung_liefern_false() -> void:
	var ziel: KiReederei = _huelle()
	ziel.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	var vorher: Array = _abschnitt(ziel)
	var faelle: Array[Array] = [
		[1, 2, 0],                # Feld fehlt
		[1, 2, 0, 0, 9],          # überzähliges Feld
		[-1],                     # negative Anzahl
		[2, 2, 0, 0, 2, 0, 0],    # Besitzer doppelt
		[2, 3, 0, 0, 2, 0, 0],    # Besitzer nicht aufsteigend
		[1, 0, 0, 0],             # Besitzer 0
		[1, 2, -1, 0],            # negativer Zeitpunkt
		[1, 2, 0, -1],
	]
	for werte: Array in faelle:
		assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new([0]), 2)).is_false()
	assert_array(_abschnitt(ziel)).is_equal(vorher)


func test_kopie_ist_unabhaengig() -> void:
	var huelle: KiReederei = _huelle()
	huelle.abschnitt_lesen(AbschnittLeser.new([1, 2, 7, 8]), 1)
	var kopie: KiReederei = huelle.kopieren() as KiReederei
	assert_array(_abschnitt(kopie)).is_equal(_abschnitt(huelle))
	kopie.abschnitt_lesen(AbschnittLeser.new([0]), 1)
	assert_int(huelle.grundsatz_seit(2, KiReederei.FACH_BEIM_LADEN)).is_equal(7)


func test_kommandos_und_ereignisse_sind_fehlaufrufe() -> void:
	var huelle: KiReederei = _huelle()
	var port: FehlerPort = FehlerPort.new()
	huelle.fehler_port_setzen(port)
	var k: Kommando = Kommando.new()
	k.art = &"x"
	assert_bool(huelle.kommando_pruefen(k).angenommen).is_false()
	huelle.kommando_anwenden(k)
	huelle.ereignis_behandeln(Ereignis.new())
	assert_int(port.wert()).is_equal(2)


# AC-4: kein Import aus tests/support/ im Quelltext; den Scan über Fremdklassen führt simulationskern/059.
func test_ac4_quelltext_importiert_nichts_aus_tests() -> void:
	var dateien: Array[String] = []
	_sammeln(WURZEL, dateien)
	assert_int(dateien.size()).is_greater_equal(1)
	for datei: String in dateien:
		assert_bool(FileAccess.get_file_as_string(datei).contains("tests/")).is_false()


func _sammeln(ordner: String, ziel: Array[String]) -> void:
	for f: String in DirAccess.get_files_at(ordner):
		if f.ends_with(".gd"):
			ziel.append(ordner.path_join(f))
	for d: String in DirAccess.get_directories_at(ordner):
		_sammeln(ordner.path_join(d), ziel)
