## Prognose Story 022: Die Forks eines Laufs werden nach `lauf_verwerfen` und nach dem Abschluss frei (GDD prognose.md,
## ADR-0006 §2, ADR-0005 §3). Belegt per [WeakRef] am echten Kern ([EchterKernAufbau]) mit der Verdrahtung des
## Produktionsstarts: Fork-Fabrik mit Brennpunkte-Adaptern und Wert-Quelle [PrognoseWirtschaftQuelle].
## Der Test hält nie selbst einen Fork: Ein `assert_object(fork)` vor dem [WeakRef]-Check hielte eine Referenz und täuschte
## ein Leck vor; die Verweise liegen nur in [WeakRef]s und werden als Zahl der Lebenden gezählt.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]

var _a: EchterKernAufbau
var _uhr_us: int = 0


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), _quelle_bauen, _messen_us)
	_p().nachweis_verdrahten(func(_k: Kommando) -> bool: return true)


func after_test() -> void:
	_a = null


func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


# Wie im Produktionsstart: Wert-Quelle über die Lesesicht der Wirtschaft im Fork.
func _quelle_bauen(fork: KernFork) -> PrognoseWertQuelle:
	return PrognoseWirtschaftQuelle.new(fork)


func _p() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten(anzahl: int = 3) -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in anzahl:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFEN[i]
		k.append(kommando)
	return k


# Startet einen Lauf mit 3 Kandidaten und rechnet, bis er [param r] Messpunkte erreicht hat (0: gleich nach dem Anlegen).
func _lauf_bis(r: int) -> void:
	_p().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_a.kern.bild()
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	var n: int = 0
	while lauf != null and lauf.erreicht < r and n < 5000:
		_a.kern.bild()
		lauf = _p().juengster_lauf()
		n += 1
	assert_bool(_p().juengster_lauf() != null and _p().juengster_lauf().erreicht >= r).is_true()


# WeakRefs auf den jüngsten Lauf (Index 0) und alle seine aktiven Forks; kein Verweis bleibt im Test.
func _refs_des_laufs() -> Array[WeakRef]:
	var refs: Array[WeakRef] = []
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	refs.append(weakref(lauf))
	for fork: KernFork in lauf.aktive_forks():
		refs.append(weakref(fork))
	return refs


# Zahl der Forks des jüngsten Laufs (aktive Forks) und Basis-Fork plus Kandidaten-Forks.
func _lebende(refs: Array[WeakRef]) -> int:
	var n: int = 0
	for r: WeakRef in refs:
		if r.get_ref() != null:
			n += 1
	return n


# Eine Zahl je Kandidat: lebt der Kandidaten-Fork noch (Index in Reihenfolge der Kandidaten ab 1 in den Refs)?
func _fork_refs(lauf: Prognose.Lauf, nur_kandidaten_index: int) -> Array[WeakRef]:
	var refs: Array[WeakRef] = []
	if nur_kandidaten_index < 0:
		refs.append(weakref(lauf.fork))
		return refs
	refs.append(weakref(lauf.kandidaten_forks[nur_kandidaten_index]))
	refs.append(weakref(lauf.kandidaten_brennpunkte[nur_kandidaten_index]))
	return refs


# AC-1: Lauf ohne Messung; nach `lauf_verwerfen` sind der Lauf und alle 4 Forks frei.
func test_ac1_lauf_verwerfen_ohne_messung_gibt_lauf_und_forks_frei() -> void:
	_lauf_bis(0)
	var refs: Array[WeakRef] = _refs_des_laufs()
	assert_int(refs.size()).is_equal(5)
	assert_int(_lebende(refs)).is_equal(5)
	_p().lauf_verwerfen(&"test")
	assert_int(_lebende(refs)).is_equal(0)


# AC-1: Lauf nach einer Messung (erreicht >= 1); nach `lauf_verwerfen` sind der Lauf und alle 4 Forks frei.
func test_ac1_lauf_verwerfen_nach_messung_gibt_lauf_und_forks_frei() -> void:
	_lauf_bis(1)
	var refs: Array[WeakRef] = _refs_des_laufs()
	assert_int(refs.size()).is_equal(5)
	assert_int(_lebende(refs)).is_equal(5)
	_p().lauf_verwerfen(&"test")
	assert_int(_lebende(refs)).is_equal(0)


# AC-2: Nach der Annahme leben nur die 2 Forks des Abschlusses; nach dessen Ende ist auch das frei.
func test_ac2_annahme_und_abschluss_geben_alle_forks_frei() -> void:
	_lauf_bis(1)
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	var kandidat_refs: Array[WeakRef] = _fork_refs(lauf, 1)
	var rest: Array[WeakRef] = _fork_refs(lauf, 0)
	rest.append_array(_fork_refs(lauf, 2))
	var basis: Array[WeakRef] = _fork_refs(lauf, -1)
	lauf = null
	# Vorher leben alle: 2 (Fork und Adapter) je Kandidat, Basis-Fork.
	assert_int(_lebende(kandidat_refs)).is_equal(2)
	assert_int(_lebende(rest)).is_equal(4)
	assert_int(_lebende(basis)).is_equal(1)
	var befehl: Kommando = _kandidaten()[1]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_true()
	var id: int = ergebnis.eingriff_id
	var p: Prognose = _p()
	assert_int(p.abschluss_forks()).is_equal(2)
	# Die Forks der anderen Kandidaten sind frei, Basis und angenommener Kandidat leben im Abschluss.
	assert_int(_lebende(rest)).is_equal(0)
	# kandidat_refs[0] ist der Fork, [1] der Adapter des Laufs (fällt mit dem Lauf weg).
	assert_bool(kandidat_refs[0].get_ref() != null).is_true()
	assert_bool(kandidat_refs[1].get_ref() == null).is_true()
	assert_int(_lebende(basis)).is_equal(1)
	var n: int = 0
	while p.abschluss(id) != null and n < 1000:
		p.rechner().rechnen(1_000_000_000)
		n += 1
	assert_bool(p.abschluss(id) == null).is_true()
	assert_int(_lebende(kandidat_refs)).is_equal(0)
	assert_int(_lebende(basis)).is_equal(0)


# AC-4: Der Zyklus Prognose -> Lauf-Rechner -> Prognose ist nicht ursächlich für festgehaltene Forks (die Forks sind oben
# frei, obwohl der Zyklus besteht); er hielte aber die Prognose selbst. Nach dem Lösen des Kerns ist sie frei.
func test_ac4_prognose_ist_nach_dem_loesen_des_kerns_frei() -> void:
	_lauf_bis(1)
	var ref: WeakRef = weakref(_p())
	assert_bool(ref.get_ref() != null).is_true()
	var kern_ref: WeakRef = weakref(_a.kern)
	_a.kern = null
	_a = null
	assert_bool(kern_ref.get_ref() == null).is_true()
	assert_bool(ref.get_ref() == null).is_true()
