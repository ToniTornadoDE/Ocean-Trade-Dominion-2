## Prüft Spielzeit, Zielzeit und Uhrregeln des Kerns (Story 013; Kern Regeln 1 bis 3,
## Edge Cases „Uhr“; AC-01, AC-26).
extends GdUnitTestSuite

const SPIELZEIT_S: int = 1794096000
const GRENZE_UNGUELTIG_S: int = 8589934592  # 2^33


## Leerer Nachweis; nur die Anmeldung zählt.
class NachweisStub extends NachweisPort:
	func naechste_grenze_s() -> int:
		return -1

	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
		pass

	func zielzeit_bestaetigt(_t_ziel: int) -> void:
		pass

	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
		pass

	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		return []

	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void: pass

	func besuch_begonnen(_spielzeit_s: int) -> void: pass

	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void:
		pass

	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
		pass

	func zuruecksetzen(_fensterdaten: Variant) -> void:
		pass

	func fensterdaten_lesen() -> Variant:
		return null


func _kern(uhr: FakeUhr) -> Kern:
	var kern: Kern = Kern.new(uhr, FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())
	assert_bool(kern.stand_uebernehmen(SPIELZEIT_S)).is_true()
	return kern


# --- Spielzeit (Klasse) ---------------------------------------------------------------

func test_spielzeit_ziel_ist_maximum_und_abwesenheit_nie_negativ() -> void:
	var z: Spielzeit = Spielzeit.new(100)

	assert_int(z.zielzeit(150)).is_equal(150)
	assert_int(z.abwesenheit(150)).is_equal(50)
	assert_int(z.zielzeit(40)).is_equal(100)
	assert_int(z.abwesenheit(40)).is_equal(0)
	assert_int(z.abwesenheit(100)).is_equal(0)


func test_spielzeit_laeuft_nie_rueckwaerts() -> void:
	var z: Spielzeit = Spielzeit.new(100)

	assert_bool(z.vorruecken_auf(99)).is_false()
	assert_bool(z.vorruecken_auf(100)).is_false()
	assert_bool(z.uebernehmen(50)).is_false()
	assert_int(z.sekunden()).is_equal(100)
	assert_bool(z.vorruecken_auf(101)).is_true()
	assert_int(z.sekunden()).is_equal(101)


func test_spielzeit_grenzen_des_bereichs() -> void:
	assert_bool(Spielzeit.ist_gueltig(-1)).is_false()
	assert_bool(Spielzeit.ist_gueltig(0)).is_true()
	assert_bool(Spielzeit.ist_gueltig(Spielzeit.MAX_S)).is_true()
	assert_bool(Spielzeit.ist_gueltig(GRENZE_UNGUELTIG_S)).is_false()
	assert_int(Spielzeit.MAX_S).is_equal(GRENZE_UNGUELTIG_S - 1)

	var z: Spielzeit = Spielzeit.new(Spielzeit.MAX_S)
	assert_bool(z.vorruecken_auf(GRENZE_UNGUELTIG_S)).is_false()
	assert_int(z.sekunden()).is_equal(Spielzeit.MAX_S)
	assert_int(Spielzeit.new(-5).sekunden()).is_equal(0)


func test_spielzeit_ungueltige_uhr_gibt_spielzeit_und_abwesenheit_null() -> void:
	var z: Spielzeit = Spielzeit.new(100)

	assert_int(z.zielzeit(-1)).is_equal(100)
	assert_int(z.abwesenheit(-1)).is_equal(0)
	assert_int(z.zielzeit(GRENZE_UNGUELTIG_S)).is_equal(100)
	assert_int(z.abwesenheit(GRENZE_UNGUELTIG_S)).is_equal(0)


# --- AC-01 -----------------------------------------------------------------------------

func test_ac01_uhr_springt_vor_und_zurueck_spielzeit_bleibt() -> void:
	var uhr: FakeUhr = FakeUhr.new(1794128400)
	var kern: Kern = _kern(uhr)

	kern.zeit_pruefen()
	assert_int(kern.abwesenheit_s()).is_equal(32400)
	assert_int(kern.zielzeit_s()).is_equal(1794128400)

	kern.auf_zielzeit_vorruecken()
	assert_int(kern.spielzeit_s()).is_equal(1794128400)

	uhr.setzen(1794095000)
	kern.zeit_pruefen()
	assert_int(kern.abwesenheit_s()).is_equal(0)
	assert_int(kern.spielzeit_s()).is_equal(1794128400)
	assert_int(kern.zielzeit_s()).is_equal(1794128400)


# --- AC-26 -----------------------------------------------------------------------------

func test_ac26_ungueltige_uhr_rechnet_nicht_und_bietet_kein_ja() -> void:
	for wert: int in [-1, GRENZE_UNGUELTIG_S]:
		var kern: Kern = _kern(FakeUhr.new(wert))

		kern.zeit_pruefen()

		assert_bool(kern.rechnet()).is_false()
		assert_bool(kern.ja_angeboten()).is_false()
		assert_bool(kern.uhr_ungueltig()).is_true()
		assert_str(String(kern.kern_status().grund)).is_equal("ungueltige_geraeteuhr")
		assert_int(kern.spielzeit_s()).is_equal(SPIELZEIT_S)
		assert_int(kern.abwesenheit_s()).is_equal(0)
		assert_bool(kern.auf_zielzeit_vorruecken()).is_false()


func test_ac26_uhr_hinter_spielzeit_null_scheiben_live_kommando_mit_spielzeit() -> void:
	var kern: Kern = _kern(FakeUhr.new(SPIELZEIT_S - 1000))

	kern.zeit_pruefen()

	assert_int(kern.scheiben_geplant()).is_equal(0)
	assert_str(String(kern.zustand())).is_equal("live")
	assert_int(kern.zielzeit_s()).is_equal(SPIELZEIT_S)
	assert_int(kern.spielzeit_s()).is_equal(SPIELZEIT_S)
	assert_int(kern.kommando_zeitstempel()).is_equal(SPIELZEIT_S)
	assert_bool(kern.uhr_ungueltig()).is_false()


# --- Gerüst ----------------------------------------------------------------------------

func test_zustand_hat_anfangswert_laden() -> void:
	var kern: Kern = _kern(FakeUhr.new(SPIELZEIT_S))

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_str(String(kern.kern_status().zustand)).is_equal("laden")


func test_uhr_gueltig_aber_vor_der_spielzeit_liegend_bleibt_ohne_fehlergrund() -> void:
	var kern: Kern = _kern(FakeUhr.new(SPIELZEIT_S + 10))

	kern.zeit_pruefen()

	assert_bool(kern.rechnet()).is_true()
	assert_str(String(kern.kern_status().grund)).is_empty()
	assert_int(kern.abwesenheit_s()).is_equal(10)


func test_zweite_nachweis_anmeldung_ist_programmfehler() -> void:
	var kern: Kern = _kern(FakeUhr.new(SPIELZEIT_S))
	var port: NachweisPort = NachweisStub.new()

	kern.nachweis_anmelden(port)
	assert_str(kern.startfehler()).is_empty()
	kern.nachweis_anmelden(port)

	assert_str(kern.startfehler()).is_not_empty()
	assert_bool(kern.starten()).is_false()
