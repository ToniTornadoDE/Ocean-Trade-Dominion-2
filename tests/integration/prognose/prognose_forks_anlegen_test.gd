## Prognose Story 008: AC-1 bis AC-3 (n + 1 Forks je Lauf, Ablehnung im Fork, gemeinsamer Seed) gegen die echte
## Prognose und den echten Kern ([EchterKernAufbau]). Die Oberfläche (Oberflächen-Double) liefert geprüfte Kandidaten.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const OBERFLAECHE: GDScript = preload("res://tests/fixtures/prognose/prognose_oberflaechen_double.gd")

const SPIELER: int = 1
## Stufen, die der Fork für die bestückte Linie annimmt (Stufe 1 ist der Stand und wird abgelehnt: `takt_unveraendert`).
const STUFEN: Array[int] = [0, 2, 3]

var _a: EchterKernAufbau
var _p: Prognose


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_p = _a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(_p)


# Ein Taktwechsel auf [param linie] mit [param stufe]; der Fork nimmt ihn an, wenn die Linie dort besteht.
func _takt(linie: int, stufe: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
	return k


func _drei() -> Array[Kommando]:
	return [_takt(EchterKernAufbau.LINIE, STUFEN[0]), _takt(EchterKernAufbau.LINIE, STUFEN[1]),
			_takt(EchterKernAufbau.LINIE, STUFEN[2])]


func _lauf(kandidaten: Array[Kommando]) -> Prognose.Lauf:
	_p.lauf_anfordern(&"linie", kandidaten, &"oeffnen")
	_p.anforderungen_verarbeiten(_a.kern)
	assert_int(_p.laeufe().size()).is_equal(1)
	return _p.laeufe()[0]


func _log_groesse(fork: KernFork) -> int:
	return fork.log_groesse()


# AC-1 (GDD AC-6): 3 Kandidaten ergeben 4 Forks vom selben Stand; 1 Basis ohne Kommando, 3 Kandidaten mit je einem.
func test_drei_kandidaten_legen_vier_forks_vom_selben_stand_an() -> void:
	var log_haupt: int = _a.kern.log_laenge()
	var lauf: Prognose.Lauf = _lauf(_drei())
	assert_int(_p.forks_angelegt()).is_equal(4)
	assert_object(lauf.fork).is_not_null()
	assert_int(lauf.kandidaten_forks.size()).is_equal(3)
	assert_int(lauf.fork.spielzeit_s()).is_equal(lauf.start_s)
	assert_int(_log_groesse(lauf.fork)).is_equal(log_haupt)
	for i: int in 3:
		var fork: KernFork = lauf.kandidaten_forks[i]
		assert_object(fork).is_not_null()
		assert_int(fork.spielzeit_s()).is_equal(lauf.start_s)
		assert_int(_log_groesse(fork)).is_equal(log_haupt + 1)
		assert_bool(lauf.ist_prognostizierbar(i)).is_true()


# AC-1: Das Kandidatenkommando liegt in der Startsekunde im Log des eigenen Forks, nicht im Hauptverlauf.
func test_kandidatenkommando_wirkt_in_der_startsekunde_nur_im_eigenen_fork() -> void:
	var summe: String = _a.summe()
	var log_haupt: int = _a.kern.log_laenge()
	var lauf: Prognose.Lauf = _lauf(_drei())
	assert_int(_a.kern.log_laenge()).is_equal(log_haupt)
	assert_str(_a.summe()).is_equal(summe)
	for i: int in 3:
		var eintraege: Array[LogEintrag] = lauf.kandidaten_forks[i].register.log_lesen(log_haupt, 10)
		assert_int(eintraege.size()).is_equal(1)
		assert_int(eintraege[0].zeit).is_equal(lauf.start_s)
		assert_int(int(eintraege[0].nutzdaten[Liniennetz.NUTZ_STUFE])).is_equal(STUFEN[i])
	assert_array(lauf.fork.register.log_lesen(log_haupt, 10)).is_empty()


# AC-1: Jeder Fork hat eigene Zustände; ein Eingriff in einen Fork berührt die anderen nicht.
func test_forks_eines_laufs_sind_voneinander_unabhaengig() -> void:
	var lauf: Prognose.Lauf = _lauf(_drei())
	var alle: Array[KernFork] = [lauf.fork]
	alle.append_array(lauf.kandidaten_forks)
	for i: int in alle.size():
		for j: int in range(i + 1, alle.size()):
			assert_bool(alle[i] == alle[j]).is_false()
			assert_bool(alle[i].systeme()[0] == alle[j].systeme()[0]).is_false()


# AC-2 (GDD AC-7): Lehnt der Fork Kandidat 2 ab, ist nur dieser nicht prognostizierbar.
func test_ablehnung_im_fork_betrifft_nur_den_abgelehnten_kandidaten() -> void:
	var geliefert: Array[Kommando] = [
		_takt(EchterKernAufbau.LINIE, 0), _takt(EchterKernAufbau.LINIE, 1), _takt(EchterKernAufbau.LINIE, 3)]
	var lauf: Prognose.Lauf = _lauf(geliefert)
	assert_int(_p.forks_angelegt()).is_equal(4)
	assert_bool(lauf.ist_prognostizierbar(0)).is_true()
	assert_bool(lauf.ist_prognostizierbar(1)).is_false()
	assert_bool(lauf.ist_prognostizierbar(2)).is_true()
	assert_object(lauf.kandidaten_forks[1]).is_null()
	assert_object(lauf.kandidaten_forks[0]).is_not_null()
	assert_object(lauf.kandidaten_forks[2]).is_not_null()
	assert_int(lauf.kandidaten.size()).is_equal(3)


# AC-2: Ein außerhalb der Reichweite liegender Index ist nicht prognostizierbar, nie ein Fehler.
func test_index_ausserhalb_ist_nicht_prognostizierbar() -> void:
	var lauf: Prognose.Lauf = _lauf(_drei())
	assert_bool(lauf.ist_prognostizierbar(-1)).is_false()
	assert_bool(lauf.ist_prognostizierbar(3)).is_false()


# AC-3 (GDD AC-10): Alle 4 Forks tragen denselben Ersatz-Seed aus Startsekunde und Log-Länge; keiner den Welt-Seed.
func test_alle_forks_teilen_den_prognose_seed_und_keiner_den_welt_seed() -> void:
	var log_haupt: int = _a.kern.log_laenge()
	var lauf: Prognose.Lauf = _lauf(_drei())
	var erwartet: int = KernFork.prognose_seed(_a.kern.welt_seed(), lauf.start_s, log_haupt)
	assert_int(lauf.seed).is_equal(erwartet)
	assert_int(erwartet).is_not_equal(_a.kern.welt_seed())
	var alle: Array[KernFork] = [lauf.fork]
	alle.append_array(lauf.kandidaten_forks)
	assert_int(alle.size()).is_equal(4)
	for fork: KernFork in alle:
		assert_int(fork.seed_wirksam()).is_equal(erwartet)


# AC-3: Der Zufallszähler des Hauptverlaufs bleibt unverändert.
func test_zufall_des_hauptverlaufs_bleibt_unveraendert() -> void:
	var vorher: Array = _a.kern.fork(&"probe", 0).zufall_zustand().als_liste()
	_lauf(_drei())
	var nachher: Array = _a.kern.fork(&"probe", 0).zufall_zustand().als_liste()
	assert_array(nachher).is_equal(vorher)


# Guardrail ADR-0006 §4: höchstens 4 Lauf-Forks; liefert der Filter mehr, bleiben Basis und 3 Kandidaten.
func test_hoechstens_vier_forks_je_lauf() -> void:
	var viele: Array[Kommando] = []
	for i: int in 6:
		viele.append(_takt(EchterKernAufbau.LINIE, 2 + i % 2))
	var lauf: Prognose.Lauf = _lauf(viele)
	assert_int(_p.forks_angelegt()).is_less_equal(Prognose.LAUF_FORKS_MAX)
	assert_int(1 + lauf.kandidaten_forks.size()).is_less_equal(Prognose.LAUF_FORKS_MAX)


# Guardrail ADR-0006 §4: Ein neuer Lauf mit 4 Forks verdrängt den ältesten; die Lauf-Forks bleiben bei höchstens 4.
# Das Ersetzen eines laufenden Laufs nach GDD Regel 2 folgt mit Story 011.
func test_neuer_lauf_verdraengt_den_aeltesten_bei_der_obergrenze() -> void:
	_lauf(_drei())
	_p.lauf_anfordern(&"linie", _drei(), &"wahl")
	_p.anforderungen_verarbeiten(_a.kern)
	assert_int(_p.laeufe().size()).is_equal(1)
	assert_int(_p.laeufe()[0].nummer).is_equal(2)
	assert_int(_p.forks_angelegt()).is_equal(8)
