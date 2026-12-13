## Kontrollverlauf nach Regel 17 (Story 033): AC-35 (KI reagiert auf das Fehlen des Eingriffs,
## geloggtes Kommando wird abgelehnt) und AC-36 (KI-Kommandos vor Spielerkommandos je Sekunde),
## dazu der Aufruf von kontrolle_am_halt mit dem Register des Forks.
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 777
const PHASE_ZUG: int = 10
const ART_FREISCHALTEN: StringName = &"test_freischalten"
const ART_NUTZEN: StringName = &"test_nutzen"
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"


## Testsystem: [constant ART_NUTZEN] ist nur gültig, wenn [constant ART_FREISCHALTEN] gewirkt hat
## (Zustandswert >= 1). Freischalten setzt 1, Nutzen addiert 10.
class Freischalter extends TestSystemBasis:
	func _init() -> void:
		super._init(SCHLUESSEL_WIRTSCHAFT)

	func kommandoarten() -> Array[StringName]:
		return [ART_FREISCHALTEN, ART_NUTZEN]

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = kommando.art == ART_FREISCHALTEN or zustandswert >= 1
		if not ergebnis.angenommen:
			ergebnis.grund = &"nicht_freigeschaltet"
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if kommando_pruefen(kommando).angenommen:
			zustandswert = 1 if kommando.art == ART_FREISCHALTEN else zustandswert + 10
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Freischalter = Freischalter.new()
		kopie.zustandswert = zustandswert
		return kopie


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _ki: KiStub
var _nachweis: TestNachweis


func before_test() -> void:
	_nachweis = TestNachweis.new()


# Hauptverlauf mit [param wirtschaft] und KI-Stub; KI-Züge zu den Zeiten [param zug_zeiten] (je Zeit ein Zug).
func _verlauf_bauen(wirtschaft: Fachsystem, zug_zeiten: Array[int]) -> void:
	_v = KernFork.Verlauf.new()
	_ki = KiStub.new(null)
	_v.systeme = [wirtschaft, _ki]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	_ki.port_setzen(_dienst)
	for i: int in zug_zeiten.size():
		var zug: Ereignis = Ereignis.new()
		zug.zeit = zug_zeiten[i]
		zug.art = KiStub.ART_ZUG
		zug.nummer = i
		assert_bool(_v.lauf.ereignis_planen(zug, PHASE_ZUG)).is_true()


# Fork vom Zwischenstand; die KI-Kopie sendet an den Port des Forks.
func _kontroll_fork() -> KernFork:
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v)
	for system: Fachsystem in fork.systeme():
		if system is KiStub:
			(system as KiStub).port_setzen(fork.kommandos)
	return fork


func _spieler(art: StringName, eingriff: bool = false) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _halt(t_s: int, vor_log_index: int = -1) -> HaltMarke:
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = t_s
	halt.vor_log_index = vor_log_index
	return halt


func _zustand(system: Fachsystem) -> int:
	return (system as TestSystemBasis).zustandswert


# Hauptverlauf zu AC-35: Eingriff X bei T (Log 0, ID 1), KI reagiert bei T+5 (Log 1), Nutzen bei T+6
# (Log 2), KI bei T+10 (Log 3), Nutzen bei T+10 (Log 4), KI bei T+15 (Log 5). Der Fork ist der
# Zwischenstand vor X.
func _haupt_ac35() -> KernFork:
	_verlauf_bauen(Freischalter.new(), [T + 5, T + 10, T + 15])
	_ki.reagiert_auf_eingriff = true
	var fork: KernFork = _kontroll_fork()
	var x: PruefErgebnis = _dienst.kommando_senden(_spieler(ART_FREISCHALTEN, true))
	assert_bool(x.angenommen).is_true()
	assert_int(x.eingriff_id).is_equal(1)
	_ki.eingriff_melden(x.eingriff_id)
	_v.lauf.bis(T + 6)
	assert_bool(_dienst.kommando_senden(_spieler(ART_NUTZEN)).angenommen).is_true()
	_v.lauf.bis(T + 10)
	assert_bool(_dienst.kommando_senden(_spieler(ART_NUTZEN)).angenommen).is_true()
	_v.lauf.bis(T + 20)
	return fork


# AC-35
func test_ac35_ki_weicht_ab_geloggtes_kommando_wird_abgelehnt_e_gleich_ergebnis_ist_differenz() -> void:
	# Arrange
	var fork: KernFork = _haupt_ac35()
	assert_int(_v.log.groesse()).is_equal(6)
	assert_str(_v.log.eintrag(1).art).is_equal(KiStub.ART_REAKTION)
	var haupt_wert: int = _zustand(_v.systeme[0])
	var haupt_e: int = _v.fehler.wert
	var e_vorher: int = fork.fehler_wert()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, 1, _nachweis)
	# Act
	var gerechnet: bool = kontrolle.rechnen(_halt(T + 20))
	# Assert: KI-Kommandos weichen vom Log ab, beide geloggten Nutzen-Kommandos sind abgelehnt
	assert_bool(gerechnet).is_true()
	var eintraege: Array[LogEintrag] = fork.lesesichten.log_lesen(0, 10)
	assert_int(eintraege.size()).is_equal(3)
	for e: LogEintrag in eintraege:
		assert_int(e.besitzer).is_equal(KiStub.BESITZER)
		assert_str(e.art).is_equal(KiStub.ART_STANDARD)
		assert_int(e.eingriff_id).is_equal(0)
	assert_str(eintraege[0].art).is_not_equal(_v.log.eintrag(1).art)
	assert_array(kontrolle.abgelehnte_indizes()).is_equal([2, 4])
	assert_int(kontrolle.angenommen_anzahl()).is_equal(0)
	# E bleibt unverändert; der Hauptverlauf ist unberührt
	assert_int(fork.fehler_wert()).is_equal(e_vorher)
	assert_int(_v.fehler.wert).is_equal(haupt_e)
	# Ergebnis = Haupt minus Kontrolle
	var kontroll_wert: int = _zustand(fork.systeme()[0])
	assert_int(kontroll_wert).is_equal(0)
	assert_int(haupt_wert - kontroll_wert).is_equal(21)
	assert_int(_zustand(_v.systeme[0])).is_equal(haupt_wert)
	assert_int(fork.spielzeit_s()).is_equal(T + 20)


# AC-36: unabhängig von der Zahl der KI-Kommandos der Sekunde
func test_ac36_ki_kommandos_laufen_vor_dem_spielerkommando_der_sekunde() -> void:
	for ki_anzahl: int in [1, 2, 5]:
		# Arrange: Log des Hauptverlaufs trägt ein KI-Kommando (wird nicht übernommen) und ein
		# Spielerkommando in Sekunde T+10; die KI-Züge entstehen im Fork neu.
		var zeiten: Array[int] = []
		for i: int in ki_anzahl:
			zeiten.append(T + 10)
		_verlauf_bauen(TestSystemKommandos.new(SCHLUESSEL_WIRTSCHAFT), zeiten)
		var ki_log: Kommando = Kommando.new()
		ki_log.zeitstempel = T + 10
		ki_log.besitzer = KiStub.BESITZER
		ki_log.art = KiStub.ART_REAKTION
		_v.log.anhaengen(ki_log)
		var spieler_log: Kommando = _spieler(TestSystemKommandos.ART_B)
		spieler_log.zeitstempel = T + 10
		_v.log.anhaengen(spieler_log)
		# Das Log des Zwischenstands ist leer: Der Kontrollverlauf rechnet ab Index 0 des Hauptlogs.
		var leer: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _verlauf_ohne_log(_v))
		for system: Fachsystem in leer.systeme():
			if system is KiStub:
				(system as KiStub).port_setzen(leer.kommandos)
		var kontrolle: Kontrollverlauf = Kontrollverlauf.new(leer, _v.log, 0, _nachweis)
		# Act
		assert_bool(kontrolle.rechnen(_halt(T + 10))).is_true()
		# Assert: erst ki_anzahl KI-Kommandos, dann das Spielerkommando
		var eintraege: Array[LogEintrag] = leer.lesesichten.log_lesen(0, 20)
		assert_int(eintraege.size()).is_equal(ki_anzahl + 1)
		for i: int in ki_anzahl:
			assert_int(eintraege[i].besitzer).is_equal(KiStub.BESITZER)
			assert_int(eintraege[i].log_index).is_equal(i)
		assert_int(eintraege[ki_anzahl].besitzer).is_equal(KommandoDienst.BESITZER_SPIELER)
		assert_str(eintraege[ki_anzahl].art).is_equal(TestSystemKommandos.ART_B)
		assert_int(kontrolle.angenommen_anzahl()).is_equal(1)
		# Das Spielerkommando hat gewirkt (läuft in Phase 255 nach den KI-Kommandos)
		assert_int((leer.systeme()[0] as TestSystemKommandos).angewendet_anzahl).is_equal(1)
		assert_int(leer.log_groesse()).is_equal(ki_anzahl + 1)


# Verlauf mit denselben Teilen wie [param quelle], aber leerem Log (Zwischenstand vor allen Kommandos).
func _verlauf_ohne_log(quelle: KernFork.Verlauf) -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = quelle.systeme
	v.schlange = quelle.schlange
	v.lauf = quelle.lauf
	v.spielzeit = quelle.spielzeit
	v.fehler = quelle.fehler
	v.besitz = quelle.besitz
	v.log = KommandoLog.new()
	v.zufall = quelle.zufall
	v.welt_seed = quelle.welt_seed
	return v


func test_halt_ruft_nachweis_einmal_mit_register_des_forks() -> void:
	var fork: KernFork = _haupt_ac35()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, 1, _nachweis)
	assert_int(_nachweis.halt_aufrufe.size()).is_equal(0)
	assert_bool(kontrolle.rechnen(_halt(T + 20))).is_true()
	assert_int(_nachweis.halt_aufrufe.size()).is_equal(1)
	var aufruf: TestNachweis.HaltAufruf = _nachweis.halt_aufrufe[0]
	assert_int(aufruf.t_z).is_equal(T)
	assert_int(aufruf.ohne_eingriff).is_equal(1)
	assert_int(aufruf.t_ende).is_equal(T + 20)
	assert_bool(aufruf.sichten == fork.register).is_true()
	assert_bool(aufruf.sichten == null).is_false()
	# Ein zweiter Lauf rechnet nicht und ruft den Nachweis nicht noch einmal
	assert_bool(kontrolle.ist_fertig()).is_true()
	assert_bool(kontrolle.rechnen(_halt(T + 20))).is_false()
	assert_int(_nachweis.halt_aufrufe.size()).is_equal(1)


func test_form_b_haelt_vor_dem_neuen_eingriff_ohne_dessen_log_index() -> void:
	var fork: KernFork = _haupt_ac35()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, 1, _nachweis)
	# Neuer Eingriff im Hauptverlauf wäre Log-Index 4: Nutzen bei T+10 gehört nicht mehr dazu.
	assert_bool(kontrolle.rechnen(_halt(T + 10, 4))).is_true()
	assert_array(kontrolle.abgelehnte_indizes()).is_equal([2])
	assert_int(fork.spielzeit_s()).is_equal(T + 10)
	assert_int(fork.log_groesse()).is_equal(2)
	assert_int(_nachweis.halt_aufrufe[0].t_ende).is_equal(T + 10)


func test_halt_vor_dem_zwischenstand_rechnet_nicht() -> void:
	var fork: KernFork = _haupt_ac35()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, 1, _nachweis)
	assert_bool(kontrolle.rechnen(_halt(T - 1))).is_false()
	assert_int(_nachweis.halt_aufrufe.size()).is_equal(0)
	assert_int(fork.spielzeit_s()).is_equal(T)


func test_verlauf_ohne_alle_eingriffe_ueberspringt_jedes_kommando_mit_eingriffs_id() -> void:
	var fork: KernFork = _haupt_ac35()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, _v.log, Kennungen.KEIN_EINGRIFF, _nachweis)
	assert_bool(kontrolle.rechnen(_halt(T + 20))).is_true()
	# Index 0 (X) liegt vor dem Zwischenstand? Nein: der Fork ist vor X, also wird X am Log-Index 0 geprüft.
	assert_int(fork.lesesichten.log_lesen(0, 10).size()).is_equal(3)
	assert_int(_zustand(fork.systeme()[0])).is_equal(0)
	assert_int(fork.seed_wirksam()).is_equal(SEED)
