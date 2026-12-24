## Plätze, Neustart und Besuchssatz einer Welt mit Vorlauf (Spielstand Story 055, GDD Regel 4 und Edge Case, AC-46;
## Test-Messung AC-27; ADR-0002 §7 und §15, Nachtrag 2026-12-24). Echter Kern mit den Systemen des Hosts, den Regeldaten
## des Spiels und dem [FakeSpeicher].
extends GdUnitTestSuite

const U: int = EchterKernAufbau.UHR_START_S
const VORLAUF_S: int = 9750
## Dauer bis zum Neustart; der erste Zug der KI liegt dazwischen.
const PAUSE_S: int = 7200
const SICHERUNG_S: int = 30
const MAX_BILDER: int = 100_000
const PLAETZE: Array[StringName] = [&"A", &"B"]

var _gemeldet: Array[Array] = []


func before_test() -> void:
	_gemeldet = []


func _gebaut(uhr_s: int = U) -> EchterKernAufbau:
	var e: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(e.startfehler).is_empty()
	# Wie der Host: Frist der Sicherung im Nachholen und der Port der KI.
	e.kern.nachhol_sicherung_setzen(SICHERUNG_S)
	(e.system(&"ki") as KiReederei).kommando_port_quelle_setzen(e.kern.kommando_dienst)
	# Schwach gehalten: Sonst hielte der Kern über sein eigenes Signal den Aufbau fest.
	var schwach: WeakRef = weakref(e)
	e.kern.vorlauf_beendet.connect(func() -> void:
		var a: EchterKernAufbau = schwach.get_ref() as EchterKernAufbau
		_gemeldet.append([a.kern.spielzeit_s(), String(a.kern.zustand()), a.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)]))
	return e


func _gegruendet(vorlauf_s: int = VORLAUF_S) -> EchterKernAufbau:
	var e: EchterKernAufbau = _gebaut()
	assert_bool(e.gruenden(vorlauf_s)).is_true()
	return e


func _bis_live(e: EchterKernAufbau) -> void:
	var bilder: int = 0
	while e.kern.zustand() != KernZustand.LIVE and bilder < MAX_BILDER:
		e.kern.bild()
		bilder += 1
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LIVE))


# Spielzeit und Gründungszeit aus dem Kopf des Platzes [param name].
func _kopf(e: EchterKernAufbau, name: StringName) -> Array[int]:
	var kopf: Dictionary = (bytes_to_var(e.speicher.platz_bytes(name)) as Array)[1] as Dictionary
	return [kopf[&"spielzeit_s"] as int, kopf[&"gruendungszeit_s"] as int]


# AC-46 (a)
func test_beide_plaetze_tragen_die_gruendungssekunde() -> void:
	var e: EchterKernAufbau = _gegruendet()
	for name: StringName in PLAETZE:
		assert_array(_kopf(e, name)).is_equal([U - VORLAUF_S, U - VORLAUF_S])


# AC-46 (b): Der Stand ist der der ersten beiden Plätze; danach schloss das Spiel, bevor der Vorlauf lief.
func test_ein_neustart_ergibt_denselben_stand_wie_ohne_unterbrechung() -> void:
	var durch: EchterKernAufbau = _gebaut()
	durch.speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(durch.gruenden(VORLAUF_S)).is_true()
	var stand: LadeStand = durch.stand_sichern()
	durch.speicher.ausliefern()
	stand.kopf.gruendungszeit_s = _kopf(durch, &"A")[1]
	_bis_live(durch)
	durch.uhr.vorwaerts(PAUSE_S)
	durch.kern.zeit_pruefen()
	durch.abarbeiten()

	var neu: EchterKernAufbau = _gebaut(U + PAUSE_S)
	Laden.new(neu.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(neu.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(String(neu.kern.lade_grund())).is_empty()
	neu.abarbeiten()

	assert_int(durch.kern.spielzeit_s()).is_equal(U + PAUSE_S)
	assert_int(neu.kern.spielzeit_s()).is_equal(U + PAUSE_S)
	# Gegenprobe: In der Zeit bis dahin hat die KI gehandelt.
	assert_int(durch.kern.log_laenge()).is_greater(0)
	assert_int(neu.kern.log_laenge()).is_equal(durch.kern.log_laenge())
	assert_str(neu.summe()).is_equal(durch.summe())
	assert_int(neu.kern.gruendungszeit_s()).is_equal(U - VORLAUF_S)
	assert_int(neu.kern.fehler_wert()).is_equal(0)


# AC-46 (c)
func test_am_ende_des_vorlaufs_entsteht_genau_ein_platz() -> void:
	var e: EchterKernAufbau = _gegruendet()
	assert_int(e.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	_bis_live(e)
	assert_int(e.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	assert_array(_kopf(e, e.speicher.gewaehlter_platz() if e.speicher.gewaehlter_platz() != &"" else &"A")) \
			.is_equal([U, U - VORLAUF_S])
	assert_int(e.kern.t_platz_ok_s()).is_equal(U)


# Das Logbuch setzt seine Besuchsgrenzen, bevor der Platz entsteht (ADR-0002 §15): Der Kern meldet das Ende vorher.
func test_das_ende_des_vorlaufs_wird_einmal_vor_dem_platz_gemeldet() -> void:
	var e: EchterKernAufbau = _gegruendet()
	assert_array(_gemeldet).is_empty()
	_bis_live(e)
	assert_array(_gemeldet).is_equal([[U, "live", 0]])
	e.live(3 * SICHERUNG_S, SICHERUNG_S)
	assert_int(_gemeldet.size()).is_equal(1)


func test_auch_in_einem_zug_wird_das_ende_gemeldet() -> void:
	var e: EchterKernAufbau = _gegruendet()
	assert_bool(e.kern.auf_zielzeit_vorruecken()).is_true()
	assert_array(_gemeldet).is_equal([[U, "live", 0]])


func test_auch_scheibenweise_wird_das_ende_gemeldet() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var scheiben: int = 0
	while e.kern.zustand() == KernZustand.NACHHOLEN and scheiben < MAX_BILDER:
		e.kern.nachholen_scheibe()
		scheiben += 1
	assert_array(_gemeldet).is_equal([[U, "live", 0]])


# Die Meldung hängt nicht am Schreiben: ohne Speicher und mit einem Platz, der noch unterwegs ist.
func test_ohne_speicher_wird_das_ende_gemeldet() -> void:
	var e: EchterKernAufbau = _gebaut()
	e.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	e.kern.nachhol_sicherung_setzen(0)
	assert_bool(e.gruenden(VORLAUF_S)).is_true()
	_bis_live(e)
	assert_array(_gemeldet).is_equal([[U, "live", 0]])


# Verstecken mitten im Vorlauf: Danach rechnet der Kern bis zur Uhr weiter; das Ende kommt einmal.
func test_verstecken_im_vorlauf_meldet_das_ende_einmal() -> void:
	var e: EchterKernAufbau = _gegruendet()
	e.speicher.modus_setzen(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.VERSPAETET)
	e.kern.sichtbarkeit_setzen(false)
	assert_array(_gemeldet).is_empty()
	e.kern.sichtbarkeit_setzen(true)
	_bis_live(e)
	assert_int(_gemeldet.size()).is_equal(1)
	assert_int(_gemeldet[0][0] as int).is_equal(U)


func test_ohne_vorlauf_kommt_keine_meldung() -> void:
	var e: EchterKernAufbau = _gegruendet(0)
	e.live(2 * SICHERUNG_S, SICHERUNG_S)
	assert_array(_gemeldet).is_empty()


# Test-Messung AC-27: Der Satz trägt die Wanduhr der Bestätigung, nicht die Gründungssekunde, und bleibt der einzige.
func test_der_vorlauf_ist_kein_besuch() -> void:
	var e: EchterKernAufbau = _gebaut()
	var uhr: HostUhr = HostUhr.new(func() -> float: return float(e.uhr.jetzt_s()))
	var eingaenge: HostEingaenge = HostEingaenge.new(func() -> Variant: return -60, func() -> Variant: return "abc1234-20261224")
	var m: HostMessung = HostMessung.fuer_host(MessungEinstellungen.new(true, MessungFixture.grenzen_start(), 14), uhr,
			eingaenge, e.kern, null)
	assert_bool(e.gruenden(VORLAUF_S)).is_true()
	m.quelle().laden(m.quelle().neue_welt_wert())
	m.welt_angelegt()
	while e.kern.zustand() != KernZustand.LIVE:
		e.kern.bild()
		m.host_bild()
	m.host_bild()

	var s: MessungStand = m.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(1)
	assert_int(s.start_utc_s).is_equal(U)
	assert_int(s.besuch(0).wand_utc_s).is_equal(U)
