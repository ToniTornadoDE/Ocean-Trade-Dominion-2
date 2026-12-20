## Prüft die Modulhülle `Investitionen` (Investitionen Story 001; GDD Regel 15 und 18; ADR-0005 §1, §2, §6):
## Schlüssel und Arten, leerer Startzustand je Besitzer, Rundlauf des Abschnitts v1 und Scan.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/investitionen"


func _huelle(besitzer: Array[int] = [1, 2]) -> Investitionen:
	return Investitionen.new(besitzer)


func _abschnitt(huelle: Investitionen) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# AC-1
func test_ac1_schluessel_version_und_leere_arten() -> void:
	var huelle: Investitionen = _huelle()
	assert_bool(huelle is Fachsystem).is_true()
	assert_str(String(huelle.schluessel())).is_equal("investitionen")
	assert_int(huelle.version()).is_equal(1)
	assert_array(huelle.kommandoarten()).is_equal([&"schiff_kaufen", &"linie_kaufen", &"region_erschliessen", &"kai_kaufen"])
	assert_array(huelle.ereignisarten()).is_empty()
	assert_bool(Kern.SYSTEMORDNUNG.has(huelle.schluessel())).is_true()


# AC-2: je Besitzer eine leere Regionsliste, aufsteigend nach Besitzer, ohne Doppelte und ohne Besitzer 0.
func test_ac2_startzustand_legt_leere_listen_je_besitzer_an() -> void:
	var huelle: Investitionen = _huelle([2, 1, 2, 0])
	huelle.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	assert_array(huelle.besitzer()).is_equal([1, 2])
	assert_array(huelle.regionen(1)).is_empty()
	assert_array(huelle.regionen(2)).is_empty()
	assert_array(_abschnitt(huelle)).is_equal([2, 1, 0, 2, 0])


# AC-2: vor dem Startzustand gibt es nichts zu schreiben.
func test_ac2_ohne_startzustand_kein_besitzer() -> void:
	var huelle: Investitionen = _huelle()
	assert_array(huelle.besitzer()).is_empty()
	assert_array(_abschnitt(huelle)).is_equal([0])


# AC-3
func test_ac3_rundlauf_ist_bitgleich_und_sortiert() -> void:
	var huelle: Investitionen = _huelle()
	huelle.abschnitt_lesen(AbschnittLeser.new([2, 1, 2, 1, 3, 2, 0]), 1)
	assert_array(huelle.regionen(1)).is_equal([1, 3])
	var werte: Array = _abschnitt(huelle)
	var geladen: Investitionen = _huelle([9])
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()
	assert_array(_abschnitt(geladen)).is_equal(werte)
	assert_array(geladen.regionen(2)).is_empty()


# AC-3: jede Abweichung vom Format ist beschädigt und ändert nichts.
func test_ac3_unbekannte_version_und_beschaedigung_liefern_false() -> void:
	var ziel: Investitionen = _huelle()
	ziel.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	var vorher: Array = _abschnitt(ziel)
	var faelle: Array[Array] = [
		[1, 1, 1],                # Region fehlt
		[1, 1, 2, 3, 2],          # absteigend
		[1, 1, 2, 3, 3],          # doppelte Region
		[2, 1, 0, 1, 0, 7],       # überzähliges Feld
		[-1],                     # negative Anzahl
		[2, 1, 0, 1, 0],          # Besitzer doppelt
		[2, 2, 0, 1, 0],          # Besitzer nicht aufsteigend
		[2, 1, 0],                # zweiter Besitzer fehlt
		[1, 1, -1],               # negative Länge
		[1, 0, 0],                # Besitzer 0
	]
	for werte: Array in faelle:
		assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new([0]), 2)).is_false()
	assert_array(_abschnitt(ziel)).is_equal(vorher)


func test_kopie_ist_unabhaengig() -> void:
	var huelle: Investitionen = _huelle()
	huelle.abschnitt_lesen(AbschnittLeser.new([1, 1, 1, 4]), 1)
	var kopie: Investitionen = huelle.kopieren() as Investitionen
	assert_array(_abschnitt(kopie)).is_equal(_abschnitt(huelle))
	kopie.abschnitt_lesen(AbschnittLeser.new([0]), 1)
	assert_array(huelle.regionen(1)).is_equal([4])


func test_kommandos_und_ereignisse_sind_fehlaufrufe() -> void:
	var huelle: Investitionen = _huelle()
	var port: FehlerPort = FehlerPort.new()
	huelle.fehler_port_setzen(port)
	var k: Kommando = Kommando.new()
	k.art = &"x"
	assert_bool(huelle.kommando_pruefen(k).angenommen).is_false()
	huelle.kommando_anwenden(k)
	huelle.ereignis_behandeln(Ereignis.new())
	assert_int(port.wert()).is_equal(2)


# AC-4: der Scan (simulationskern/059) kennt das System ohne Ausnahme; hier nur: keine Dateien fehlen.
func test_ac4_quelltext_liegt_unter_dem_systemordner() -> void:
	assert_bool(FileAccess.file_exists(WURZEL + "/investitionen.gd")).is_true()
