## Mehrere Spielerkommandos derselben Sekunde (GDD Regel 13, AC-21): Jedes sieht die Wirkung des vorigen, live, nach dem
## Laden und im Kontrollverlauf. Folge aus Story simulationskern/077, in der der Dienst die Sekunde vor der Prüfung
## zu Ende rechnet.
extends GdUnitTestSuite

const T_S: int = 100_000
const SPAETER_S: int = T_S + 5
const PHASE_KI: int = 10
const BESITZER_KI: int = 2
const ART: StringName = &"stufe_setzen"
const NUTZ_STUFE: String = "stufe"
const NUTZ_DAZU: String = "dazu"
const START_STUFE: int = 3
const KEINER: int = 999


## Eine Stufe, die ein Kommando setzt; dieselbe Stufe noch einmal lehnt es ab. Der KI-Zug addiert über dieselbe
## Schnittstelle [member ki_dazu]. Das Ergebnis hängt so von Reihenfolge und Annahme jedes Kommandos ab.
class Regler extends TestSystemBasis:
	var dienst: KommandoDienst = null
	var fehler: Fehlerzaehler = null
	var ki_dazu: int = 10

	func _init() -> void:
		super._init(&"wirtschaft")
		zustandswert = START_STUFE

	func kommandoarten() -> Array[StringName]:
		return [ART]

	func ereignisarten() -> Array[StringName]:
		return [&"ki_probe"]

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		var k: Kommando = Kommando.new()
		k.art = ART
		k.besitzer = BESITZER_KI
		k.nutzdaten[NUTZ_DAZU] = ki_dazu
		dienst.kommando_senden(k)

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = kommando.nutzdaten.has(NUTZ_DAZU) or int(kommando.nutzdaten[NUTZ_STUFE]) != zustandswert % 10
		if not ergebnis.angenommen:
			ergebnis.grund = &"stufe_unveraendert"
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if not kommando_pruefen(kommando).angenommen:
			fehler.erhoehen()
		elif kommando.nutzdaten.has(NUTZ_DAZU):
			zustandswert += int(kommando.nutzdaten[NUTZ_DAZU])
		else:
			zustandswert = zustandswert - zustandswert % 10 + int(kommando.nutzdaten[NUTZ_STUFE])
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Regler = Regler.new()
		kopie.zustandswert = zustandswert
		kopie.ki_dazu = ki_dazu
		kopie.fehler = Fehlerzaehler.new()
		return kopie

	func fork_verdrahten(port: KommandoPort) -> void:
		dienst = port as KommandoDienst


func _aufbau(speicher: FakeSpeicher) -> FensterAufbau:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	var regler: Regler = Regler.new()
	v.systeme = [regler]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T_S)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = 1
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var zustand: KernZustand = KernZustand.new(KernStatus.new())
	zustand.geladen()
	zustand.uhr_erreicht()
	var d: KommandoDienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler, zustand,
			FakeUhr.new(T_S), 10, JournalWeg.new(speicher))
	regler.dienst = d
	regler.fehler = v.fehler
	for zeit: int in [T_S, T_S + 2]:
		var e: Ereignis = Ereignis.new()
		e.zeit = zeit
		e.art = &"ki_probe"
		e.quelle = 77
		e.nummer = zeit - T_S
		assert_bool(v.lauf.ereignis_planen(e, PHASE_KI)).is_true()
	return FensterAufbau.bauen_auf(v, d, speicher)


func _senden(a: FensterAufbau, stufe: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten = {NUTZ_STUFE: stufe, KommandoDienst.NUTZ_EINGRIFF: 1}
	var spaet: Array[PruefErgebnis] = []
	var merken: Callable = func(e: PruefErgebnis) -> void: spaet.append(e)
	a.dienst.kommando_entschieden.connect(merken)
	var sofort: PruefErgebnis = a.zwischenstand.senden(k, T_S)
	a.speicher.ausliefern()
	a.dienst.kommando_entschieden.disconnect(merken)
	return spaet[0] if sofort.offen else sofort


func _summe(a: FensterAufbau) -> int:
	return KernFork.erzeugen(&"vergleich", KernFork.KEIN_ERSATZ, a.verlauf).zustand_pruefsumme()


func _kontrolle(a: FensterAufbau, fork: KernFork, ohne_id: int, halt_s: int, vor_log_index: int = -1) -> Kontrollverlauf:
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, a.verlauf.log, ohne_id, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = halt_s
	halt.vor_log_index = vor_log_index
	assert_bool(kontrolle.rechnen(halt)).is_true()
	return kontrolle


func _wert(fork: KernFork) -> int:
	return (fork.systeme()[0] as TestSystemBasis).zustandswert


# AC-21: live, nach dem Laden und im Kontrollverlauf ohne weggelassenen Eingriff entsteht derselbe Zustand. In T_S läuft
# ein KI-Kommando vor den Befehlen. Der Halt liegt einmal in der Sekunde der Befehle und einmal dahinter.
func test_befehle_einer_sekunde_gleich_nach_laden_und_im_kontrollverlauf(stufen: Array, angenommen: Array, halt_s: int,
		ende: int, _test_parameters := [
		[[1], [true], T_S, 11],
		[[1], [true], SPAETER_S, 21],
		[[1, 1], [true, false], SPAETER_S, 21],
		[[1, 3], [true, true], T_S, 13],
		[[1, 3], [true, true], SPAETER_S, 23],
		[[1, 3, 1], [true, true, true], T_S, 11],
		[[1, 3, 1], [true, true, true], SPAETER_S, 21],
		[[1, 1, 3], [true, false, true], SPAETER_S, 23],
		]) -> void:
	# Arrange
	var a: FensterAufbau = _aufbau(FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)

	# Act: live
	var antworten: Array = []
	for stufe: int in stufen:
		var e: PruefErgebnis = _senden(a, stufe)
		antworten.append(e.angenommen)
		if not e.angenommen:
			assert_str(String(e.grund)).is_equal("stufe_unveraendert")
	a.verlauf.lauf.bis(halt_s)

	# Assert: live
	assert_array(antworten).is_equal(angenommen)
	assert_int(a.wert()).is_equal(ende)
	assert_int(a.verlauf.fehler.wert).is_equal(0)

	# Act / Assert: neu laden
	var n: FensterAufbau = _aufbau(FakeSpeicher.new())
	n.besuch.oeffnen_feststellen(T_S)
	var eintraege: Array[JournalWiedergabe.Eintrag] = []
	var indizes: Array[int] = a.speicher.journal_log_indizes()
	for i: int in indizes.size():
		eintraege.append(JournalWiedergabe.Eintrag.aus_kommando(indizes[i], 1, a.speicher.journal_kommando(i)))
	assert_int(n.zwischenstand.wiedergeben(eintraege, 0, 1)).is_equal(angenommen.count(true))
	n.verlauf.lauf.bis(halt_s)
	assert_int(_summe(n)).override_failure_message("Laden: %d statt %d" % [n.wert(), a.wert()]).is_equal(_summe(a))

	# Act / Assert: Kontrollverlauf, der keinen Eingriff weglässt
	var kontrolle: Kontrollverlauf = _kontrolle(a, fork, KEINER, halt_s)
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	assert_int(fork.zustand_pruefsumme()).override_failure_message(
			"Kontrollverlauf: %d statt %d" % [_wert(fork), a.wert()]).is_equal(_summe(a))


# GDD Regel 13 und 17: Das KI-Kommando der Sekunde wirkt vor dem Befehl. Erst mit ihm (3 + 12 = 15) ist Stufe 3 gültig.
func test_einzelner_eingriff_sieht_das_ki_kommando_seiner_sekunde() -> void:
	var a: FensterAufbau = _aufbau(FakeSpeicher.new())
	(a.verlauf.systeme[0] as Regler).ki_dazu = 12
	a.besuch.oeffnen_feststellen(T_S)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)
	assert_bool(_senden(a, 3).angenommen).is_true()
	a.verlauf.lauf.bis(T_S)

	var kontrolle: Kontrollverlauf = _kontrolle(a, fork, KEINER, T_S)

	assert_int(a.wert()).is_equal(13)
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	assert_int(fork.zustand_pruefsumme()).is_equal(_summe(a))


# GDD Regel 17: Der weggelassene Eingriff fehlt, und der zweite derselben Sekunde wird gegen den Stand ohne ihn geprüft.
# Stufe 3 gilt am Anfang schon; ohne den ersten Befehl (1) ist der zweite (3) deshalb ungültig, der andere (2) gültig.
func test_ausgelassener_eingriff_vor_einem_zweiten_derselben_sekunde(zweite: int, ohne_erster: int, abgelehnt: int,
		halt_s: int, _test_parameters := [
		[3, 23, 1, SPAETER_S],
		[3, 13, 1, T_S],
		[2, 22, 0, SPAETER_S],
		[2, 12, 0, T_S],
		]) -> void:
	# Arrange
	var a: FensterAufbau = _aufbau(FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	var ohne_eins: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)
	var ohne_zwei: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)
	var eins: PruefErgebnis = _senden(a, 1)
	var zwei: PruefErgebnis = _senden(a, zweite)
	assert_bool(eins.angenommen and zwei.angenommen).is_true()
	a.verlauf.lauf.bis(halt_s)

	# Act
	var erste: Kontrollverlauf = _kontrolle(a, ohne_eins, eins.eingriff_id, halt_s)
	_kontrolle(a, ohne_zwei, zwei.eingriff_id, halt_s)

	# Assert
	assert_int(_wert(ohne_eins)).is_equal(ohne_erster)
	assert_int(erste.abgelehnte_indizes().size()).is_equal(abgelehnt)
	assert_int(_wert(ohne_zwei)).is_equal(a.wert() - a.wert() % 10 + 1)
	assert_int(ohne_eins.fehler_wert() + ohne_zwei.fehler_wert()).is_equal(0)


# Form (b) der Halt-Marke: Der neue Eingriff derselben Sekunde gehört nicht mehr zum Fenster, der frühere schon.
func test_halt_vor_dem_zweiten_eingriff_derselben_sekunde() -> void:
	var a: FensterAufbau = _aufbau(FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)
	_senden(a, 1)
	var zwei: PruefErgebnis = _senden(a, 3)

	_kontrolle(a, fork, KEINER, T_S, zwei.log_index)

	assert_int(_wert(fork)).is_equal(11)
