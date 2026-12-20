## Story 068: Ein [KernFork] ist frei, sobald niemand ihn mehr hält (kein RefCounted-Zyklus über Lesesicht,
## Systeme oder gebundene Zufallsquellen). Belegt per [WeakRef] am echten [Kern].
extends GdUnitTestSuite

const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
const TAG_S: int = 86400
const WEITE_S: int = 3600

var _sz: SzFabrik.SzAufbau
var _kern: Kern


func before_test() -> void:
	_bauen()


# Baut Kern und Testsysteme mit den Klasse-B-Werten der Fixture; [param ueberschreiben] ersetzt einzelne Werte.
func _bauen(ueberschreiben: Dictionary = {}) -> void:
	_sz = SzFabrik.sz_bauen()
	var scheibe: FakeScheibe = FakeScheibe.new()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	
	_kern = Kern.new(_sz.uhr, scheibe, _sz.speicher, _sz.regeln, null, einstellungen)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = str(TAG_S)
	b.merge(ueberschreiben, true)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_kern.welt_seed_setzen(_sz.welt_seed)
	_kern.ereignis_tabellen_setzen({ART_ZUG: ID_ZUG}, {})
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine,
			&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, _sz.phasen[ART_ZUG] as int,
				_kern.fehler_port().zaehler())).is_true()


# AC-1: Ein frischer Fork ohne weiteren Halter ist nach dem Lösen des Verweises frei.
func test_ac1_frischer_fork_ist_nach_dem_loesen_frei() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var ref: WeakRef = weakref(fork)
	fork = null
	assert_object(ref.get_ref()).is_null()


# AC-1: Auch ein Fork, der gerechnet hat und dessen Lesesicht, Kommandos und Register benutzt wurden, ist frei.
func test_ac1_benutzter_fork_ist_nach_dem_loesen_frei() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 99)
	fork.bis(_sz.uhr.jetzt_s() + WEITE_S)
	var sicht: LesesichtPort = fork.lesesichten
	assert_int(sicht.snapshot().spielzeit_s).is_equal(fork.spielzeit_s())
	assert_int(sicht.log_lesen(0, 10).size()).is_greater_equal(0)
	sicht = null
	var ref: WeakRef = weakref(fork)
	fork = null
	assert_object(ref.get_ref()).is_null()


# AC-1: Ein Fork aus einem Fork (Kontrollverlauf) ist ebenfalls frei.
func test_ac1_fork_eines_forks_ist_frei() -> void:
	var basis: KernFork = _kern.fork(&"prognose", 0)
	var kind: KernFork = KernFork.erzeugen(&"kontrolle", 0, basis.als_verlauf())
	var ref_kind: WeakRef = weakref(kind)
	var ref_basis: WeakRef = weakref(basis)
	kind = null
	basis = null
	assert_object(ref_kind.get_ref()).is_null()
	assert_object(ref_basis.get_ref()).is_null()


# Solange die Lesesicht gehalten wird, liest sie weiter den Fork; ohne den Fork liefert sie keinen Absturz.
func test_lesesicht_ueberlebt_ihren_fork_ohne_fehler() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var sicht: LesesichtPort = fork.lesesichten
	fork = null
	assert_object(sicht.kern_status()).is_not_null()


# AC-1: Systeme mit gebundenen Zufallsquellen ([method KernFork.ziehen]) halten den Fork nicht (Methoden-Callable
# trägt nur die Objekt-ID).
func test_ac1_fork_mit_gebundenen_zufallsquellen_ist_frei() -> void:
	var verlauf: KernFork.Verlauf = _kern._verlauf
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var original: Array[Fachsystem] = verlauf.systeme
	verlauf.systeme = [fracht] as Array[Fachsystem]
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, verlauf)
	verlauf.systeme = original
	var ref: WeakRef = weakref(fork)
	fork = null
	assert_object(ref.get_ref()).is_null()
