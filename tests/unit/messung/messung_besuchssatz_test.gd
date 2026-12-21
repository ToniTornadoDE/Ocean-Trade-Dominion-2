## Test-Messung Story 003: Besuchssatz und Teststart (TR-messung-002; GDD `test-messung.md` Regeln 3 und 4, Edge Cases
## Uhr; ADR-0003 §2, ADR-0005 §7). Auslöser hier nur „Kern meldet Öffnen“ über [member KernStatus.oeffnen_seit] eines
## echten Kerns mit Fake-Uhr (Aufbau wie `zeitraffer_sichtbarkeit_test`); die anderen Auslöser verdrahtet Story 007.
extends GdUnitTestSuite

## `besuch_pause_s` aus `tests/fixtures/simulationskern/kern_regeln.json`.
const BESUCH_PAUSE_S: int = 300
## Werte aus AC-4.
const T_AC4: int = 1_795_000_000
const OFFSET_AC4: int = 60
const BUILD_AC4: String = "0.3.1"
const HUB_AC4: int = 500
const REGIONEN_AC4: int = 3
## Pseudonym der Fake-Zufallsquelle.
const PERSON: int = 0xA1B2C3D4
const EIN_TAG_S: int = 86_400
## Bilder je Schritt, bis der Kern Schreibantworten verarbeitet hat (eine Handvoll genügt; Obergrenze großzügig).
const BILDER: int = 50

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _quelle: MessungQuelle
var _besuche: MessungBesuche
# Eingaben des Hosts, die die Fake-Eingabe liefert: [Offset (null = keiner), Build, hub_pm, Regionen].
var _host: Array = [OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4]
var _personen: int = 0


func before_test() -> void:
	_host = [OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4]
	_personen = 0
	_quelle = MessungQuelle.new(MessungFixture.grenzen_start())


func _eingaben() -> MessungBesuche.Eingaben:
	var e: MessungBesuche.Eingaben = MessungBesuche.Eingaben.new()
	e.wand_utc_s = _sz.uhr.jetzt_s() if _sz != null else T_AC4
	e.offset_min = _host[0]
	e.build_kennung = _host[1]
	e.hub_pm = _host[2]
	e.regionen = _host[3]
	return e


func _person() -> int:
	_personen += 1
	return PERSON


func _besuche_bauen() -> MessungBesuche:
	return MessungBesuche.new(_quelle, _eingaben, _person)


# Echter Kern mit Fake-Uhr bei T_AC4, `besuch_pause_s` 300 aus der Fixture.
func _kern_bauen() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(_kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	_sz.uhr.setzen(T_AC4)


# Bilder, damit der Kern die Schreibantworten (`zuletzt_aktiv`) verarbeitet und nach Live geht.
func _bilder() -> void:
	for i: int in BILDER:
		_kern.bild()


func _pause(sekunden: int) -> void:
	_bilder()
	_kern.sichtbarkeit_setzen(false)
	_besuche.status_pruefen(_kern.kern_status())
	_sz.uhr.vorwaerts(sekunden)
	_kern.sichtbarkeit_setzen(true)
	_besuche.status_pruefen(_kern.kern_status())


func _satz(i: int) -> Array:
	var b: MessungStand.BesuchsSatz = _quelle.stand().besuch(i)
	return [b.wand_utc_s, b.offset_min, b.build, b.hub_pm, b.regionen]


# --- AC-4 --------------------------------------------------------------------------------------------------------

func test_ac4_pause_unter_besuch_pause_ergibt_keinen_besuchssatz() -> void:
	# Arrange: erstes Öffnen gesehen
	_kern_bauen()
	_besuche = _besuche_bauen()
	_pause(BESUCH_PAUSE_S)
	var vorher: int = _quelle.stand().besuche_anzahl()
	assert_int(vorher).is_equal(1)

	# Act
	_pause(BESUCH_PAUSE_S - 1)

	# Assert
	assert_int(_quelle.stand().besuche_anzahl()).is_equal(vorher)


func test_ac4_pause_von_besuch_pause_ergibt_genau_einen_besuchssatz_mit_den_werten() -> void:
	# Arrange
	_kern_bauen()
	_besuche = _besuche_bauen()
	_pause(BESUCH_PAUSE_S)
	var vorher: int = _quelle.stand().besuche_anzahl()
	assert_int(vorher).is_equal(1)
	var t: int = _sz.uhr.jetzt_s() + BESUCH_PAUSE_S

	# Act
	_pause(BESUCH_PAUSE_S)

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_int(s.besuche_anzahl()).is_equal(vorher + 1)
	assert_array(_satz(vorher)).is_equal([t, OFFSET_AC4, s.builds.find(BUILD_AC4), HUB_AC4, REGIONEN_AC4])
	assert_int(s.builds.find(BUILD_AC4)).is_greater_equal(0)


func test_ac4_derselbe_status_zweimal_gelesen_ergibt_einen_satz() -> void:
	_kern_bauen()
	_besuche = _besuche_bauen()
	_pause(BESUCH_PAUSE_S)

	_besuche.status_pruefen(_kern.kern_status())
	_besuche.status_pruefen(_kern.kern_status())

	assert_int(_quelle.stand().besuche_anzahl()).is_equal(1)


func test_ac4_besuch_beginnen_haengt_genau_den_satz_aus_ac4_an() -> void:
	_besuche = _besuche_bauen()

	assert_bool(_besuche.besuch_beginnen(T_AC4, OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4)).is_true()

	assert_array(_satz(0)).is_equal([T_AC4, OFFSET_AC4, 0, HUB_AC4, REGIONEN_AC4])
	assert_str(_quelle.stand().builds[0]).is_equal(BUILD_AC4)


# --- AC-5 --------------------------------------------------------------------------------------------------------

func test_ac5_erster_satz_setzt_start_und_person_zweiter_aendert_sie_nicht() -> void:
	# Arrange
	_besuche = _besuche_bauen()

	# Act
	_besuche.besuch_beginnen(T_AC4, OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4)
	_besuche.besuch_beginnen(T_AC4 + EIN_TAG_S, -120, BUILD_AC4, HUB_AC4, REGIONEN_AC4)

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_int(s.besuche_anzahl()).is_equal(2)
	assert_int(s.start_utc_s).is_equal(T_AC4)
	assert_int(s.start_offset_min).is_equal(OFFSET_AC4)
	assert_int(s.person).is_equal(PERSON)
	assert_int(_personen).is_equal(1)


func test_ac5_person_ist_als_8_hex_zeichen_darstellbar() -> void:
	_besuche = _besuche_bauen()

	_besuche.besuch_beginnen(T_AC4, OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4)

	assert_str(MessungStand.person_text(_quelle.stand().person)).is_equal("a1b2c3d4")
	assert_str(MessungStand.person_text(0x0000000F)).is_equal("0000000f")


# --- AC-22 -------------------------------------------------------------------------------------------------------

func test_ac22_besuch_vor_dem_start_wird_mit_echten_werten_gespeichert() -> void:
	_besuche = _besuche_bauen()
	_besuche.besuch_beginnen(T_AC4, OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4)

	_besuche.besuch_beginnen(T_AC4 - EIN_TAG_S, OFFSET_AC4, BUILD_AC4, HUB_AC4, REGIONEN_AC4)

	assert_array(_satz(1)).is_equal([T_AC4 - EIN_TAG_S, OFFSET_AC4, 0, HUB_AC4, REGIONEN_AC4])
	assert_int(_quelle.stand().start_utc_s).is_equal(T_AC4)


func test_ac22_ohne_offset_vom_host_ist_offset_min_0() -> void:
	_besuche = _besuche_bauen()

	_besuche.besuch_beginnen(T_AC4, null, BUILD_AC4, HUB_AC4, REGIONEN_AC4)

	assert_int(_satz(0)[1]).is_equal(0)
	assert_int(_quelle.stand().start_offset_min).is_equal(0)


func test_ac22_ohne_offset_ueber_den_kern_ist_offset_min_0() -> void:
	_host[0] = null
	_kern_bauen()
	_besuche = _besuche_bauen()

	_pause(BESUCH_PAUSE_S)

	assert_int(_satz(0)[1]).is_equal(0)
