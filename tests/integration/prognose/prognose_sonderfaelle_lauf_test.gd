## Prognose Story 018, mit echtem Kern: Lauf und Abschluss bei gleichem Betriebsergebnis von Kandidat und Basis und bei
## ungültigem Messpunkt (GDD AC-40, AC-41). Die Wert-Quelle ist ein Double mit festen Raten je Fork (Erlös 1000 je
## Sekunde, Betrieb je Kandidat aus `_raten`); gesättigt wird ab `_saettigen_ab_m` (Sekunden ab Start). „Gleiche Forks“
## heißt hier gleiches `be` an allen Messpunkten (nicht gleiches Kommando): Die drei Kandidaten haben verschiedene Stufen des
## Kommandos, ihr gemessener Verlauf ist über die Raten gleich der Basis.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]

var _a: EchterKernAufbau
var _uhr_us: int = 0
var _saettigen_ab_m: int = -1
var _raten: Array[int] = [0, 0, 0]


# Wert-Quelle mit festen Raten: Erlös 1000 je Sekunde, Betrieb je Fork (Basis 0, Kandidat i: _raten[i]). Die Rate eines Forks
# wird beim ersten Lesen gemerkt, solange der Lauf ihn noch führt. Ab `saettigen_ab_m` ist der Wert ungültig.
class Rate extends PrognoseWertQuelle:
	var fork: KernFork
	var prognose: Prognose
	var raten: Array[int] = []
	var start_s: int = 0
	var saettigen_ab_m: int = -1
	var rate: int = -1

	func wert_kumuliert(art: StringName, t: int) -> int:
		if art == PrognoseWertQuelle.ART_ERLOES:
			return 1000 * t
		return (1000 - _betrieb()) * t

	func wert_gueltig(_art: StringName, t: int) -> bool:
		return saettigen_ab_m < 0 or t - start_s < saettigen_ab_m

	func _betrieb() -> int:
		if rate < 0:
			var lauf: Prognose.Lauf = prognose.juengster_lauf()
			var i: int = lauf.kandidaten_forks.find(fork) if lauf != null else -1
			rate = raten[i] if i >= 0 else 0
		return rate


class StrichFenster extends PrognoseStrichQuelle:
	var t_i: int = 0
	var jetzt: int = 0
	var id: int = 0

	func spielzeit_s() -> int:
		return jetzt

	func eingriffs_ids() -> Array[int]:
		var l: Array[int] = [id]
		return l

	func annahme_s(_i: int) -> int:
		return t_i


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	_saettigen_ab_m = -1
	_raten = [0, 0, 0]
	var fabrik: Callable = func(fork: KernFork) -> PrognoseWertQuelle:
		var q: Rate = Rate.new()
		q.fork = fork
		q.prognose = _p()
		q.raten = _raten
		q.start_s = fork.spielzeit_s()
		q.saettigen_ab_m = _saettigen_ab_m
		return q
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), fabrik, _messen_us)
	_p().nachweis_verdrahten(func(_k: Kommando) -> bool: return true)


func after_test() -> void:
	_a = null


func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


func _p() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in 3:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFEN[i]
		k.append(kommando)
	return k


# Bilder, bis die Bedingung [param fertig] für den jüngsten Lauf gilt.
func _bis(fertig: Callable) -> Prognose.Lauf:
	if _p().juengster_lauf() == null:
		_p().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	var n: int = 0
	while (lauf == null or not fertig.call(lauf)) and n < 5000:
		_a.kern.bild()
		lauf = _p().juengster_lauf()
		n += 1
	assert_bool(lauf != null).is_true()
	return lauf


func _bestaetigen(index: int) -> PruefErgebnis:
	var befehl: Kommando = _kandidaten()[index]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())


# Bestätigt Kandidat 0, lässt den Abschluss bis zum Ende rechnen und gibt die Eintrags-ID zurück.
func _abschluss_laufen_lassen() -> int:
	var id: int = _bestaetigen(0).eingriff_id
	assert_int(id).is_greater(0)
	var n: int = 0
	while _p().abschluss(id) != null and n < 1000:
		_p().rechner().rechnen(1_000_000_000)
		n += 1
	assert_object(_p().abschluss(id)).is_null()
	return id


# AC-1 (GDD AC-40), Lauf: Gleiches `be` von Kandidat und Basis: Stufe 0 und Delta 0 an allen Punkten, kein lohnt_ab.
func test_ac1_gleiches_be_im_lauf_ergibt_stufe_0_und_kein_lohnt_ab() -> void:
	var lauf: Prognose.Lauf = _bis(func(l: Prognose.Lauf) -> bool: return l.erreicht >= 5)
	assert_bool(lauf.ungueltig).is_false()
	for i: int in 3:
		assert_array(lauf.stufen[i]).is_equal([0, 0, 0, 0, 0])
		assert_array(lauf.deltas[i]).is_equal([0, 0, 0, 0, 0])
		var stufen: Array[int] = [0, 0, 0, 0, 0]
		assert_bool(PrognoseLohntAb.rechnen(stufen, MESSPUNKTE_S).da).is_false()


# AC-1, Strich: Nach der Annahme und dem fertigen Abschluss gibt es in der Lesesicht keinen Strich.
func test_ac1_gleiches_be_ergibt_keinen_strich() -> void:
	var fenster: StrichFenster = StrichFenster.new()
	_p().strich_quelle_verdrahten(fenster)
	_bis(func(l: Prognose.Lauf) -> bool: return l.erreicht >= 1)
	fenster.t_i = _a.kern.spielzeit_s()
	var id: int = _bestaetigen(0).eingriff_id
	fenster.id = id
	var n: int = 0
	while _p().abschluss(id) != null and n < 1000:
		_p().rechner().rechnen(1_000_000_000)
		n += 1
	var eintrag: PrognoseAblage.Eintrag = _p().ablage().eintrag(id)
	assert_bool(eintrag.vollstaendig).is_true()
	assert_int(eintrag.stufe_idx).is_equal(0)
	fenster.jetzt = fenster.t_i + 300
	var sicht: PrognoseLesesicht = _p().lesesicht() as PrognoseLesesicht
	assert_object(sicht.strich(id)).is_null()


# Positivkontrolle zu AC-1: Mit Wirkung (Kandidat 0 verliert 100 je Sekunde) ist Delta ungleich 0, die Stufe ungleich 0 und
# der Strich da; sonst wäre die Fixture inert.
func test_ac1_positivkontrolle_kandidat_mit_wirkung_hat_delta_stufe_und_strich() -> void:
	_raten = [100, 0, 0]
	var fenster: StrichFenster = StrichFenster.new()
	_p().strich_quelle_verdrahten(fenster)
	var lauf: Prognose.Lauf = _bis(func(l: Prognose.Lauf) -> bool: return l.erreicht >= 5)
	assert_array(lauf.deltas[0]).is_equal([-6000, -12000, -18000, -24000, -30000])
	assert_array(lauf.deltas[1]).is_equal([0, 0, 0, 0, 0])
	assert_int(lauf.stufen[0][4] as int).is_equal(-2)
	lauf = null
	fenster.t_i = _a.kern.spielzeit_s()
	var id: int = _abschluss_laufen_lassen()
	fenster.id = id
	fenster.jetzt = fenster.t_i + 300
	var sicht: PrognoseLesesicht = _p().lesesicht() as PrognoseLesesicht
	assert_object(sicht.strich(id)).is_not_null()
	assert_int(sicht.strich(id).stufe_idx).is_equal(-2)


# AC-2 (GDD AC-41), Lauf: Ungültig ab dem dritten Messpunkt (180 s): r = 2, die Stufen der gültigen Punkte bleiben.
func test_ac2_ungueltiger_messpunkt_haelt_den_lauf_bei_r_2() -> void:
	_raten = [100, 0, 0]
	_saettigen_ab_m = 180
	var lauf: Prognose.Lauf = _bis(func(l: Prognose.Lauf) -> bool: return l.ungueltig)
	assert_int(lauf.erreicht).is_equal(2)
	assert_bool(lauf.hat_arbeit()).is_false()
	assert_array(lauf.deltas[0]).is_equal([-6000, -12000])
	assert_array(lauf.stufen[0]).is_equal([-2, -2])
	assert_array(lauf.erl_basis).is_equal([60000, 120000])


# AC-2, Bestätigen nach dem ungültigen Punkt: Eintrag mit „ungültig“ und „unvollständig“, kein laufender Abschluss.
func test_ac2_eintrag_aus_ungueltigem_lauf_traegt_beide_flags() -> void:
	_raten = [100, 0, 0]
	_saettigen_ab_m = 180
	_bis(func(l: Prognose.Lauf) -> bool: return l.ungueltig)
	var ergebnis: PruefErgebnis = _bestaetigen(0)
	assert_bool(ergebnis.angenommen).is_true()
	var id: int = ergebnis.eingriff_id
	var eintrag: PrognoseAblage.Eintrag = _p().ablage().eintrag(id)
	assert_int(eintrag.erreicht).is_equal(2)
	assert_array(eintrag.delta).is_equal([-6000, -12000])
	assert_int(eintrag.stufe_idx).is_equal(-2)
	assert_int(eintrag.lohnt_ab_idx).is_equal(-1)
	assert_bool(eintrag.ungueltig).is_true()
	assert_bool(eintrag.vollstaendig).is_false()
	assert_object(_p().abschluss(id)).is_null()


# AC-2, Abschluss: Bestätigen nach dem ersten Messpunkt; der Abschluss trifft den ungültigen Punkt, misst nicht weiter und
# endet unvollständig. Die Stufe stammt vom letzten gültigen Punkt (Punkt 2), lohnt_ab aus r = 2 Punkten entfällt (j* = r).
func test_ac2_abschluss_trifft_ungueltigen_punkt_und_endet_unvollstaendig() -> void:
	_raten = [100, 0, 0]
	_saettigen_ab_m = 180
	_bis(func(l: Prognose.Lauf) -> bool: return l.erreicht >= 1)
	var id: int = _abschluss_laufen_lassen()
	var eintrag: PrognoseAblage.Eintrag = _p().ablage().eintrag(id)
	assert_int(eintrag.erreicht).is_equal(2)
	assert_array(eintrag.delta).is_equal([-6000, -12000])
	assert_array(eintrag.erl_basis).is_equal([60000, 120000])
	assert_int(eintrag.stufe_idx).is_equal(-2)
	assert_int(eintrag.lohnt_ab_idx).is_equal(-1)
	assert_bool(eintrag.ungueltig).is_true()
	assert_bool(eintrag.vollstaendig).is_false()
