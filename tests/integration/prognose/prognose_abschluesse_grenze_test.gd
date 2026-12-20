## Prognose Story 014 mit echtem Kern: Die vierte Annahme mit eigenem Nachweis beendet den ältesten Abschluss bei
## `abschluesse_max` = 3 als „Abgelegt unvollständig“ (GDD AC-50 Laufzeitteil); Pausiert beendet alle (GDD AC-28).
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]

var _a: EchterKernAufbau
var _uhr_us: int = 0
# Eingriffs-ID zu den WeakRefs auf Basis- und Kandidaten-Fork des Abschlusses; der Test hält nie selbst einen Fork.
var _fork_refs: Dictionary = {}


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), Callable(), _messen_us)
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
	for stufe: int in STUFEN:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
		k.append(kommando)
	return k


# Neuer Lauf, dann Kandidat [param index] als Spielereingriff bestätigen; gibt die Eingriffs-ID zurück.
func _annehmen(a: EchterKernAufbau, index: int, merken: bool = false) -> int:
	var p: Prognose = a.kern.prognose as Prognose
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	a.kern.bild()
	var refs: Array[WeakRef] = []
	if merken:
		var lauf: Prognose.Lauf = p.juengster_lauf()
		refs.append(weakref(lauf.fork))
		refs.append(weakref(lauf.kandidaten_forks[index]))
		lauf = null
	var befehl: Kommando = _kandidaten()[index]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = a.kern.zwischenstand_ablauf().senden(befehl, a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_true()
	if merken:
		_fork_refs[ergebnis.eingriff_id] = refs
	return ergebnis.eingriff_id


# Zahl der lebenden Forks (nur über get_ref gezählt).
func _lebende(id: int) -> int:
	var n: int = 0
	for r: WeakRef in _fork_refs[id]:
		if r.get_ref() != null:
			n += 1
	return n


# Der Hauptverlauf, soweit die Prognose ihn nie berühren darf (GDD Regel 15): Log, E, ID-Zähler, Prüfsumme, Spielzeit.
func _hauptverlauf(a: EchterKernAufbau) -> Dictionary:
	var besitz: Besitz = a.kern.besitz()
	return {
		&"log_laenge": a.kern.log_laenge(),
		&"log_inhalt": str(a.kern._log.als_wertbaum()),
		&"id_zaehler": besitz.naechster_eingriff(),
		&"fehler": a.kern.fehler_wert(),
		&"summe": a.summe(),
		&"zeit_s": a.kern.spielzeit_s(),
	}


func test_ac1_vierte_annahme_beendet_den_aeltesten_abschluss() -> void:
	var ids: Array[int] = []
	for index: int in [1, 2, 0]:
		ids.append(_annehmen(_a, index, true))
	assert_array(_p().abschluss_ids()).contains_exactly(ids)
	for id: int in ids:
		assert_int(_lebende(id)).is_equal(2)
		assert_str(String(_p().abschluss(id).zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	var aeltester: PrognoseAbschluss = _p().abschluss(ids[0])
	ids.append(_annehmen(_a, 1, true))
	assert_array(_p().abschluss_ids()).contains_exactly(ids.slice(1))
	assert_str(String(aeltester.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
	assert_object(_p().abschluss(ids[0])).is_null()
	assert_bool(_p().ablage().eintrag(ids[0]).vollstaendig).is_false()
	# Die Forks des verdrängten Abschlusses sind frei, die der drei laufenden leben.
	assert_int(_lebende(ids[0])).is_equal(0)
	for id: int in ids.slice(1):
		assert_int(_lebende(id)).is_equal(2)
		assert_str(String(_p().abschluss(id).zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	assert_int(_p().abschluss_forks()).is_equal(6)


# GDD Regel 15: Der Überlauf ändert den Hauptverlauf nicht, verglichen mit einem Zwillingskern, der dieselben Annahmen
# ohne Prognose-Lauf sieht (kein Lauf, kein Abschluss, nichts zu verdrängen).
func test_ueberlauf_aendert_den_hauptverlauf_nicht() -> void:
	var zwilling: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(zwilling.startfehler).is_empty()
	assert_bool(zwilling.gruenden()).is_true()
	zwilling.bestuecken()
	var abfolge: Array[int] = [1, 2, 0, 1]
	for index: int in abfolge:
		_annehmen(_a, index)
	assert_int(_p().abschluss_ids().size()).is_equal(3)
	for index: int in abfolge:
		var befehl: Kommando = _kandidaten()[index]
		befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
		zwilling.kern.bild()
		assert_bool(zwilling.kern.zwischenstand_ablauf().senden(befehl, zwilling.kern.spielzeit_s()).angenommen).is_true()
	assert_int((zwilling.kern.prognose as Prognose).forks_angelegt()).is_equal(0)
	var ist: Dictionary = _hauptverlauf(_a)
	var soll: Dictionary = _hauptverlauf(zwilling)
	assert_int(soll[&"log_laenge"] as int).is_greater(0)
	for schluessel: StringName in soll:
		assert_that(ist[schluessel]).override_failure_message(String(schluessel)).is_equal(soll[schluessel])


func test_ac2_pausiert_beendet_alle_abschluesse() -> void:
	var id: int = _annehmen(_a, 1, true)
	var abschluss: PrognoseAbschluss = _p().abschluss(id)
	assert_str(String(abschluss.zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	assert_int(_lebende(id)).is_equal(2)
	_p().pausiert()
	assert_str(String(abschluss.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
	assert_array(_p().abschluss_ids()).is_empty()
	assert_int(_p().abschluss_forks()).is_equal(0)
	assert_int(_lebende(id)).is_equal(0)
