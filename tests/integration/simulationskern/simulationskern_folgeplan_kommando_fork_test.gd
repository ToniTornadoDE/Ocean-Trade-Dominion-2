## Story 058, AC-5 und AC-6: Der Folgeplan nach einem Kommando am echten [KernFork] und über die Wiedergabe.
## AC-5: Ein Kommando im Fork plant den Folgeeintrag nur im Fork. AC-6: Live-Lauf, zweiter Lauf und
## Wiedergabe aus dem Log (Platz plus Journal-Eintrag) ergeben dieselbe Prüfsumme.
extends GdUnitTestSuite

const T: int = 100
const SENDEN: int = T + 25
const ZIEL: int = T + 60
const ART_KMD: StringName = &"fk_kmd"
const ART_PLAN: StringName = &"fk_plan"
const PHASE_PLAN: int = 40
const VERZUG: int = 5

var _v: KernFork.Verlauf


## Plant im Kommando bei sich einen Eintrag [constant VERZUG] Sekunden nach dem Zeitstempel; zählt die gelaufenen.
class PlanSystem extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var gelaufen: int = 0

	func kommandoarten() -> Array[StringName]:
		return [ART_KMD]

	func ereignisarten() -> Array[StringName]:
		return [ART_PLAN]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		var e: Ereignis = Ereignis.new()
		e.art = ART_PLAN
		e.zeit = kommando.zeitstempel + VERZUG
		e.nummer = 1
		plan.append(e)
		return Wirkung.new()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		gelaufen += 1
		plan = plan.filter(func(p: Ereignis) -> bool: return p.zeit != ereignis.zeit)

	func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
		schreiber.ganzzahl(gelaufen)
		schreiber.ganzzahl(plan.size())

	func kopieren() -> Fachsystem:
		var kopie: PlanSystem = PlanSystem.new(_schluessel, _version)
		kopie.gelaufen = gelaufen
		for e: Ereignis in plan:
			var c: Ereignis = Ereignis.new()
			c.art = e.art
			c.zeit = e.zeit
			c.quelle = e.quelle
			c.nummer = e.nummer
			kopie.plan.append(c)
		return kopie


func before_test() -> void:
	_v = _verlauf_bauen()


func _verlauf_bauen() -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [PlanSystem.new(&"plan")]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = 99
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	v.lauf.folgeplan_setzen([&"plan"])
	v.lauf.phasen_setzen({ART_PLAN: PHASE_PLAN, ART_KMD: 255})
	return v


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_KMD
	k.besitzer = 1
	return k


func _summe(systeme: Array[Fachsystem], schlange: EreignisWarteschlange, zeit: Spielzeit,
		fehler: Fehlerzaehler, log: KommandoLog) -> int:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	var rest: AbschnittSchreiber = AbschnittSchreiber.new()
	rest.schluessel = &"kern"
	rest.version = 1
	rest.ganzzahl(log.groesse())
	rest.ganzzahl(fehler.wert)
	rest.ganzzahl(schlange.groesse())
	rest.ganzzahl(zeit.sekunden())
	rest.liste(log.als_wertbaum())
	schreiber.append(rest)
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _summe_verlauf(v: KernFork.Verlauf) -> int:
	return _summe(v.systeme, v.schlange, v.spielzeit, v.fehler, v.log)


func _summe_fork(fork: KernFork) -> int:
	return _summe(fork.systeme(), fork._schlange, fork._spielzeit, fork._fehler, fork._log)


# Ein ununterbrochener Lauf mit dem Kommando bei SENDEN.
func _live() -> int:
	var v: KernFork.Verlauf = _verlauf_bauen()
	var dienst: KommandoDienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)
	v.lauf.bis(SENDEN)
	assert_bool(dienst.kommando_senden(_kommando()).angenommen).is_true()
	v.lauf.bis(ZIEL)
	return _summe_verlauf(v)


# AC-5
func test_ac5_kommando_im_fork_plant_nur_im_fork() -> void:
	_v.lauf.bis(SENDEN)
	var schlange_vorher: int = _v.schlange.groesse()
	var summe_vorher: int = _summe_verlauf(_v)
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	assert_bool(fork.kommandos.kommando_senden(_kommando()).angenommen).is_true()
	# Das Kommando läuft in seiner Sekunde (Phase 255); danach steht der Folgeeintrag in der Fork-Schlange.
	fork.bis(SENDEN)
	assert_int(fork.warteschlange_groesse()).is_equal(schlange_vorher + 1)
	assert_bool(fork._schlange.enthaelt(ART_PLAN, 0, 1)).is_true()
	# Hauptverlauf: Schlange, Plan und Prüfsumme unverändert.
	_v.lauf.bis(SENDEN)
	assert_int(_v.schlange.groesse()).is_equal(schlange_vorher)
	assert_bool(_v.schlange.enthaelt(ART_PLAN, 0, 1)).is_false()
	assert_int(_summe_verlauf(_v)).is_equal(summe_vorher)
	# Der Fork läuft den Eintrag; der Hauptverlauf nicht.
	fork.bis(ZIEL)
	assert_int((fork.systeme()[0] as PlanSystem).gelaufen).is_equal(1)
	assert_int((_v.systeme[0] as PlanSystem).gelaufen).is_equal(0)
	assert_int(fork.fehler_wert()).is_equal(0)
	assert_int(_summe_verlauf(_v)).is_equal(summe_vorher)


# AC-6: zwei Läufe
func test_ac6_zwei_laeufe_mit_demselben_kommando_ergeben_dieselbe_summe() -> void:
	assert_int(_live()).is_equal(_live())


# AC-6: Wiedergabe aus Platz und Journal-Eintrag
func test_ac6_wiedergabe_aus_dem_log_ergibt_die_summe_des_live_laufs() -> void:
	var erwartet: int = _live()
	_v.lauf.bis(SENDEN)
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var k: Kommando = _kommando()
	k.zeitstempel = SENDEN
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, k)]
	var ergebnis: JournalWiedergabe.Ergebnis = JournalWiedergabe.anwenden(eintraege, 0, 1,
			platz.kommandos as KommandoDienst, platz._lauf)
	assert_int(ergebnis.angewendet).is_equal(1)
	platz.bis(ZIEL)
	assert_int((platz.systeme()[0] as PlanSystem).gelaufen).is_equal(1)
	assert_int(platz.fehler_wert()).is_equal(0)
	assert_int(_summe_fork(platz)).is_equal(erwartet)
