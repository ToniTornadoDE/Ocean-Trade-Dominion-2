## Stabile Kennungen im Kontrollverlauf (Story 034): AC-55 (Stammobjekte aus Spielerkommando, KI und
## Ereignis) und AC-65 (Bewegungsobjekte erben die Quelle ihres Stammobjekts), mit Gegenprobe ohne Eingriff.
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const PHASE_EREIGNIS: int = 10
const ART_ZUG: StringName = &"kenn_zug"
const ART_EREIGNIS_BAU: StringName = &"kenn_ereignis_bau"
const ART_BEWEGEN: StringName = &"kenn_bewegen"
const ART_BAUEN: StringName = &"kenn_bauen"
const ART_EXTRA: StringName = &"kenn_extra"
const ZIEHART: int = 1001
const BEWEGUNGSART: int = 1
const BESITZER_KI: int = 2
const NUTZ_ZIEL: String = "ziel"
const SCHLUESSEL: StringName = &"wirtschaft"


## Testsystem: legt Stammobjekte an (KI-Zug, Ereignis, Kommando), erzeugt Bewegungsobjekte und zieht
## dazu. Besitz und Zufall verdrahtet der Test je Verlauf von Hand ([method verdrahten]).
class Baumeister extends TestSystemBasis:
	## `quellen` der angelegten Stammobjekte in Anlegereihenfolge.
	var angelegt: Array[int] = []
	## Je Stammobjekt-Ziehung flach: quelle, Wert.
	var gezogen: Array[int] = []
	## Je Bewegungsobjekt flach: quelle, Zähler, Ziehwert.
	var protokoll: Array[int] = []
	## Stammobjekte, auf die [constant ART_BEWEGEN] mit `nummer` zeigt.
	var stamm: Array[int] = []

	var _port: KommandoPort
	var _besitz: Besitz
	var _zufall: ZufallZustand
	var _zaehler: Fehlerzaehler = Fehlerzaehler.new()

	func _init() -> void:
		super._init(SCHLUESSEL)

	func verdrahten(besitz: Besitz, zufall: ZufallZustand) -> void:
		_besitz = besitz
		_zufall = zufall

	func fork_verdrahten(port: KommandoPort) -> void:
		_port = port

	func ereignisarten() -> Array[StringName]:
		return [ART_ZUG, ART_EREIGNIS_BAU, ART_BEWEGEN]

	func kommandoarten() -> Array[StringName]:
		return [ART_BAUEN, ART_EXTRA]

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = true
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if kommando.art == ART_BAUEN:
			for quelle: Variant in (kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, []) as Array):
				angelegt.append(int(quelle))
				gezogen.append(int(quelle))
				gezogen.append(Zufall.zufall_wert(SEED, int(quelle), ZIEHART, 0))
		elif kommando.art == ART_EXTRA:
			_bewegen(int(kommando.nutzdaten.get(NUTZ_ZIEL, 0)))
		return Wirkung.new()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		if ereignis.art == ART_ZUG:
			var kommando: Kommando = Kommando.new()
			kommando.zeitstempel = ereignis.zeit
			kommando.besitzer = BESITZER_KI
			kommando.art = ART_BAUEN
			kommando.nutzdaten[KommandoDienst.NUTZ_STAMM_NEU] = 1
			_port.kommando_senden(kommando)
		elif ereignis.art == ART_EREIGNIS_BAU:
			angelegt.append(_besitz.stammobjekt_vergeben(KommandoDienst.BESITZER_SPIELER,
					Kennungen.BEREICH_ANDERE, _zaehler))
		elif ereignis.art == ART_BEWEGEN:
			_bewegen(ereignis.nummer)

	func kopieren() -> Fachsystem:
		var kopie: Baumeister = Baumeister.new()
		kopie.angelegt = angelegt.duplicate()
		kopie.gezogen = gezogen.duplicate()
		kopie.protokoll = protokoll.duplicate()
		kopie.stamm = stamm.duplicate()
		return kopie

	func _bewegen(nummer: int) -> void:
		var quelle: int = stamm[nummer]
		var zaehler: int = _besitz.bewegung_vergeben(quelle, BEWEGUNGSART, _zaehler)
		var wert: int = _zufall.ziehen(SEED, quelle, ZIEHART, zaehler, _zaehler)
		protokoll.append(quelle)
		protokoll.append(zaehler)
		protokoll.append(wert)


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _sys: Baumeister


func _verlauf_bauen() -> void:
	_sys = Baumeister.new()
	_v = KernFork.Verlauf.new()
	_v.systeme = [_sys]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	_sys.fork_verdrahten(_dienst)
	_sys.verdrahten(_v.besitz, _v.zufall)


func _planen(zeit: int, art: StringName, nummer: int = 0) -> void:
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = zeit
	ereignis.art = art
	ereignis.nummer = nummer
	assert_bool(_v.lauf.ereignis_planen(ereignis, PHASE_EREIGNIS)).is_true()


func _kontroll_fork() -> KernFork:
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v)
	(fork.systeme()[0] as Baumeister).verdrahten(fork.besitz(), fork.zufall_zustand())
	return fork


func _spieler(art: StringName, eingriff: bool, neu: int = 0, ziel: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_STAMM_NEU] = neu
	k.nutzdaten[NUTZ_ZIEL] = ziel
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _halt(t_s: int) -> HaltMarke:
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = t_s
	halt.vor_log_index = -1
	return halt


# Die Dreiergruppen (quelle, zaehler, wert) des Protokolls zu einer Quelle.
func _bewegungen(system: Baumeister, quelle: int) -> Array[int]:
	var liste: Array[int] = []
	for i: int in range(0, system.protokoll.size(), 3):
		if system.protokoll[i] == quelle:
			liste.append_array(system.protokoll.slice(i, i + 3))
	return liste


# AC-55
func test_ac55_ki_und_ereignis_stamm_bleiben_gleich_spielerstamm_kollidiert_nicht() -> void:
	# Arrange: Spieler t1 (Eingriff), KI-Zug t2, Ereignis t3, später Spielerkommando t4 ohne Eingriff
	_verlauf_bauen()
	_planen(T + 10, ART_ZUG)
	_planen(T + 15, ART_EREIGNIS_BAU)
	var fork: KernFork = _kontroll_fork()
	_v.lauf.bis(T + 5)
	var p1: PruefErgebnis = _dienst.kommando_senden(_spieler(ART_BAUEN, true, 1))
	assert_bool(p1.angenommen).is_true()
	_v.lauf.bis(T + 20)
	assert_bool(_dienst.kommando_senden(_spieler(ART_BAUEN, false, 1)).angenommen).is_true()
	_v.lauf.bis(T + 30)
	assert_int(_sys.angelegt.size()).is_equal(4)
	# Act
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, p1.eingriff_id, null)
	assert_bool(kontrolle.rechnen(_halt(T + 30))).is_true()
	# Assert
	var haupt: Array[int] = _sys.angelegt
	var ohne: Array[int] = (fork.systeme()[0] as Baumeister).angelegt
	assert_int(ohne.size()).is_equal(3)
	var p1_quelle: int = haupt[0]
	var ki_quelle: int = haupt[1]
	var ereignis_quelle: int = haupt[2]
	var p2_quelle: int = haupt[3]
	assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(p1_quelle))).is_equal(Kennungen.BEREICH_SPIELER)
	assert_int(Kennungen.besitzer_von(ki_quelle)).is_equal(BESITZER_KI)
	assert_array(ohne).is_equal([ki_quelle, ereignis_quelle, p2_quelle])
	# gleiche Ziehung der KI-Entität in beiden Verläufen
	var haupt_zug: Array[int] = _sys.gezogen.slice(2, 4)
	var kontroll_zug: Array[int] = (fork.systeme()[0] as Baumeister).gezogen.slice(0, 2)
	assert_array(kontroll_zug).is_equal(haupt_zug)
	# Ereignis-Stamm (Bereich 1) und spätere Spieler-ID (Bereich 0) sind verschieden; P1 bleibt frei
	assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(ereignis_quelle))).is_equal(Kennungen.BEREICH_ANDERE)
	assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(p2_quelle))).is_equal(Kennungen.BEREICH_SPIELER)
	assert_int(p2_quelle).is_not_equal(ereignis_quelle)
	assert_int(p2_quelle).is_not_equal(p1_quelle)
	assert_int(fork.besitz().naechste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER)) \
			.is_equal(Kennungen.laufnummer_von(p2_quelle) + 1)


# AC-65
func test_ac65_eingriff_auf_a_aendert_nur_kennungen_und_ziehungen_von_a() -> void:
	# Arrange: Stammobjekte A und B im Zwischenstand; der Eingriff erzeugt ein Bewegungsobjekt mehr auf A
	_verlauf_bauen()
	var a: int = _v.besitz.stammobjekt_vergeben(Kennungen.BESITZER_WELT, Kennungen.BEREICH_ANDERE, _v.fehler)
	var b: int = _v.besitz.stammobjekt_vergeben(Kennungen.BESITZER_WELT, Kennungen.BEREICH_ANDERE, _v.fehler)
	_sys.stamm = [a, b]
	_planen(T + 10, ART_BEWEGEN, 0)
	_planen(T + 11, ART_BEWEGEN, 1)
	_planen(T + 20, ART_BEWEGEN, 0)
	_planen(T + 21, ART_BEWEGEN, 1)
	var fork: KernFork = _kontroll_fork()
	_v.lauf.bis(T + 5)
	var eingriff: PruefErgebnis = _dienst.kommando_senden(_spieler(ART_EXTRA, true, 0, 0))
	assert_bool(eingriff.angenommen).is_true()
	_v.lauf.bis(T + 30)
	# Act
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, eingriff.eingriff_id, null)
	assert_bool(kontrolle.rechnen(_halt(T + 30))).is_true()
	# Assert
	var ohne: Baumeister = fork.systeme()[0] as Baumeister
	assert_int(_bewegungen(_sys, a).size()).is_equal(9)
	assert_int(_bewegungen(ohne, a).size()).is_equal(6)
	assert_int(_bewegungen(_sys, b).size()).is_equal(6)
	assert_array(_bewegungen(ohne, b)).is_equal(_bewegungen(_sys, b))
	assert_int(_v.besitz.naechste_bewegung(a, BEWEGUNGSART)).is_equal(3)
	assert_int(fork.besitz().naechste_bewegung(a, BEWEGUNGSART)).is_equal(2)


# Gegenprobe: ohne Eingriff sind alle Kennungen und Ziehungen beider Verläufe gleich.
func test_gegenprobe_ohne_eingriff_sind_alle_kennungen_gleich() -> void:
	# Arrange
	_verlauf_bauen()
	var a: int = _v.besitz.stammobjekt_vergeben(Kennungen.BESITZER_WELT, Kennungen.BEREICH_ANDERE, _v.fehler)
	var b: int = _v.besitz.stammobjekt_vergeben(Kennungen.BESITZER_WELT, Kennungen.BEREICH_ANDERE, _v.fehler)
	_sys.stamm = [a, b]
	_planen(T + 10, ART_BEWEGEN, 0)
	_planen(T + 11, ART_BEWEGEN, 1)
	_planen(T + 15, ART_EREIGNIS_BAU)
	_planen(T + 20, ART_ZUG)
	var fork: KernFork = _kontroll_fork()
	_v.lauf.bis(T + 5)
	assert_bool(_dienst.kommando_senden(_spieler(ART_EXTRA, false, 0, 0)).angenommen).is_true()
	_v.lauf.bis(T + 12)
	assert_bool(_dienst.kommando_senden(_spieler(ART_BAUEN, false, 1)).angenommen).is_true()
	_v.lauf.bis(T + 30)
	# Act
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, Kennungen.KEIN_EINGRIFF, null)
	assert_bool(kontrolle.rechnen(_halt(T + 30))).is_true()
	# Assert
	var ohne: Baumeister = fork.systeme()[0] as Baumeister
	assert_array(ohne.protokoll).is_equal(_sys.protokoll)
	assert_array(ohne.angelegt).is_equal(_sys.angelegt)
	assert_array(ohne.gezogen).is_equal(_sys.gezogen)
	assert_int(_sys.angelegt.size()).is_equal(3)
