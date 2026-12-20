## Prognose Story 009: AC-1 bis AC-4 (Lauf-Rechner reihum, Messkonvention, Zustände, Lesesicht über das Register)
## gegen die echte Prognose und den echten Kern ([EchterKernAufbau]). Die Wert-Quelle je Fork ist ein Double mit linearen
## Raten; die Uhr des Rechners ist eine Zählung je Aufruf (nie Wanduhr, ADR-0008).
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")

const SPIELER: int = 1
## Kurze Messpunkte für die schnellen Tests; die Vorgaben des GDD (3 600 bis 172 800) prüft ein eigener Test.
const MESSPUNKTE_KURZ: Array[int] = [120, 360, 720]
## Messpunkte, die die Standardscheibe von 60 s nicht teilen.
const MESSPUNKTE_UNGLATT: Array[int] = [100, 250, 410]
const TICK_US: int = 1000
const STUFEN: Array[int] = [0, 2, 3]


## Wert-Quelle mit linearen Raten je Sekunde; [member probe] bekommt jeden Aufruf (Art, Sekunde, Fork).
class Rate extends PrognoseWertQuelle:
	var fork: KernFork
	var erloes_je_s: int = 0
	var betrieb_je_s: int = 0
	var probe: Callable
	## Liefert beim Lesen den Betrieb je Sekunde des Forks; die Quelle entsteht schon beim Anlegen des Laufs, wenn die
	## Kandidaten-Forks noch nicht in `Lauf.kandidaten_forks` stehen.
	var betrieb_quelle: Callable

	func wert_kumuliert(art: StringName, t: int) -> int:
		if probe.is_valid():
			probe.call(art, t, fork)
		if betrieb_quelle.is_valid():
			betrieb_je_s = betrieb_quelle.call(fork)
		if art == PrognoseWertQuelle.ART_ERLOES:
			return erloes_je_s * t
		return (erloes_je_s - betrieb_je_s) * t

	func wert_gueltig(_art: StringName, _t: int) -> bool:
		return true


var _a: EchterKernAufbau
var _p: Prognose
var _uhr: int = 0
var _raten: Array[int] = [-100, 20, 0]
var _probe: Callable
var _lauf: Prognose.Lauf


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_p = _a.kern.prognose as Prognose
	_uhr = 0
	_probe = Callable()
	_raten = [-100, 20, 0]


func _takt(stufe: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
	return k


func _drei() -> Array[Kommando]:
	return [_takt(STUFEN[0]), _takt(STUFEN[1]), _takt(STUFEN[2])]


# Der Basis-Fork hat Erlös 1000 je Sekunde, die Kandidaten die Raten des Tests als Betriebsergebnis-Abweichung.
func _quelle(fork: KernFork) -> PrognoseWertQuelle:
	var q: Rate = Rate.new()
	q.fork = fork
	q.erloes_je_s = 1000
	q.betrieb_je_s = 1000
	q.probe = _probe
	q.betrieb_quelle = _betrieb_je_s
	return q


func _betrieb_je_s(fork: KernFork) -> int:
	if _lauf != null:
		for i: int in _lauf.kandidaten_forks.size():
			if _lauf.kandidaten_forks[i] == fork:
				return 1000 - _raten[i]
	return 1000


func _messen_us() -> int:
	_uhr += TICK_US
	return _uhr


func _starten(kurz: bool = true, kandidaten: Array[Kommando] = [], messpunkte: Array[int] = MESSPUNKTE_KURZ) -> Prognose.Lauf:
	EINSTELLUNGEN.verdrahten(_p, messpunkte if kurz else ([] as Array[int]), _quelle, _messen_us)
	# 50 teilt die Messpunkte nicht: Ohne Barriere am Messpunkt liefe ein Fork über ihn hinaus.
	_p.scheibe_s = 50
	_p.lauf_anfordern(&"linie", _drei() if kandidaten.is_empty() else kandidaten, &"oeffnen")
	_p.anforderungen_verarbeiten(_a.kern)
	_lauf = _p.laeufe()[0]
	return _lauf


func _alle_forks(lauf: Prognose.Lauf) -> Array[KernFork]:
	var forks: Array[KernFork] = [lauf.fork]
	for f: KernFork in lauf.kandidaten_forks:
		if f != null:
			forks.append(f)
	return forks


func _erreicht(lauf: Prognose.Lauf, fork: KernFork) -> int:
	var n: int = 0
	for m: int in lauf.messpunkte_s:
		if fork.spielzeit_s() >= lauf.start_s + m:
			n += 1
	return n


# AC-1 (GDD AC-19): Nach jeder Scheibe hat kein Fork Messpunkt j + 1 erreicht, solange ein anderer j nicht erreicht hat.
func test_reihum_kein_fork_laeuft_einem_anderen_einen_messpunkt_voraus() -> void:
	var lauf: Prognose.Lauf = _starten()
	var rechner: RechenPlaner.PrognoseRechner = _p.rechner()
	var scheiben: int = 0
	while rechner.hat_arbeit() and scheiben < 100000:
		rechner.rechnen(2 * TICK_US)
		scheiben += 1
		var kleinste: int = 99
		var groesste: int = 0
		for fork: KernFork in _alle_forks(lauf):
			kleinste = mini(kleinste, _erreicht(lauf, fork))
			groesste = maxi(groesste, _erreicht(lauf, fork))
		assert_int(groesste).is_less_equal(kleinste + 1)
	assert_int(scheiben).is_greater(3)
	for fork: KernFork in _alle_forks(lauf):
		assert_int(fork.spielzeit_s()).is_equal(lauf.start_s + MESSPUNKTE_KURZ[2])


# AC-1: Mit den Vorgaben des GDD enden alle Forks bei horizont_s = 172 800.
func test_vorgaben_des_gdd_enden_bei_172800() -> void:
	var lauf: Prognose.Lauf = _starten(false)
	assert_array(lauf.messpunkte_s).is_equal([3600, 14400, 43200, 86400, 172800] as Array[int])
	var rechner: RechenPlaner.PrognoseRechner = _p.rechner()
	rechner.rechnen(1_000_000_000)
	for fork: KernFork in _alle_forks(lauf):
		assert_int(fork.spielzeit_s()).is_equal(lauf.start_s + 172800)
	assert_bool(rechner.hat_arbeit()).is_false()


# AC-2 (GDD AC-15): Die Messung liest in der Messsekunde erst nach allen Ereignissen dieser Sekunde.
func test_messung_liest_nach_allen_ereignissen_der_messsekunde() -> void:
	var gelesen: Array[int] = []
	var fehl: Array[int] = []
	_probe = func(_art: StringName, t: int, fork: KernFork) -> void:
		if t == fork.spielzeit_s():
			gelesen.append(t)
			var naechstes: Ereignis = fork.als_verlauf().schlange.vorschau()
			if naechstes != null and naechstes.zeit <= t:
				fehl.append(t)
	var lauf: Prognose.Lauf = _starten()
	_p.rechner().rechnen(1_000_000_000)
	for m: int in MESSPUNKTE_KURZ:
		assert_bool(gelesen.has(lauf.start_s + m)).is_true()
	assert_array(fehl).is_empty()


# AC-3 (GDD Zustände): Rechnet nach dem Anlegen, Reift am ersten Messpunkt (erstanzeige), Fertig am letzten.
func test_zustaende_rechnet_reift_fertig_und_die_lesesicht_zeigt_die_stufen() -> void:
	var lauf: Prognose.Lauf = _starten()
	var rechner: RechenPlaner.PrognoseRechner = _p.rechner()
	var sicht: PrognoseLesesicht = _sicht()
	assert_str(String(sicht.zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RECHNET))
	assert_bool(rechner.erstanzeige()).is_false()
	var zustaende: Array[StringName] = [sicht.zustand]
	while rechner.hat_arbeit():
		rechner.rechnen(2 * TICK_US)
		sicht = _sicht()
		if sicht.zustand != zustaende[zustaende.size() - 1]:
			zustaende.append(sicht.zustand)
			if sicht.zustand == PrognoseLesesicht.ZUSTAND_REIFT:
				assert_bool(rechner.erstanzeige()).is_true()
				assert_int(lauf.erreicht).is_equal(1)
	assert_array(zustaende).is_equal([PrognoseLesesicht.ZUSTAND_RECHNET, PrognoseLesesicht.ZUSTAND_REIFT,
			PrognoseLesesicht.ZUSTAND_FERTIG] as Array[StringName])
	assert_int(sicht.anforderungsnummer).is_equal(lauf.nummer)
	# Erlös 1000 je Sekunde, m = 720: basis_m = 720 000. Raten -100, 20, 0 ergeben -72 000 (mittel), 14 400 (klein), 0.
	assert_int(sicht.kandidaten[0].stufe_idx).is_equal(-2)
	assert_int(sicht.kandidaten[1].stufe_idx).is_equal(1)
	assert_int(sicht.kandidaten[2].stufe_idx).is_equal(0)
	assert_array(lauf.stufen[0]).is_equal([-2, -2, -2] as Array)
	assert_int(lauf.deltas[0][2]).is_equal(-72000)
	assert_int(lauf.erl_basis[2]).is_equal(720000)
	assert_bool(sicht.kandidaten[0].vorlaeufig).is_false()


# AC-3: Ein im Fork abgelehnter Kandidat zeigt keine Prognose und hält die anderen nicht auf.
func test_abgelehnter_kandidat_hat_keine_stufe_und_haelt_die_anderen_nicht_auf() -> void:
	var geliefert: Array[Kommando] = [_takt(STUFEN[0]), _takt(1), _takt(STUFEN[2])]
	var lauf: Prognose.Lauf = _starten(true, geliefert)
	_p.rechner().rechnen(1_000_000_000)
	var sicht: PrognoseLesesicht = _sicht()
	assert_str(String(sicht.zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_FERTIG))
	assert_bool(sicht.kandidaten[1].erreicht).is_false()
	assert_bool(sicht.kandidaten[1].keine_prognose).is_true()
	assert_bool(sicht.kandidaten[0].erreicht).is_true()
	assert_bool(sicht.kandidaten[2].erreicht).is_true()
	assert_array(lauf.stufen[1]).is_empty()


# Ohne verdrahtete Messung startet kein Lauf: Nummer ja, Fork nein, Sicht Ruht. Der Produktionsstart verdrahtet sie
# (Story 020), der Test löst sie wieder.
func test_ohne_messung_startet_kein_lauf_und_die_sicht_bleibt_ruht() -> void:
	_p.messung_verdrahten(Callable(), Callable())
	var nummer: int = _p.lauf_anfordern(&"linie", _drei(), &"oeffnen")
	_p.anforderungen_verarbeiten(_a.kern)
	assert_int(nummer).is_equal(1)
	assert_int(_p.forks_angelegt()).is_equal(0)
	assert_bool(_p.rechner().hat_arbeit()).is_false()
	assert_str(String(_sicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(_sicht().anforderungsnummer).is_equal(nummer)


# AC-4: Die Sicht trägt die Snapshot-ID und die Spielzeit des Snapshots; das Register liefert die Prognose nicht.
func test_sicht_traegt_snapshot_id_und_das_register_liefert_sie_nicht() -> void:
	_starten()
	var port: LesesichtPort = _a.kern.lesesicht_port()
	var snap: Snapshot = port.snapshot()
	var sicht: Lesesicht = port.prognose_lesen(snap)
	assert_int(sicht.snapshot_id).is_equal(snap.snapshot_id)
	assert_int(sicht.snapshot_id).is_greater(-1)
	assert_int(sicht.gueltig_ab_s).is_equal(snap.spielzeit_s)
	assert_object(_a.kern.lesesicht_register().sicht(&"prognose")).is_null()


# Reihum auch mit Messpunkten, die die Scheibe nicht teilen (Standardscheibe 60 s).
func test_reihum_mit_messpunkten_die_die_scheibe_nicht_teilt() -> void:
	var lauf: Prognose.Lauf = _starten(true, [], MESSPUNKTE_UNGLATT)
	_p.scheibe_s = 60
	var rechner: RechenPlaner.PrognoseRechner = _p.rechner()
	var scheiben: int = 0
	while rechner.hat_arbeit() and scheiben < 100000:
		rechner.rechnen(2 * TICK_US)
		scheiben += 1
		var kleinste: int = 99
		var groesste: int = 0
		for fork: KernFork in _alle_forks(lauf):
			kleinste = mini(kleinste, _erreicht(lauf, fork))
			groesste = maxi(groesste, _erreicht(lauf, fork))
		assert_int(groesste).is_less_equal(kleinste + 1)
	for fork: KernFork in _alle_forks(lauf):
		assert_int(fork.spielzeit_s()).is_equal(lauf.start_s + 410)
	assert_int(lauf.erreicht).is_equal(3)


# Fortschrittsgarantie: Steht ein Fork am Halt, endet der Lauf fehlerhaft und zählt, statt ewig zu laufen.
func test_stehender_fork_beendet_den_lauf_fehlerhaft() -> void:
	var lauf: Prognose.Lauf = _starten()
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = lauf.start_s
	lauf.kandidaten_forks[0].halt_setzen(halt)
	var rechner: RechenPlaner.PrognoseRechner = _p.rechner()
	rechner.rechnen(1_000_000_000)
	assert_bool(lauf.fehlerhaft).is_true()
	assert_bool(rechner.hat_arbeit()).is_false()
	assert_int(_p.lauf_rechner().stillstaende).is_equal(1)
	assert_int(lauf.erreicht).is_less(3)
	assert_str(String(_sicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))


# Messpunkte gehören dem Lauf: Neue Einstellungen mitten im Lauf ändern ihn nicht.
func test_neue_einstellungen_aendern_einen_laufenden_lauf_nicht() -> void:
	var lauf: Prognose.Lauf = _starten()
	_p.einstellungen_setzen(EINSTELLUNGEN.einstellungen([10, 20] as Array[int]))
	_p.rechner().rechnen(1_000_000_000)
	assert_array(lauf.messpunkte_s).is_equal(MESSPUNKTE_KURZ)
	assert_int(lauf.erreicht).is_equal(3)
	assert_int(_sicht().kandidaten[0].stufe_idx).is_equal(-2)


# AC-4: Die Lesesicht kommt über den LesesichtPort (nicht über das Register, ADR-0005 §7), mit Zustand und Nummer.
func test_lesesicht_ueber_den_port_ruht_wartet_und_laeuft() -> void:
	EINSTELLUNGEN.verdrahten(_p, MESSPUNKTE_KURZ, _quelle, _messen_us)
	var leer: PrognoseLesesicht = _sicht()
	assert_str(String(leer.zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(leer.anforderungsnummer).is_equal(0)
	var nummer: int = _p.lauf_anfordern(&"linie", _drei(), &"oeffnen")
	var wartet: PrognoseLesesicht = _sicht()
	assert_str(String(wartet.zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(wartet.anforderungsnummer).is_equal(nummer)
	assert_int(wartet.kandidaten.size()).is_equal(3)
	_p.anforderungen_verarbeiten(_a.kern)
	assert_str(String(_sicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RECHNET))
	assert_int(_sicht().anforderungsnummer).is_equal(nummer)
	# Ohne Kandidat: keine Anforderung, aber die Nummer; die Sicht meldet Ruht mit ihr.
	var leer_nummer: int = _p.lauf_anfordern(&"linie", [] as Array[Kommando], &"wahl")
	assert_str(String(_sicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(_sicht().anforderungsnummer).is_equal(leer_nummer)


# AC-4: Die Sicht ist eine reine Funktion: Lesen ändert Prüfsumme und Log des Hauptverlaufs nicht.
func test_lesen_der_sicht_aendert_den_hauptverlauf_nicht() -> void:
	_starten()
	var summe: String = _a.summe()
	var log_n: int = _a.kern.log_laenge()
	for i: int in 3:
		_sicht()
	assert_str(_a.summe()).is_equal(summe)
	assert_int(_a.kern.log_laenge()).is_equal(log_n)


func _sicht() -> PrognoseLesesicht:
	var port: LesesichtPort = _a.kern.lesesicht_port()
	var s: Lesesicht = port.prognose_lesen(port.snapshot())
	assert_object(s).is_not_null()
	return s as PrognoseLesesicht
