## Story simulationskern/065: Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster (Befund B11).
## Echter Kern über [SzFabrik]; ein Test-Port meldet das vorbereitete [LadeErgebnis] und merkt kleine Schreibaufträge.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"


## Meldet das vorbereitete Ergebnis und merkt die Schreibaufträge auf kleine Einträge.
class PortStub extends SpeicherPort:
	var ergebnis: LadeErgebnis = null
	var klein: Array = []
	var _id: int = 0

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(ergebnis)

	func platz_schreiben(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 0

	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return 0

	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(schluessel: StringName, wert: int) -> int:
		klein.append([schluessel, wert])
		_id += 1
		return _id

	func schreibt() -> bool:
		return true

	func generation() -> int:
		return 1

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 0

	func geschrieben_mit(schluessel: StringName) -> Array:
		return klein.filter(func(e: Array) -> bool: return e[0] == schluessel)


var _sz: SzFabrik.SzAufbau
var _port: PortStub
var _kern: Kern
var _pause_s: int = 0


func before_test() -> void:
	_neu_bauen()


# Frischer Kern mit identischem Setup; auch für den Vergleichslauf eines Tests.
func _neu_bauen() -> void:
	_sz = SzFabrik.sz_bauen()
	_port = PortStub.new()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _port, _sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(_kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	_pause_s = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"besuch_pause_s"] as int
	_kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	# Die Uhr steht über der Pause, sonst wäre ein negatives zuletzt_aktiv „kein Wert bekannt“.
	_sz.uhr.vorwaerts(10000)


# Stand auf der aktuellen Spielzeit mit den Abschnitten des Kerns und den übergebenen Kommandos im Log.
func _stand(log: Array[Kommando] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = _kern.lesesicht_spielzeit_s()
	stand.log_ende = log.size()
	stand.log = log
	return stand


func _spieler_kommando(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	return k


# Lädt den Stand; zuletzt_aktiv liegt [param abstand_s] Sekunden vor der Uhr.
func _laden(stand: LadeStand, abstand_s: int, zielzeit: int = -1) -> void:
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = &"L1"
	e.zuletzt_aktiv = _sz.uhr.jetzt_s() - abstand_s
	e.zielzeit = zielzeit
	_port.ergebnis = e
	assert_bool(_kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(_kern.lade_grund()).is_equal(&"")


func _summe() -> int:
	return Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben()).wert


# AC-1
func test_ac1_laden_mit_oeffnen_schreibt_zuletzt_aktiv_mit_der_uhr_und_zaehlt_einen_besuch() -> void:
	# Arrange
	var vorher: int = _kern.besuch().nummer()
	var uhr: int = _sz.uhr.jetzt_s()

	# Act
	_laden(_stand(), _pause_s)

	# Assert
	var schreiben: Array = _port.geschrieben_mit(Besuch.SCHLUESSEL)
	assert_int(schreiben.size()).is_equal(1)
	assert_int((schreiben[0] as Array)[1] as int).is_equal(uhr)
	assert_int(_kern.besuch().nummer()).is_equal(vorher + 1)


func test_ac1_grenze_eine_sekunde_unter_der_pause_ist_kein_oeffnen() -> void:
	var vorher: int = _kern.besuch().nummer()

	_laden(_stand(), _pause_s - 1)

	assert_int(_port.geschrieben_mit(Besuch.SCHLUESSEL).size()).is_equal(0)
	assert_int(_kern.besuch().nummer()).is_equal(vorher)


func test_ac1_ohne_bekanntes_zuletzt_aktiv_ist_das_laden_ein_oeffnen() -> void:
	var vorher: int = _kern.besuch().nummer()
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = &"L1"
	_port.ergebnis = e

	assert_bool(_kern.laden_starten(func() -> LadeStand: return _stand())).is_true()

	assert_int(_port.geschrieben_mit(Besuch.SCHLUESSEL).size()).is_equal(1)
	assert_int(_kern.besuch().nummer()).is_equal(vorher + 1)


# AC-2: Das Fenster ist nach dem Neubau geschlossen, der Aufruf ist wirkungslos, aber genau einmal.
func test_ac2_oeffnen_ruft_das_fenster_genau_einmal_und_es_bleibt_geschlossen() -> void:
	_laden(_stand(), _pause_s, 12345)

	assert_int(_kern.fenster().oeffnen_aufrufe()).is_equal(1)
	assert_bool(_kern.fenster().ist_offen()).is_false()
	assert_int(_port.geschrieben_mit(Fenster.SCHLUESSEL_ZIELZEIT).size()).is_equal(0)


func test_ac2_nach_dem_laden_folgt_kein_zweites_oeffnen_beim_ersten_zeitpruefen() -> void:
	_laden(_stand(), _pause_s)
	var besuch: int = _kern.besuch().nummer()

	_kern.zeit_pruefen()

	assert_int(_kern.besuch().nummer()).is_equal(besuch)
	assert_int(_kern.fenster().oeffnen_aufrufe()).is_equal(1)


# AC-3
func test_ac3_gleicher_besuch_schreibt_nichts_und_oeffnet_kein_fenster() -> void:
	var vorher: int = _kern.besuch().nummer()

	_laden(_stand(), 10, 12345)

	assert_int(_port.klein.size()).is_equal(0)
	assert_int(_kern.besuch().nummer()).is_equal(vorher)
	assert_int(_kern.fenster().oeffnen_aufrufe()).is_equal(0)


func test_ac3_pruefsumme_ist_vor_dem_laden_und_in_beiden_faellen_gleich() -> void:
	# Arrange: Laufbaustein mit identischem Setup; nur der Abstand von zuletzt_aktiv unterscheidet sich
	var davor: int = _summe()
	_laden(_stand(), 10)
	var fortsetzen: int = _summe()
	_neu_bauen()
	_laden(_stand(), _pause_s)

	# Assert
	assert_int(fortsetzen).is_equal(davor)
	assert_int(_summe()).is_equal(davor)


# AC-4
func test_ac4_besuchsgrenze_nach_laden_mit_oeffnen_ist_die_laenge_des_logs() -> void:
	var log: Array[Kommando] = [_spieler_kommando(100), _spieler_kommando(110)]

	_laden(_stand(log), _pause_s)

	assert_int(_kern.lesesicht_port().besuch_log_beginn()).is_equal(2)


func test_ac4_gleicher_besuch_leitet_die_grenze_aus_dem_log_ab() -> void:
	# Arrange: das erste Kommando liegt weit vor dem zweiten, das zweite gehört zum laufenden Besuch
	var uhr: int = _sz.uhr.jetzt_s()
	var log: Array[Kommando] = [_spieler_kommando(uhr - 5000), _spieler_kommando(uhr - 20)]

	# Act
	_laden(_stand(log), 10)

	# Assert
	assert_int(_kern.lesesicht_port().besuch_log_beginn()).is_equal(1)
