## Vorlauf der Gründung vor Live (Story 079, GDD AC-86, ADR-0001 Entscheidung 7 mit Nachtrag 2026-12-24): Die Welt entsteht
## um `vorlauf_s` vor der Bestätigung, der Kern rechnet diese Zeit im Nachholen und meldet erst danach Live. Echter Kern mit
## den Systemen des Hosts und den Regeldaten des Spiels.
extends GdUnitTestSuite

const U: int = EchterKernAufbau.UHR_START_S
const VORLAUF_S: int = 9750
## Dauer des Schreibens der beiden ersten Plätze.
const SCHREIBEN_S: int = 40
const MAX_BILDER: int = 100_000


func _gebaut(uhr_s: int = U) -> EchterKernAufbau:
	var e: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(e.startfehler).is_empty()
	return e


# Gründet; das Schreiben der Plätze dauert [constant SCHREIBEN_S].
func _gegruendet(vorlauf_s: int, uhr_s: int = U) -> EchterKernAufbau:
	var e: EchterKernAufbau = _gebaut(uhr_s)
	e.speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(e.gruenden(vorlauf_s)).is_true()
	e.uhr.vorwaerts(SCHREIBEN_S)
	return e


func _kommando_grund(e: EchterKernAufbau) -> StringName:
	var k: Kommando = Kommando.new()
	k.art = Investitionen.ART_REGION_ERSCHLIESSEN
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten = {Investitionen.NUTZ_REGION: 2}
	return e.kern.kommando_dienst().kommando_senden(k).grund


# Bilder bis zum ersten Live; in jedem Zustand davor lehnt der Kern Spielerkommandos ab. Liefert die Zahl der Bilder.
func _bis_live(e: EchterKernAufbau) -> int:
	var bilder: int = 0
	while e.kern.zustand() != KernZustand.LIVE and bilder < MAX_BILDER:
		assert_str(String(_kommando_grund(e))).is_equal(String(KernZustand.GRUND_NICHT_LIVE))
		e.kern.bild()
		bilder += 1
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LIVE))
	return bilder


func _oeffnungen(e: EchterKernAufbau) -> Array:
	return [e.kern.besuch().nummer(), e.kern.kern_status().oeffnen_seit]


# AC-86 (a)
func test_beim_ersten_live_steht_die_spielzeit_auf_der_bestaetigung() -> void:
	var e: EchterKernAufbau = _gegruendet(VORLAUF_S)
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LADEN))
	assert_int(e.kern.spielzeit_s()).is_equal(U - VORLAUF_S)
	assert_str(String(_kommando_grund(e))).is_equal(String(KernZustand.GRUND_NICHT_LIVE))
	e.speicher.ausliefern()
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	assert_int(e.kern.scheiben_geplant()).is_equal(-1)

	assert_int(_bis_live(e)).is_greater_equal(1)

	assert_int(e.kern.spielzeit_s()).is_equal(U)
	assert_int(e.kern.gruendungszeit_s()).is_equal(U - VORLAUF_S)
	assert_int(e.gruendung.vorlauf_s).is_equal(VORLAUF_S)
	assert_int(e.kern.fehler_wert()).is_equal(0)
	assert_int(e.kern.scheiben_geplant()).is_greater_equal(1)
	# Danach holt Live die Dauer des Schreibens auf.
	e.kern.zeit_pruefen()
	e.abarbeiten()
	assert_int(e.kern.spielzeit_s()).is_equal(U + SCHREIBEN_S)


# AC-86 (a), Wanduhr: Der Takt der Plätze in Live zählt ab der Bestätigung, nicht ab der Gründungssekunde.
func test_die_zeit_des_letzten_platzes_faellt_nicht_um_den_vorlauf_zurueck() -> void:
	var e: EchterKernAufbau = _gegruendet(VORLAUF_S)
	assert_int(e.kern.t_platz_ok_s()).is_equal(U)


# AC-86 (b)
func test_der_vorlauf_meldet_kein_zusaetzliches_oeffnen() -> void:
	var mit: EchterKernAufbau = _gegruendet(VORLAUF_S)
	var ohne: EchterKernAufbau = _gegruendet(0)
	for e: EchterKernAufbau in [mit, ohne]:
		e.speicher.ausliefern()
		_bis_live(e)
		e.kern.zeit_pruefen()
		e.abarbeiten()
	assert_array(_oeffnungen(mit)).is_equal(_oeffnungen(ohne))


# AC-86 (c)
func test_ohne_vorlauf_gibt_es_keine_scheibe() -> void:
	var e: EchterKernAufbau = _gegruendet(0)
	e.speicher.ausliefern()
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(e.kern.gruendungszeit_s()).is_equal(U)
	assert_int(e.kern.spielzeit_s()).is_equal(U)
	assert_int(e.kern._nachholen.scheiben()).is_equal(0)


# AC-86 (c): Uhr zu klein, Uhr ungültig, Vorlauf negativ. Der wirksame Wert steht in der Gründung.
func test_ein_unmoeglicher_vorlauf_gilt_als_null(uhr_s: int, vorlauf_s: int, start_s: int,
		_test_parameters := [[5000, VORLAUF_S, 5000], [-1, VORLAUF_S, 0], [U, -1, U]]) -> void:
	var e: EchterKernAufbau = _gebaut(uhr_s)
	assert_bool(e.gruenden(vorlauf_s)).is_true()
	assert_int(e.gruendung.vorlauf_s).is_equal(0)
	assert_int(e.kern.gruendungszeit_s()).is_equal(start_s)
	assert_int(e.kern.spielzeit_s()).is_equal(start_s)
	assert_int(e.kern._nachholen.scheiben()).is_equal(0)


# Grenze: Die Gründungssekunde darf 0 sein.
func test_der_vorlauf_reicht_bis_sekunde_null() -> void:
	var e: EchterKernAufbau = _gebaut(VORLAUF_S)
	assert_bool(e.gruenden(VORLAUF_S)).is_true()
	assert_int(e.gruendung.vorlauf_s).is_equal(VORLAUF_S)
	assert_int(e.kern.spielzeit_s()).is_equal(0)
	_bis_live(e)
	assert_int(e.kern.spielzeit_s()).is_equal(VORLAUF_S)


# Ohne Speicher gilt derselbe Weg.
func test_ohne_speicher_laeuft_der_vorlauf_genauso() -> void:
	var e: EchterKernAufbau = _gebaut()
	e.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	assert_bool(e.gruenden(VORLAUF_S)).is_true()
	_bis_live(e)
	assert_int(e.kern.spielzeit_s()).is_equal(U)
	assert_int(e.kern.gruendungszeit_s()).is_equal(U - VORLAUF_S)
