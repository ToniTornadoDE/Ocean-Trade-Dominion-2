## S7 Region im echten Kern (KI Story 006, AC-8, AC-9, AC-49): Wahl, Kassenstand am Sekundenende, Aufrufprotokoll.
## Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const KI: int = 2


## Register, das alle Sichten an das echte Register gibt, nur `identitaet` ersetzt es durch eine Sicht ohne Heimatregion.
class OhneHeimatregion:
	extends LesesichtRegister
	var echt: LesesichtRegister

	func sicht(schluessel: StringName) -> Lesesicht:
		if schluessel == &"identitaet":
			return IdentitaetLesesicht.new()
		return echt.sicht(schluessel)

	func laufzeit_s() -> int:
		return echt.laufzeit_s()


func _lauf(seams: Array[Dictionary] = []) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = seams
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	return [s, l, ki]


func _kasse(l: Szenarien.Lauf) -> int:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(KI).kasse


func _regionen(l: Szenarien.Lauf) -> Array[int]:
	return (l.a.system(&"investitionen") as Investitionen).regionen(KI)


# AC-8
func test_ac8_erster_zug_erschliesst_region_4_kasse_4_millionen() -> void:
	var t: Array = _lauf()
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	var aufrufe: Array = []
	ki.aufruf_beobachter = func(b: int, name: StringName, _a: Array) -> void: aufrufe.append([b, name])
	Szenarien.laufen(l, s, 3600)
	assert_array(_regionen(l)).is_equal([3, 4])
	assert_int(_kasse(l)).is_equal(4_000_000)
	assert_array(aufrufe).is_equal([[KI, &"kauf_vorpruefen"], [KI, &"kommando_pruefen"]])
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-9
func test_ac9_reihenfolge_und_preise_bis_alle_erschlossen() -> void:
	var seams: Array[Dictionary] = [{"offset": 100, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 200_000_000}]
	var t: Array = _lauf(seams)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	var aufrufe: Array = []
	ki.aufruf_beobachter = func(_b: int, name: StringName, _a: Array) -> void: aufrufe.append(name)
	var soll: Array[int] = [4, 5, 2, 6, 1]
	var preise: Array[int] = [6_000_000, 10_800_000, 19_440_000, 34_992_000, 62_985_600]
	var erschlossen: Array[int] = [3]
	var kasse: int = 200_000_000
	for i: int in 5:
		Szenarien.laufen(l, s, (i + 1) * 3600)
		erschlossen.append(soll[i])
		kasse -= preise[i]
		assert_array(_regionen(l)).contains_exactly_in_any_order(erschlossen)
		assert_int(_kasse(l)).is_equal(kasse)
	assert_int(_kasse(l)).is_equal(65_782_400)
	aufrufe.clear()
	Szenarien.laufen(l, s, 6 * 3600)
	assert_array(aufrufe).is_empty()
	# +21 600: kein Kommando mehr (alle Regionen erschlossen); die Kasse ändert nur der Stichtag.
	assert_int(_regionen(l).size()).is_equal(6)


# AC-49
func test_ac49_leere_heimatregion_erschliesst_region_1() -> void:
	var t: Array = _lauf()
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	var reg: OhneHeimatregion = OhneHeimatregion.new()
	reg.echt = l.a.kern.lesesicht_register()
	ki.nach_laden_ableiten(reg)
	var spieler: Array = []
	ki.lese_beobachter = func(sicht: StringName, methode: StringName, b: int, _a: Array) -> void:
		if b == KiWeltKlasse.SPIELER:
			spieler.append([sicht, methode])
	Szenarien.laufen(l, s, 3600)
	assert_array(_regionen(l)).is_equal([1, 3])
	assert_int(_kasse(l)).is_equal(4_000_000)
	assert_array(spieler).is_equal([[&"identitaet", &"heimatregion"]])


func _im_fork(fork: KernFork, schluessel: StringName) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == schluessel:
			return system
	return null


# Fork-Sicherheit (GDD Regel 17): Die KI im Fork sendet in den Port des Forks; der Hauptverlauf bleibt unberührt.
func test_fork_erschliesst_im_fork_und_laesst_den_hauptverlauf_unveraendert() -> void:
	var t: Array = _lauf()
	var l: Szenarien.Lauf = t[1]
	var kasse_vorher: int = _kasse(l)
	var fork: KernFork = l.a.kern.fork(&"prognose", 0)
	fork.bis(l.s0 + 3600)
	var im_fork: Investitionen = _im_fork(fork, &"investitionen") as Investitionen
	var wirtschaft_fork: Wirtschaft = _im_fork(fork, &"wirtschaft") as Wirtschaft
	assert_array(im_fork.regionen(KI)).is_equal([3, 4])
	assert_int(wirtschaft_fork.konto(KI).kasse).is_equal(4_000_000)
	assert_array(_regionen(l)).is_equal([3])
	assert_int(_kasse(l)).is_equal(kasse_vorher)
