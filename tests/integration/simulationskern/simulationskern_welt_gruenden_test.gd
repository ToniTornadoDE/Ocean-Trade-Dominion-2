## Gründung einer neuen Welt im Kern (Story 042; ADR-0001 Entscheidung 7, GDD States and
## Transitions). Das GDD hat dazu kein eigenes AC; die Kriterien stammen aus der Story.
extends GdUnitTestSuite

const T: int = 1000
const SEED: int = 20261213
const ART: StringName = TestSystemKommandos.ART_B

## Zeichnet Hook-Aufrufe auf und schreibt den Startzustand aus Seed und Heimathafen.
class Rekorder extends TestSystemBasis:
	var ablauf: Array[String]

	func _init(schluessel_: StringName, ablauf_: Array[String]) -> void:
		super._init(schluessel_)
		ablauf = ablauf_

	func startzustand_anlegen(gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
		ablauf.append("start:%s" % _schluessel)
		zustandswert = gruendung.welt_seed % 1000003 + gruendung.heimathafen

	func nach_laden_ableiten(_lesesichten: LesesichtRegister) -> void:
		ablauf.append("ableiten:%s" % _schluessel)


class ProtokollNachweis extends NachweisPort:
	var zuruecksetzungen: Array = []

	func naechste_grenze_s() -> int:
		return -1

	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
		pass

	func zielzeit_bestaetigt(_t_ziel: int) -> void:
		pass

	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
		pass

	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		return []

	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void: pass

	func besuch_begonnen(_spielzeit_s: int) -> void: pass

	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void:
		pass

	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
		pass

	func zuruecksetzen(fensterdaten: Variant) -> void:
		zuruecksetzungen.append(fensterdaten)

	func fensterdaten_lesen() -> Variant:
		return null


class Aufbau extends RefCounted:
	var ablauf_log: Array[String] = []
	var systeme: Array[Fachsystem] = []
	var status: KernStatus = KernStatus.new()
	var zustand: KernZustand
	var spielzeit: Spielzeit = Spielzeit.new(5)
	var uhr: FakeUhr = FakeUhr.new(T)
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var nachweis: ProtokollNachweis = ProtokollNachweis.new()
	var log: KommandoLog = KommandoLog.new()
	var verworfen: Array[int] = []
	var nachholen: Nachholen
	var ablauf: GruendungAblauf
	var dienst: KommandoDienst
	var antworten: Array[StringName] = []


func _aufbauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.zustand = KernZustand.new(a.status)
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		if schluessel == &"wirtschaft":
			a.systeme.append(TestSystemKommandos.new(schluessel))
		else:
			a.systeme.append(Rekorder.new(schluessel, a.ablauf_log))
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lauf: EreignisLauf = EreignisLauf.new(schlange, a.spielzeit, fehler, a.systeme, 100)
	a.nachholen = Nachholen.new(lauf, a.spielzeit, FakeScheibe.new(), a.zustand, KernEinstellungen.new())
	var verworfen: Array[int] = a.verworfen
	var spielzeit: Spielzeit = a.spielzeit
	a.ablauf = GruendungAblauf.new(a.speicher, a.zustand, a.status, a.systeme, a.nachweis,
			a.nachholen, a.spielzeit, a.uhr, null, func(start_s: int) -> void:
				verworfen.append(start_s)
				spielzeit.zuruecksetzen(start_s))
	var journal: JournalWeg = JournalWeg.new(a.speicher)
	a.dienst = KommandoDienst.new(a.systeme, lauf, a.spielzeit, Besitz.new(), a.log, fehler,
			a.zustand, a.uhr, 0, journal)
	var antworten: Array[StringName] = a.antworten
	a.ablauf.abgeschlossen.connect(func(e: StringName) -> void: antworten.append(e))
	# Alte Welt: Live.
	a.zustand.geladen()
	a.zustand.uhr_erreicht()
	return a


func _gruendung(welt_seed: int = SEED) -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = welt_seed
	return g


func _spieler_kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


func _summe(a: Aufbau) -> String:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in a.systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(e.ok).is_true()
	return e.als_text()


# AC-1
func test_laufende_gruendung_liefert_minus_eins_und_aendert_nichts() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	var id: int = a.ablauf.welt_gruenden(_gruendung())
	assert_int(id).is_greater_equal(0)
	var eintraege: int = a.ablauf_log.size()
	assert_int(a.ablauf.welt_gruenden(_gruendung(7))).is_equal(-1)
	assert_int(a.ablauf_log.size()).is_equal(eintraege)
	assert_int(a.speicher.aufrufe(FakeSpeicher.Aufruf.ANLEGEN)).is_equal(1)
	assert_int(a.ablauf.welt_seed()).is_equal(SEED)
	assert_int(a.nachweis.zuruecksetzungen.size()).is_equal(1)


# AC-2
func test_gruendung_laeuft_in_laden_mit_systemordnung_und_ohne_log() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	a.ablauf.welt_gruenden(_gruendung())
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LADEN)
	assert_str(a.status.grund).is_equal(GruendungAblauf.GRUND_GRUENDUNG)
	assert_array(a.verworfen).is_equal([T])
	assert_int(a.spielzeit.sekunden()).is_equal(T)
	assert_array(a.nachweis.zuruecksetzungen).is_equal([null])
	var erwartet: Array[String] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		if schluessel != &"wirtschaft":
			erwartet.append("start:%s" % schluessel)
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		if schluessel != &"wirtschaft":
			erwartet.append("ableiten:%s" % schluessel)
	assert_str(a.ablauf_log[0]).is_equal("start:identitaet")
	assert_array(a.ablauf_log).is_equal(erwartet)
	assert_int(a.log.groesse()).is_equal(0)
	var ergebnis: PruefErgebnis = a.dienst.kommando_senden(_spieler_kommando())
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(ergebnis.grund).is_equal(KernZustand.GRUND_NICHT_LIVE)
	assert_int(a.log.groesse()).is_equal(0)


# AC-3, Antwort ok (Gegenprobe Normalfall)
func test_antwort_ok_geht_nach_live_ohne_scheiben() -> void:
	var a: Aufbau = _aufbauen()
	a.ablauf.welt_gruenden(_gruendung())
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LIVE)
	assert_str(a.status.grund).is_equal(&"")
	assert_int(a.nachholen.scheiben()).is_equal(0)
	assert_bool(a.ablauf.ohne_sicherung()).is_false()
	assert_array(a.antworten).is_equal([&"ok"])
	assert_bool(a.dienst.kommando_senden(_spieler_kommando()).angenommen).is_true()


# AC-3, verspätete Antwort ok
func test_verspaetete_antwort_ok_geht_nach_live() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	a.ablauf.welt_gruenden(_gruendung())
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LADEN)
	a.speicher.ausliefern()
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LIVE)
	assert_bool(a.ablauf.laeuft()).is_false()


# AC-3, nicht_verfuegbar
func test_nicht_verfuegbar_geht_ohne_sicherung_nach_live() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	a.ablauf.welt_gruenden(_gruendung())
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LIVE)
	assert_bool(a.ablauf.ohne_sicherung()).is_true()
	var ergebnis: PruefErgebnis = a.dienst.kommando_senden(_spieler_kommando())
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(ergebnis.grund).is_equal(JournalWeg.GRUND_NICHT_GESICHERT)


# AC-3, gescheitert
func test_gescheitert_bleibt_in_laden_mit_leeren_lesesichten_und_sperrt() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.SCHEITERN)
	a.ablauf.welt_gruenden(_gruendung())
	var sichten: LesesichtRegister = a.ablauf.lesesichten()
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LADEN)
	assert_str(a.status.grund).is_equal(GruendungAblauf.GRUND_GESCHEITERT)
	assert_object(sichten.sicht(&"identitaet")).is_null()
	assert_bool(a.dienst.kommando_senden(_spieler_kommando()).angenommen).is_false()
	assert_int(a.ablauf.welt_gruenden(_gruendung())).is_equal(-1)
	assert_int(a.speicher.aufrufe(FakeSpeicher.Aufruf.ANLEGEN)).is_equal(1)
	assert_str(a.status.grund).is_equal(GruendungAblauf.GRUND_GESCHEITERT)
	# Der Fake-Speicher sperrt bis zum nächsten Laden weiter; der Ablauf reicht seinen Aufruf durch.
	a.ablauf.neu_geladen()
	assert_int(a.ablauf.welt_gruenden(_gruendung())).is_equal(-1)


# AC-3, woanders geöffnet
func test_woanders_geoeffnet_bleibt_in_laden_mit_eigenem_grund() -> void:
	var a: Aufbau = _aufbauen()
	a.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.WOANDERS_GEOEFFNET)
	a.ablauf.welt_gruenden(_gruendung())
	assert_str(a.zustand.zustand()).is_equal(KernZustand.LADEN)
	assert_str(a.status.grund).is_equal(GruendungAblauf.GRUND_WOANDERS)
	assert_array(a.antworten).is_equal([&"woanders_geoeffnet"])
	assert_int(a.ablauf.welt_gruenden(_gruendung())).is_equal(-1)


# AC-4
func test_gleicher_seed_gleiche_pruefsumme() -> void:
	var a: Aufbau = _aufbauen()
	var b: Aufbau = _aufbauen()
	a.ablauf.welt_gruenden(_gruendung())
	b.ablauf.welt_gruenden(_gruendung())
	assert_str(_summe(a)).is_equal(_summe(b))
	var c: Aufbau = _aufbauen()
	c.ablauf.welt_gruenden(_gruendung(SEED + 1))
	assert_str(_summe(c)).is_not_equal(_summe(a))
