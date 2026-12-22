## Story simulationskern/077: Sind in der laufenden Sekunde noch Ereignisse der KI offen, laufen sie vor der Vergabe des
## Log-Index (GDD Regeln 11, 13 und 14). Journal und Log nennen dann denselben Index, und nach dem Laden wirkt jedes
## bestätigte Kommando. Mit echtem [KommandoDienst], [ZwischenstandAblauf] und [JournalWeg] über [FakeSpeicher].
extends GdUnitTestSuite

const T_S: int = 100_000
const RUECKSTAND_MAX_S: int = 10
const PHASE_KI: int = 10
const BESITZER_KI: int = 2


## Zählsystem mit einem KI-Zug, der über dieselbe Schnittstelle sendet wie der Spieler.
class KiZaehler extends FensterAufbau.Zaehler:
	var dienst: KommandoDienst = null
	## Grund, mit dem Spielerkommandos abgelehnt werden; leer nimmt an.
	var ablehnen: StringName = &""

	func ereignisarten() -> Array[StringName]:
		return [&"ki_probe"]

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		var k: Kommando = Kommando.new()
		k.art = FensterAufbau.ART_NORMAL
		k.besitzer = BESITZER_KI
		dienst.kommando_senden(k)

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = super.kommando_pruefen(kommando)
		if ablehnen != &"" and kommando.besitzer == KommandoDienst.BESITZER_SPIELER:
			ergebnis.angenommen = false
			ergebnis.grund = ablehnen
		return ergebnis

	func kopieren() -> Fachsystem:
		var kopie: KiZaehler = KiZaehler.new()
		kopie.zustandswert = zustandswert
		kopie.dienst = dienst
		kopie.ablehnen = ablehnen
		return kopie


var _uhr: FakeUhr = null


func before_test() -> void:
	_uhr = FakeUhr.new(T_S)


# Ein Verlauf in Live mit [param zuege] offenen KI-Zügen in der Sekunde T_S.
func _aufbau(zuege: int, speicher: FakeSpeicher) -> FensterAufbau:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	var ki: KiZaehler = KiZaehler.new()
	v.systeme = [ki]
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
	var d: KommandoDienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler, zustand, _uhr,
			RUECKSTAND_MAX_S, JournalWeg.new(speicher))
	ki.dienst = d
	for i: int in zuege:
		var e: Ereignis = Ereignis.new()
		e.zeit = T_S
		e.art = &"ki_probe"
		e.quelle = 77 + i
		assert_bool(v.lauf.ereignis_planen(e, PHASE_KI)).is_true()
	return FensterAufbau.bauen_auf(v, d, speicher)


func _ki(a: FensterAufbau) -> KiZaehler:
	return a.verlauf.systeme[0] as KiZaehler


func _besitzer(a: FensterAufbau) -> Array[int]:
	var liste: Array[int] = []
	for i: int in a.verlauf.log.groesse():
		liste.append(a.verlauf.log.eintrag(i).besitzer)
	return liste


# Sendet ein Spielerkommando und liefert alle Antworten des Speichers aus.
func _senden(a: FensterAufbau, eingriff: bool) -> PruefErgebnis:
	var spaet: Array[PruefErgebnis] = []
	var merken: Callable = func(e: PruefErgebnis) -> void: spaet.append(e)
	a.dienst.kommando_entschieden.connect(merken)
	var sofort: PruefErgebnis = a.zwischenstand.senden(FensterAufbau.kommando(eingriff), _uhr.jetzt_s())
	a.speicher.ausliefern()
	a.dienst.kommando_entschieden.disconnect(merken)
	return spaet[0] if sofort.offen else sofort


# Die Einträge des Journals, wie der Spielstand sie beim Laden übergibt.
func _journal(speicher: FakeSpeicher) -> Array[JournalWiedergabe.Eintrag]:
	var eintraege: Array[JournalWiedergabe.Eintrag] = []
	var indizes: Array[int] = speicher.journal_log_indizes()
	for i: int in indizes.size():
		eintraege.append(JournalWiedergabe.Eintrag.aus_kommando(indizes[i], 1, speicher.journal_kommando(i)))
	return eintraege


func test_offene_ki_zuege_laufen_vor_der_index_vergabe(zuege: int, erster_eingriff: bool,
		_test_parameters := [[0, true], [1, true], [3, true], [1, false], [3, false]]) -> void:
	# Arrange
	var a: FensterAufbau = _aufbau(zuege, FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)

	# Act
	var erstes: PruefErgebnis = _senden(a, erster_eingriff)
	var zweites: PruefErgebnis = _senden(a, true)

	# Assert
	assert_int(erstes.log_index).is_equal(zuege)
	assert_int(zweites.log_index).is_equal(zuege + 1)
	assert_array(a.speicher.journal_log_indizes()).is_equal([zuege, zuege + 1])
	assert_int(_besitzer(a).size()).is_equal(zuege + 2)
	assert_int(_besitzer(a)[zuege]).is_equal(KommandoDienst.BESITZER_SPIELER)
	assert_int(a.verlauf.fehler.wert).is_equal(0)

	# Act: neu laden, bevor ein Platz die Kommandos enthält
	var n: FensterAufbau = _aufbau(zuege, FakeSpeicher.new())
	n.besuch.oeffnen_feststellen(T_S)
	var angewendet: int = n.zwischenstand.wiedergeben(_journal(a.speicher), 0, 1)
	n.verlauf.lauf.bis(T_S)

	# Assert
	assert_int(angewendet).is_equal(2)
	assert_int(n.zwischenstand.wiedergabe_abbruch()).is_equal(-1)
	assert_int(n.wert()).is_equal(a.wert())
	assert_array(_besitzer(n)).is_equal(_besitzer(a))
	assert_int(n.verlauf.fehler.wert).is_equal(0)


# Beim Aufholen laufen die Züge der Sekunden dazwischen und die der Uhrsekunde vor der Vergabe.
func test_mit_rueckstand_gilt_dasselbe() -> void:
	var a: FensterAufbau = _aufbau(1, FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	var spaeter: Ereignis = Ereignis.new()
	spaeter.zeit = T_S + 3
	spaeter.art = &"ki_probe"
	spaeter.quelle = 90
	a.verlauf.lauf.ereignis_planen(spaeter, PHASE_KI)
	_uhr.setzen(T_S + 3)

	var ergebnis: PruefErgebnis = _senden(a, true)

	assert_int(ergebnis.log_index).is_equal(2)
	assert_array(a.speicher.journal_log_indizes()).is_equal([2])
	assert_int(a.verlauf.spielzeit.sekunden()).is_equal(T_S + 3)


# Geht die Uhr zurück, rechnet der Dienst die laufende Sekunde zu Ende, nie die Spielzeit zurück.
func test_uhr_hinter_der_spielzeit() -> void:
	var a: FensterAufbau = _aufbau(1, FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	_uhr.setzen(T_S - 5)

	var ergebnis: PruefErgebnis = _senden(a, true)

	assert_int(ergebnis.log_index).is_equal(1)
	assert_int(a.verlauf.spielzeit.sekunden()).is_equal(T_S)


# Ein abgelehntes Kommando verbraucht keinen Index; das nächste bekommt den Platz nach dem KI-Zug.
func test_abgelehntes_kommando_verbraucht_keinen_index() -> void:
	var a: FensterAufbau = _aufbau(1, FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	_ki(a).ablehnen = &"probe"

	var abgelehnt: PruefErgebnis = _senden(a, true)

	assert_str(String(abgelehnt.grund)).is_equal("probe")
	assert_array(_besitzer(a)).is_equal([BESITZER_KI])
	assert_array(a.speicher.journal_log_indizes()).is_empty()
	_ki(a).ablehnen = &""
	assert_int(_senden(a, true).log_index).is_equal(1)
	assert_int(a.verlauf.fehler.wert).is_equal(0)


# Außerhalb von Live rechnet ein Spielerkommando nichts voraus: Der Kern lehnt es ab, der KI-Zug bleibt offen.
func test_zu_grosser_rueckstand_rechnet_nichts_voraus() -> void:
	var a: FensterAufbau = _aufbau(1, FakeSpeicher.new())
	a.besuch.oeffnen_feststellen(T_S)
	_uhr.setzen(T_S + RUECKSTAND_MAX_S + 1)

	var ergebnis: PruefErgebnis = _senden(a, true)

	assert_str(String(ergebnis.grund)).is_equal(String(KommandoDienst.GRUND_NICHT_LIVE))
	assert_int(a.verlauf.log.groesse()).is_equal(0)
	assert_int(a.verlauf.schlange.groesse()).is_equal(1)


# Ein Journal aus einem Bau mit doppelt vergebenem Index: Die Wiedergabe endet dort und nennt die Stelle.
func test_doppelter_index_im_journal_nennt_die_stelle_des_abbruchs() -> void:
	var n: FensterAufbau = _aufbau(1, FakeSpeicher.new())
	n.besuch.oeffnen_feststellen(T_S)
	var erstes: Kommando = FensterAufbau.kommando(true)
	erstes.zeitstempel = T_S
	erstes.eingriff_id = 1
	erstes.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = 3600
	var zweites: Kommando = FensterAufbau.kommando(true)
	zweites.zeitstempel = T_S
	zweites.eingriff_id = 2
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, erstes),
			JournalWiedergabe.Eintrag.aus_kommando(2, 1, zweites)]

	assert_int(n.zwischenstand.wiedergeben(eintraege, 0, 1)).is_equal(0)

	assert_int(n.zwischenstand.wiedergabe_abbruch()).is_equal(0)
