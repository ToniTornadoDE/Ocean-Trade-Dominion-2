## Wiedergabe aus Platz und Journal (Story 030): AC-43, AC-44, AC-61, AC-71 und die Gegenprobe
## zu Befund K1 (Kommandoart als Name). Der gesicherte Stand ist ein tiefes Duplikat des Verlaufs
## ([KernFork]); die echte Abschnittsübernahme beim Laden folgt mit Story 032. Die Prüfsumme läuft
## über die Abschnitte der Systeme plus Besitz, Zufall, Log und E.
extends GdUnitTestSuite

const T: int = 100
const ZIEL: int = T + 50
const SEED: int = 123456
const ART_ZUG: StringName = &"test_zug"
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const SCHLUESSEL_TERMINE: StringName = &"ereignisse"
# Log-Index des ersten Kommandos nach dem Platz (AC-71: Eintrag 101).
const LOG_ENDE: int = 101
# Fake-Wanduhr des Testgerüsts: Millisekunden je Ereignis und Sicherungsfrist (nachhol_sicherung_s).
const WANDUHR_JE_EREIGNIS_MS: int = 1000
const NACHHOL_SICHERUNG_MS: int = 2000

var _v: KernFork.Verlauf
var _dienst: KommandoDienst


func before_test() -> void:
	_v = _verlauf_bauen()
	_dienst = _dienst_zu(_v)


func _verlauf_bauen() -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	var zeiten: Array[int] = [T + 10, T + 20, T + 30, T + 40]
	var termine: TestSystemTermine = TestSystemTermine.new(SCHLUESSEL_TERMINE, ART_ZUG, zeiten)
	v.systeme = [TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS), termine]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	for ereignis: Ereignis in termine.geplante_ereignisse():
		assert_bool(v.lauf.ereignis_planen(ereignis, 10)).is_true()
	# Der Platz enthält schon LOG_ENDE Kommandos im Log (Log-Index 0 bis 100).
	for i: int in LOG_ENDE:
		v.log.anhaengen(_kommando(2))
	return v


func _dienst_zu(v: KernFork.Verlauf) -> KommandoDienst:
	return KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)


func _kommando(besitzer: int = 1) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = besitzer
	return k


# Der ununterbrochene Lauf: sendet zu den Zeiten ein Kommando und läuft bis zur Zielzeit.
func _ununterbrochen(sendezeiten: Array[int]) -> int:
	var v: KernFork.Verlauf = _verlauf_bauen()
	var dienst: KommandoDienst = _dienst_zu(v)
	for zeit: int in sendezeiten:
		v.lauf.bis(zeit)
		assert_bool(dienst.kommando_senden(_kommando()).angenommen).is_true()
	v.lauf.bis(ZIEL)
	return _summe(v.systeme, v.besitz, v.zufall, v.log, v.fehler, v.schlange, v.spielzeit)


func _summe(systeme: Array[Fachsystem], besitz: Besitz, zufall: ZufallZustand, log: KommandoLog,
		fehler: Fehlerzaehler, schlange: EreignisWarteschlange, zeit: Spielzeit) -> int:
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
	besitz.abschnitt_schreiben(rest)
	zufall.abschnitt_schreiben(rest)
	rest.ganzzahl(log.groesse())
	rest.ganzzahl(fehler.wert)
	rest.ganzzahl(schlange.groesse())
	rest.ganzzahl(zeit.sekunden())
	rest.liste(log.als_wertbaum())
	schreiber.append(rest)
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _summe_fork(fork: KernFork) -> int:
	return _summe(fork.systeme(), fork.besitz(), fork.zufall_zustand(),
			fork._log, fork._fehler, fork._schlange, fork._spielzeit)


# Ein gültiger Journal-Eintrag mit Zeitstempel und Besitzer 1.
func _eintrag(log_index: int, generation: int, zeitstempel: int) -> JournalWiedergabe.Eintrag:
	var k: Kommando = _kommando()
	k.zeitstempel = zeitstempel
	return JournalWiedergabe.Eintrag.aus_kommando(log_index, generation, k)


func _beschaedigt(log_index: int, generation: int) -> JournalWiedergabe.Eintrag:
	var e: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.new()
	e.log_index = log_index
	e.generation = generation
	return e


func _wiedergeben(platz: KernFork, eintraege: Array[JournalWiedergabe.Eintrag], basis: int,
		geloescht: Array[int] = []) -> JournalWiedergabe.Ergebnis:
	var loeschen: Callable = func(ab: int) -> void: geloescht.append(ab)
	return JournalWiedergabe.anwenden(eintraege, LOG_ENDE, basis, platz.kommandos as KommandoDienst,
			platz._lauf, loeschen)


# AC-43
func test_ac43_abbruch_im_nachholen_beginnt_beim_letzten_gesicherten_stand_und_endet_gleich() -> void:
	# Arrange: ununterbrochener Lauf als Vergleich
	var erwartet: int = _ununterbrochen([])
	# Act: Nachholen mit Sicherung am Ereignisrand nach der Fake-Wanduhr; Abbruch nach 3 Ereignissen
	var wanduhr_ms: int = 0
	var letzte_sicherung_ms: int = 0
	var sicherungen: int = 0
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var gelaufen: int = 0
	while gelaufen < 3:
		if _v.lauf.schritt(ZIEL) != EreignisLauf.SCHRITT_GELAUFEN:
			break
		gelaufen += 1
		wanduhr_ms += WANDUHR_JE_EREIGNIS_MS
		if wanduhr_ms - letzte_sicherung_ms >= NACHHOL_SICHERUNG_MS:
			letzte_sicherung_ms = wanduhr_ms
			platz = KernFork.erzeugen(&"platz", 0, _v)
			sicherungen += 1
	assert_int(gelaufen).is_equal(3)
	assert_int(sicherungen).is_equal(1)
	# Assert: Neuladen beginnt beim Stand nach 2 Ereignissen (Spielzeit T + 20) und endet gleich
	assert_int(platz.spielzeit_s()).is_equal(T + 20)
	platz.bis(ZIEL)
	assert_int(_summe_fork(platz)).is_equal(erwartet)


# AC-44
func test_ac44_gesichertes_kommando_wirkt_nach_neuladen_an_seinem_log_index() -> void:
	# Arrange: Platz vor dem Kommando; ununterbrochener Lauf sendet es bei T + 25
	_v.lauf.bis(T + 25)
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var erwartet: int = _ununterbrochen([T + 25])
	# Act: Neuladen: Platz plus Journal-Eintrag 101
	var eintraege: Array[JournalWiedergabe.Eintrag] = [_eintrag(LOG_ENDE, 1, T + 25)]
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(platz, eintraege, 1)
	assert_int(ergebnis.angewendet).is_equal(1)
	assert_int(platz.log_groesse()).is_equal(LOG_ENDE + 1)
	platz.bis(ZIEL)
	# Assert: Log, Zähler und Prüfsumme gleichen dem ununterbrochenen Lauf
	assert_int(platz._log.naechster_index()).is_equal(LOG_ENDE + 1)
	assert_int(platz.fehler_wert()).is_equal(0)
	assert_int(_summe_fork(platz)).is_equal(erwartet)


# AC-61
func test_ac61_beschaedigter_eintrag_beendet_die_wiedergabe_und_wird_samt_dahinter_geloescht() -> void:
	# Arrange: älterer Platz (T + 10), drei Kommandos im Journal, das mittlere beschädigt
	_v.lauf.bis(T + 10)
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var erwartet: int = _ununterbrochen([T + 15])
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		_eintrag(LOG_ENDE, 1, T + 15), _beschaedigt(LOG_ENDE + 1, 1), _eintrag(LOG_ENDE + 2, 1, T + 35)]
	var geloescht: Array[int] = []
	# Act
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(platz, eintraege, 1, geloescht)
	platz.bis(ZIEL)
	# Assert: nur der Eintrag vor der Beschädigung wirkte; ab dem beschädigten ist gelöscht
	assert_int(ergebnis.angewendet).is_equal(1)
	assert_str(String(ergebnis.stopp)).is_equal(String(JournalWiedergabe.STOPP_BESCHAEDIGT))
	assert_int(ergebnis.geloescht_ab).is_equal(LOG_ENDE + 1)
	assert_array(geloescht).is_equal([LOG_ENDE + 1])
	assert_int(_summe_fork(platz)).is_equal(erwartet)


func test_ac61_speicher_waehlt_aelteren_platz_und_loescht_beschaedigten_eintrag_samt_dahinter() -> void:
	# Arrange: zwei Plätze, der neuere beschädigt; Journal mit drei Einträgen, der mittlere beschädigt
	var speicher: FakeSpeicher = FakeSpeicher.new()
	speicher.laden_starten(null)
	speicher.platz_schreiben({}, PlatzKopf.new())
	speicher.platz_schreiben({}, PlatzKopf.new())
	for i: int in 3:
		speicher.journal_anhaengen(LOG_ENDE + i, _kommando())
	var aelterer: StringName = &"A" if speicher.platz_nummer(&"A") < speicher.platz_nummer(&"B") else &"B"
	var neuerer: StringName = &"B" if aelterer == &"A" else &"A"
	speicher.platz_beschaedigen(neuerer)
	speicher.eintrag_beschaedigen(1)
	# Act
	speicher.laden_starten(null)
	# Assert
	assert_str(String(speicher.gewaehlter_platz())).is_equal(String(aelterer))
	assert_array(speicher.journal_log_indizes()).is_equal([LOG_ENDE])


# AC-71
func test_ac71_platz_aus_dem_nachholen_traegt_basis_4_und_eintrag_101_wirkt() -> void:
	# Arrange: Generation 5 übernahm Eintrag 101 (Generation 4) und schreibt im Nachholen vor T + 25
	var basis: int = JournalWiedergabe.basis_berechnen(5, [4])
	assert_int(basis).is_equal(4)
	_v.lauf.bis(T + 20)
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var erwartet: int = _ununterbrochen([T + 25])
	# Act: Neuladen als Generation 6; ein Eintrag aus Generation 3 und ein älterer Doppelgänger zählen nicht
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		_eintrag(LOG_ENDE, 3, T + 99), _eintrag(LOG_ENDE, 4, T + 25), _eintrag(LOG_ENDE, 5, T + 77)]
	eintraege.pop_back()
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(platz, eintraege, basis)
	platz.bis(ZIEL)
	# Assert
	assert_int(ergebnis.angewendet).is_equal(1)
	assert_int(_summe_fork(platz)).is_equal(erwartet)


func test_basis_ohne_offene_eintraege_ist_die_eigene_generation() -> void:
	assert_int(JournalWiedergabe.basis_berechnen(6, [])).is_equal(6)
	assert_int(JournalWiedergabe.basis_berechnen(6, [5, 4, 7])).is_equal(4)


func test_gleicher_log_index_hoehere_generation_gilt_und_ausgabe_ist_aufsteigend() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		_eintrag(LOG_ENDE + 1, 4, T + 30), _eintrag(LOG_ENDE, 4, T + 20), _eintrag(LOG_ENDE, 5, T + 21)]
	var stopp: Array[int] = []
	var gewaehlt: Array[JournalWiedergabe.Eintrag] = JournalWiedergabe.auswaehlen(eintraege, LOG_ENDE, 4, stopp)
	assert_int(gewaehlt.size()).is_equal(2)
	assert_int(gewaehlt[0].log_index).is_equal(LOG_ENDE)
	assert_int(gewaehlt[0].generation).is_equal(5)
	assert_int(gewaehlt[1].log_index).is_equal(LOG_ENDE + 1)
	assert_int(stopp[0]).is_equal(-1)


func test_eintrag_unter_basis_oder_im_platz_enthalten_wirkt_nicht() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		_eintrag(LOG_ENDE - 1, 9, T), _eintrag(LOG_ENDE, 3, T + 20)]
	var stopp: Array[int] = []
	assert_int(JournalWiedergabe.auswaehlen(eintraege, LOG_ENDE, 4, stopp).size()).is_equal(0)


# Gegenprobe zu Befund K1: eine Kommandoart als Nummer ist nicht lesbar und beendet die Wiedergabe.
func test_k1_kommandoart_als_nummer_beendet_die_wiedergabe_und_wird_geloescht() -> void:
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var numerisch: JournalWiedergabe.Eintrag = _eintrag(LOG_ENDE, 1, T + 15)
	(numerisch.baum as Dictionary)["art"] = 7
	var geloescht: Array[int] = []
	var eintraege: Array[JournalWiedergabe.Eintrag] = [numerisch]
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(platz, eintraege, 1, geloescht)
	assert_int(ergebnis.angewendet).is_equal(0)
	assert_array(geloescht).is_equal([LOG_ENDE])
	assert_int(platz.log_groesse()).is_equal(LOG_ENDE)
	assert_object(JournalWiedergabe.kommando_lesen({"art": "test_kommando_b", "besitzer": 1,
			"zeitstempel": T, "eingriff_id": 0, "nutzdaten": {}})).is_not_null()
	assert_object(JournalWiedergabe.kommando_lesen({"art": 7, "besitzer": 1,
			"zeitstempel": T, "eingriff_id": 0, "nutzdaten": {}})).is_null()


func test_luecke_im_log_index_beendet_die_wiedergabe_ohne_zu_loeschen() -> void:
	var platz: KernFork = KernFork.erzeugen(&"platz", 0, _v)
	var geloescht: Array[int] = []
	var eintraege: Array[JournalWiedergabe.Eintrag] = [_eintrag(LOG_ENDE + 2, 1, T + 15)]
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(platz, eintraege, 1, geloescht)
	assert_str(String(ergebnis.stopp)).is_equal(String(JournalWiedergabe.STOPP_LUECKE))
	assert_int(ergebnis.angewendet).is_equal(0)
	assert_array(geloescht).is_empty()
